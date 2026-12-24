// ConstantHoisting: port of llvm/lib/Transforms/Scalar/ConstantHoisting.cpp (ConstantHoistingPass::runImpl and the
// legacy pass llc runs), with X86TTIImpl::getIntImmCostInst / getIntImmCostIntrin
// (llvm/lib/Target/X86/X86TargetTransformInfo.cpp) and X86TargetLowering::isLegalAddImmediate.
// -consthoist-with-block-frequency and -consthoist-gep (both values); -consthoist-min-num-to-rebase at its default (0).
// Not ported (fail loudly): PGSO with a profile summary (shouldOptimizeForSize of the function).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import analyses;
import apint;
import pm;
import cfold;
import constfold;
import domtree;
import bfi;
import psi;
import tti;
import tti_x86;
import knownbits;
import vt;
import cfgutil;
import gen_iids;
import gen_attrs;
import simplifycfg;
import implied;

// ConstantUser + ConstantCandidate. A candidate's uses are a linked list over ch_uses in addUser order.
struct ChUse { inst: i32, idx: i32, next: i32 }
// cexpr: the constant GEP expression of a -consthoist-gep candidate (cint is then its i32 offset), else -1
struct ChCand { cint: i32, cexpr: i32, cum: i64, first: i32, last: i32, nuses: i32 }
// UserAdjustment: (Offset, Ty, MatInsertPt, User); ty -1 = null
struct ChAdj { off: i32, ty: i32, mat_pt: i32, inst: i32, idx: i32 }

var ch_uses: ChUse[>..<];
var ch_cands: ChCand[>..<];
var ch_tmp: ChCand[>..<];
// ConstantInfo: BaseInt, BaseExpr (-1 = null) + a run of RebasedConstantInfo (offset, ty, the candidate's uses)
struct ChInfo { base: i32, bexpr: i32, rc_at: i32, rc_n: i32 }
struct ChRc { off: i32, ty: i32, first: i32 }
var ch_infos: ChInfo[>..<];
var ch_rc: ChRc[>..<];
// ClonedCastMap: (cast, clone) in insertion order
var ch_cloned_from: i32[>..<];
var ch_cloned_to: i32[>..<];
// ConstGEPCandMap: the GEP candidates of every base global (gv in ch_gcand_gv), the globals in first-use order
var ch_gcands: ChCand[>..<];
var ch_gcand_gv: i32[>..<];
var ch_gvs: i32[>..<];

fn ch_np(what: const u8[:]) { fatal(str("consthoist: ", what, " is not ported yet")); }

// X86TargetLowering::isLegalAddImmediate
fn x86_is_legal_add_immediate(imm: i64) -> bool { imm >= -2147483648 && imm <= 2147483647 }

// X86TTIImpl::getIntImmCostIntrin
fn x86_int_imm_cost_intrin(id: i32, idx: i64, imm: AP, ty: i32, kind: i64) -> i64 {
    let bs = tt_prim_bits(ty);
    if bs == 0 { return TCC_FREE; }
    let w = imm.w as i64;
    if id == IID_sadd_with_overflow || id == IID_uadd_with_overflow || id == IID_ssub_with_overflow ||
       id == IID_usub_with_overflow || id == IID_smul_with_overflow || id == IID_umul_with_overflow {
        if idx == 1 && w <= 64 && ap_is_signed_int_n(imm, 32) { return TCC_FREE; }
    } else if id == IID_experimental_stackmap {
        if idx < 2 || (w <= 64 && ap_is_signed_int_n(imm, 64)) { return TCC_FREE; }
    } else if id == IID_experimental_patchpoint_void || id == IID_experimental_patchpoint {
        if idx < 4 || (w <= 64 && ap_is_signed_int_n(imm, 64)) { return TCC_FREE; }
    } else {
        return TCC_FREE;
    }
    return x86_int_imm_cost(imm, ty, kind);
}

// F.hasOptSize() || shouldOptimizeForSize(F, PSI, BFI, PGSOQueryType::IRPass) (SizeOpts.cpp); with_bfi: the
// pass has a BlockFrequencyInfo (-consthoist-with-block-frequency)
fn ch_opt_for_size_fn(fv: i32, with_bfi: bool) -> bool {
    if func_has_fn_attr(fv, AK_OptimizeForSize) || func_has_fn_attr(fv, AK_MinSize) { return true; }
    if !with_bfi || !psi_has_summary { return false; }
    if flag_bool("force-pgso", false) { return true; }
    if !flag_bool("pgso", true) { return false; }
    if psi_is_pgso_cold_code_only() { return ch_fn_in_call_graph(fv, false, -1); }
    if psi_has_sample_profile() { return ch_fn_in_call_graph(fv, false, flag_int("pgso-cutoff-sample-prof", 990000)); }
    return !ch_fn_in_call_graph(fv, true, flag_int("pgso-cutoff-instr-prof", 950000));
}
// ProfileSummaryInfo::isFunction{Hot,Cold}InCallGraph[NthPercentile](Cutoff, F, BFI); cutoff -1: the summary's own
// hot / cold thresholds (isFunctionColdInCallGraph)
fn ch_fn_in_call_graph(fv: i32, hot: bool, cutoff: i64) -> bool {
    if !psi_has_summary { return false; }
    var tok = true;
    var th: u64 = 0;
    if cutoff >= 0 { let a, b = psi_compute_threshold(cutoff); tok = a; th = b; }
    fn is_hot(c: u64) -> bool { if cutoff < 0 { psi_is_hot_count(c) } else { tok && c >= th } }
    fn is_cold(c: u64) -> bool { if cutoff < 0 { psi_is_cold_count(c) } else { tok && c <= th } }
    let eok, ec = fn_entry_count(fv);
    if eok {
        if hot && is_hot(ec) { return true; }
        if !hot && !is_cold(ec) { return false; }
    }
    if psi_has_sample_profile() {
        var total: u64 = 0;
        var b = func_first_block(fv);
        while b >= 0 {
            var i = block_first(b);
            while i >= 0 {
                if iop(i) == OP_CALL || iop(i) == OP_INVOKE {
                    let ok, c = psi_profile_count(i, false);
                    if ok { total += c; }
                }
                i = inst_next(i);
            }
            b = block_next(b);
        }
        if hot && is_hot(total) { return true; }
        if !hot && !is_cold(total) { return false; }
    }
    var b = func_first_block(fv);
    while b >= 0 {
        let ok, c = bfi_block_profile_count(b);
        if hot && ok && is_hot(c) { return true; }
        if !hot && !(ok && is_cold(c)) { return false; }
        b = block_next(b);
    }
    return !hot;
}

fn ch_block_is_eh_pad(bb: i32) -> bool { let f = first_non_phi(bb); f >= 0 && inst_is_eh_pad(f) }
fn ch_reachable(bb: i32) -> bool { dt_has_node(DT_DOM, bb) }
fn ch_dbg(i: i32) -> i32 { inst_get_md(i, MDK_DBG_SC) }
fn ch_set_dbg(i: i32, m: i32) { if m >= 0 { inst_set_md(i, MDK_DBG_SC, m); } else { inst_erase_md(i, MDK_DBG_SC); } }

fn consthoist_run(fv: i32) -> u32 {
    let entry = func_entry(fv);
    dt_get(fv, DT_DOM);
    if flag_bool("consthoist-with-block-frequency", true) { bfi_get(fv); }
    psi_get(cur_module);
    let opt_for_size = ch_opt_for_size_fn(fv, flag_bool("consthoist-with-block-frequency", true));
    ch_uses.clear(); ch_cands.clear(); ch_infos.clear(); ch_rc.clear();
    ch_cloned_from.clear(); ch_cloned_to.clear();
    ch_gcands.clear(); ch_gcand_gv.clear(); ch_gvs.clear();
    let hoist_gep = flag_bool("consthoist-gep", false);

    // collectConstantCandidates(Fn). ConstCandMap: ConstantInt -> index in ch_cands (VM_PASS0).
    vm_clear(VM_PASS0);
    fn add_cand(ci: i32, inst: i32, idx: i64, cost: i64) {
        var c: i64 = -1;
        if vm_has(VM_PASS0, ci) { c = vm_get(VM_PASS0, ci, -1); }
        else {
            c = ch_cands.len;
            ch_cands.push(ChCand { cint: ci, cexpr: -1, cum: 0, first: -1, last: -1, nuses: 0 });
            vm_set(VM_PASS0, ci, c);
        }
        let u = ch_uses.len as i32;
        ch_uses.push(ChUse { inst: inst, idx: idx as i32, next: -1 });
        if ch_cands[c].last >= 0 { ch_uses[ch_cands[c].last].next = u; } else { ch_cands[c].first = u; }
        ch_cands[c].last = u;
        ch_cands[c].nuses += 1;
        ch_cands[c].cum += cost;
    }
    // collectConstantCandidates(ConstCandMap, Inst, Idx, ConstExpr): an inbounds constant GEP off a global
    fn collect_gep(inst: i32, idx: i64, ce: i32) {
        if ty_is_vector(vals[ce].ty) { return; }
        let gv = op(ce, 0);
        if vals[gv].kind != VK_GVAR { return; }
        let ib = dl_ptr(ptr_as(vals[gv].ty)).idx;
        if (gep_flags(ce) & GEP_INBOUNDS) == 0 { return; }
        let ok, off0 = gep_accumulate_constant_offset(ce);
        if !ok { return; }
        let off = ap_u64(off0 as! u64, ib);
        // Offset.isIntN(32): its active bits
        if ap_active_bits(off) > 32 { return; }
        let cost = ch_int_imm_cost_inst(OP_ADD, 1, off, ty_int(ib), inst);
        if position(ch_gvs, gv) < 0 { ch_gvs.push(gv); }
        var c: i64 = -1;
        if vm_has(VM_PASS0, ce) { c = vm_get(VM_PASS0, ce, -1); }
        else {
            c = ch_gcands.len;
            let oc = c_int(T_I32, ap_zext64(off) as! i64);
            ch_gcands.push(ChCand { cint: oc, cexpr: ce, cum: 0, first: -1, last: -1, nuses: 0 });
            ch_gcand_gv.push(gv);
            vm_set(VM_PASS0, ce, c);
        }
        let u = ch_uses.len as i32;
        ch_uses.push(ChUse { inst: inst, idx: idx as i32, next: -1 });
        if ch_gcands[c].last >= 0 { ch_uses[ch_gcands[c].last].next = u; } else { ch_gcands[c].first = u; }
        ch_gcands[c].last = u;
        ch_gcands[c].nuses += 1;
        ch_gcands[c].cum += cost;
    }
    fn collect_int(inst: i32, idx: i64, ci: i32) {
        if ty_is_vector(vals[ci].ty) { return; }
        var cost: i64 = 0;
        let id = inst_iid(inst);
        if id != 0 { cost = x86_int_imm_cost_intrin(id as i32, idx, ci_ap(ci), vals[ci].ty, TCK_SIZE_AND_LATENCY); }
        else { cost = ch_int_imm_cost_inst(iop(inst), idx, ci_ap(ci), vals[ci].ty, inst); }
        // TargetTransformInfoImplBase (no x86 triple) says every immediate is free
        if tti_kind == TTI_X86 && cost > TCC_BASIC { add_cand(ci, inst, idx, cost); }
    }
    fn collect_operand(inst: i32, idx: i64) {
        let opnd = op(inst, idx);
        if is_cint(opnd) { collect_int(inst, idx, opnd); return; }
        if is_inst(opnd) {
            if !is_cast_op(iop(opnd)) { return; }
            if is_cint(op(opnd, 0)) { collect_int(inst, idx, op(opnd, 0)); return; }
        }
        if is_cexpr(opnd) {
            if hoist_gep && cexpr_op(opnd) == OP_GEP { collect_gep(inst, idx, opnd); }
            if !is_cast_op(cexpr_op(opnd)) { return; }
            if is_cint(op(opnd, 0)) { collect_int(inst, idx, op(opnd, 0)); return; }
        }
    }
    var b = entry;
    while b >= 0 {
        if ch_reachable(b) {
            var i = block_first(b);
            while i >= 0 {
                if !is_cast_op(iop(i)) {
                    for k in nops(i) {
                        if iop(i) == OP_PHI && !ch_reachable(phi_block(i, k)) { continue; }
                        if cu_can_replace_operand_with_variable(i, k) { collect_operand(i, k); }
                    }
                }
                i = inst_next(i);
            }
        }
        b = block_next(b);
    }

    // findBaseConstants(nullptr), then findBaseConstants(GV) for every GV of ConstGEPCandMap
    ch_find_base_constants(opt_for_size);
    for gv in ch_gvs {
        ch_cands.clear();
        for k in ch_gcands.len { if ch_gcand_gv[k] == gv { ch_cands.push(ch_gcands[k]); } }
        ch_find_base_constants(opt_for_size);
    }

    // emitBaseConstants(nullptr) and emitBaseConstants(GV): ch_infos holds them in that order
    var changed = false;
    if ch_infos.len > 0 { changed = ch_emit_base_constants(fv, entry); }

    // deleteDeadCastInst
    for c in ch_cloned_from { if vals[c].first_use < 0 { inst_erase_from_parent(c); } }
    vm_clear(VM_PASS0);
    if !changed { return PA_ALL; }
    return PA_CFG;
}

// findBaseConstants over ch_cands
fn ch_find_base_constants(opt_for_size: bool) {
    if ch_cands.len > 0 {
        ch_sort_cands();
        var minv: i64 = 0;
        for cc in 1..ch_cands.len {
            let t0 = vals[ch_cands[minv].cint].ty;
            if t0 == vals[ch_cands[cc].cint].ty {
                var mem_ty: i32 = -1;
                var u = ch_cands[cc].first;
                while u >= 0 {
                    let ui = ch_uses[u].inst;
                    if iop(ui) == OP_LOAD { mem_ty = vals[ui].ty; break; }
                    if iop(ui) == OP_STORE && op(ui, 1) == op(ui, ch_uses[u].idx as i64) { mem_ty = vals[op(ui, 0)].ty; break; }
                    u = ch_uses[u].next;
                }
                let diff = ap_sub(ci_ap(ch_cands[cc].cint), ci_ap(ch_cands[minv].cint));
                if diff.w <= 64 && x86_is_legal_add_immediate(ap_sext64(diff)) &&
                   (mem_ty < 0 || tti_legal_addressing_mode(mem_ty, -1, ap_sext64(diff), true, 0, 0)) {
                    continue;
                }
            }
            ch_find_and_make_base(minv, cc, opt_for_size);
            minv = cc;
        }
        ch_find_and_make_base(minv, ch_cands.len, opt_for_size);
    }
}

// getIntImmCostInst(Opcode, Idx, Imm, Ty, TCK_SizeAndLatency, Inst) for X86: the icmp equality case looks at the
// known bits of operand 0 (computeKnownBits(V, DL): no context, no assumptions, no DT)
fn ch_int_imm_cost_inst(o: i64, idx: i64, imm: AP, ty: i32, inst: i32) -> i64 {
    if inst >= 0 && o == OP_ICMP && idx == 1 && imm.w == 64 && tt_prim_bits(ty) != 0 {
        let v = ap_zext64(imm);
        if v != 0x100000000 && v != 0xffffffff {
            let p = insts[inst_of(inst)].pred as i64;
            if p == P_EQ || p == P_NE {
                let sc = kb_cxt; let sdt = sq_no_dt; let sac = sq_no_ac;
                kb_cxt = -1; sq_no_dt = true; sq_no_ac = true;
                let k = kb_compute_all(op(inst, 0), 0);
                kb_cxt = sc; sq_no_dt = sdt; sq_no_ac = sac;
                if kb_min_tz(k) >= 32 { return TCC_FREE; }
            }
        }
    }
    return x86_int_imm_cost_inst(o, idx, imm, ty, TCK_SIZE_AND_LATENCY, -1);
}

// llvm::stable_sort of ConstCandVec: by bit width when the types differ, else by unsigned value
fn ch_cand_less(a: ChCand, b: ChCand) -> bool {
    let ta = vals[a.cint].ty;
    let tb = vals[b.cint].ty;
    if ta != tb { return ty_bits(ta) < ty_bits(tb); }
    return ap_ult(ci_ap(a.cint), ci_ap(b.cint));
}
fn ch_sort_cands() {
    // bottom-up merge sort (stable)
    let n = ch_cands.len;
    ch_tmp.clear();
    for k in n { ch_tmp.push(ch_cands[k]); }
    var width: i64 = 1;
    while width < n {
        var lo: i64 = 0;
        while lo < n {
            let mid = if lo + width < n { lo + width } else { n };
            let hi = if lo + 2 * width < n { lo + 2 * width } else { n };
            var i = lo; var j = mid; var k = lo;
            while i < mid && j < hi {
                if ch_cand_less(ch_cands[j], ch_cands[i]) { ch_tmp[k] = ch_cands[j]; j++; }
                else { ch_tmp[k] = ch_cands[i]; i++; }
                k++;
            }
            while i < mid { ch_tmp[k] = ch_cands[i]; i++; k++; }
            while j < hi { ch_tmp[k] = ch_cands[j]; j++; k++; }
            lo = hi;
        }
        for k in n { ch_cands[k] = ch_tmp[k]; }
        width = width * 2;
    }
}

// maximizeConstantsInRange + findAndMakeBaseConstant over ch_cands[s..e)
fn ch_find_and_make_base(s: i64, e: i64, opt_for_size: bool) {
    var maxc = s;
    var nuses: i64 = 0;
    if !opt_for_size || e - s > 100 {
        for c in s..e {
            nuses += ch_cands[c].nuses as i64;
            if ch_cands[c].cum > ch_cands[maxc].cum { maxc = c; }
        }
    } else {
        var max_cost: i64 = -1;
        for c in s..e {
            let v = ci_ap(ch_cands[c].cint);
            let ty = vals[ch_cands[c].cint].ty;
            var cost: i64 = 0;
            nuses += ch_cands[c].nuses as i64;
            var u = ch_cands[c].first;
            while u >= 0 {
                cost += x86_int_imm_cost_inst(iop(ch_uses[u].inst), ch_uses[u].idx as i64, v, ty, TCK_SIZE_AND_LATENCY, -1);
                // getIntImmCodeSizeCost: X86 keeps TargetTransformInfoImplBase's 0
                u = ch_uses[u].next;
            }
            if cost > max_cost { max_cost = cost; maxc = c; }
        }
    }
    if nuses <= 1 { return; }
    let base = ch_cands[maxc].cint;
    let ty = vals[base].ty;
    let at = ch_rc.len as i32;
    for c in s..e {
        let diff = ap_sub(ci_ap(ch_cands[c].cint), ci_ap(base));
        let off = if ap_is_zero(diff) { -1 } else { c_int_ap(ty, diff) };
        let cty = if ch_cands[c].cexpr >= 0 { vals[ch_cands[c].cexpr].ty as i32 } else { -1 };
        ch_rc.push(ChRc { off: off, ty: cty, first: ch_cands[c].first });
    }
    ch_infos.push(ChInfo { base: base, bexpr: ch_cands[maxc].cexpr, rc_at: at, rc_n: (e - s) as i32 });
}

// findMatInsertPt(Inst, Idx); idx < 0 = ~0U
fn ch_find_mat_insert_pt(inst: i32, idx: i64) -> i32 {
    if idx >= 0 {
        let opnd = op(inst, idx);
        if is_inst(opnd) && is_cast_op(iop(opnd)) { return opnd; }
    }
    if iop(inst) != OP_PHI && !inst_is_eh_pad(inst) { return inst; }
    var ib: i32 = -1;
    if idx >= 0 && iop(inst) == OP_PHI {
        ib = phi_block(inst, idx);
        if !ch_block_is_eh_pad(ib) { return block_terminator(ib); }
    } else {
        ib = inst_parent(inst);
    }
    var idom = dt_idom(DT_DOM, ib);
    while ch_block_is_eh_pad(idom) { idom = dt_idom(DT_DOM, idom); }
    return block_terminator(idom);
}

// findBestInsertionSet(DT, BFI, Entry, BBs): bbs is the SetVector (in and out)
fn ch_find_best_insertion_set(fv: i32, entry: i32, bbs: i32[>..<]&) {
    let nb = func_max_block_number(fv) as i64;
    // per block: 1 = in BBs, 2 = candidate, 4 = on the current path; InsertPtsMap as lists over a pool
    var mark: u8[>..<] = [];
    for k in nb { mark.push(0); }
    var ip_first: i32[>..<] = [];
    var ip_last: i32[>..<] = [];
    var ip_n: i64[>..<] = [];
    var ip_freq: u64[>..<] = [];
    for k in nb { ip_first.push(-1); ip_last.push(-1); ip_n.push(0); ip_freq.push(0); }
    var pool_bb: i32[>..<] = [];
    var pool_next: i32[>..<] = [];
    for x in bbs { mark[block_number(x)] |= 1; }
    var path: i32[>..<] = [];
    for x in bbs {
        if !ch_reachable(x) { continue; }
        for p in path { mark[block_number(p)] &= 3; }
        path.clear();
        var node = x;
        var is_cand = false;
        while true {
            if (mark[block_number(node)] & 4) == 0 { mark[block_number(node)] |= 4; path.push(node); }
            if node == entry || (mark[block_number(node)] & 2) != 0 { is_cand = true; break; }
            node = dt_idom(DT_DOM, node);
            if (mark[block_number(node)] & 1) != 0 { break; }
        }
        if !is_cand { continue; }
        for p in path { mark[block_number(p)] |= 2; }
    }
    for p in path { mark[block_number(p)] &= 3; }
    var orders: i32[>..<] = [];
    orders.push(entry);
    var oi: i64 = 0;
    while oi < orders.len {
        let node = orders[oi];
        oi++;
        var c = dt_first_child(fv, DT_DOM, node);
        while c >= 0 {
            if (mark[block_number(c)] & 2) != 0 { orders.push(c); }
            c = dt_next_sibling(DT_DOM, c);
        }
    }
    fn sat_add(a: u64, b: u64) -> u64 { let s = a + b; if s < a { 0xFFFFFFFFFFFFFFFF } else { s } }
    var r = orders.len - 1;
    while r >= 0 {
        let node = orders[r];
        r--;
        let nn = block_number(node);
        let in_bbs = (mark[nn] & 1) != 0;
        let nf = bfi_freq(node);
        if node == entry {
            bbs.clear();
            if ip_freq[nn] > nf || (ip_freq[nn] == nf && ip_n[nn] > 1) { bbs.push(entry); }
            else {
                var q = ip_first[nn];
                while q >= 0 { bbs.push(pool_bb[q]); q = pool_next[q]; }
            }
            break;
        }
        let parent = dt_idom(DT_DOM, node);
        let pn = block_number(parent);
        if in_bbs || (!ch_block_is_eh_pad(node) && (ip_freq[nn] > nf || (ip_freq[nn] == nf && ip_n[nn] > 1))) {
            let q = pool_bb.len as i32;
            pool_bb.push(node); pool_next.push(-1);
            if ip_last[pn] >= 0 { pool_next[ip_last[pn]] = q; } else { ip_first[pn] = q; }
            ip_last[pn] = q;
            ip_n[pn] += 1;
            ip_freq[pn] = sat_add(ip_freq[pn], nf);
        } else if ip_first[nn] >= 0 {
            // insert_range: the child's points are in its own subtree, so none is in the parent's set yet
            if ip_last[pn] >= 0 { pool_next[ip_last[pn]] = ip_first[nn]; } else { ip_first[pn] = ip_first[nn]; }
            ip_last[pn] = ip_last[nn];
            ip_n[pn] += ip_n[nn];
            ip_freq[pn] = sat_add(ip_freq[pn], ip_freq[nn]);
        } else {
            ip_freq[pn] = sat_add(ip_freq[pn], ip_freq[nn]);
        }
    }
}

// updateOperand(Inst, Idx, Mat)
fn ch_update_operand(inst: i32, idx: i64, mat: i32) -> bool {
    if iop(inst) == OP_PHI {
        let ib = phi_block(inst, idx);
        for k in idx {
            if phi_block(inst, k) == ib { set_op(inst, idx, op(inst, k)); return false; }
        }
    }
    set_op(inst, idx, mat);
    return true;
}

// emitBaseConstants(Base, Adj)
fn ch_emit_adj(base: i32, a0: ChAdj) {
    var a = a0;
    var mat = base;
    if a.off < 0 && a.ty >= 0 && a.ty != vals[base].ty as i32 { a.off = c_int(T_I32, 0); }
    if a.off >= 0 {
        if a.ty >= 0 {
            let g = create_inst(OP_GEP, vals[base].ty as i32, [base, a.off]);
            insts[inst_of(g)].ty2 = T_I8;
            inst_insert_before(g, a.mat_pt);
            set_name(g, "mat_gep");
            mat = build_before(OP_BITCAST, a.ty, [g], "mat_bitcast", a.mat_pt);
        } else {
            mat = build_before(OP_ADD, vals[base].ty, [base, a.off], "const_mat", a.mat_pt);
        }
        ch_set_dbg(mat, ch_dbg(a.inst));
    }
    let opnd = op(a.inst, a.idx as i64);
    if is_cint(opnd) {
        if !ch_update_operand(a.inst, a.idx as i64, mat) && a.off >= 0 { inst_erase_from_parent(mat); }
        return;
    }
    if is_inst(opnd) {
        var cl: i32 = -1;
        for k in ch_cloned_from.len { if ch_cloned_from[k] == opnd { cl = ch_cloned_to[k]; break; } }
        if cl < 0 {
            cl = inst_clone(opnd);
            set_op(cl, 0, mat);
            inst_insert_after(cl, opnd);
            ch_set_dbg(cl, ch_dbg(opnd));
            ch_cloned_from.push(opnd);
            ch_cloned_to.push(cl);
        }
        ch_update_operand(a.inst, a.idx as i64, cl);
        return;
    }
    if is_cexpr(opnd) && cexpr_op(opnd) == OP_GEP {
        ch_update_operand(a.inst, a.idx as i64, mat);
        return;
    }
    if is_cexpr(opnd) {
        // ConstantExpr::getAsInstruction of a cast
        let ce = create_inst(cexpr_op(opnd), vals[opnd].ty, [op(opnd, 0)]);
        inst_insert_before(ce, a.mat_pt);
        set_op(ce, 0, mat);
        ch_set_dbg(ce, ch_dbg(a.inst));
        if !ch_update_operand(a.inst, a.idx as i64, ce) {
            inst_erase_from_parent(ce);
            if a.off >= 0 { inst_erase_from_parent(mat); }
        }
        return;
    }
}

// emitBaseConstants(nullptr)
fn ch_emit_base_constants(fv: i32, entry: i32) -> bool {
    var changed = false;
    var mat_pts: i32[>..<] = [];
    var bbs: i32[>..<] = [];
    var ips: i32[>..<] = [];
    var todo: ChAdj[>..<] = [];
    for ii in ch_infos.len {
        let info = ch_infos[ii];
        // collectMatInsertPts
        mat_pts.clear();
        for r in info.rc_n {
            var u = ch_rc[info.rc_at + r].first;
            while u >= 0 { mat_pts.push(ch_find_mat_insert_pt(ch_uses[u].inst, ch_uses[u].idx as i64)); u = ch_uses[u].next; }
        }
        // findConstantInsertionPoint
        bbs.clear();
        ips.clear();
        vs_clear(VS_PASS0);
        for p in mat_pts { let pb = inst_parent(p); if vs_add(VS_PASS0, pb) { bbs.push(pb); } }
        // the insertion points come from begin() / getFirstInsertionPt(): iterators with the head bit, except
        // findMatInsertPt(&FirstInst) on the path without BlockFrequencyInfo
        var ip_head = true;
        if vs_has(VS_PASS0, entry) {
            ips.push(block_first(entry));
        } else if flag_bool("consthoist-with-block-frequency", true) {
            ch_find_best_insertion_set(fv, entry, bbs);
            for x in bbs { ips.push(first_insertion_pt(x)); }
        } else {
            // BBs is a SetVector: pop two, push their nearest common dominator
            var at_entry = false;
            while bbs.len >= 2 {
                let b1 = bbs.pop();
                let b2 = bbs.pop();
                let b = dt_find_ncd(DT_DOM, b1, b2);
                if b == entry { at_entry = true; break; }
                var dup = false;
                for x in bbs { if x == b { dup = true; } }
                if !dup { bbs.push(b); }
            }
            if at_entry { ips.push(block_first(entry)); }
            else { ips.push(ch_find_mat_insert_pt(block_first(bbs[0]), -1)); ip_head = false; }
        }
        if ips.len == 0 { continue; }
        for ip in ips {
            todo.clear();
            var mc: i64 = 0;
            for r in info.rc_n {
                let rc = ch_rc[info.rc_at + r];
                var u = rc.first;
                while u >= 0 {
                    let mp = mat_pts[mc];
                    mc++;
                    if ips.len == 1 || dt_dominates_block(DT_DOM, inst_parent(ip), inst_parent(mp)) {
                        todo.push(ChAdj { off: rc.off, ty: rc.ty, mat_pt: mp, inst: ch_uses[u].inst, idx: ch_uses[u].idx });
                    }
                    u = ch_uses[u].next;
                }
            }
            let bc = if info.bexpr >= 0 { info.bexpr } else { info.base };
            let ty = vals[bc].ty;
            let base = create_inst(OP_BITCAST, ty, [bc]);
            if ip_head { inst_insert_before_head(base, ip); } else { inst_insert_before(base, ip); }
            set_name(base, "const");
            ch_set_dbg(base, ch_dbg(ip));
            for a in todo {
                ch_emit_adj(base, a);
                ch_set_dbg(base, merged_location(ch_dbg(base), ch_dbg(a.inst)));
            }
        }
        changed = true;
    }
    vs_clear(VS_PASS0);
    return changed;
}
