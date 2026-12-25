// bounds-checking: port of llvm/lib/Transforms/Instrumentation/BoundsChecking.cpp (BoundsCheckingPass::run,
// addBoundsChecking, getBoundsCheckCond, InsertTrap, InsertCall, insertBoundsCheck, getRuntimeCallName, the
// NoSanitizeInserter, -bounds-checking-single-trap) and parseBoundsCheckingOptions
// (llvm/lib/Passes/PassBuilder.cpp) with StringRef::getAsInteger<int8_t>(0, ...) (llvm/lib/Support/StringRef.cpp).
// Sizes and offsets come from object_size_eval.goose's ObjectSizeOffsetEvaluator (RoundToAlign,
// ExactUnderlyingSizeAndOffset); ranges from ScalarEvolution. The IRBuilder<TargetFolder, NoSanitizeInserter> is
// object_size_eval.goose's tfb_* with tfb.nosan set.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import apint;
import datalayout;
import pm;
import constrange;
import scev;
import scev_create;
import scev_range;
import simplifycfg;
import build_libcalls;
import ic;
import ic_common;
import object_size_eval;
import passmgr;
import tli;

// BoundsCheckingPass::Options, packed into the pass argument
let BC_RT = 1;            // Rt present
let BC_MIN_RT = 2;        // Rt->MinRuntime
let BC_MAY_RETURN = 4;    // Rt->MayReturn
let BC_PRESERVE = 8;      // Rt->HandlerPreserveAllRegs
let BC_MERGE = 16;
let BC_GUARD = 32;        // GuardKind present; the int8_t in bits 8..15

// StringRef::getAsInteger(0, Id) for an int8_t: (ok, value)
fn bc_get_as_int8(s0: const u8[:]) -> bool, i64 {
    var s = s0;
    var neg = false;
    if s.len > 0 && s[0] == '-' { neg = true; s = s[1..]; }
    // getAutoSenseRadix
    var radix: u64 = 10;
    if s.len >= 2 && s[0] == '0' && (s[1] == 'x' || s[1] == 'X') { radix = 16; s = s[2..]; }
    else if s.len >= 2 && s[0] == '0' && (s[1] == 'b' || s[1] == 'B') { radix = 2; s = s[2..]; }
    else if s.len >= 2 && s[0] == '0' && s[1] == 'o' { radix = 8; s = s[2..]; }
    else if s.len >= 2 && s[0] == '0' && s[1] >= '0' && s[1] <= '9' { radix = 8; s = s[1..]; }
    if s.len == 0 { return false, 0; }
    var v: u64 = 0;
    for c in s {
        var d: u64 = 99;
        if c >= '0' && c <= '9' { d = (c - '0') as u64; }
        else if c >= 'a' && c <= 'z' { d = (c - 'a') as u64 + 10; }
        else if c >= 'A' && c <= 'Z' { d = (c - 'A') as u64 + 10; }
        if d >= radix { return false, 0; }
        // overflow of unsigned long long
        if v > (0xFFFFFFFFFFFFFFFF - d) / radix { return false, 0; }
        v = v * radix + d;
    }
    // getAsSignedInteger: the magnitude must fit a long long; then the int8_t range
    if v > 0x7FFFFFFFFFFFFFFF { return false, 0; }
    let x = if neg { -(v as i64) } else { v as i64 };
    if x < -128 || x > 127 { return false, 0; }
    return true, x;
}

// parseBoundsCheckingOptions(Params)
fn bounds_checking_parse(params: const u8[:]) -> i32 {
    var o: i32 = 0;
    var rest = params;
    while rest.len > 0 {
        var e: i64 = 0;
        while e < rest.len && rest[e] != ';' { e++; }
        let p = rest[..e];
        rest = if e < rest.len { rest[e + 1..] } else { "" };
        if p == "trap" {
            o &= ~(BC_RT | BC_MIN_RT | BC_MAY_RETURN | BC_PRESERVE);
        } else if p == "rt" {
            o = (o & ~(BC_RT | BC_MIN_RT | BC_MAY_RETURN | BC_PRESERVE)) | BC_RT | BC_MAY_RETURN;
        } else if p == "rt-abort" {
            o = (o & ~(BC_RT | BC_MIN_RT | BC_MAY_RETURN | BC_PRESERVE)) | BC_RT;
        } else if p == "min-rt" {
            o = (o & ~(BC_RT | BC_MIN_RT | BC_MAY_RETURN | BC_PRESERVE)) | BC_RT | BC_MIN_RT | BC_MAY_RETURN;
        } else if p == "min-rt-abort" {
            o = (o & ~(BC_RT | BC_MIN_RT | BC_MAY_RETURN | BC_PRESERVE)) | BC_RT | BC_MIN_RT;
        } else if p == "merge" {
            o |= BC_MERGE;
        } else if p == "handler-preserve-all-regs" {
            if (o & BC_RT) != 0 { o |= BC_PRESERVE; }
        } else {
            var q: i64 = 0;
            while q < p.len && p[q] != '=' { q++; }
            let pe = p[..q];
            let val = if q < p.len { p[q + 1..] } else { "" };
            let ok, id = bc_get_as_int8(val);
            if pe == "guard" && ok {
                o = (o & 0xFF) | BC_GUARD | (((id & 0xFF) as i32) << 8);
            } else {
                perr_pipeline(str("invalid BoundsChecking pass parameter '", p, "'"));
            }
        }
    }
    return o;
}

// Opts.GuardKind (an int8_t)
fn bc_guard_kind(o: i32) -> i64 { let g = ((o >> 8) & 0xFF) as i64; return if g >= 128 { g - 256 } else { g }; }

var bc_trap_inst: i32[>..<];   // TrapInfo
var bc_trap_or: i32[>..<];

// getBoundsCheckCond(Ptr, InstVal, ...): -1 = nullptr
fn bc_get_bounds_check_cond(ptr: i32, ival: i32) -> i32 {
    let vt = vals[ival].ty;
    let needed = dl_store_size(vt);
    let needed_scalable = dl_ty_scalable(vt);
    let so = ose_compute(ptr);
    if !sov_both(so) { return -1; }
    let size = so.size;
    let off = so.off;
    let size_ci = if vals[size].kind == VK_CINT { size } else { -1 };
    let it = ic::dl_index_type(vals[ptr].ty);
    let needed_val = tfb_type_size(it, needed, needed_scalable);
    let size_r = sc_get_unsigned_range(sc_get_scev(size));
    let off_r = sc_get_unsigned_range(sc_get_scev(off));
    let need_r = sc_get_unsigned_range(sc_get_scev(needed_val));
    // Offset >= 0; Size >= Offset (unsigned); Size - Offset >= NeededSize (unsigned)
    let obj_size = tfb_sub(size, off);
    let cmp2 = if ap_uge(rg_umin(size_r), rg_umax(off_r)) { c_false() } else { tfb_icmp(36, size, off) };
    let cmp3 = if ap_uge(rg_umin(rg_sub(size_r, off_r)), rg_umax(need_r)) { c_false() } else { tfb_icmp(36, obj_size, needed_val) };
    var orv = tfb_or(cmp2, cmp3);
    if (size_ci < 0 || ap_is_neg(ci_ap(size_ci))) && ap_is_neg(rg_smin(size_r)) {
        let cmp1 = tfb_icmp(40, off, c_int_ty(it, 0));
        orv = tfb_or(cmp1, orv);
    }
    return orv;
}

// getRuntimeCallName(Opts.Rt)
fn bc_runtime_call_name(o: i32, nm: u8[>..]&) {
    nm.append("__ubsan_handle_local_out_of_bounds");
    if (o & BC_MIN_RT) != 0 { nm.append("_minimal"); }
    if (o & BC_MAY_RETURN) == 0 { nm.append("_abort"); }
    else if (o & BC_PRESERVE) != 0 { nm.append("_preserve"); }
}

fn bc_call_attrs(nomerge: bool, noreturn: bool) -> i32 {
    var xs: i32[>..<] = [];
    if nomerge { xs.push(attr_enum(AK_NoMerge)); }
    xs.push(attr_enum(AK_NoUnwind));
    if noreturn { xs.push(attr_enum(AK_NoReturn)); }
    return alist_get([aset_get(xs)]);
}

// the GetTrapBB callback
var bc_reuse_trap: i32 = -1;
fn bc_get_trap_bb(fv: i32, o: i32, dl: i32, cont: i32) -> i32 {
    if bc_reuse_trap >= 0 { return bc_reuse_trap; }
    let trap = create_block_after(fv, -1, "trap");
    let saved = tfb;
    tfb = TFB { bb: trap, pos: -1, head: false, dl: dl, nosan: true, record: false };
    let debug_trap = (o & BC_MERGE) == 0;
    let rt = (o & BC_RT) != 0;
    let may_return = rt && (o & BC_MAY_RETURN) != 0;
    var call: i32 = -1;
    if rt {
        // InsertCall(IRB, MayReturn, Name): getOrInsertFunction(Name, {nounwind[, noreturn]}, void())
        var nm: u8[>..] = [];
        bc_runtime_call_name(o, nm);
        let none: i32[0] = [];
        let fty = ty_func_of(T_VOID, none[..], false);
        let fal = bc_call_attrs(false, !may_return);
        let callee = module_get_or_insert_function(nm, fty, fal);
        let ci = create_inst(OP_CALL, T_VOID, [callee]);
        insts[inst_of(ci)].ty2 = fty;
        call = tfb_insert(ci, "");
    } else if !debug_trap {
        let none: i32[0] = [];
        call = tfb_intrinsic(IID_trap as i64, none[..], none[..]);
    } else {
        // InsertTrap: the guard kind, else the function's block count, at most 255 (as uint64_t)
        var imm: u64 = func_block_count(fv) as u64;
        if (o & BC_GUARD) != 0 { imm = bc_guard_kind(o) as! u64; }
        if imm > 255 { imm = 255; }
        let none: i32[0] = [];
        call = tfb_intrinsic(IID_ubsantrap as i64, none[..], [c_int(T_I8, imm as i64)]);
    }
    // addFnAttr(NoMerge) when DebugTrapBB, setDoesNotThrow, setDoesNotReturn when it may not return
    insts[inst_of(call)].attrs = bc_call_attrs(debug_trap, !may_return);
    if dl >= 0 { inst_set_md(call, MDK_DBG, dl); }
    if may_return {
        tfb_insert(create_inst(OP_BR, T_VOID, [cont]), "");
    } else {
        tfb_insert(create_inst(OP_UNREACHABLE, T_VOID, []), "");
    }
    if rt && (o & BC_PRESERVE) != 0 && may_return { insts[inst_of(call)].cc = 15; }   // CallingConv::PreserveAll
    if !may_return && flag_bool("bounds-checking-single-trap", false) && !debug_trap { bc_reuse_trap = trap; }
    tfb = saved;
    return trap;
}

// insertBoundsCheck(Or, IRB, GetTrapBB)
fn bc_insert_bounds_check(fv: i32, o: i32, inst: i32, orv: i32) {
    let is_c = vals[orv].kind == VK_CINT;
    if is_c && cint_is_zero(orv) { return; }
    let old = inst_parent(inst);
    let dl = inst_get_md(inst, MDK_DBG);
    let cont = split_block(old, inst, "");
    scf_erase(block_terminator(old));
    let trap = bc_get_trap_bb(fv, o, dl, cont);
    if is_c {
        block_append_inst(old, create_inst(OP_BR, T_VOID, [trap]));
        return;
    }
    block_append_inst(old, create_inst(OP_CONDBR, T_VOID, [orv, trap, cont]));
}

// BoundsCheckingPass::run / addBoundsChecking
fn bounds_checking_run(fv: i32, o: i32) -> u32 {
    if func_has_fn_attr(fv, AK_NoSanitizeBounds) { return PA_ALL; }
    tli_cur_fn = fv;   // AM.getResult<TargetLibraryAnalysis>(F)
    scev_get(fv);
    ose_begin();
    bc_trap_inst.clear();
    bc_trap_or.clear();
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            // BuilderTy IRB(I.getParent(), BasicBlock::iterator(&I), TargetFolder(DL))
            tfb = TFB { bb: inst_parent(i), pos: i, head: false, dl: inst_get_md(i, MDK_DBG), nosan: true, record: false };
            var orv: i32 = -1;
            let op_ = iop(i);
            if op_ == OP_LOAD {
                if !inst_is_volatile(i) { orv = bc_get_bounds_check_cond(op(i, 0), i); }
            } else if op_ == OP_STORE {
                if !inst_is_volatile(i) { orv = bc_get_bounds_check_cond(op(i, 1), op(i, 0)); }
            } else if op_ == OP_CMPXCHG {
                if !inst_is_volatile(i) { orv = bc_get_bounds_check_cond(op(i, 0), op(i, 1)); }
            } else if op_ == OP_ATOMICRMW {
                if !inst_is_volatile(i) { orv = bc_get_bounds_check_cond(op(i, 0), op(i, 1)); }
            }
            if orv >= 0 {
                if (o & BC_GUARD) != 0 {
                    let g = bc_guard_kind(o);
                    let none: i32[0] = [];
                    let allow = tfb_intrinsic(IID_allow_ubsan_check as i64, none[..], [c_int(T_I8, g)]);
                    orv = tfb_and(orv, allow);
                }
                bc_trap_inst.push(i);
                bc_trap_or.push(orv);
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    tfb = TFB { bb: -1, pos: -1, head: false, dl: -1, nosan: false, record: false };
    bc_reuse_trap = -1;
    for k in bc_trap_inst.len { bc_insert_bounds_check(fv, o, bc_trap_inst[k], bc_trap_or[k]); }
    if bc_trap_inst.len == 0 { return PA_ALL; }
    return PA_NONE;
}
