// Lint: port of llvm/lib/Analysis/Lint.cpp (LintPass::run, the Lint InstVisitor: visitFunction, visitCallBase,
// visitMemoryReference, visitReturnInst, the memory / arithmetic / vector / control visitors, findValue /
// findValueImpl, isZero, WriteValues / CheckFailed), with FindInsertedValue (llvm/lib/Analysis/ValueTracking.cpp)
// and the ScanBB / ScanFrom form of FindAvailableLoadedValue (llvm/lib/Analysis/Loads.cpp: findAvailablePtrLoadStore
// with a BatchAAResults). The messages go to stderr after the function is visited, as LintPass::run prints them.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import flags;
import gen_iids;
import gen_attrs;
import datalayout;
import domtree;
import vt;
import knownbits;
import local;
import memloc;
import aa;
import loads;
import instsimplify;
import cfold;
import constfold;
import assume;
import tli;
import printer;
import apint;
import cfgutil;
import subtarget;

var lnt_msgs: u8[>..];
var lnt_fn: i32 = -1;
var lnt_q: i32 = -1;            // the BatchAAResults of the current findValue load scan
var lnt_visited: i32[>..<];     // findValueImpl's Visited set
var lnt_idx: i32[>..<];         // FindInsertedValue index runs

let LNT_UNKNOWN_SIZE: u64 = 0xFFFFFFFFFFFFFFFF;   // MemoryLocation::UnknownSize
let LNT_READ: i64 = 1;
let LNT_WRITE: i64 = 2;
let LNT_CALLEE: i64 = 4;
let LNT_BRANCHEE: i64 = 8;

// ---------------------------------------------------------------------------------------------
// Messages

// Value::print of an instruction: a fresh ModuleSlotTracker (initializing all metadata if the instruction refers
// to an MDNode), incorporating the function
fn lnt_put_inst(iv: i32) {
    let fv = inst_func(iv);
    let m = globs[glob_of(fv)].module;
    var refs_md = false;
    for k in nops(iv) {
        let o = op(iv, k);
        if o >= 0 && vals[o].kind == VK_MDVAL && md_is_node(vals[o].sub) { refs_md = true; }
    }
    out.clear();
    printer_reset_slots();
    pr_init_all_md = refs_md;
    process_module(m);
    pr_init_all_md = false;
    type_finder(m);
    process_function(fv);
    print_inst(iv);
    // printInfoComment: the gc.relocate (base, derived) comment
    if iop(iv) == OP_CALL && is_gc_relocate(iv) {
        while out.len > 0 && out[out.len - 1] == '\n' { out.resize(out.len - 1); }
        print_gc_relocate_comment(iv);
    }
    purge_function();
    // printInstruction ends without a newline
    while out.len > 0 && out[out.len - 1] == '\n' { out.resize(out.len - 1); }
    lnt_msgs.append(out);
    out.clear();
}

// Value::printAsOperand(OS, PrintType = true, M): a module-level SlotTracker
fn lnt_put_operand(v: i32) {
    let m = globs[glob_of(lnt_fn)].module;
    out.clear();
    printer_reset_slots();
    process_module(m);
    type_finder(m);
    put_operand(v, true);
    lnt_msgs.append(out);
    out.clear();
}

// CheckFailed(Message, V)
fn lnt_fail(msg: const u8[:], v: i32) {
    lnt_msgs.append(msg);
    lnt_msgs.push('\n');
    if v < 0 { return; }
    if is_inst(v) { lnt_put_inst(v); } else { lnt_put_operand(v); }
    lnt_msgs.push('\n');
}

// ---------------------------------------------------------------------------------------------
// FindInsertedValue(V, idx_range) (no InsertBefore): idx run lnt_idx[at..at + n]; -1 = null
recursive fn lnt_find_inserted_value(v: i32, at: i64, n: i64) -> i32 {
    if n == 0 { return v; }
    if is_constant(v) {
        let c = c_aggregate_element(v, lnt_idx[at] as i64);
        if c < 0 { return -1; }
        return lnt_find_inserted_value(c, at + 1, n - 1);
    }
    if is_inst_op(v, OP_INSERTVALUE) {
        let x = insts[inst_of(v)];
        var r: i64 = 0;
        for k in x.naux as i64 {
            if r == n { return -1; }
            if lnt_idx[at + r] != ints[x.aux + k] { return lnt_find_inserted_value(op(v, 0), at, n); }
            r++;
        }
        return lnt_find_inserted_value(op(v, 1), at + r, n - r);
    }
    if is_inst_op(v, OP_EXTRACTVALUE) {
        let x = insts[inst_of(v)];
        let mark = lnt_idx.len;
        for k in x.naux as i64 { lnt_idx.push(ints[x.aux + k]); }
        for k in n { lnt_idx.push(lnt_idx[at + k]); }
        let r = lnt_find_inserted_value(op(v, 0), mark, x.naux as i64 + n);
        lnt_idx.resize(mark);
        return r;
    }
    return -1;
}

// ---------------------------------------------------------------------------------------------
// FindAvailableLoadedValue(Load, ScanBB, ScanFrom, DefMaxInstsToScan, &BatchAA): (value or -1, ScanFrom)
fn lnt_find_available(li: i32, scan_bb: i32, scan_from0: i32) -> i32, i32 {
    if !ld_is_unordered(li) { return -1, scan_from0; }
    let loc = ml_get(li);
    let access_ty = vals[li].ty;
    let at_least_atomic = ld_is_atomic(li);
    var max: i64 = ld_max_insts_to_scan();
    if max == 0 { max = 0xFFFFFFFF; }
    let sp = strip_ptr_casts(loc.ptr);
    var sf = scan_from0;
    while sf != block_first(scan_bb) {
        let inst = if sf < 0 { block_last(scan_bb) } else { inst_prev(sf) };
        sf = inst;
        if ld_is_debug_or_pseudo(inst) { continue; }
        sf = inst_next(inst);
        if max == 0 { return -1, sf; }
        max--;
        sf = inst;
        let avail = ld_get_available_load_store(inst, sp, access_ty, at_least_atomic);
        if avail >= 0 { return avail, sf; }
        if iop(inst) == OP_STORE {
            let stp = strip_ptr_casts(op(inst, 1));
            let a1 = is_inst_op(sp, OP_ALLOCA) || vals[sp].kind == VK_GVAR;
            let a2 = is_inst_op(stp, OP_ALLOCA) || vals[stp].kind == VK_GVAR;
            if a1 && a2 && sp != stp { continue; }
            if (aa_inst_loc_mr(inst, loc, lnt_q) & MR_MOD) == 0 { continue; }
            sf = inst_next(inst);
            return -1, sf;
        }
        if inst_may_write_memory(inst) {
            if (aa_inst_loc_mr(inst, loc, lnt_q) & MR_MOD) == 0 { continue; }
            sf = inst_next(inst);
            return -1, sf;
        }
    }
    return -1, sf;
}

// CastInst::isNoopCast(Opcode, SrcTy, DestTy, DL)
fn lnt_is_noop_cast(o: i64, st: i32, dt: i32) -> bool {
    if o == OP_BITCAST { return true; }
    if o == OP_PTRTOINT || o == OP_PTRTOADDR {
        return dl_ptr(ptr_as(st)).bits == ty_bits(ty_scalar(dt));
    }
    if o == OP_INTTOPTR { return dl_ptr(ptr_as(dt)).bits == ty_bits(ty_scalar(st)); }
    return false;
}

fn lnt_find_value(v: i32, offset_ok: bool) -> i32 {
    lnt_visited.clear();
    return lnt_find_value_impl(v, offset_ok);
}

recursive fn lnt_find_value_impl(v0: i32, offset_ok: bool) -> i32 {
    for x in lnt_visited { if x == v0 { return c_poison(vals[v0].ty); } }
    lnt_visited.push(v0);
    let v = if offset_ok { get_underlying_object(v0, 6) } else { strip_ptr_casts(v0) };
    if is_inst_op(v, OP_LOAD) {
        var bbi = v;
        var bb = inst_parent(v);
        let mark = lnt_idx.len;           // visited blocks (a scratch run of lnt_idx)
        let q = aq_push(CA_SIMPLE);
        let sq = lnt_q;
        lnt_q = q;
        var found: i32 = -1;
        loop {
            var seen = false;
            for k in mark..lnt_idx.len { if lnt_idx[k] == bb { seen = true; } }
            if seen { break; }
            lnt_idx.push(bb);
            let u, nf = lnt_find_available(v, bb, bbi);
            bbi = nf;
            if u >= 0 { found = u; break; }
            if bbi != block_first(bb) { break; }
            bb = cu_unique_pred(bb);
            if bb < 0 { break; }
            bbi = -1;
        }
        lnt_q = sq;
        aq_pop(q);
        lnt_idx.resize(mark);
        if found >= 0 { return lnt_find_value_impl(found, offset_ok); }
    } else if is_inst_op(v, OP_PHI) {
        let w = phi_has_constant_value(v);
        if w >= 0 { return lnt_find_value_impl(w, offset_ok); }
    } else if is_inst(v) && is_cast_op(iop(v)) {
        if lnt_is_noop_cast(iop(v), vals[op(v, 0)].ty, vals[v].ty) { return lnt_find_value_impl(op(v, 0), offset_ok); }
    } else if is_inst_op(v, OP_EXTRACTVALUE) {
        let x = insts[inst_of(v)];
        let mark = lnt_idx.len;
        for k in x.naux as i64 { lnt_idx.push(ints[x.aux + k]); }
        let w = lnt_find_inserted_value(op(v, 0), mark, x.naux as i64);
        lnt_idx.resize(mark);
        if w >= 0 && w != v { return lnt_find_value_impl(w, offset_ok); }
    } else if vals[v].kind == VK_CEXPR {
        let o = opcode_of(v);
        if is_cast_op(o) && lnt_is_noop_cast(o, vals[op(v, 0)].ty, vals[v].ty) { return lnt_find_value_impl(op(v, 0), offset_ok); }
    }
    if is_inst(v) {
        let w = simplify_instruction(v);
        if w >= 0 { return lnt_find_value_impl(w, offset_ok); }
    } else if is_constant(v) {
        let w = cf_fold_constant(v);
        if w != v { return lnt_find_value_impl(w, offset_ok); }
    }
    return v;
}

// ---------------------------------------------------------------------------------------------
// visitMemoryReference(I, Loc, Align (0 = none), Ty (-1 = none), Flags)

fn lnt_is_undef(v: i32) -> bool { let k = vals[v].kind; k == VK_UNDEF || k == VK_POISON }

fn lnt_visit_memory_reference(i: i32, loc: ML, align0: i64, ty: i32, flags: i64) {
    if ls_is_zero(loc.size) { return; }
    let ptr = loc.ptr;
    let uo = lnt_find_value(ptr, true);
    let uk = vals[uo].kind;
    if uk == VK_CNULL { lnt_fail("Undefined behavior: Null pointer dereference", i); return; }
    if lnt_is_undef(uo) { lnt_fail("Undefined behavior: Undef pointer dereference", i); return; }
    if uk == VK_CINT && ap_is_all_ones(ci_ap(uo)) { lnt_fail("Unusual: All-ones pointer dereference", i); return; }
    if uk == VK_CINT && ap_is_one(ci_ap(uo)) { lnt_fail("Unusual: Address one pointer dereference", i); return; }
    if (flags & LNT_WRITE) != 0 {
        if uk == VK_GVAR && globs[glob_of(uo)].is_const != 0 { lnt_fail("Undefined behavior: Write to read-only memory", i); return; }
        if uk == VK_FUNC || uk == VK_BLOCKADDR { lnt_fail("Undefined behavior: Write to text section", i); return; }
    }
    if (flags & LNT_READ) != 0 {
        if uk == VK_FUNC { lnt_fail("Unusual: Load from function body", i); return; }
        if uk == VK_BLOCKADDR { lnt_fail("Undefined behavior: Load from block address", i); return; }
    }
    if (flags & LNT_CALLEE) != 0 {
        if uk == VK_BLOCKADDR { lnt_fail("Undefined behavior: Call to block address", i); return; }
    }
    if (flags & LNT_BRANCHEE) != 0 {
        if is_constant(uo) && uk != VK_BLOCKADDR { lnt_fail("Undefined behavior: Branch to non-blockaddress", i); return; }
    }
    // GetPointerBaseWithConstantOffset(Ptr, Offset, DL)
    let base = strip_and_accumulate_offsets(ptr, true, false, false);
    let offset = vt_off;
    var base_size: u64 = LNT_UNKNOWN_SIZE;
    var base_align: i64 = 0;
    if is_inst_op(base, OP_ALLOCA) {
        let sz, ok, sc = ml_alloca_size(base);
        if ok && !sc { base_size = sz; }
        let a = insts[inst_of(base)].align;
        base_align = if a == 0 { 1 } else { 1 << (a - 1) };
    } else if vals[base].kind == VK_GVAR {
        if lnt_has_definitive_initializer(base) {
            let gt = globs[glob_of(base)].vty;
            let sized = ty_is_sized(gt);
            if sized { base_size = dl_alloc_size(gt) as u64; }
            let a = globs[glob_of(base)].align;
            base_align = if a == 0 { 0 } else { 1 << (a - 1) };
            if base_align == 0 && sized { base_align = dl_align(gt, true); }
        }
    }
    let s = loc.size;
    if ls_has_value(s) && !ls_is_scalable(s) && base_size != LNT_UNKNOWN_SIZE {
        if !(offset >= 0 && (offset as u64) + ls_value(s) <= base_size) { lnt_fail("Undefined behavior: Buffer overflow", i); return; }
    }
    var al = align0;
    if al == 0 && ty >= 0 && ty_is_sized(ty) { al = dl_align(ty, true); }
    if base_align != 0 && al != 0 {
        // commonAlignment(BaseAlign, Offset) = MinAlign(BaseAlign, Offset)
        let x = (base_align as u64) | (offset as! u64);
        let ca = (x & (0 - x)) as! i64;
        if !(al <= ca) { lnt_fail("Undefined behavior: Memory reference address is misaligned", i); return; }
    }
}

// GlobalVariable::hasDefinitiveInitializer
fn lnt_has_definitive_initializer(gv: i32) -> bool {
    let g = globs[glob_of(gv)];
    if nops(gv) == 0 || g.is_decl != 0 { return false; }
    let l = g.linkage as i64;
    if l == LK_WEAK_ANY || l == LK_LINKONCE_ANY || l == LK_COMMON || l == LK_EXTERN_WEAK { return false; }
    if g.ext_init != 0 { return false; }
    return true;
}

// ---------------------------------------------------------------------------------------------
// visitCallBase

let LNT_ABI_ATTRS: i64[] = [AK_ZExt, AK_SExt, AK_InReg, AK_ByVal, AK_ByRef, AK_InAlloca, AK_Preallocated, AK_StructRet];
let LNT_ABI_NAMES: const u8[:][] = ["zeroext", "signext", "inreg", "byval", "byref", "inalloca", "preallocated", "sret"];

fn lnt_param_attr(l: i32, k: i64, kind: i64) -> i32 { aset_find(alist_param(l, k), kind) }

// CallBase::onlyReadsMemory(OpNo) / doesNotAccessMemory(OpNo)
fn lnt_call_arg_only_reads(c: i32, k: i64) -> bool { cb_arg_only_reads(c, k) }
fn lnt_call_arg_no_memory(c: i32, k: i64) -> bool { cb_arg_no_memory(c, k) }

fn lnt_visit_call_base(i: i32) {
    let callee = cb_callee(i);
    lnt_visit_memory_reference(i, ml_after(callee), 0, -1, LNT_CALLEE);
    let f = lnt_find_value(callee, false);
    if vals[f].kind == VK_FUNC {
        if insts[inst_of(i)].cc != globs[glob_of(f)].cc { lnt_fail("Undefined behavior: Caller and callee calling convention differ", i); return; }
        let ft = globs[glob_of(f)].vty;
        let na = cb_nargs(i);
        let np = ty_fn_nparams(ft);
        let ok = if ty_fn_vararg(ft) { np <= na } else { np == na };
        if !ok { lnt_fail("Undefined behavior: Call argument count mismatches callee argument count", i); return; }
        if ty_fn_ret(ft) != vals[i].ty { lnt_fail("Undefined behavior: Call return type mismatches callee return type", i); return; }
        let cal = insts[inst_of(i)].attrs;
        let fal = globs[glob_of(f)].attrs;
        let nformal = func_nargs(f);
        for k in na {
            let actual = cb_arg(i, k);
            if k >= nformal { continue; }
            let formal = func_arg(f, k);
            if vals[formal].ty != vals[actual].ty { lnt_fail("Undefined behavior: Call argument type mismatches callee parameter type", i); return; }
            let fset = alist_param(fal, k);
            if aset_has(fset, AK_NoAlias) && ty_kind(vals[actual].ty) == TK_PTR {
                for b in na {
                    if aset_has(alist_param(cal, b), AK_ByVal) { continue; }
                    if lnt_arg_only_reads_memory(formal) && lnt_call_arg_only_reads(i, b) { continue; }
                    if lnt_call_arg_no_memory(i, b) { continue; }
                    let bv = cb_arg(i, b);
                    if k != b && ty_kind(vals[bv].ty) == TK_PTR && vals[bv].kind != VK_CNULL {
                        let r = aa_alias_simple(ml_before_or_after(actual), ml_before_or_after(bv));
                        if r.k == AR_MUST as u8 || r.k == AR_PARTIAL as u8 { lnt_fail("Unusual: noalias argument aliases another argument", i); return; }
                    }
                }
            }
            let sr = aset_find(fset, AK_StructRet);
            if sr >= 0 && ty_kind(vals[actual].ty) == TK_PTR {
                let t = attrs[sr].ty;
                let loc = ml_make(actual, ls_precise(dl_store_size(t) as u64));
                lnt_visit_memory_reference(i, loc, dl_align(t, true), t, LNT_READ | LNT_WRITE);
            }
            for a, ai in LNT_ABI_ATTRS {
                let ca = lnt_param_attr(cal, k, a);
                let fa = lnt_param_attr(fal, k, a);
                if (ca >= 0) != (fa >= 0) {
                    lnt_fail(str("Undefined behavior: ABI attribute ", LNT_ABI_NAMES[ai], " not present on both function and call-site"), i);
                    return;
                }
                if ca >= 0 && fa >= 0 && ca != fa {
                    lnt_fail(str("Undefined behavior: ABI attribute ", LNT_ABI_NAMES[ai], " does not have same argument for function and call-site"), i);
                    return;
                }
            }
        }
    }
    if iop(i) == OP_CALL && lnt_is_tail_call(i) {
        let cal = insts[inst_of(i)].attrs;
        for k in cb_nargs(i) {
            if aset_has(alist_param(cal, k), AK_ByVal) { continue; }
            let obj = lnt_find_value(cb_arg(i, k), true);
            if is_inst_op(obj, OP_ALLOCA) { lnt_fail("Undefined behavior: Call with \"tail\" keyword references alloca", i); return; }
        }
    }
    let id = sgr_iid(i);
    if id == IID_memcpy || id == IID_memcpy_inline {
        lnt_visit_memory_reference(i, ml_for_dest(i), cb_param_align_or0(i, 0), -1, LNT_WRITE);
        lnt_visit_memory_reference(i, ml_for_source(i), cb_param_align_or0(i, 1), -1, LNT_READ);
        var size = LS_AFTER;
        let len = lnt_find_value(cb_arg(i, 2), false);
        if vals[len].kind == VK_CINT && !ty_is_vector(vals[len].ty) && ap_active_bits(ci_ap(len)) <= 32 {
            size = ls_precise(cint_lo(len));
        }
        let r = aa_alias_simple(ml_make(cb_arg(i, 1), size), ml_make(cb_arg(i, 0), size));
        if r.k == AR_MUST as u8 { lnt_fail("Undefined behavior: memcpy source and destination overlap", i); return; }
    } else if id == IID_memmove {
        lnt_visit_memory_reference(i, ml_for_dest(i), cb_param_align_or0(i, 0), -1, LNT_WRITE);
        lnt_visit_memory_reference(i, ml_for_source(i), cb_param_align_or0(i, 1), -1, LNT_READ);
    } else if id == IID_memset || id == IID_memset_inline {
        lnt_visit_memory_reference(i, ml_for_dest(i), cb_param_align_or0(i, 0), -1, LNT_WRITE);
    } else if id == IID_va_start || id == IID_va_end || id == IID_stackrestore {
        lnt_visit_memory_reference(i, ml_for_argument(i, 0, true), 0, -1, LNT_READ | LNT_WRITE);
    } else if id == IID_va_copy {
        lnt_visit_memory_reference(i, ml_for_argument(i, 0, true), 0, -1, LNT_WRITE);
        lnt_visit_memory_reference(i, ml_for_argument(i, 1, true), 0, -1, LNT_READ);
    }
}

fn sgr_iid(v: i32) -> i64 {
    if !is_callbase(v) { return 0; }
    let c = cb_callee(v);
    if vals[c].kind != VK_FUNC { return 0; }
    return func_iid(c);
}
// the MaybeAlign of a param's align attribute (0 = none)
fn cb_param_align_or0(c: i32, k: i64) -> i64 {
    let a = aset_find(alist_param(insts[inst_of(c)].attrs, k), AK_Alignment);
    if a >= 0 { return attrs[a].i1 as i64; }
    return 0;
}
// CallInst::isTailCall: tail or musttail
fn lnt_is_tail_call(c: i32) -> bool { let p = insts[inst_of(c)].pred; p == 1 || p == 2 }
// Argument::onlyReadsMemory: readonly or readnone
fn lnt_arg_only_reads_memory(a: i32) -> bool {
    let s = arg_attrs(a);
    return aset_has(s, AK_ReadOnly) || aset_has(s, AK_ReadNone);
}

// ---------------------------------------------------------------------------------------------
// isZero(V, DL, DT, AC)

fn lnt_known_zero(v: i32, cxt: i32, with_ac_dt: bool) -> bool {
    let sc = kb_cxt; let sdt = sq_no_dt; let sac = sq_no_ac;
    kb_cxt = cxt; sq_no_dt = !with_ac_dt; sq_no_ac = !with_ac_dt;
    let k = kb_compute_all(v, 0);
    kb_cxt = sc; sq_no_dt = sdt; sq_no_ac = sac;
    return kb_is_zero_known(k);
}

fn lnt_is_zero(v: i32) -> bool {
    if lnt_is_undef(v) { return true; }
    let t = vals[v].ty;
    if !ty_is_vector(t) { return lnt_known_zero(v, if is_inst(v) { v } else { -1 }, true); }
    if !is_constant(v) { return false; }
    if is_null_value(v) { return true; }
    if types[t].kind == TK_SVEC { fatal("Lint: isZero of a scalable vector constant (cast<FixedVectorType>) is not supported"); }
    for k in ty_count(t) {
        let e = c_aggregate_element(v, k);
        if e < 0 { continue; }
        if lnt_is_undef(e) { return true; }
        if lnt_known_zero(e, -1, false) { return true; }
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// The visitors

fn lnt_shift_count(i: i32) {
    let c = lnt_find_value(op(i, 1), false);
    if vals[c].kind == VK_CINT && !ty_is_vector(vals[c].ty) {
        if ty_is_vector(vals[i].ty) { fatal("Lint: a vector shift by a scalar ConstantInt (cast<IntegerType>) is not supported"); }
        if !ap_ult_u64(ci_ap(c), ty_bits(vals[i].ty) as u64) { lnt_fail("Undefined result: Shift count out of range", i); }
    }
}

fn lnt_visit_inst(i: i32) {
    let o = iop(i);
    if is_callbase(i) { lnt_visit_call_base(i); return; }
    if o == OP_RET {
        if func_has_fn_attr(lnt_fn, AK_NoReturn) { lnt_fail("Unusual: Return statement in function with noreturn attribute", i); return; }
        if nops(i) > 0 {
            let obj = lnt_find_value(op(i, 0), true);
            if is_inst_op(obj, OP_ALLOCA) { lnt_fail("Unusual: Returning alloca value", i); }
        }
        return;
    }
    if o == OP_LOAD {
        let a = insts[inst_of(i)].align;
        lnt_visit_memory_reference(i, ml_get(i), if a == 0 { 1 } else { 1 << (a - 1) }, vals[i].ty, LNT_READ);
        return;
    }
    if o == OP_STORE || o == OP_CMPXCHG || o == OP_ATOMICRMW {
        let a = insts[inst_of(i)].align;
        lnt_visit_memory_reference(i, ml_get(i), if a == 0 { 1 } else { 1 << (a - 1) }, vals[op(i, 0)].ty, LNT_WRITE);
        return;
    }
    if o == OP_XOR {
        if lnt_is_undef(op(i, 0)) && lnt_is_undef(op(i, 1)) { lnt_fail("Undefined result: xor(undef, undef)", i); }
        return;
    }
    if o == OP_SUB {
        if lnt_is_undef(op(i, 0)) && lnt_is_undef(op(i, 1)) { lnt_fail("Undefined result: sub(undef, undef)", i); }
        return;
    }
    if o == OP_LSHR || o == OP_ASHR || o == OP_SHL { lnt_shift_count(i); return; }
    if o == OP_SDIV || o == OP_UDIV || o == OP_SREM || o == OP_UREM {
        if lnt_is_zero(op(i, 1)) { lnt_fail("Undefined behavior: Division by zero", i); }
        return;
    }
    if o == OP_ALLOCA {
        if vals[op(i, 0)].kind == VK_CINT && inst_parent(i) != func_entry(lnt_fn) {
            lnt_fail("Pessimization: Static alloca outside of entry block", i);
        }
        return;
    }
    if o == OP_VAARG { lnt_visit_memory_reference(i, ml_get(i), 0, -1, LNT_READ | LNT_WRITE); return; }
    if o == OP_INDIRECTBR {
        lnt_visit_memory_reference(i, ml_after(op(i, 0)), 0, -1, LNT_BRANCHEE);
        if term_nsucc(i) == 0 { lnt_fail("Undefined behavior: indirectbr with no destinations", i); }
        return;
    }
    if o == OP_EXTRACTELEMENT || o == OP_INSERTELEMENT {
        let idx = lnt_find_value(op(i, if o == OP_EXTRACTELEMENT { 1 } else { 2 }), false);
        if vals[idx].kind == VK_CINT && !ty_is_vector(vals[idx].ty) {
            let vt = if o == OP_EXTRACTELEMENT { vals[op(i, 0)].ty } else { vals[i].ty };
            if types[vt].kind != TK_SVEC && !ap_ult_u64(ci_ap(idx), ty_count(vt) as u64) {
                lnt_fail(if o == OP_EXTRACTELEMENT { "Undefined result: extractelement index out of range" } else { "Undefined result: insertelement index out of range" }, i);
            }
        }
        return;
    }
    if o == OP_UNREACHABLE {
        let p = inst_prev(i);
        if !(p < 0 || inst_may_have_side_effects(p)) {
            lnt_fail("Unusual: unreachable immediately preceded by instruction without side effects", i);
        }
        return;
    }
}

// LintPass::run(F) (arg 1: abort-on-error)
fn lint_run(fv: i32, abort_on_error: bool) -> u32 {
    lnt_fn = fv;
    lnt_msgs.clear();
    // the TargetMachine's subtarget for F (its feature warnings), as LLVM's analyses create it
    st_touch(fv);
    tli_cur_fn = fv;
    aa_begin(fv);
    ac_build(fv);
    dt_get(fv, DT_DOM);
    // visitFunction
    let lk = globs[glob_of(fv)].linkage as i64;
    if !(vals[fv].name >= 0 || lk == LK_INTERNAL || lk == LK_PRIVATE) {
        lnt_fail("Unusual: Unnamed function with non-local linkage", fv);
    }
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { lnt_visit_inst(i); i = inst_next(i); }
        bb = block_next(bb);
    }
    errs(lnt_msgs);
    if abort_on_error && lnt_msgs.len > 0 {
        // report_fatal_error(..., gen_crash_diag = false)
        write_stderr(errbuf);
        errbuf.clear();
        write_stderr("LLVM ERROR: linter found errors, aborting. (enabled by abort-on-error)\n");
        exit(1);
    }
    lnt_msgs.clear();
    lnt_fn = -1;
    return PA_ALL;
}
