// HWAddressSanitizer, the per-function part: a port of llvm/lib/Transforms/Instrumentation/HWAddressSanitizer.cpp's
// initializeCallbacks, getOpaqueNoopCast, getShadowNonTls, ignoreAccess(WithoutRemark), getInterestingMemoryOperands,
// memToShadow, getAccessInfo, insertShadowTagCheck, instrumentMemAccessInline, ignoreMemIntrinsic,
// instrumentMemIntrinsic, instrumentMemAccess, untagPointer / tagPointer, emitPrologue, getFrameRecordInfo,
// instrumentLandingPads, selectiveInstrumentationShouldSkip and sanitizeFunction. Stack tagging: hwasan_stack.goose.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import datalayout;
import triple;
import gen_triple;
import tli;
import constfold;
import sroa;
import simplifycfg;
import cfgutil;
import ipoutil;
import ipo_globals;
import build_libcalls;
import sancov;
import sanmd;
import tsan;
import vt;
import knownbits;
import parser;
import autoupgrade;
import code_extractor;
import consthoist;
import psi;
import lower_allow_check;
import cgp_inst;
import apint;
import pm;
import wpd;
import asan_common;
import asan;
import stack_safety;
import hwasan;
import hwasan_stack;

// ---------------------------------------------------------------------------------------------
// initializeCallbacks(M)

var hwa_cb: AsnCallee[>..<];        // HwasanMemoryAccessCallback[IsWrite][AccessSizeIndex]: w * 5 + idx
var hwa_cb_sized: AsnCallee[>..<];  // HwasanMemoryAccessCallbackSized[IsWrite]
var hwa_memmove: AsnCallee;
var hwa_memcpy: AsnCallee;
var hwa_memset: AsnCallee;
var hwa_tag_memory: AsnCallee;
var hwa_generate_tag: AsnCallee;
var hwa_add_frame_record: AsnCallee;
var hwa_handle_vfork: AsnCallee;
var hwa_shadow_global: i32 = -1;

fn hwa_initialize_callbacks() {
    hwa_cb.clear();
    hwa_cb_sized.clear();
    let ip = hwa_intptr;
    let pt = ty_ptr(0);
    let ma: const u8[:] = if hwa_match_all_cb { "_match_all" } else { "" };
    for w in 2 {
        let ts: const u8[:] = if w == 1 { "store" } else { "load" };
        let es: const u8[:] = if hwa_recover { "_noabort" } else { "" };
        if hwa_match_all_cb {
            hwa_cb_sized.push(asn_insert_fn3(str(hwa_cl_prefix, ts, "N", ma, es), T_VOID, ip, ip, T_I8));
        } else {
            hwa_cb_sized.push(asn_insert_fn2(str(hwa_cl_prefix, ts, "N", ma, es), T_VOID, ip, ip));
        }
        for k in 5 {
            let nm = str(hwa_cl_prefix, ts, str((1 as i64) << k), ma, es);
            if hwa_match_all_cb { hwa_cb.push(asn_insert_fn2(nm, T_VOID, ip, T_I8)); }
            else { hwa_cb.push(asn_insert_fn1(nm, T_VOID, ip)); }
        }
    }
    var mp: u8[>..] = [];
    if !(hwa_kernel && !hwa_cl_kasan_mem_intrin_prefix) { mp.append(hwa_cl_prefix); }
    if hwa_match_all_cb {
        hwa_memmove = asn_insert_fn(str(mp, "memmove", ma), pt, [pt, pt, ip, T_I8], 0);
        hwa_memcpy = asn_insert_fn(str(mp, "memcpy", ma), pt, [pt, pt, ip, T_I8], 0);
        hwa_memset = asn_insert_fn(str(mp, "memset", ma), pt, [pt, T_I32, ip, T_I8], 0);
    } else {
        hwa_memmove = asn_insert_fn3(str(mp, "memmove", ma), pt, pt, pt, ip);
        hwa_memcpy = asn_insert_fn3(str(mp, "memcpy", ma), pt, pt, pt, ip);
        hwa_memset = asn_insert_fn3(str(mp, "memset", ma), pt, pt, T_I32, ip);
    }
    hwa_tag_memory = asn_insert_fn3("__hwasan_tag_memory", T_VOID, pt, T_I8, ip);
    hwa_generate_tag = asn_insert_fn0("__hwasan_generate_tag", T_I8);
    hwa_add_frame_record = asn_insert_fn1("__hwasan_add_frame_record", T_VOID, T_I64);
    hwa_shadow_global = hwa_get_or_insert_global("__hwasan_shadow", ty_array(T_I8, 0));
    hwa_handle_vfork = asn_insert_fn1("__hwasan_handle_vfork", T_VOID, ip);
}

// ---------------------------------------------------------------------------------------------
// IRBuilder helpers (IRBuilder<> with the ConstantFolder, no name prefix)

fn hwa_irb_before(i: i32) { irb_set_before(i); irb_set_prefix(""); irb_prefixed = false; }
fn hwa_ptrtoint(v: i32) -> i32 { irb_cast(OP_PTRTOINT, v, hwa_intptr, "", false) }
fn hwa_bin(o: i64, a: i32, b: i32) -> i32 { irb_binop(o, a, b, "", false) }
fn hwa_icmp(p: i64, a: i32, b: i32) -> i32 { asn_icmp(p, a, b, "") }
fn hwa_call(c: AsnCallee, argsv: const i32[:]) -> i32 { san_call(c.f, c.fty, argsv) }

// a call of an InlineAsm with function type fty
fn hwa_asm_call(fty: i32, text: const u8[:], cons: const u8[:], side: bool, argsv: const i32[:], name: const u8[:]) -> i32 {
    let ia = get_inline_asm(T_PTR, intern(text), intern(cons), side, false, false, false);
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(ia);
    let c = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(c)].ty2 = fty;
    return irb_insert(c, name, name.len > 0);
}

// getOpaqueNoopCast(IRB, Val)
fn hwa_opaque_noop_cast(v: i32) -> i32 {
    let vt: i32 = vals[v].ty;
    let fty = ty_func_of(ty_ptr(0), [vt], false);
    return hwa_asm_call(fty, "", "=r,0", false, [v], ".hwasan.shadow");
}

// getShadowNonTls(IRB)
fn hwa_shadow_non_tls() -> i32 {
    if hwa_map_kind == HWA_FIXED {
        return hwa_opaque_noop_cast(ce_cast(OP_INTTOPTR, hwa_ci(hwa_map_offset), ty_ptr(0)));
    }
    if hwa_map_kind == HWA_IFUNC { return hwa_opaque_noop_cast(hwa_shadow_global); }
    let g = hwa_get_or_insert_global("__hwasan_shadow_memory_dynamic_address", ty_ptr(0));
    return irb_load(ty_ptr(0), g, dl_align(ty_ptr(0), true), false, "", false);
}

// ConstantInt::get(Ty, uint64_t V) as the release-build oracle has it (knowledge/llvm/sanitizers.md): a wider type
// zero-extends V; a narrower one keeps V's high bits, which gives a distinct constant ("weird") that prints truncated
// and that ConstantFoldBinaryInstruction's identity / all-ones checks do not recognise
fn hwa_wide_c(ty: i32, v: u64) -> i32, bool {
    let w = ty_bits(ty);
    if w > 64 { return c_int_ap(ty, ap_u64(v, w)), false; }
    if w == 64 { return c_int(ty, v as! i64), false; }
    return c_int_u64(ty, v), (v >> (w as u64)) != 0;
}
// IRB.CreateAnd / CreateOr(P, ConstantInt::get(P->getType(), V)) with the ConstantFolder
fn hwa_bin_wide(o: i64, p: i32, v: u64) -> i32 {
    let t: i32 = vals[p].ty;
    let c, weird = hwa_wide_c(t, v);
    if !weird || !is_constant(p) { return hwa_bin(o, p, c); }
    if is_poison(p) { return c_poison(t); }
    if vals[p].kind == VK_UNDEF { return if o == OP_AND { c_null(t) } else { c_all_ones(t) }; }
    if vals[p].kind == VK_CINT { hwa_fail("a constant pointer with a mask wider than the pointer"); }
    // a constant expression: no fold applies (FoldBinOp: `and` / `or` are not desirable constant expressions)
    let iv = create_inst(o, t, [p, c]);
    return irb_insert(iv, "", false);
}

// untagPointer(IRB, PtrLong)
fn hwa_untag_pointer(p: i32) -> i32 {
    let m = hwa_tag_mask << (hwa_tag_shift as u64);
    if hwa_kernel { return hwa_bin_wide(OP_OR, p, m); }
    return hwa_bin_wide(OP_AND, p, ~m);
}

// tagPointer(IRB, Ty, PtrLong, Tag)
fn hwa_tag_pointer(ty: i32, p: i32, tag: i32) -> i32 {
    var r: i32 = -1;
    if hwa_kernel {
        let sh = hwa_bin(OP_SHL, tag, hwa_ci(hwa_tag_shift as u64));
        let st = hwa_bin_wide(OP_OR, sh, ((1 as u64) << (hwa_tag_shift as u64)) - 1);
        r = hwa_bin(OP_AND, p, st);
    } else {
        let sh = hwa_bin(OP_SHL, tag, hwa_ci(hwa_tag_shift as u64));
        r = hwa_bin(OP_OR, p, sh);
    }
    return irb_cast(OP_INTTOPTR, r, ty, "", false);
}

var hwa_shadow_base: i32 = -1;     // ShadowBase
var hwa_stack_base_tag: i32 = -1;  // StackBaseTag
var hwa_cached_fp: i32 = -1;       // CachedFP

// memToShadow(Mem, IRB)
fn hwa_mem_to_shadow(mem: i32) -> i32 {
    let sh = hwa_bin(OP_LSHR, mem, c_int(vals[mem].ty, hwa_map_scale));
    if hwa_map_kind == HWA_FIXED && hwa_map_offset == 0 { return irb_cast(OP_INTTOPTR, sh, ty_ptr(0), "", false); }
    return irb_gep(T_I8, hwa_shadow_base, [sh], 0, "", false);
}

// getAccessInfo(IsWrite, AccessSizeIndex)
fn hwa_access_info(w: bool, idx: i64) -> i64 {
    var r: i64 = 0;
    if hwa_kernel { r |= 1 << 25; }
    if hwa_has_match_all { r |= 1 << 24; r |= hwa_match_all << 16; }
    if hwa_recover { r |= 1 << 5; }
    if w { r |= 1 << 4; }
    r |= idx;
    return r;
}

// SplitBlockAndInsertIfThen(Cond, SplitBefore, Unreachable, BranchWeights, DTU, LI, ThenBlock): with a given
// ThenBlock no block is created; returns ThenBlock's terminator
fn hwa_split_if_then(cond: i32, before: i32, unreachable: bool, weights: i32, then_bb: i32) -> i32 {
    let sdtu = cu_dtu;
    cu_dtu = false;
    if then_bb < 0 {
        let t = split_block_and_insert_if_then(cond, before, unreachable, weights);
        cu_dtu = sdtu;
        return t;
    }
    let head = inst_parent(before);
    let loc = di_loc_without_atom(inst_get_md(before, MDK_DBG_SC));
    let tail = split_block(head, before, "");
    let hbr = block_terminator(head);
    if loc >= 0 { inst_set_md(hbr, MDK_DBG_SC, loc); }
    let nt = create_inst(OP_CONDBR, T_VOID, [cond, then_bb, tail]);
    if weights >= 0 { inst_set_md(nt, MDK_PROF_SC, weights); }
    let odl = inst_get_md(hbr, MDK_DBG_SC);
    inst_insert_before(nt, hbr);
    if inst_get_md(nt, MDK_DBG_SC) < 0 && odl >= 0 { inst_set_md(nt, MDK_DBG_SC, odl); }
    scf_erase(hbr);
    cu_dtu = sdtu;
    return block_terminator(then_bb);
}

// insertShadowTagCheck(Ptr, InsertBefore): (TagMismatchTerm, PtrLong, AddrLong, PtrTag, MemTag)
fn hwa_shadow_tag_check(p: i32, before: i32) -> i32, i32, i32, i32, i32 {
    hwa_irb_before(before);
    let ptr_long = hwa_ptrtoint(p);
    let ptr_tag = irb_cast(OP_TRUNC, hwa_bin(OP_LSHR, ptr_long, c_int(vals[ptr_long].ty, hwa_tag_shift)), T_I8, "", false);
    let addr_long = hwa_untag_pointer(ptr_long);
    let shadow = hwa_mem_to_shadow(addr_long);
    let mem_tag = irb_load(T_I8, shadow, 1, false, "", false);
    var mismatch = hwa_icmp(ASN_NE, ptr_tag, mem_tag);
    if hwa_has_match_all {
        let not_ignored = hwa_icmp(ASN_NE, ptr_tag, c_int(T_I8, hwa_match_all));
        mismatch = hwa_bin(OP_AND, mismatch, not_ignored);
    }
    let term = hwa_split_if_then(mismatch, before, false, asn_unlikely_bw(), -1);
    return term, ptr_long, addr_long, ptr_tag, mem_tag;
}

// instrumentMemAccessInline(Ptr, IsWrite, AccessSizeIndex, InsertBefore)
fn hwa_instrument_inline(p: i32, w: bool, idx: i64, before: i32) {
    let info = hwa_access_info(w, idx);
    let term, ptr_long, addr_long, ptr_tag, mem_tag = hwa_shadow_tag_check(p, before);
    hwa_irb_before(term);
    let oor = hwa_icmp(34, mem_tag, c_int(T_I8, 15));   // ICMP_UGT
    let fail_term = hwa_split_if_then(oor, term, !hwa_recover, asn_unlikely_bw(), -1);
    let fail_bb = inst_parent(fail_term);
    hwa_irb_before(term);
    var low = irb_cast(OP_TRUNC, hwa_bin(OP_AND, ptr_long, c_int(vals[ptr_long].ty, 15)), T_I8, "", false);
    low = hwa_bin(OP_ADD, low, c_int(T_I8, ((1 as i64) << idx) - 1));
    let oob = hwa_icmp(35, low, mem_tag);                // ICMP_UGE
    hwa_split_if_then(oob, term, false, asn_unlikely_bw(), fail_bb);
    hwa_irb_before(term);
    let ita = irb_cast(OP_INTTOPTR, hwa_bin(OP_OR, addr_long, c_int(vals[addr_long].ty, 15)), ty_ptr(0), "", false);
    let itag = irb_load(T_I8, ita, 1, false, "", false);
    let imis = hwa_icmp(ASN_NE, ptr_tag, itag);
    hwa_split_if_then(imis, term, false, asn_unlikely_bw(), fail_bb);
    hwa_irb_before(fail_term);
    if hwa_tt.arch != TA_x86_64 { fatal("LLVM ERROR: unsupported architecture"); }
    let plt: i32 = vals[ptr_long].ty;
    let fty = ty_func_of(T_VOID, [plt], false);
    let text = str("int3\nnopl ", str(0x40 + (info & 0xffff)), "(%rax)");
    hwa_asm_call(fty, text, "{rdi}", true, [ptr_long], "");
    if hwa_recover { set_op(fail_term, 0, inst_parent(term)); }
}

// ---------------------------------------------------------------------------------------------
// Interesting memory operands

// ignoreAccessWithoutRemark(Inst, Ptr)
fn hwa_ignore_access(i: i32, p: i32) -> bool {
    if !asn_is_supported_addrspace(p) { return true; }
    if ce_is_swift_error(p) { return true; }
    if sbm_find_alloca_for_value(p) >= 0 {
        if !hwa_stack { return true; }
        if hwa_ssi && stk_access_is_safe(i) { return true; }
    }
    let u = get_underlying_object(p, 6);
    if vals[u].kind == VK_GVAR && !hwa_globals { return true; }
    return false;
}

// getInterestingMemoryOperands(ORE, I, TLI, Interesting)
fn hwa_interesting_operands(i: i32, out: AsnMop[>..<]&) {
    if inst_get_md(i, MDK_NOSANITIZE) >= 0 { return; }
    if hwa_shadow_base == i { return; }
    let o = iop(i);
    if o == OP_LOAD {
        if !hwa_cl_reads || hwa_ignore_access(i, op(i, 0)) { return; }
        out.push(asn_mop(i, 0, false, vals[i].ty, asn_inst_align(i), -1, -1, -1));
    } else if o == OP_STORE {
        if !hwa_cl_writes || hwa_ignore_access(i, op(i, 1)) { return; }
        out.push(asn_mop(i, 1, true, vals[op(i, 0)].ty, asn_inst_align(i), -1, -1, -1));
    } else if o == OP_ATOMICRMW {
        if !hwa_cl_atomics || hwa_ignore_access(i, op(i, 0)) { return; }
        out.push(asn_mop(i, 0, true, vals[op(i, 1)].ty, 0, -1, -1, -1));
    } else if o == OP_CMPXCHG {
        if !hwa_cl_atomics || hwa_ignore_access(i, op(i, 0)) { return; }
        out.push(asn_mop(i, 0, true, vals[op(i, 1)].ty, 0, -1, -1, -1));
    } else if o == OP_CALL {
        for k in cb_nargs(i) {
            if !hwa_cl_byval || !cb_is_byval_arg(i, k) || hwa_ignore_access(i, cb_arg(i, k)) { continue; }
            out.push(asn_mop(i, k, false, cb_param_byval_type(i, k), 1, -1, -1, -1));
        }
        tsn_maybe_mark_nobuiltin(i);
    }
}

fn hwa_is_mem_transfer(i: i32) -> bool { let id = inst_iid(i); id == IID_memcpy || id == IID_memmove || id == IID_memcpy_inline }
fn hwa_is_mem_set(i: i32) -> bool { let id = inst_iid(i); id == IID_memset || id == IID_memset_inline }

// ignoreMemIntrinsic(ORE, MI): MemIntrinsic::getDest() / getSource() are the raw operands after stripPointerCasts
fn hwa_ignore_mem_intrinsic(mi: i32) -> bool {
    if hwa_is_mem_transfer(mi) {
        return (!hwa_cl_writes || hwa_ignore_access(mi, cgp_strip_pointer_casts(op(mi, 0)))) &&
               (!hwa_cl_reads || hwa_ignore_access(mi, cgp_strip_pointer_casts(op(mi, 1))));
    }
    if hwa_is_mem_set(mi) { return !hwa_cl_writes || hwa_ignore_access(mi, cgp_strip_pointer_casts(op(mi, 0))); }
    return false;
}

// instrumentMemIntrinsic(MI)
fn hwa_instrument_mem_intrinsic(mi: i32) {
    hwa_irb_before(mi);
    var argsv: i32[>..<] = [];
    if hwa_is_mem_transfer(mi) {
        argsv.push(op(mi, 0));
        argsv.push(op(mi, 1));
        argsv.push(asn_zext_or_trunc(op(mi, 2), hwa_intptr));
        if hwa_match_all_cb { argsv.push(c_int(T_I8, hwa_match_all)); }
        hwa_call(if inst_iid(mi) == IID_memmove { hwa_memmove } else { hwa_memcpy }, argsv);
    } else if hwa_is_mem_set(mi) {
        argsv.push(op(mi, 0));
        argsv.push(asn_zext_or_trunc(op(mi, 1), T_I32));
        argsv.push(asn_zext_or_trunc(op(mi, 2), hwa_intptr));
        if hwa_match_all_cb { argsv.push(c_int(T_I8, hwa_match_all)); }
        hwa_call(hwa_memset, argsv);
    }
    inst_erase_from_parent(mi);
}

// instrumentMemAccess(O, DTU, LI, DL)
fn hwa_instrument_mem_access(m: AsnMop) {
    let addr = asn_mop_ptr(m);
    let sc = kb_cxt; let sdt = sq_no_dt; let sac = sq_no_ac;
    kb_cxt = -1; sq_no_dt = true; sq_no_ac = true;
    let k = kb_compute_all(addr, 0);
    kb_cxt = sc; sq_no_dt = sdt; sq_no_ac = sac;
    if kb_is_zero_known(k) { return; }
    if m.mask >= 0 { return; }
    let bits = m.store_bits;
    let insn = m.insn;
    hwa_irb_before(insn);
    let al = m.align;
    let oa = hwa_object_align();
    let pow2 = bits != 0 && (bits & (bits - 1)) == 0;
    if !m.scalable && pow2 && bits / 8 <= 16 && (al == 0 || al >= oa || (al as u64) >= bits / 8) {
        let idx = asn_size_index(bits);
        if hwa_with_calls {
            var argsv: i32[>..<] = [];
            argsv.push(hwa_ptrtoint(addr));
            if hwa_match_all_cb { argsv.push(c_int(T_I8, hwa_match_all)); }
            let w: i64 = if m.is_write { 1 } else { 0 };
            hwa_call(hwa_cb[w * 5 + idx], argsv);
        } else if hwa_outlined {
            hwa_fail("outlined checks (llvm.hwasan.check.memaccess)");
        } else {
            hwa_instrument_inline(addr, m.is_write, idx, insn);
        }
    } else {
        if m.scalable { hwa_fail("a scalable access"); }
        var argsv: i32[>..<] = [];
        argsv.push(hwa_ptrtoint(addr));
        argsv.push(hwa_bin(OP_UDIV, hwa_ci(bits), hwa_ci(8)));
        if hwa_match_all_cb { argsv.push(c_int(T_I8, hwa_match_all)); }
        hwa_call(hwa_cb_sized[if m.is_write { 1 } else { 0 }], argsv);
    }
    hwa_untag_pointer_operand(insn, addr);
}

// untagPointerOperand(I, Addr)
fn hwa_untag_pointer_operand(i: i32, addr: i32) {
    if hwa_is_aarch64() || hwa_tt.arch == TA_x86_64 || hwa_is_riscv64() { return; }
    hwa_irb_before(i);
    let al = hwa_ptrtoint(addr);
    let up = irb_cast(OP_INTTOPTR, hwa_untag_pointer(al), vals[addr].ty, "", false);
    let o = iop(i);
    var k: i64 = -1;
    if o == OP_LOAD || o == OP_ATOMICRMW || o == OP_CMPXCHG { k = 0; }
    else if o == OP_STORE { k = 1; }
    else { fatal("LLVM ERROR: Unexpected instruction"); }
    set_op(i, k, up);
}

// ---------------------------------------------------------------------------------------------
// The prologue

// memtag::getFP(IRB)
fn hwa_get_fp() -> i32 {
    let pt = ty_ptr(dl_alloca_addr_space);
    let z = c_int(T_I32, 0);
    let none: i32[0] = [];
    let fa = irb_intrinsic_call(IID_frameaddress, [pt], [z], none[..]);
    return hwa_ptrtoint(fa);
}
fn hwa_cached_fp_get() -> i32 {
    if hwa_cached_fp < 0 { hwa_cached_fp = hwa_get_fp(); }
    return hwa_cached_fp;
}
// memtag::readRegister(IRB, Name)
fn hwa_read_register(name: const u8[:]) -> i32 {
    let md = md_get(MK_TUPLE, -1, [md_string(name)], false);
    let mv = get_md_as_value(md);
    return irb_intrinsic_call(IID_read_register, [hwa_intptr], [mv], []);
}

// getFrameRecordInfo(IRB)
fn hwa_frame_record_info(f: i32) -> i32 {
    if hwa_tt.arch == TA_aarch64 { hwa_fail("aarch64 frame records"); }
    let pc = irb_cast(OP_PTRTOINT, f, hwa_intptr, "", false);
    var fp = hwa_cached_fp_get();
    fp = hwa_bin(OP_SHL, fp, hwa_ci(44));
    return hwa_bin(OP_OR, pc, fp);
}

// memtag::incrementThreadLong(IRB, ThreadLong, Inc)
fn hwa_increment_thread_long(tl: i32, inc: u64) -> i32 {
    let t = vals[tl].ty;
    let sh = hwa_bin(OP_SHL, hwa_bin(OP_ASHR, tl, c_int(t, 56)), c_int(t, 12));
    if is_inst(sh) { insts[inst_of(sh)].flags = FL_NUW | FL_NSW; }
    let wrap = hwa_bin(OP_XOR, sh, c_int(t, -1));
    return hwa_bin(OP_AND, hwa_bin(OP_ADD, tl, c_int(t, inc as! i64)), wrap);
}

// emitPrologue(IRB, WithFrameRecord)
fn hwa_emit_prologue(f: i32, with_frame_record: bool) {
    if hwa_map_kind != HWA_TLS { hwa_shadow_base = hwa_shadow_non_tls(); }
    else if !with_frame_record && tt_is_android(hwa_tt) { hwa_shadow_base = hwa_opaque_noop_cast(hwa_shadow_global); }
    if !with_frame_record && hwa_shadow_base >= 0 { return; }
    var slot: i32 = -1;
    var tl: i32 = -1;
    var tlmu: i32 = -1;
    if with_frame_record {
        if hwa_cl_record_history == 2 {
            let fri = hwa_frame_record_info(f);
            hwa_call(hwa_add_frame_record, [fri]);
        } else if hwa_cl_record_history == 1 {
            if hwa_thread_ptr < 0 { hwa_fail("the Android thread slot"); }
            slot = hwa_thread_ptr;
            tl = irb_load(hwa_intptr, slot, dl_align(hwa_intptr, true), false, "", false);
            tlmu = hwa_untag_pointer(tl);
            hwa_stack_base_tag = hwa_bin(OP_ASHR, tl, hwa_ci(3));
            let fri = hwa_frame_record_info(f);
            let rp = irb_cast(OP_INTTOPTR, tlmu, ty_ptr(0), "", false);
            irb_store(fri, rp, dl_align(vals[fri].ty, true), false);
            let ntl = hwa_increment_thread_long(tl, 8);
            irb_store(ntl, slot, dl_align(vals[ntl].ty, true), false);
        } else {
            fatal("LLVM ERROR: A stack history recording mode should've been selected.");
        }
    }
    if hwa_shadow_base < 0 {
        if tlmu < 0 {
            if hwa_thread_ptr < 0 { hwa_fail("the Android thread slot"); }
            slot = hwa_thread_ptr;
            if tl < 0 { tl = irb_load(hwa_intptr, slot, dl_align(hwa_intptr, true), false, "", false); }
            tlmu = hwa_untag_pointer(tl);
        }
        let o = hwa_bin_wide(OP_OR, tlmu, ((1 as u64) << 32) - 1);
        let sb = irb_binop(OP_ADD, o, hwa_ci(1), "hwasan.shadow", true);
        hwa_shadow_base = irb_cast(OP_INTTOPTR, sb, ty_ptr(0), "", false);
    }
}

// instrumentLandingPads(LandingPadVec)
fn hwa_instrument_landing_pads(lps: const i32[:]) {
    for lp in lps {
        hwa_irb_before(inst_next(lp));
        let sp = hwa_read_register(if hwa_tt.arch == TA_x86_64 { "rsp" } else { "sp" });
        hwa_call(hwa_handle_vfork, [sp]);
    }
}

// selectiveInstrumentationShouldSkip(F, FAM)
fn hwa_should_skip(f: i32) -> bool {
    if flag_given("hwasan-random-rate") {
        let lo, hi, ok = fp_parse_decimal(TK_FLOAT, flag_str("hwasan-random-rate"));
        if !ok { fatal("opt: hwasan: could not parse -hwasan-random-rate"); }
        let dlo, dhi = fp_convert(TK_FLOAT, TK_DOUBLE, lo, 0);
        let p = lac_f64(dlo);
        let x = lac_next();
        let clo, chi = fp_convert_from_u64(x);
        var r = lac_f64(clo) / lac_f64(0x43F0000000000000);
        if r >= 1.0 { r = lac_f64(0x3FEFFFFFFFFFFFFF); }
        if !(r < p) { return true; }
    }
    if flag_given("hwasan-percentile-cutoff-hot") {
        if !psi_cached() || !psi_has_summary { return false; }
        return ch_fn_in_call_graph(f, true, flag_int("hwasan-percentile-cutoff-hot", 0));
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// sanitizeFunction(F, FAM)

fn hwa_sanitize_function(f: i32) {
    if f == hwa_ctor { return; }
    if func_has_fn_attr(f, AK_Naked) { return; }
    if !func_has_fn_attr(f, AK_SanitizeHWAddress) { return; }
    if func_is_decl(f) { return; }
    if func_has_fn_attr(f, AK_PresplitCoroutine) { return; }
    if hwa_should_skip(f) { return; }
    var mops: AsnMop[>..<] = [];
    var intrs: i32[>..<] = [];
    var lps: i32[>..<] = [];
    hws_reset();
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if hwa_stack { hws_visit(i); }
            if hwa_landing_pads && iop(i) == OP_LANDINGPAD { lps.push(i); }
            hwa_interesting_operands(i, mops);
            if (hwa_is_mem_transfer(i) || hwa_is_mem_set(i)) && !hwa_ignore_mem_intrinsic(i) { intrs.push(i); }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    hwa_initialize_callbacks();
    if lps.len > 0 { hwa_instrument_landing_pads(lps); }
    let g = glob_of(f);
    if hws_nallocas() == 0 && globs[g].has_personality != 0 && val_name(op(f, 0)) == "__hwasan_personality_thunk" {
        set_op(f, 0, c_null(ty_ptr(0)));
        globs[g].has_personality = 0;
    }
    if hws_nallocas() == 0 && mops.len == 0 && intrs.len == 0 { return; }
    let entry = func_entry(f);
    // IRBuilder<> EntryIRB(&F.getEntryBlock(), F.getEntryBlock().begin()): the head bit is set
    irb_set_at(entry, block_first(entry), true);
    irb_set_prefix("");
    irb_prefixed = false;
    let ebb = irb_bb;
    hwa_emit_prologue(f, hwa_cl_record_history != 0 && hwa_map_frame_record && hws_nallocas() > 0);
    if hws_nallocas() > 0 {
        var stack_tag: i32 = -1;
        if !hwa_cl_tags_with_calls {
            if hwa_stack_base_tag >= 0 { stack_tag = hwa_stack_base_tag; }
            else {
                let fpl = hwa_cached_fp_get();
                stack_tag = hwa_apply_tag_mask(hwa_bin(OP_XOR, fpl, hwa_bin(OP_LSHR, fpl, hwa_ci(20))));
                set_name(stack_tag, "hwasan.stack.base.tag");
            }
        }
        let fpl = hwa_cached_fp_get();
        let uar = hwa_apply_tag_mask(hwa_bin(OP_LSHR, fpl, hwa_ci(hwa_tag_shift as u64)));
        set_name(uar, "hwasan.uar.tag");
        hws_instrument_stack(f, stack_tag, uar);
    }
    if ebb != func_entry(f) { hwa_fail("a split entry block"); }
    for m in mops { hwa_instrument_mem_access(m); }
    if hwa_cl_mem_intrinsics { for mi in intrs { hwa_instrument_mem_intrinsic(mi); } }
    hwa_shadow_base = -1;
    hwa_stack_base_tag = -1;
    hwa_cached_fp = -1;
    dt_invalidate(f, DT_DOM);
    dt_invalidate(f, DT_POST);
    li_invalidate(f);
}

// applyTagMask(IRB, OldTag)
fn hwa_apply_tag_mask(t: i32) -> i32 {
    if hwa_tag_mask == 0xFF { return t; }
    return hwa_bin(OP_AND, t, c_int(vals[t].ty, hwa_tag_mask as! i64));
}
