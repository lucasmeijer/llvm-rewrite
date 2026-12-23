// ScalarizeMaskedMemIntrin: port of llvm/lib/Transforms/Scalar/ScalarizeMaskedMemIntrin.cpp
// (ScalarizeMaskedMemIntrinPass::run, runImpl, optimizeBlock, optimizeCallInst and the scalarizeMasked*
// expansions). The IRBuilder<> (ConstantFolder) is sroa.goose's irb_*; SplitBlockAndInsertIfThen is
// simplifycfg.goose's, driving the active lazy DomTreeUpdater (dtu.goose) when a dominator tree is cached.
// The TTI legality queries are X86TTIImpl's (tti_x86_vec.goose); NoTTIImpl answers false to all of them.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import constfold;
import cfold;
import datalayout;
import domtree;
import dtu;
import cfgutil;
import simplifycfg;
import analyses;
import ic_builder;
import ic_combining;
import ic_calls;
import tti;
import tti_x86;
import tti_x86_vec;
import sroa;

var smi_dtu: bool = false;
var smi_unknown_bw: i32 = -1;   // getExplicitlyUnknownBranchWeightsIfProfiled (-1 = nullptr)

// CI->getParamAlign(k).valueOrOne()
fn smi_param_align(ci: i32, k: i64) -> i64 {
    let a = ic::cb_param_align(ci, k) as i64;   // CallBase::getParamAlign (call site, then callee)
    return if a == 0 { 1 } else { a };
}
// commonAlignment(A, Offset) = MinAlign(A, Offset)
fn smi_common_align(a: i64, off: i64) -> i64 { let x = a | off; return x & (0 - x); }

// isConstantIntVector
fn smi_is_constant_int_vector(m: i32) -> bool {
    if !is_constant(m) { return false; }
    let n = ty_count(vals[m].ty);
    for i in n {
        let e = c_aggregate_element(m, i);
        if e < 0 || !is_cint(e) { return false; }
    }
    return true;
}
fn smi_mask_elt_is_null(m: i32, i: i64) -> bool { is_null_value(c_aggregate_element(m, i)) }

// Value::takeName for an instruction destination
fn smi_take_name(dst: i32, src: i32) {
    if vals[src].name < 0 { return; }
    var buf: u8[>..] = [];
    buf.append(sbytes(vals[src].name));
    set_name(src, "");
    set_name(dst, buf);
}

fn smi_i64(v: i64) -> i32 { c_int(T_I64, v) }

// Builder.CreateConstInBoundsGEP1_32(EltTy, Ptr, Idx)
fn smi_gep1(et: i32, p: i32, idx: i64, name: const u8[:]) -> i32 {
    return irb_gep(et, p, [c_int(T_I32, idx)], GEP_INBOUNDS, name, true);
}

// Builder.CreateICmpNE(a, b) (ConstantFolder)
fn smi_icmp_ne(a: i32, b: i32) -> i32 {
    if is_constant(a) && is_constant(b) {
        let f = cf_compare(33, a, b);
        if f >= 0 { return f; }
    }
    let c = create_inst(OP_ICMP, cmp_result_ty(vals[a].ty), [a, b]);
    insts[inst_of(c)].pred = 33;   // ICMP_NE
    return irb_insert(c, "", true);
}

// Builder.getInt(APInt::getOneBitSet(W, Bit))
fn smi_one_bit(w: i64, bit: i64) -> i32 {
    let t = ty_int(w);
    if w <= 128 {
        let lo: u64 = if bit < 64 { (1 as u64) << bit } else { 0 };
        let hi: u64 = if bit >= 64 { (1 as u64) << (bit - 64) } else { 0 };
        return c_int_words(t, lo, hi);
    }
    var ws: u64[>..] = [];
    for k in (w + 63) / 64 { ws.push(if k == bit / 64 { (1 as u64) << (bit % 64) } else { 0 }); }
    return c_int_wide(t, ws);
}

// The predicate of element Idx: a bit test of the scalar mask, or an extractelement of the mask.
fn smi_predicate(sclr: i32, m: i32, w: i64, idx: i64, name_mask: bool) -> i32 {
    if sclr >= 0 {
        let bit = if dl_big_endian { w - 1 - idx } else { idx };
        let a = irb_binop(OP_AND, sclr, smi_one_bit(w, bit), "", false);
        return smi_icmp_ne(a, c_int(ty_int(w), 0));
    }
    if name_mask { return irb_extractelement(m, smi_i64(idx), str("Mask", idx)); }
    return irb_extractelement(m, smi_i64(idx), "");
}
fn smi_scalar_mask(m: i32, w: i64) -> i32 {
    if w == 1 { return -1; }   // !HasBranchDivergence on x86 and NoTTIImpl
    return irb_cast(OP_BITCAST, m, ty_int(w), "scalar_mask", true);
}

// SplitBlockAndInsertIfThen(Predicate, InsertPt, false, BranchWeights, DTU) + CondBlock->setName(name)
fn smi_split(pred: i32, at: i32, weights: i32, name: const u8[:]) -> i32 {
    cu_dtu = smi_dtu;
    let tt = split_block_and_insert_if_then(pred, at, false, weights);
    cu_dtu = false;
    set_name(inst_parent(tt), name);
    return tt;
}
// Builder.SetInsertPoint(Block, Block->begin())
fn smi_set_begin(bb: i32) { irb_set_at(bb, block_first(bb), true); }

fn smi_phi2(t: i32, a: i32, ba: i32, b: i32, bb: i32, name: const u8[:]) -> i32 {
    let p = irb_phi(t, 2, name);
    phi_add_incoming(p, a, ba);
    phi_add_incoming(p, b, bb);
    return p;
}

fn smi_finish_replace(ci: i32, v: i32) {
    rauw(ci, v);
    inst_erase_from_parent(ci);
}

fn smi_load(ci: i32) -> bool {
    let ptr = cb_arg(ci, 0);
    let m = cb_arg(ci, 1);
    let src0 = cb_arg(ci, 2);
    let al = smi_param_align(ci, 0);
    let vt: i32 = vals[ci].ty;
    let et = ty_elem(vt);
    var ifb = inst_parent(ci);
    irb_set_before(ci);
    if is_constant(m) && is_all_ones_value(m) {
        let nl = irb_load(vt, ptr, al, false, "", false);
        ic::inst_copy_metadata(nl, ci);
        smi_take_name(nl, ci);
        smi_finish_replace(ci, nl);
        return false;
    }
    let aal = smi_common_align(al, smi_prim_bits(et) / 8);
    let w = ty_count(vt);
    var vr = src0;
    if smi_is_constant_int_vector(m) {
        for idx in w {
            if smi_mask_elt_is_null(m, idx) { continue; }
            let g = smi_gep1(et, ptr, idx, "");
            let l = irb_load(et, g, aal, false, "", false);
            vr = irb_insertelement(vr, l, smi_i64(idx), "");
        }
        smi_finish_replace(ci, vr);
        return false;
    }
    if ic::vu_is_splat_value(m, 0, 0) {
        let pr = irb_extractelement(m, smi_i64(0), str(val_name(m), ".first"));
        let tt = smi_split(pr, ci, -1, "cond.load");
        let cb = inst_parent(tt);
        irb_set_before(tt);
        let l = irb_load(vt, ptr, al, false, str(val_name(ci), ".cond.load"), true);
        ic::inst_copy_metadata(l, ci);
        let post = op(tt, 0);
        smi_set_begin(post);
        let p = smi_phi2(vt, l, cb, src0, ifb, "");
        smi_take_name(p, ci);
        smi_finish_replace(ci, p);
        return true;
    }
    let sm = smi_scalar_mask(m, w);
    for idx in w {
        let pr = smi_predicate(sm, m, w, idx, false);
        let tt = smi_split(pr, ci, -1, "cond.load");
        let cb = inst_parent(tt);
        irb_set_before(tt);
        let g = smi_gep1(et, ptr, idx, "");
        let l = irb_load(et, g, aal, false, "", false);
        let nv = irb_insertelement(vr, l, smi_i64(idx), "");
        let nb = op(tt, 0);
        set_name(nb, "else");
        let prev = ifb;
        ifb = nb;
        smi_set_begin(nb);
        vr = smi_phi2(vt, nv, cb, vr, prev, "res.phi.else");
    }
    smi_finish_replace(ci, vr);
    return true;
}

fn smi_store(ci: i32) -> bool {
    let src = cb_arg(ci, 0);
    let ptr = cb_arg(ci, 1);
    let m = cb_arg(ci, 2);
    let al = smi_param_align(ci, 1);
    let vt: i32 = vals[src].ty;
    let et = ty_elem(vt);
    irb_set_before(ci);
    if is_constant(m) && is_all_ones_value(m) {
        let s = irb_store(src, ptr, al, false);
        ic::inst_copy_metadata(s, ci);
        inst_erase_from_parent(ci);
        return false;
    }
    let aal = smi_common_align(al, smi_prim_bits(et) / 8);
    let w = ty_count(vt);
    if smi_is_constant_int_vector(m) {
        for idx in w {
            if smi_mask_elt_is_null(m, idx) { continue; }
            let e = irb_extractelement(src, smi_i64(idx), "");
            let g = smi_gep1(et, ptr, idx, "");
            irb_store(e, g, aal, false);
        }
        inst_erase_from_parent(ci);
        return false;
    }
    if ic::vu_is_splat_value(m, 0, 0) {
        let pr = irb_extractelement(m, smi_i64(0), str(val_name(m), ".first"));
        let tt = smi_split(pr, ci, -1, "cond.store");
        irb_set_before(tt);
        let s = irb_store(src, ptr, al, false);
        ic::inst_copy_metadata(s, ci);
        inst_erase_from_parent(ci);
        return true;
    }
    let sm = smi_scalar_mask(m, w);
    for idx in w {
        let pr = smi_predicate(sm, m, w, idx, false);
        let tt = smi_split(pr, ci, -1, "cond.store");
        irb_set_before(tt);
        let e = irb_extractelement(src, smi_i64(idx), "");
        let g = smi_gep1(et, ptr, idx, "");
        irb_store(e, g, aal, false);
        let nb = op(tt, 0);
        set_name(nb, "else");
        smi_set_begin(nb);
    }
    inst_erase_from_parent(ci);
    return true;
}

fn smi_gather(ci: i32) -> bool {
    let ptrs = cb_arg(ci, 0);
    let m = cb_arg(ci, 1);
    let src0 = cb_arg(ci, 2);
    let vt: i32 = vals[ci].ty;
    let et = ty_elem(vt);
    var ifb = inst_parent(ci);
    irb_set_before(ci);
    let al = smi_param_align(ci, 0);
    var vr = src0;
    let w = ty_count(vt);
    if smi_is_constant_int_vector(m) {
        for idx in w {
            if smi_mask_elt_is_null(m, idx) { continue; }
            let p = irb_extractelement(ptrs, smi_i64(idx), str("Ptr", idx));
            let l = irb_load(et, p, al, false, str("Load", idx), true);
            vr = irb_insertelement(vr, l, smi_i64(idx), str("Res", idx));
        }
        smi_finish_replace(ci, vr);
        return false;
    }
    let sm = smi_scalar_mask(m, w);
    for idx in w {
        let pr = smi_predicate(sm, m, w, idx, true);
        let tt = smi_split(pr, ci, smi_unknown_bw, "cond.load");
        let cb = inst_parent(tt);
        irb_set_before(tt);
        let p = irb_extractelement(ptrs, smi_i64(idx), str("Ptr", idx));
        let l = irb_load(et, p, al, false, str("Load", idx), true);
        let nv = irb_insertelement(vr, l, smi_i64(idx), str("Res", idx));
        let nb = op(tt, 0);
        set_name(nb, "else");
        let prev = ifb;
        ifb = nb;
        smi_set_begin(nb);
        vr = smi_phi2(vt, nv, cb, vr, prev, "res.phi.else");
    }
    smi_finish_replace(ci, vr);
    return true;
}

fn smi_scatter(ci: i32) -> bool {
    let src = cb_arg(ci, 0);
    let ptrs = cb_arg(ci, 1);
    let m = cb_arg(ci, 2);
    irb_set_before(ci);
    let al = smi_param_align(ci, 1);
    let w = ty_count(vals[src].ty);
    if smi_is_constant_int_vector(m) {
        for idx in w {
            if smi_mask_elt_is_null(m, idx) { continue; }
            let e = irb_extractelement(src, smi_i64(idx), str("Elt", idx));
            let p = irb_extractelement(ptrs, smi_i64(idx), str("Ptr", idx));
            irb_store(e, p, al, false);
        }
        inst_erase_from_parent(ci);
        return false;
    }
    let sm = smi_scalar_mask(m, w);
    for idx in w {
        let pr = smi_predicate(sm, m, w, idx, true);
        let tt = smi_split(pr, ci, smi_unknown_bw, "cond.store");
        irb_set_before(tt);
        let e = irb_extractelement(src, smi_i64(idx), str("Elt", idx));
        let p = irb_extractelement(ptrs, smi_i64(idx), str("Ptr", idx));
        irb_store(e, p, al, false);
        let nb = op(tt, 0);
        set_name(nb, "else");
        smi_set_begin(nb);
    }
    inst_erase_from_parent(ci);
    return true;
}

fn smi_expandload(ci: i32) -> bool {
    var ptr = cb_arg(ci, 0);
    let m = cb_arg(ci, 1);
    let pt = cb_arg(ci, 2);
    let al = smi_param_align(ci, 0);
    let vt: i32 = vals[ci].ty;
    let et = ty_elem(vt);
    var ifb = inst_parent(ci);
    irb_set_before(ci);
    let w = ty_count(vt);
    var vr = pt;
    let aal = smi_common_align(al, smi_prim_bits(et) / 8);
    if smi_is_constant_int_vector(m) {
        var mem: i64 = 0;
        vr = c_poison(vt);
        var sh: i32[>..<] = [];
        for idx in w { sh.push(-1); }
        for idx in w {
            var e: i32 = -1;
            if smi_mask_elt_is_null(m, idx) {
                e = c_poison(et);
                sh[idx] = (idx + w) as i32;
            } else {
                let np = smi_gep1(et, ptr, mem, "");
                e = irb_load(et, np, aal, false, str("Load", idx), true);
                sh[idx] = idx as i32;
                mem++;
            }
            vr = irb_insertelement(vr, e, smi_i64(idx), str("Res", idx));
        }
        vr = irb_shuffle(vr, pt, sh, "", true);
        smi_finish_replace(ci, vr);
        return false;
    }
    let sm = smi_scalar_mask(m, w);
    for idx in w {
        let pr = smi_predicate(sm, m, w, idx, true);
        let tt = smi_split(pr, ci, -1, "cond.load");
        let cb = inst_parent(tt);
        irb_set_before(tt);
        let l = irb_load(et, ptr, aal, false, "", false);
        let nv = irb_insertelement(vr, l, smi_i64(idx), "");
        var np: i32 = -1;
        if idx + 1 != w { np = smi_gep1(et, ptr, 1, ""); }
        let nb = op(tt, 0);
        set_name(nb, "else");
        let prev = ifb;
        ifb = nb;
        smi_set_begin(nb);
        vr = smi_phi2(vt, nv, cb, vr, prev, "res.phi.else");
        if idx + 1 != w { ptr = smi_phi2(vals[ptr].ty, np, cb, ptr, prev, "ptr.phi.else"); }
    }
    smi_finish_replace(ci, vr);
    return true;
}

fn smi_compressstore(ci: i32) -> bool {
    let src = cb_arg(ci, 0);
    var ptr = cb_arg(ci, 1);
    let m = cb_arg(ci, 2);
    let al = smi_param_align(ci, 1);
    let vt: i32 = vals[src].ty;
    var ifb = inst_parent(ci);
    irb_set_before(ci);
    let et = ty_elem(vt);
    let aal = smi_common_align(al, smi_prim_bits(et) / 8);
    let w = ty_count(vt);
    if smi_is_constant_int_vector(m) {
        var mem: i64 = 0;
        for idx in w {
            if smi_mask_elt_is_null(m, idx) { continue; }
            let e = irb_extractelement(src, smi_i64(idx), str("Elt", idx));
            let np = smi_gep1(et, ptr, mem, "");
            irb_store(e, np, aal, false);
            mem++;
        }
        inst_erase_from_parent(ci);
        return false;
    }
    let sm = smi_scalar_mask(m, w);
    for idx in w {
        let pr = smi_predicate(sm, m, w, idx, true);
        let tt = smi_split(pr, ci, -1, "cond.store");
        let cb = inst_parent(tt);
        irb_set_before(tt);
        let e = irb_extractelement(src, smi_i64(idx), "");
        irb_store(e, ptr, aal, false);
        var np: i32 = -1;
        if idx + 1 != w { np = smi_gep1(et, ptr, 1, ""); }
        let nb = op(tt, 0);
        set_name(nb, "else");
        let prev = ifb;
        ifb = nb;
        smi_set_begin(nb);
        if idx + 1 != w { ptr = smi_phi2(vals[ptr].ty, np, cb, ptr, prev, "ptr.phi.else"); }
    }
    inst_erase_from_parent(ci);
    return true;
}

// The histogram update: add, or the uadd_sat / umin / umax intrinsic
fn smi_hist_update(id: i64, l: i32, inc: i32) -> i32 {
    let et: i32 = vals[inc].ty;
    if id == IID_experimental_vector_histogram_add { return irb_binop(OP_ADD, l, inc, "", false); }
    let iid = if id == IID_experimental_vector_histogram_uadd_sat { IID_uadd_sat }
              else if id == IID_experimental_vector_histogram_umin { IID_umin } else { IID_umax };
    return irb_intrinsic_call(iid, [et], [l, inc], []);
}

fn smi_histogram(ci: i32, id: i64) -> bool {
    let ptrs = cb_arg(ci, 0);
    let inc = cb_arg(ci, 1);
    let m = cb_arg(ci, 2);
    let et: i32 = vals[inc].ty;
    irb_set_before(ci);
    let w = ty_count(vals[ptrs].ty);
    let al = dl_align(et, true);
    if smi_is_constant_int_vector(m) {
        for idx in w {
            if smi_mask_elt_is_null(m, idx) { continue; }
            let p = irb_extractelement(ptrs, smi_i64(idx), str("Ptr", idx));
            let l = irb_load(et, p, al, false, str("Load", idx), true);
            let u = smi_hist_update(id, l, inc);
            irb_store(u, p, al, false);
        }
        inst_erase_from_parent(ci);
        return false;
    }
    for idx in w {
        let pr = irb_extractelement(m, smi_i64(idx), str("Mask", idx));
        let tt = smi_split(pr, ci, -1, "cond.histogram.update");
        irb_set_before(tt);
        let p = irb_extractelement(ptrs, smi_i64(idx), str("Ptr", idx));
        let l = irb_load(et, p, al, false, str("Load", idx), true);
        let u = smi_hist_update(id, l, inc);
        irb_store(u, p, al, false);
        let nb = op(tt, 0);
        set_name(nb, "else");
        smi_set_begin(nb);
    }
    inst_erase_from_parent(ci);
    return true;
}

fn smi_is_scalable(t: i32) -> bool { ty_kind(t) == TK_SVEC }
fn smi_x86() -> bool { tti_kind == TTI_X86 }

// optimizeCallInst: returns (changed, ModifiedDT)
fn smi_optimize_call(ci: i32) -> bool, bool {
    let id = inst_iid(ci) as i64;
    if id == 0 { return false, false; }
    if smi_is_scalable(vals[ci].ty) { return false, false; }
    for k in cb_nargs(ci) { if smi_is_scalable(vals[cb_arg(ci, k)].ty) { return false, false; } }
    if id == IID_experimental_vector_histogram_add || id == IID_experimental_vector_histogram_uadd_sat ||
       id == IID_experimental_vector_histogram_umin || id == IID_experimental_vector_histogram_umax {
        // isLegalMaskedVectorHistogram: false for X86TTIImpl and NoTTIImpl
        return true, smi_histogram(ci, id);
    }
    if id == IID_masked_load {
        if smi_x86() && x86_is_legal_masked_load(vals[ci].ty) { return false, false; }
        return true, smi_load(ci);
    }
    if id == IID_masked_store {
        if smi_x86() && x86_is_legal_masked_store(vals[cb_arg(ci, 0)].ty) { return false, false; }
        return true, smi_store(ci);
    }
    if id == IID_masked_gather {
        let t: i32 = vals[ci].ty;
        if smi_x86() && x86_is_legal_masked_gather(t) && !x86_force_scalarize_masked_gather(t) { return false, false; }
        return true, smi_gather(ci);
    }
    if id == IID_masked_scatter {
        let t: i32 = vals[cb_arg(ci, 0)].ty;
        if smi_x86() && x86_is_legal_masked_scatter(t) && !x86_force_scalarize_masked_gather(t) { return false, false; }
        return true, smi_scatter(ci);
    }
    if id == IID_masked_expandload {
        if smi_x86() && x86_is_legal_masked_expand_load(vals[ci].ty) { return false, false; }
        return true, smi_expandload(ci);
    }
    if id == IID_masked_compressstore {
        if smi_x86() && x86_is_legal_masked_expand_load(vals[cb_arg(ci, 0)].ty) { return false, false; }
        return true, smi_compressstore(ci);
    }
    return false, false;
}

// optimizeBlock: returns (changed, ModifiedDT)
fn smi_optimize_block(bb: i32) -> bool, bool {
    var changed = false;
    var i = block_first(bb);
    while i >= 0 {
        let cur = i;
        i = inst_next(i);
        if iop(cur) == OP_CALL {
            let c, mdt = smi_optimize_call(cur);
            if c { changed = true; }
            if mdt { return true, true; }
        }
    }
    return changed, false;
}

fn smi_entry_count(fv: i32) -> u64 {
    let m = func_get_md(fv, md_kind_id("prof"));
    if m < 0 || mds[m].nops < 2 { return 0; }
    let s = md_op(m, 0);
    if s < 0 || mds[s].kind != MK_STRING { return 0; }
    let nm = sbytes(mds[s].extra);
    if nm != "function_entry_count" { return 0; }   // getEntryCount(AllowSynthetic = false)
    return ap_zext64(ci_ap(mds[md_op(m, 1)].extra));
}

// ScalarizeMaskedMemIntrinPass::run
fn scalarize_masked_run(fv: i32) -> u32 {
    tti_init_function(fv, globs[glob_of(fv)].module);
    smi_dtu = dt_valid(fv, DT_DOM);
    if smi_dtu { dtu_begin(fv, true, false, true); }
    smi_unknown_bw = -1;
    if smi_entry_count(fv) != 0 {
        let ops: i32[2] = [md_string("unknown"), md_string("scalarize-masked-mem-intrin")];
        smi_unknown_bw = md_get(MK_TUPLE, -1, ops, false);
    }
    irb_set_prefix("");
    var ever = false;
    var made = true;
    while made {
        made = false;
        var bb = func_first_block(fv);
        while bb >= 0 {
            let nx = block_next(bb);
            let c, mdt = smi_optimize_block(bb);
            if c { made = true; }
            if mdt { break; }
            bb = nx;
        }
        if made { ever = true; }
    }
    if smi_dtu { dtu_end(); }
    smi_dtu = false;
    if !ever { return PA_ALL; }
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_TARGET_IR);
}

// Type::getPrimitiveSizeInBits of a scalar element type (0 for pointers)
fn smi_prim_bits(t: i32) -> i64 {
    let k = ty_kind(t);
    if k == TK_INT || k == TK_BYTE { return ty_bits(t); }
    if k == TK_PTR { return 0; }
    if k == TK_HALF || k == TK_BFLOAT { return 16; }
    if k == TK_FLOAT { return 32; }
    if k == TK_DOUBLE { return 64; }
    if k == TK_X86_FP80 { return 80; }
    if k == TK_FP128 || k == TK_PPC_FP128 { return 128; }
    return 0;
}
