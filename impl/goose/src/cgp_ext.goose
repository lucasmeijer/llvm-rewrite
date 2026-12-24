// The rest of CodeGenPrepare: port of llvm/lib/CodeGen/CodeGenPrepare.cpp (tryToPromoteExts, hasSameExtUse,
// canFormExtLd, optimizeExt, optimizeExtUses, optimizeLoadExt, optimizePhiType(s), sinkSelectOperand,
// isFormingBranchFromSelectProfitable, getTrueOrFalseValue, optimizeSelectInst, optimizeShiftInst,
// optimizeFunnelShift, tryToSinkFreeOperands, optimizeSwitchType, optimizeSwitchPhiConstants, fixupDbgVariableRecord,
// placeDbgValues, placePseudoProbes) and of llvm/lib/Transforms/Utils/BypassSlowDivision.cpp (bypassSlowDivision),
// with the X86 hooks: X86TTIImpl::isProfitableToSinkOperands / isVectorShiftByScalarCheap /
// isExpensiveToSpeculativelyExecute (llvm/lib/Target/X86/X86TargetTransformInfo.cpp); splitMergedValStore with
// X86TargetLowering::isMultiStoresCheaperThanBitsMerge.
// What X86 turns off is a constant here: shouldConsiderAddressTypePromotion (so performAddressTypePromotion and
// mergeSExts never run), shouldConvertSplatType, canCombineStoreAndExtract, preferZeroCompareBranch, shouldOptimizeMulOverflowWithZeroHighBits, optimizeExtendOrTruncateConversion;
// splitBranchCondition needs FastISel (never at -O1 and above).
// Also optimizeInlineAsmInst / IsOperandAMemoryOperand (with the constraint parsing below),
// tryUnmergingGEPsAcrossIndirectBr and SplitIndirectBrCriticalEdges.
// Not ported (fail loudly): pseudo probes.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import analyses;
import apint;
import pm;
import domtree;
import dtu;
import loopinfo;
import bfi;
import psi;
import tli;
import tti;
import tti_x86;
import x86_lower;
import gen_x86target;
import datalayout;
import cfgutil;
import wvh;
import dinfo;
import knownbits;
import vt;
import constfold;
import cfold;
import gen_iids;
import gen_attrs;
import sroa;
import loopsimplify;
import profdata;
import instsimplify;
import ic_vectorops;
import cgp;
import cgp_tl;
import cgp_inst;
import cgp_addr;
import vecutils;
import mem2reg;
import speculate;
import salvage;
import bpi;
import clone_function;
import value_mapper;

fn cgp_tl_optimize_extend_or_truncate_conversion(i: i32) -> bool { false }
fn cgp_val_to_sext_nonempty() -> bool { false }
fn cgp_merge_sexts(fv: i32) -> bool { false }
fn cgp_seen_chains_clear() { }
fn cgp_val_to_sext_clear() { }
// splitMergedValStore(SI, DL, TLI): a store of `or (zext L), (shl (zext H), half)` becomes two half-width stores
// when X86TargetLowering::isMultiStoresCheaperThanBitsMerge (one side floating point before its bitcast, the other
// integer) or -force-split-store
fn cgp_split_merged_val_store(si: i32) -> bool {
    let v = op(si, 0);
    let st = vals[v].ty as i32;
    if ty_kind(st) == TK_SVEC { return false; }
    let bits = dl_size_bits(st);
    if bits == 0 || dl_store_size(st) * 8 != bits { return false; }
    let half = bits / 2;
    let sst = ty_int(half);
    if dl_store_size(sst) * 8 != half { return false; }
    // isSimple: not volatile, not atomic
    if (insts[inst_of(si)].bits & 1) != 0 || insts[inst_of(si)].ord != 0 { return false; }
    if !(is_inst(v) && iop(v) == OP_OR) { return false; }
    var lv: i32 = -1;
    var hv: i32 = -1;
    for k in 2 {
        let a = op(v, k);
        let b = op(v, 1 - k);
        if !(is_inst(a) && iop(a) == OP_ZEXT && cgp_one_use(a)) { continue; }
        if !(is_inst(b) && iop(b) == OP_SHL && cgp_one_use(b) && cgp_specific_int(op(b, 1), half as u64)) { continue; }
        let z = op(b, 0);
        if !(is_inst(z) && iop(z) == OP_ZEXT && cgp_one_use(z)) { continue; }
        lv = op(a, 0);
        hv = op(z, 0);
        break;
    }
    if lv < 0 { return false; }
    if !ty_is_int(vals[lv].ty) || dl_size_bits(vals[lv].ty) > half || !ty_is_int(vals[hv].ty) || dl_size_bits(vals[hv].ty) > half {
        return false;
    }
    let lbc = if is_inst(lv) && iop(lv) == OP_BITCAST { lv } else { -1 };
    let hbc = if is_inst(hv) && iop(hv) == OP_BITCAST { hv } else { -1 };
    let lt = if lbc >= 0 { vals[op(lbc, 0)].ty as i32 } else { vals[lv].ty as i32 };
    let ht = if hbc >= 0 { vals[op(hbc, 0)].ty as i32 } else { vals[hv].ty as i32 };
    let cheaper = (ty_is_fp(lt) && ty_is_int(ht)) || (ty_is_int(lt) && ty_is_fp(ht));
    if !flag_bool("force-split-store", false) && !cheaper { return false; }
    irb_set_prefix("");
    irb_set_before(si);
    var l2 = lv;
    var h2 = hv;
    if lbc >= 0 && inst_parent(lbc) != inst_parent(si) { l2 = irb_cast(OP_BITCAST, op(lbc, 0), vals[lbc].ty as i32, "", false); }
    if hbc >= 0 && inst_parent(hbc) != inst_parent(si) { h2 = irb_cast(OP_BITCAST, op(hbc, 0), vals[hbc].ty as i32, "", false); }
    let little = !dl_big_endian;
    cgp_create_split_store(si, l2, false, sst, half, little);
    cgp_create_split_store(si, h2, true, sst, half, little);
    inst_erase_from_parent(si);
    return true;
}
fn cgp_create_split_store(si: i32, v0: i32, upper: bool, sst: i32, half: i64, little: bool) {
    // CreateZExtOrBitCast
    let v = if vals[v0].ty as i32 == sst { v0 } else if ty_bits(vals[v0].ty) == half { irb_cast(OP_BITCAST, v0, sst, "", false) }
            else { irb_cast(OP_ZEXT, v0, sst, "", false) };
    var addr = op(si, 1);
    var al = cgp_inst_align(si);
    if (little && upper) || (!little && !upper) {
        let one = c_int(T_I32, 1);
        addr = irb_gep(sst, addr, [one], 0, "", false);
        // commonAlignment(Alignment, HalfValBitSize / 8)
        let hb = half / 8;
        var m = al | hb;
        al = m & (0 - m);
    }
    irb_store(v, addr, al, false);
}
fn cgp_inst_align(i: i32) -> i64 { let a = insts[inst_of(i)].align; return if a == 0 { 1 } else { (1 as i64) << ((a - 1) as u64) }; }
fn cgp_optimize_shuffle_vector_inst(i: i32) -> bool { false }
fn cgp_optimize_extract_element_inst(i: i32) -> bool { false }
fn cgp_optimize_branch(i: i32) -> bool { false }
fn cgp_optimize_mul_with_overflow(ci: i32, signed: bool) -> bool, i64 { return false, CGP_NOT_MODIFY_DT; }
// m_LogicalAnd / m_LogicalOr of i1: (matched, L, R); `a & b` or `select a, b, false` (`a | b` or `select a, true, b`)
fn cgp_m_logical(v: i32, is_and: bool) -> bool, i32, i32 {
    if !is_inst(v) || types[vals[v].ty].kind != TK_INT || ty_bits(vals[v].ty) != 1 { return false, -1, -1; }
    let o = iop(v);
    if (is_and && o == OP_AND) || (!is_and && o == OP_OR) { return true, op(v, 0), op(v, 1); }
    if o == OP_SELECT {
        let c = op(v, 0);
        if vals[c].ty != vals[v].ty { return false, -1, -1; }
        if is_and {
            let f = op(v, 2);
            if is_constant(f) && is_null_value(f) { return true, c, op(v, 1); }
        } else {
            let t = op(v, 1);
            if is_cint(t) && cint_lo(t) == 1 { return true, c, op(v, 2); }
        }
    }
    return false, -1, -1;
}
fn cgp_good_cond(v: i32) -> bool {
    if is_inst(v) && (iop(v) == OP_ICMP || iop(v) == OP_FCMP) { return true; }
    let a, x, y = cgp_m_logical(v, true);
    if a { return true; }
    let b, x2, y2 = cgp_m_logical(v, false);
    return b;
}

// splitBranchCondition(F): with TM->Options.EnableFastISel (-fast-isel at -O1+), unless jumps are expensive
// (X86 does not set JumpIsExpensive; -jump-is-expensive overrides it)
fn cgp_split_branch_condition(fv: i32) -> bool {
    // (CodeGenPrepare never runs at -O0 in llc, so only an explicit -fast-isel matters; opt's TM likewise)
    if !flag_bool("fast-isel", false) || flag_bool("jump-is-expensive", false) { return false; }
    var made = false;
    var bb = func_first_block(fv);
    while bb >= 0 {
        let nb = block_next(bb);
        let br1 = block_terminator(bb);
        if br1 < 0 || iop(br1) != OP_CONDBR { bb = nb; continue; }
        let lop = op(br1, 0);
        if !is_inst(lop) || !cgp_one_use(lop) { bb = nb; continue; }
        if inst_get_md(br1, MDK_UNPREDICTABLE) >= 0 { bb = nb; continue; }
        var tbb = term_succ(br1, 0);
        var fbb = term_succ(br1, 1);
        if tbb == fbb { bb = nb; continue; }
        var is_and = true;
        var ok, c1, c2 = cgp_m_logical(lop, true);
        if !ok { is_and = false; ok, c1, c2 = cgp_m_logical(lop, false); }
        if !ok || !cgp_one_use(c1) || !cgp_one_use(c2) { bb = nb; continue; }
        if !cgp_good_cond(c1) || !cgp_good_cond(c2) { bb = nb; continue; }
        // BasicBlock::Create(BB.getName() + ".cond.split", F, BB.getNextNode())
        var nm: u8[>..] = [];
        nm.append(val_name(bb));
        nm.append(".cond.split");
        let tmp = create_block_after(fv, bb, nm);
        cgp_fresh_insert(tmp);
        set_op(br1, 0, c1);
        inst_erase_from_parent(lop);
        if is_and { term_set_succ(br1, 0, tmp); } else { term_set_succ(br1, 1, tmp); }
        // IRBuilder<>(TmpBB).CreateCondBr(Cond2, TBB, FBB), with Cond2 moved in front of it
        let br2 = create_inst(OP_CONDBR, T_VOID, [c2, tbb, fbb]);
        block_append_inst(tmp, br2);
        if is_inst(c2) { inst_remove_from_parent(c2); inst_insert_before(c2, br2); }
        if !is_and { let t = tbb; tbb = fbb; fbb = t; }
        // TBB->replacePhiUsesWith(&BB, TmpBB); FBB's phis get an incoming edge from TmpBB
        var p = block_first(tbb);
        while p >= 0 && iop(p) == OP_PHI {
            for k in phi_nincoming(p) { if phi_block(p, k) == bb { phi_set_block(p, k, tmp); } }
            p = inst_next(p);
        }
        p = block_first(fbb);
        while p >= 0 && iop(p) == OP_PHI {
            let v = phi_value(p, phi_block_index(p, bb));
            phi_add_incoming(p, v, tmp);
            p = inst_next(p);
        }
        let l = li_loop_for(bb);
        if l >= 0 { loop_add_basic_block_to_loop(l, tmp); }
        var ups: DTUpdate[>..<] = [];
        ups.push(DTUpdate { kind: DT_INSERT, from: bb, to: tmp });
        ups.push(DTUpdate { kind: DT_INSERT, from: tmp, to: tbb });
        ups.push(DTUpdate { kind: DT_INSERT, from: tmp, to: fbb });
        ups.push(DTUpdate { kind: DT_DELETE, from: bb, to: tbb });
        dtu_apply_updates(ups);
        // the branch weights of SelectionDAGBuilder::FindMergedConditions
        let has, tw, fw = pd_extract2(br1);
        if has {
            if !is_and {
                let w1: u64[2] = [tw, tw + 2 * fw];
                pd_set_fitted(br1, w1[..], pd_has_origin(pd_prof(br1)), false);
                let w2: u64[2] = [tw, 2 * fw];
                pd_set_fitted(br2, w2[..], false, false);
            } else {
                let w1: u64[2] = [2 * tw + fw, fw];
                pd_set_fitted(br1, w1[..], false, false);
                let w2: u64[2] = [2 * tw, fw];
                pd_set_fitted(br2, w2[..], false, false);
            }
        }
        made = true;
        // for (auto &BB : F): the new block, right after BB, is visited next
        bb = block_next(bb);
    }
    return made;
}

// SplitIndirectBrCriticalEdges(F, IgnoreBlocksWithoutPHI = true, BPI, BFI, DTU) (BreakCriticalEdges.cpp, with
// findIBRPredecessor): CodeGenPrepare's own BPI / BFI are updated (ShouldUpdateAnalysis)
fn cgp_split_indirectbr_critical_edges(fv: i32) -> bool {
    var targets: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 {
        let t = block_terminator(b);
        if t >= 0 && iop(t) == OP_INDIRECTBR {
            for k in term_nsucc(t) { let s = term_succ(t, k); if position(targets, s) < 0 { targets.push(s); } }
        }
        b = block_next(b);
    }
    if targets.len == 0 { return false; }
    var changed = false;
    for target in targets {
        if iop(block_first(target)) != OP_PHI { continue; }
        // findIBRPredecessor(Target, OtherPreds)
        var other: i32[>..<] = [];
        var ibr: i32 = -1;
        var bad = false;
        each_pred(target) { pb =>
            if !bad {
                let o = iop(block_terminator(pb));
                if o == OP_INDIRECTBR { if ibr >= 0 { bad = true; } else { ibr = pb; } }
                else if o == OP_BR || o == OP_CONDBR || o == OP_SWITCH { other.push(pb); }
                else { bad = true; }
            }
        };
        if bad || ibr < 0 || other.len == 0 { continue; }
        let fnp = first_non_phi(target);
        if inst_is_eh_pad(fnp) { continue; }
        if !bpi_valid(fv) { cgp_np("SplitIndirectBrCriticalEdges without a BranchProbabilityInfo"); }
        var probs: u32[>..<] = [];
        for k in term_nsucc(block_terminator(target)) { probs.push(bpi_edge_prob_idx(target, k)); }
        bpi_erase_block(target);
        // SplitBlock(Target, FirstNonPHIIt, DTU, nullptr, nullptr, ".split"): getFirstNonPHIIt has the head bit,
        // so the records in front of the first non-phi move into the body
        let body = split_block_head(target, fnp, ".split");
        var ups: DTUpdate[>..<] = [];
        ups.push(DTUpdate { kind: DT_INSERT, from: target, to: body });
        var seen: i32[>..<] = [];
        let bt = block_terminator(body);
        for k in term_nsucc(bt) {
            let sc = term_succ(bt, k);
            if position(seen, sc) >= 0 { continue; }
            seen.push(sc);
            ups.push(DTUpdate { kind: DT_INSERT, from: body, to: sc });
            ups.push(DTUpdate { kind: DT_DELETE, from: target, to: sc });
        }
        dtu_apply_updates(ups);
        bpi_set_edge_probability(body, probs);
        bfi_set_freq(body, bfi_freq(target));
        if ibr == target { ibr = body; }
        let vmark = vmm_mark();
        let vm = vmm_new();
        let direct = clone_basic_block(target, vm, ".clone", fv, false);
        vmm_release(vmark);
        var freq_direct: u64 = 0;
        ups.clear();
        seen.clear();
        for pred in other {
            let src = if pred != target { pred } else { body };
            term_replace_uses_of_with(block_terminator(src), target, direct);
            let add = bf_mul(bfi_freq(src), bpi_edge_prob_to(src, direct));
            freq_direct = if freq_direct + add < freq_direct { 0xFFFFFFFFFFFFFFFF } else { freq_direct + add };
            if position(seen, src) < 0 {
                seen.push(src);
                ups.push(DTUpdate { kind: DT_INSERT, from: src, to: direct });
                ups.push(DTUpdate { kind: DT_DELETE, from: src, to: target });
            }
        }
        bfi_set_freq(direct, freq_direct);
        let ft = bfi_freq(target);
        bfi_set_freq(target, if ft > freq_direct { ft - freq_direct } else { 0 });
        ups.push(DTUpdate { kind: DT_INSERT, from: direct, to: body });
        dtu_apply_updates(ups);
        var ind = block_first(target);
        var dir = block_first(direct);
        let merge_at = sx_first_insertion_pt_cgp(body);
        while ind >= 0 && iop(ind) == OP_PHI {
            let dphi = dir;
            let iphi = ind;
            phi_remove_incoming_block(dphi, ibr, true);
            dir = inst_next(dir);
            ind = inst_next(ind);
            let nind = new_inst(OP_PHI, vals[iphi].ty, 1);
            vals[nind].nops = 0;
            inst_insert_before(nind, iphi);
            set_name(nind, "ind");
            phi_add_incoming(nind, phi_value(iphi, phi_block_index(iphi, ibr)), ibr);
            let idl = inst_get_md(iphi, 0);
            if idl >= 0 { inst_set_md(nind, 0, idl); }
            let mp = new_inst(OP_PHI, vals[iphi].ty, 2);
            vals[mp].nops = 0;
            // MergePHI->insertBefore(MergeInsert): getFirstInsertionPt has the head bit (in front of the records)
            if merge_at >= 0 { inst_insert_before_head(mp, merge_at); } else { block_append_inst(body, mp); }
            set_name(mp, "merge");
            phi_add_incoming(mp, nind, target);
            phi_add_incoming(mp, dphi, direct);
            // applyMergedLocation(DirPHI->getDebugLoc(), IndPHI->getDebugLoc())
            inst_set_md(mp, 0, m2r_merged_location(inst_get_md(dphi, 0), idl));
            rauw(iphi, mp);
            inst_erase_from_parent(iphi);
        }
        changed = true;
    }
    return changed;
}
// BasicBlock::getFirstInsertionPt (an instruction; -1 = end())
fn sx_first_insertion_pt_cgp(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_is_eh_pad(i)) { i = inst_next(i); }
    return i;
}

// GEPSequentialConstIndexed: one index (the first index of a GEP is always sequential), a ConstantInt
fn cgp_gep_seq_const_indexed(g: i32) -> bool { nops(g) == 2 && is_cint(op(g, 1)) }
fn cgp_imm_cost_ok(a: AP, ty: i32) -> bool { x86_int_imm_cost(a, ty, TCK_SIZE_AND_LATENCY) <= TCC_BASIC }
// tryUnmergingGEPsAcrossIndirectBr(GEPI, TTI)
fn cgp_try_unmerging_geps_across_indirectbr(g: i32) -> bool {
    let src = inst_parent(g);
    let t = block_terminator(src);
    if t < 0 || iop(t) != OP_INDIRECTBR { return false; }
    if !cgp_gep_seq_const_indexed(g) { return false; }
    let gidx = op(g, 1);
    let ity = vals[gidx].ty as i32;
    if !cgp_imm_cost_ok(ci_ap(gidx), ity) { return false; }
    let base = op(g, 0);
    if !is_inst(base) || inst_parent(base) != src { return false; }
    var outside = false;
    var u = vals[g].first_use;
    while u >= 0 { let us = uses[u].user; if is_inst(us) && inst_parent(us) != src { outside = true; break; } u = uses[u].next; }
    if !outside { return false; }
    var ug: i32[>..<] = [];
    u = vals[base].first_use;
    while u >= 0 {
        let us = uses[u].user;
        u = uses[u].next;
        if us == g { continue; }
        if !is_inst(us) { return false; }
        if inst_parent(us) == src { continue; }
        if iop(us) != OP_GEP { return false; }
        if !cgp_gep_seq_const_indexed(us) { return false; }
        if op(us, 0) != base { return false; }
        if insts[inst_of(us)].ty2 != insts[inst_of(g)].ty2 { return false; }
        if vals[op(us, 1)].ty != vals[gidx].ty { return false; }
        if !cgp_imm_cost_ok(ci_ap(op(us, 1)), vals[op(us, 1)].ty as i32) { return false; }
        ug.push(us);
    }
    if ug.len == 0 { return false; }
    for x in ug {
        if !cgp_imm_cost_ok(ap_sub(ci_ap(op(x, 1)), ci_ap(gidx)), ity) { return false; }
    }
    for x in ug {
        set_op(x, 0, g);
        let ni = ap_sub(ci_ap(op(x, 1)), ci_ap(gidx));
        set_op(x, 1, c_int_ap(ity, ni));
        // UGEPI->getNoWrapFlags().intersectForOffsetAdd(GEPI->getNoWrapFlags())
        var tf = insts[inst_of(x)].flags & insts[inst_of(g)].flags;
        if (tf & GEP_INBOUNDS) == 0 && (tf & GEP_NUSW) != 0 { tf = tf & (GEP_NUSW ^ 0xFF); }
        if ap_is_neg(ni) && (tf & GEP_NUW) != 0 { tf = tf & (GEP_NUW ^ 0xFF); }
        insts[inst_of(x)].flags = tf;
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// Inline asm constraints: InlineAsm::ParseConstraints / ConstraintInfo::Parse (InlineAsm.cpp), the parts of
// TargetLowering::ParseConstraints, ComputeConstraintToUse and getConstraintPreferences (TargetLowering.cpp) that
// pick the constraint type with no SelectionDAG operand, and X86TargetLowering::getConstraintType. Multiple
// alternatives ('|') fail loudly.

let CGP_C_REGISTER: i64 = 0;
let CGP_C_REGCLASS: i64 = 1;
let CGP_C_MEMORY: i64 = 2;
let CGP_C_ADDRESS: i64 = 3;
let CGP_C_IMMEDIATE: i64 = 4;
let CGP_C_OTHER: i64 = 5;
let CGP_C_UNKNOWN: i64 = 6;
let CGP_ASM_IN: i32 = 0;
let CGP_ASM_OUT: i32 = 1;
let CGP_ASM_CLOBBER: i32 = 2;
let CGP_ASM_LABEL: i32 = 3;
struct CgpAsmOp { kind: i32, indirect: bool, codes_at: i32, codes_n: i32, matching: i32, ctype: i64, val: i32,
                  alt_at: i32, nalt: i32 }
var cgp_asm_ops: CgpAsmOp[>..<];
// SubConstraintInfo: the alternatives of a constraint with '|' (codes range, MatchingInput)
struct CgpAsmAlt { codes_at: i32, codes_n: i32, matching: i32 }
var cgp_asm_alts: CgpAsmAlt[>..<];
var cgp_asm_codes: i32[>..<];     // (start, length) pairs into the constraint string
var cgp_asm_str: u8[>..];

fn cgp_x86_cc_code(m: const u8[:]) -> bool {
    let ccs: const u8[:][] = ["a", "ae", "b", "be", "c", "e", "g", "ge", "l", "le", "na", "nae", "nb", "nbe", "nc", "ne",
                              "ng", "nge", "nl", "nle", "no", "np", "ns", "nz", "o", "p", "pe", "po", "s", "z"];
    for c in ccs { if c == m { return true; } }
    return false;
}
// X86TargetLowering::getConstraintType(Constraint), then TargetLowering::getConstraintType
fn cgp_asm_constraint_type(c: const u8[:]) -> i64 {
    let n = c.len;
    if n == 1 {
        let x = c[0];
        if x == 'R' || x == 'q' || x == 'Q' || x == 'f' || x == 't' || x == 'u' || x == 'y' || x == 'x' || x == 'v' ||
           x == 'l' || x == 'k' { return CGP_C_REGCLASS; }
        if x == 'a' || x == 'b' || x == 'c' || x == 'd' || x == 'S' || x == 'D' || x == 'A' { return CGP_C_REGISTER; }
        if x == 'I' || x == 'J' || x == 'K' || x == 'N' || x == 'G' || x == 'L' || x == 'M' { return CGP_C_IMMEDIATE; }
        if x == 'C' || x == 'e' || x == 'Z' { return CGP_C_OTHER; }
    } else if n == 2 {
        if c[0] == 'W' && c[1] == 's' { return CGP_C_OTHER; }
        if c[0] == 'Y' {
            if c[1] == 'z' { return CGP_C_REGISTER; }
            if c[1] == 'i' || c[1] == 'm' || c[1] == 'k' || c[1] == 't' || c[1] == '2' { return CGP_C_REGCLASS; }
        }
        if c[0] == 'j' && (c[1] == 'r' || c[1] == 'R') { return CGP_C_REGCLASS; }
    } else if n > 5 && c[0] == '{' && c[1] == '@' && c[2] == 'c' && c[3] == 'c' && c[n - 1] == '}' && cgp_x86_cc_code(c[4..n - 1]) {
        return CGP_C_OTHER;
    }
    if n == 1 {
        let x = c[0];
        if x == 'r' { return CGP_C_REGCLASS; }
        if x == 'm' || x == 'o' || x == 'V' { return CGP_C_MEMORY; }
        if x == 'p' { return CGP_C_ADDRESS; }
        if x == 'n' || x == 'E' || x == 'F' { return CGP_C_IMMEDIATE; }
        if x == 'i' || x == 's' || x == 'X' || x == 'I' || x == 'J' || x == 'K' || x == 'L' || x == 'M' || x == 'N' ||
           x == 'O' || x == 'P' || x == '<' || x == '>' { return CGP_C_OTHER; }
    }
    if n > 1 && c[0] == '{' && c[n - 1] == '}' {
        if n == 8 && c[1..7] == "memory" { return CGP_C_MEMORY; }
        return CGP_C_REGISTER;
    }
    return CGP_C_UNKNOWN;
}
fn cgp_asm_code(k: i64) -> const u8[:] { cgp_asm_str[cgp_asm_codes[2 * k]..cgp_asm_codes[2 * k] + cgp_asm_codes[2 * k + 1]] }
fn cgp_asm_prio(t: i64) -> i64 {
    if t == CGP_C_IMMEDIATE || t == CGP_C_OTHER { return 4; }
    if t == CGP_C_MEMORY || t == CGP_C_ADDRESS { return 3; }
    if t == CGP_C_REGCLASS { return 2; }
    if t == CGP_C_REGISTER { return 1; }
    return 0;
}
// TargetLowering::ParseConstraints(DL, TRI, Call) + ComputeConstraintToUse(OpInfo, SDValue()) for every operand
fn cgp_parse_asm_constraints(ci: i32) {
    cgp_asm_ops.clear();
    cgp_asm_codes.clear();
    cgp_asm_alts.clear();
    cgp_asm_str.resize(0);
    let ia = cb_callee(ci);
    cgp_asm_str.append(sbytes(asms[vals[ia].sub].cons));
    let e = cgp_asm_str.len;
    var i: i64 = 0;
    var ok = true;
    while i < e {
        var ce = i;
        while ce < e && cgp_asm_str[ce] != ',' { ce++; }
        if ce == i { ok = false; break; }
        // ConstraintInfo::Parse(StringRef(I, ConstraintEnd))
        var kind = CGP_ASM_IN;
        var ind = false;
        var p = i;
        if cgp_asm_str[p] == '~' { kind = CGP_ASM_CLOBBER; p++; if p < ce && cgp_asm_str[p] != '{' { ok = false; break; } }
        else if cgp_asm_str[p] == '=' { p++; kind = CGP_ASM_OUT; }
        else if cgp_asm_str[p] == '!' { p++; kind = CGP_ASM_LABEL; }
        if p < ce && cgp_asm_str[p] == '*' { ind = true; p++; }
        if p == ce { ok = false; break; }
        loop {
            let x = cgp_asm_str[p];
            if x == '&' || x == '%' { p++; if p == ce { ok = false; break; } continue; }
            if x == '#' || x == '*' { ok = false; }
            break;
        }
        if !ok { break; }
        let cat = (cgp_asm_codes.len / 2) as i32;
        // multipleAlternativeCount = Str.count('|') + 1 (over the whole constraint string)
        var nbar: i32 = 0;
        for q in i..ce { if cgp_asm_str[q] == '|' { nbar++; } }
        let alt_at = cgp_asm_alts.len as i32;
        let nalt: i32 = if nbar > 0 { nbar + 1 } else { 0 };
        for q in nalt { cgp_asm_alts.push(CgpAsmAlt { codes_at: cat, codes_n: 0, matching: -1 }); }
        var alt_i: i32 = 0;
        var alt_start = cat;
        while p < ce {
            let x = cgp_asm_str[p];
            if x == '{' {
                var q = p + 1;
                while q < ce && cgp_asm_str[q] != '}' { q++; }
                if q == ce { ok = false; break; }
                cgp_asm_codes.push(p as i32); cgp_asm_codes.push((q + 1 - p) as i32);
                p = q + 1;
            } else if x >= '0' && x <= '9' {
                let ns = p;
                var num: i64 = 0;
                while p < ce && cgp_asm_str[p] >= '0' && cgp_asm_str[p] <= '9' { num = num * 10 + (cgp_asm_str[p] - '0') as i64; p++; }
                cgp_asm_codes.push(ns as i32); cgp_asm_codes.push((p - ns) as i32);
                if num >= cgp_asm_ops.len || cgp_asm_ops[num].kind != CGP_ASM_OUT || kind != CGP_ASM_IN { ok = false; break; }
                if nalt > 0 {
                    // the matching input of operand N's alternative of the same index
                    if alt_i >= cgp_asm_ops[num].nalt { ok = false; break; }
                    let ai = cgp_asm_ops[num].alt_at + alt_i;
                    if cgp_asm_alts[ai].matching >= 0 { ok = false; break; }
                    cgp_asm_alts[ai].matching = cgp_asm_ops.len as i32;
                } else {
                    if cgp_asm_ops[num].matching >= 0 { ok = false; break; }
                    cgp_asm_ops[num].matching = cgp_asm_ops.len as i32;
                }
            } else if x == '|' {
                let now = (cgp_asm_codes.len / 2) as i32;
                cgp_asm_alts[alt_at + alt_i].codes_at = alt_start;
                cgp_asm_alts[alt_at + alt_i].codes_n = now - alt_start;
                alt_i++;
                alt_start = now;
                p++;
            } else if x == '^' {
                cgp_asm_codes.push((p + 1) as i32); cgp_asm_codes.push(2);
                p += 3;
            } else if x == '@' {
                p++;
                let nn = (cgp_asm_str[p] - '0') as i64;
                p++;
                cgp_asm_codes.push(p as i32); cgp_asm_codes.push(nn as i32);
                p += nn;
            } else {
                cgp_asm_codes.push(p as i32); cgp_asm_codes.push(1);
                p++;
            }
        }
        if !ok { break; }
        // with alternatives the codes all went to them: Codes stays empty
        var ncodes = (cgp_asm_codes.len / 2) as i32 - cat;
        if nalt > 0 {
            let now = (cgp_asm_codes.len / 2) as i32;
            cgp_asm_alts[alt_at + alt_i].codes_at = alt_start;
            cgp_asm_alts[alt_at + alt_i].codes_n = now - alt_start;
            ncodes = 0;
        }
        cgp_asm_ops.push(CgpAsmOp { kind: kind, indirect: ind, codes_at: cat, codes_n: ncodes,
                                    matching: -1, ctype: CGP_C_UNKNOWN, val: -1, alt_at: alt_at, nalt: nalt });
        i = ce;
        if i < e { i++; if i == e { ok = false; break; } }
    }
    if !ok { cgp_asm_ops.clear(); return; }
    // CallOperandVal: indirect outputs and inputs consume a call argument
    var argno: i64 = 0;
    for k in cgp_asm_ops.len {
        let o = cgp_asm_ops[k];
        if (o.kind == CGP_ASM_OUT && o.indirect) || o.kind == CGP_ASM_IN {
            cgp_asm_ops[k].val = cb_arg(ci, argno);
            argno++;
        }
    }
    cgp_select_asm_alternative(ci);
    // ComputeConstraintToUse(OpInfo, SDValue())
    for k in cgp_asm_ops.len {
        let o = cgp_asm_ops[k];
        if o.codes_n == 1 { cgp_asm_ops[k].ctype = cgp_asm_constraint_type(cgp_asm_code(o.codes_at as i64)); continue; }
        // getConstraintPreferences: stable-sorted by priority (highest first); the first that is not
        // C_Other / C_Immediate wins, else the first
        var best_t: i64 = -1;
        var best_p: i64 = -1;
        var first_t: i64 = -1;
        var first_p: i64 = -1;
        for j in o.codes_n {
            let t = cgp_asm_constraint_type(cgp_asm_code((o.codes_at + j) as i64));
            if o.indirect && !(t == CGP_C_MEMORY || t == CGP_C_REGISTER || t == CGP_C_REGCLASS) { continue; }
            if t == CGP_C_MEMORY && o.matching >= 0 { continue; }
            let pr = cgp_asm_prio(t);
            if pr > first_p { first_p = pr; first_t = t; }
            if t != CGP_C_OTHER && t != CGP_C_IMMEDIATE && pr > best_p { best_p = pr; best_t = t; }
        }
        if first_t < 0 { continue; }
        cgp_asm_ops[k].ctype = if best_t >= 0 { best_t } else { first_t };
    }
}

// X86TargetLowering::getSingleConstraintMatchWeight(Info, Constraint) (CW_Invalid -1, SpecificReg / Default 0,
// Register 1, Memory 2, Constant 3)
fn cgp_asm_single_weight(v: i32, c: const u8[:]) -> i64 {
    if v < 0 { return 0; }
    let t = vals[v].ty;
    let is_int = types[t].kind == TK_INT;
    let pbits = if types[t].kind == TK_PTR || ty_is_struct(t) || types[t].kind == TK_ARRAY { 0 } else { dl_size_bits(t) };
    let x = c[0];
    var w: i64 = -1;
    if x == 'R' || x == 'q' || x == 'Q' || x == 'a' || x == 'b' || x == 'c' || x == 'd' || x == 'S' || x == 'D' || x == 'A' {
        if is_int { w = 0; }
        return w;
    }
    if x == 'f' || x == 't' || x == 'u' { if ty_is_fp(t) { w = 0; } return w; }
    if x == 'y' { if pbits == 64 && xst_hasMMX() { w = 0; } return w; }
    if x == 'Y' {
        if c.len != 2 { return w; }
        let y = c[1];
        if y == 'z' { if (pbits == 128 && x86_sse1()) || (pbits == 256 && x86_avx()) || (pbits == 512 && x86_avx512()) { return 0; } return -1; }
        if y == 'k' { if pbits == 64 && x86_avx512() { return 1; } return -1; }
        if y == 'm' { if pbits == 64 && xst_hasMMX() { return 0; } return -1; }
        if y == 'i' || y == 't' || y == '2' { if !x86_sse2() { return -1; } return w; }
        return -1;
    }
    if x == 'j' {
        if c.len != 2 { return w; }
        if c[1] == 'r' || c[1] == 'R' { if is_int { w = 0; } return w; }
        return -1;
    }
    if x == 'v' || x == 'x' {
        if x == 'v' && pbits == 512 && x86_avx512() { w = 1; }
        if (pbits == 128 && x86_sse1()) || (pbits == 256 && x86_avx()) { w = 1; }
        return w;
    }
    if x == 'k' { if pbits == 64 && x86_avx512() { w = 1; } return w; }
    let ci = is_cint(v);
    let z = if ci { cint_lo(v) } else { 0 };
    let sv = if ci { cint_sext(v) } else { 0 };
    if x == 'I' { if ci && z <= 31 { w = 3; } return w; }
    if x == 'J' { if ci && z <= 63 { w = 3; } return w; }
    if x == 'K' { if ci && sv >= -128 && sv <= 127 { w = 3; } return w; }
    if x == 'L' { if ci && (z == 0xff || z == 0xffff) { w = 3; } return w; }
    if x == 'M' { if ci && z <= 3 { w = 3; } return w; }
    if x == 'N' { if ci && z <= 0xff { w = 3; } return w; }
    if x == 'G' || x == 'C' { if vals[v].kind == VK_CFP { w = 3; } return w; }
    if x == 'e' { if ci && sv >= -2147483648 && sv <= 2147483647 { w = 3; } return w; }
    if x == 'Z' { if ci && z <= 0xffffffff { w = 3; } return w; }
    // default: TargetLowering::getSingleConstraintMatchWeight, then (fallthrough) an integer operand is
    // CW_SpecificReg
    if x == 'i' || x == 'n' { if ci { w = 3; } }
    else if x == 's' { if is_global(v) { w = 3; } }
    else if x == 'E' || x == 'F' { if vals[v].kind == VK_CFP { w = 3; } }
    else if x == '<' || x == '>' || x == 'm' || x == 'o' || x == 'V' { w = 2; }
    else if x == 'r' || x == 'g' { if is_int { w = 1; } }
    else { w = 0; }
    if is_int { w = 0; }
    return w;
}
// getMultipleConstraintMatchWeight(Info, maIndex)
fn cgp_asm_multi_weight(k: i64, ma: i32) -> i64 {
    let o = cgp_asm_ops[k];
    var at = o.codes_at;
    var n = o.codes_n;
    if ma < o.nalt { at = cgp_asm_alts[o.alt_at + ma].codes_at; n = cgp_asm_alts[o.alt_at + ma].codes_n; }
    var best: i64 = -1;
    for j in n {
        let w = cgp_asm_single_weight(o.val, cgp_asm_code((at + j) as i64));
        if w > best { best = w; }
    }
    return best;
}
// the ConstraintVT of an operand as far as the matched-operand check needs it: (integer, bits)
fn cgp_asm_vt(k: i64, ci: i32) -> bool, i64 {
    let o = cgp_asm_ops[k];
    var t: i32 = -1;
    if o.kind == CGP_ASM_OUT && !o.indirect {
        let rt = vals[ci].ty;
        if ty_is_struct(rt) {
            var resno: i64 = 0;
            for j in k { if cgp_asm_ops[j].kind == CGP_ASM_OUT && !cgp_asm_ops[j].indirect { resno++; } }
            t = ty_field(rt, resno);
        } else { t = rt; }
    } else if o.val >= 0 {
        t = vals[o.val].ty;
        if o.indirect { cgp_np("the operand type of an indirect operand with multiple alternatives"); }
        if ty_is_struct(t) && ty_count(t) == 1 { t = ty_field(t, 0); }
    }
    if t < 0 { return false, 0; }
    // EVT::isInteger: integers, pointers (as their integer MVT) and integer vectors
    let st = ty_scalar(t);
    let isint = types[st].kind == TK_INT || types[st].kind == TK_PTR;
    return isint, dl_size_bits(t);
}
// ParseConstraints: with multiple alternatives, the alternative of the highest summed weight is selected
fn cgp_select_asm_alternative(ci: i32) {
    var ma_count: i32 = 0;
    for o in cgp_asm_ops { if o.nalt > ma_count { ma_count = o.nalt; } }
    if ma_count == 0 || cgp_asm_ops.len == 0 { return; }
    var best_ma: i32 = 0;
    var best_w: i64 = -1;
    for ma in ma_count {
        var sum: i64 = 0;
        for k in cgp_asm_ops.len {
            let o = cgp_asm_ops[k];
            if o.kind == CGP_ASM_CLOBBER { continue; }
            if o.matching >= 0 {
                let i1, b1 = cgp_asm_vt(k as i64, ci);
                let i2, b2 = cgp_asm_vt(o.matching as i64, ci);
                if i1 != i2 || b1 != b2 { sum = -1; break; }
            }
            let w = cgp_asm_multi_weight(k as i64, ma);
            if w == -1 { sum = -1; break; }
            sum += w;
        }
        if sum > best_w { best_w = sum; best_ma = ma; }
    }
    // selectAlternative(bestMAIndex)
    for k in cgp_asm_ops.len {
        let o = cgp_asm_ops[k];
        if o.kind == CGP_ASM_CLOBBER || best_ma >= o.nalt { continue; }
        let a = cgp_asm_alts[o.alt_at + best_ma];
        cgp_asm_ops[k].matching = a.matching;
        cgp_asm_ops[k].codes_at = a.codes_at;
        cgp_asm_ops[k].codes_n = a.codes_n;
    }
}

// optimizeInlineAsmInst(CS)
fn cgp_optimize_inline_asm_inst(ci: i32) -> bool {
    var made = false;
    cgp_parse_asm_constraints(ci);
    // ArgNo advances only for indirect memory operands and inputs (an indirect output that is not C_Memory, e.g.
    // "=*r", consumes a call argument without advancing it)
    var mem: i32[>..<] = [];
    var argno: i64 = 0;
    for o in cgp_asm_ops {
        if o.ctype == CGP_C_MEMORY && o.indirect { mem.push(cb_arg(ci, argno)); argno++; }
        else if o.kind == CGP_ASM_IN { argno++; }
    }
    for v in mem { if cgp_optimize_memory_inst(ci, v, vals[v].ty as i32, 4294967295) { made = true; } }
    return made;
}
// IsOperandAMemoryOperand(CI, IA, OpVal, TLI, TRI)
fn cgp_is_operand_a_memory_operand(ci: i32, v: i32) -> bool {
    cgp_parse_asm_constraints(ci);
    for o in cgp_asm_ops { if o.val == v && (o.ctype != CGP_C_MEMORY || !o.indirect) { return false; } }
    return true;
}

// DataLayout::getIndexType(PtrTy) for a scalar pointer type
fn cgp_dl_index_type(pt: i32) -> i32 { ty_int(dl_ptr(ptr_as(pt)).idx) }
// GetElementPtrInst::getIndexedType(Ty, Idxs) for Idxs = idx[0..]: the type after the indices past the first
fn cgp_gep_indexed_type(srcty: i32, idx: const i32[:]) -> i32 {
    var t = srcty;
    for k in 1..idx.len {
        if ty_is_struct(t) {
            let c = idx[k];
            if !is_cint(c) { return -1; }
            t = ty_field(t, ap_zext64(ci_ap(c)) as i64);
        } else if ty_is_array(t) || ty_is_vector(t) {
            t = types[t].a;
        } else { return -1; }
    }
    return t;
}
// optimizeGatherScatterInst(MemoryInst, Ptr): a splat base / index of a gather or scatter address becomes scalar
fn cgp_optimize_gather_scatter_inst(ci: i32, p: i32) -> bool {
    var na: i32 = -1;
    if is_inst(p) && iop(p) == OP_GEP {
        if nops(p) <= 1 { return false; }
        if inst_parent(ci) != inst_parent(p) { return false; }
        var ops: i32[>..<] = [];
        for k in nops(p) { ops.push(op(p, k)); }
        var rewrite = false;
        if ty_is_vector(vals[ops[0]].ty) {
            ops[0] = vu_get_splat_value(ops[0]);
            if ops[0] < 0 { return false; }
            rewrite = true;
        }
        let fin = ops.len - 1;
        for i in 1..fin {
            var c = ops[i];
            if !is_constant(c) { return false; }
            if ty_is_vector(vals[c].ty) { c = c_splat_value(c); }
            if c < 0 || !is_cint(c) || !ap_is_zero(ci_ap(c)) { return false; }
            ops[i] = c;
        }
        if ty_is_vector(vals[ops[fin]].ty) {
            let v = vu_get_splat_value(ops[fin]);
            if v >= 0 {
                if !(is_cint(v) && ap_is_zero(ci_ap(v))) {
                    ops[fin] = v;
                    rewrite = true;
                }
            }
        }
        if !rewrite && ops.len == 2 { return false; }
        let nelts = ty_count(vals[p].ty);
        irb_set_prefix("");
        irb_set_before(ci);
        var srcty = insts[inst_of(p)].ty2 as i32;
        let sit = cgp_dl_index_type(ty_scalar(vals[ops[0]].ty));
        if !ty_is_vector(vals[ops[fin]].ty) {
            na = irb_gep(srcty, ops[0], ops[1..], 0, "", false);
            let it = ty_vector(sit, nelts, false);
            let second = cgp_gep_indexed_type(srcty, ops[1..]);
            let z = c_null(it);
            na = irb_gep(second, na, [z], 0, "", false);
        } else {
            var base = ops[0];
            let index = ops[fin];
            if ops.len != 2 {
                ops[fin] = c_null(ty_scalar(vals[ops[fin]].ty));
                base = irb_gep(srcty, base, ops[1..], 0, "", false);
                srcty = cgp_gep_indexed_type(srcty, ops[1..]);
            }
            na = irb_gep(srcty, base, [index], 0, "", false);
        }
    } else if !is_constant(p) {
        let v = vu_get_splat_value(p);
        if v < 0 { return false; }
        let nelts = ty_count(vals[p].ty);
        irb_set_prefix("");
        irb_set_before(ci);
        let sit = cgp_dl_index_type(ty_scalar(vals[v].ty));
        let it = ty_vector(sit, nelts, false);
        let st = if inst_iid(ci) == IID_masked_gather { ty_scalar(vals[ci].ty) } else { ty_scalar(vals[cb_arg(ci, 0)].ty) };
        let z = c_null(it);
        na = irb_gep(st, v, [z], 0, "", false);
    } else {
        return false;
    }
    for k in nops(ci) { if op(ci, k) == p { set_op(ci, k, na); } }
    if vals[p].first_use < 0 { cgp_large_offset_gep_erase(p); cu_recursively_delete_dead(p); }
    return true;
}

// ---------------------------------------------------------------------------------------------
// Debug records and pseudo probes

// fixupDbgVariableRecordsOnInst: a dbg_value / dbg_assign whose location is a sunk address
fn cgp_fixup_dbg_records_on_inst(i: i32) -> bool {
    if inst_first_dbg(i) < 0 { return false; }
    var any = false;
    var r = inst_first_dbg(i);
    while r >= 0 {
        let nr = dbgrecs[r].next;
        if cgp_fixup_dbg_variable_record(r) { any = true; }
        r = nr;
    }
    return any;
}
// fixupDbgVariableRecord(DVR): a location that is a sunk address calculation points at the local one
fn cgp_fixup_dbg_variable_record(r: i32) -> bool {
    let k = dbgrecs[r].kind as i64;
    if k != DR_VALUE && k != DR_ASSIGN { return false; }
    var ops: i32[>..<] = [];
    dbg_location_ops(r, ops);
    var seen: i32[>..<] = [];
    var any = false;
    for v in ops {
        if v < 0 || cgp_pos(seen, v) >= 0 { continue; }
        seen.push(v);
        if !hm_has(cgp_sunk, v as u64) { continue; }
        let sv = wvh_get(hm_get(cgp_sunk, v as u64, -1) as i32);
        if sv >= 0 && !is_dead(sv) {
            sv_replace_location_op(r, v, sv);
            any = true;
        }
    }
    return any;
}

// DbgInserterHelper(DVR, VI)
fn cgp_dbg_inserter_helper(r: i32, vi: i32) {
    dbg_erase_record(r);
    let vbb = inst_parent(vi);
    if iop(vi) == OP_PHI {
        // insertDbgRecordBefore(DVR, getFirstInsertionPt()): the iterator has the head bit, so at the head
        marker_absorb(vbb, first_insertion_pt(vbb), r, true);
    } else {
        // insertDbgRecordAfter(DVR, VI): at the head of the next marker
        marker_absorb(vbb, inst_next(vi), r, true);
    }
}
// placeDbgValues: dbg_value records using an instruction that doesn't dominate them move after it
fn cgp_place_dbg_values(fv: i32) -> bool {
    if dbgrecs.len == 0 { return false; }
    dtu_get_dt();
    var made = false;
    var vis: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            let ni = inst_next(i);
            var r = inst_first_dbg(i);
            while r >= 0 {
                let nr = dbgrecs[r].next;
                if dbgrecs[r].kind as i64 == DR_VALUE {
                    vis.clear();
                    var ops: i32[>..<] = [];
                    dbg_location_ops(r, ops);
                    for v in ops { if v >= 0 && is_inst(v) { vis.push(v); } }
                    for vi in vis {
                        if is_terminator_op(iop(vi)) { continue; }
                        if iop(vi) == OP_PHI && inst_is_eh_pad(block_terminator(inst_parent(vi))) { continue; }
                        if dt_value_dominates_inst(vi, i) { continue; }
                        if vis.len > 1 { sv_set_kill_location(r); break; }
                        cgp_dbg_inserter_helper(r, vi);
                        made = true;
                    }
                }
                r = nr;
            }
            i = ni;
        }
        b = block_next(b);
    }
    return made;
}

fn cgp_place_pseudo_probes(fv: i32) -> bool {
    each_inst(fv) { i => if inst_iid(i) == IID_pseudoprobe { cgp_np("placePseudoProbes"); } };
    return false;
}

// ---------------------------------------------------------------------------------------------
// BypassSlowDivision

// isHashLikeValue / getValueRange: 0 VALRNG_KNOWN_SHORT, 1 VALRNG_UNKNOWN, 2 VALRNG_LIKELY_LONG
recursive fn bsd_is_hash_like(v: i32, short_bits: i64, visited: HMap&) -> bool {
    if !is_inst(v) { return false; }
    let o = iop(v);
    if o == OP_XOR { return true; }
    if o == OP_MUL {
        let o1 = op(v, 1);
        var c: i32 = if is_cint(o1) { o1 } else { -1 };
        if c < 0 && is_inst(o1) && iop(o1) == OP_BITCAST && is_cint(op(o1, 0)) { c = op(o1, 0); }
        return c >= 0 && ap_sig_bits(ci_ap(c)) > short_bits;
    }
    if o == OP_PHI {
        if visited.n >= 16 { return false; }
        if hm_has(visited, v as u64) { return true; }
        hm_put(visited, v as u64, 1);
        for k in nops(v) {
            let x = op(v, k);
            if !(bsd_value_range(x, short_bits, visited) == 2 || cf_is_undef(x)) { return false; }
        }
        return true;
    }
    return false;
}
recursive fn bsd_value_range(v: i32, short_bits: i64, visited: HMap&) -> i64 {
    let long_bits = ty_bits(vals[v].ty);
    let hi = long_bits - short_bits;
    // computeKnownBits(V, Known, DL): no context, assumptions or DT
    let sc = kb_cxt; let sdt = sq_no_dt; let sac = sq_no_ac;
    kb_cxt = -1; sq_no_dt = true; sq_no_ac = true;
    let k = kb_compute_all(v, 0);
    kb_cxt = sc; sq_no_dt = sdt; sq_no_ac = sac;
    if kb_min_lz(k) >= hi { return 0; }
    if kb_max_lz(k) < hi { return 2; }
    if bsd_is_hash_like(v, short_bits, visited) { return 2; }
    return 1;
}

// SplitBlock(Old, SplitPt, DTU, LI): ".split" name, the new block in Old's loop
fn cgp_split_block(old: i32, at0: i32, name: const u8[:]) -> i32 { return cgp_split_block_at(old, at0, name, false); }
// head: SplitPt carries the head bit (the records in front of it move along)
fn cgp_split_block_at(old: i32, at0: i32, name: const u8[:], head: bool) -> i32 {
    var at = at0;
    var hb = head;
    while iop(at) == OP_PHI || inst_is_eh_pad(at) { at = inst_next(at); hb = false; }
    var nm: u8[>..] = [];
    if name.len == 0 { nm.append(val_name(old)); nm.append(".split"); } else { nm.append(name); }
    let nb = if hb { split_block_head(old, at, nm) } else { split_block(old, at, nm) };
    let l = li_loop_for(old);
    if l >= 0 { loop_add_basic_block_to_loop(l, nb); }
    var ups: DTUpdate[>..<] = [];
    var uniq: i32[>..<] = [];
    ups.push(DTUpdate { kind: DT_INSERT, from: old, to: nb });
    for k in block_nsucc(nb) {
        let s = block_succ(nb, k);
        if cgp_pos(uniq, s) >= 0 { continue; }
        uniq.push(s);
        ups.push(DTUpdate { kind: DT_INSERT, from: nb, to: s });
        ups.push(DTUpdate { kind: DT_DELETE, from: old, to: s });
    }
    dtu_apply_updates(ups);
    return nb;
}

// The div / rem of a task in the per-block cache: (signed, dividend, divisor) -> (quotient, remainder)
struct BsdEnt { signed: bool, a: i32, b: i32, q: i32, r: i32 }
var bsd_cache: BsdEnt[>..<];

fn bsd_irb_init(bb: i32, at: i32, dl: i32) {
    irb_set_prefix("");
    irb_bb = bb; irb_pos = at; irb_head = at >= 0;
    irb_dl = dl;
}

// insertFastDivAndRem: (ok, quotient, remainder)
fn bsd_insert_fast_div_and_rem(i: i32, short_bits: i64) -> bool, i32, i32 {
    let a = op(i, 0);
    let b = op(i, 1);
    let o = iop(i);
    let signed = o == OP_SDIV || o == OP_SREM;
    let slow_ty = vals[i].ty;
    let bt = ty_int(short_bits);
    let dl = inst_get_md(i, 0);
    let main = inst_parent(i);
    var setl = hm_new();
    let dr = bsd_value_range(a, short_bits, setl);
    if dr == 2 { return false, -1, -1; }
    var setr = hm_new();
    let vr = bsd_value_range(b, short_bits, setr);
    if vr == 2 { return false, -1, -1; }
    let dshort = dr == 0;
    let vshort = vr == 0;
    if dshort && vshort {
        irb_set_prefix("");
        irb_set_before(i);
        let ta = irb_cast(OP_TRUNC, a, bt, "", false);
        let tb = irb_cast(OP_TRUNC, b, bt, "", false);
        let td = irb_binop(OP_UDIV, ta, tb, "", false);
        let tr = irb_binop(OP_UREM, ta, tb, "", false);
        let ed = irb_cast(OP_ZEXT, td, slow_ty, "", false);
        let er = irb_cast(OP_ZEXT, tr, slow_ty, "", false);
        return true, ed, er;
    }
    if is_cint(b) { return false, -1, -1; }
    if is_inst(b) && iop(b) == OP_BITCAST && inst_parent(b) == inst_parent(i) && is_cint(op(b, 0)) { return false, -1, -1; }
    let fv = block_func(main);
    if dshort && !signed {
        let succ = cgp_split_block(main, i, "");
        inst_erase_from_parent(block_last(main));
        // createFastBB
        let fbb = create_block_before(fv, succ, "");
        let fq, fr = bsd_fill_fast_bb(fbb, succ, a, b, bt, slow_ty, dl);
        // createDivRemPhiNodes(Fast, Long)
        bsd_irb_init(succ, block_first(succ), dl);
        let qp = irb_phi(slow_ty, 2, "");
        phi_add_incoming(qp, fq, fbb);
        phi_add_incoming(qp, c_int(slow_ty, 0), main);
        let rp = irb_phi(slow_ty, 2, "");
        phi_add_incoming(rp, fr, fbb);
        phi_add_incoming(rp, a, main);
        bsd_irb_init(main, -1, dl);
        let cmp = cgp_irb_icmp(P_UGE, a, b);
        let br = create_inst(OP_CONDBR, T_VOID, [cmp, fbb, succ]);
        irb_insert(br, "", false);
        let ups: DTUpdate[2] = [DTUpdate { kind: DT_INSERT, from: main, to: fbb }, DTUpdate { kind: DT_INSERT, from: fbb, to: succ }];
        dtu_apply_updates(ups);
        let l = li_loop_for(main);
        if l >= 0 { loop_add_basic_block_to_loop(l, fbb); }
        return true, qp, rp;
    }
    let succ = cgp_split_block(main, i, "");
    inst_erase_from_parent(block_last(main));
    let fbb = create_block_before(fv, succ, "");
    let fq, fr = bsd_fill_fast_bb(fbb, succ, a, b, bt, slow_ty, dl);
    // createSlowBB
    let sbb = create_block_before(fv, succ, "");
    bsd_irb_init(sbb, -1, dl);
    let sq = irb_binop(if signed { OP_SDIV } else { OP_UDIV }, a, b, "", false);
    let sr = irb_binop(if signed { OP_SREM } else { OP_UREM }, a, b, "", false);
    irb_insert(create_inst(OP_BR, T_VOID, [succ]), "", false);
    bsd_irb_init(succ, block_first(succ), dl);
    let qp = irb_phi(slow_ty, 2, "");
    phi_add_incoming(qp, fq, fbb);
    phi_add_incoming(qp, sq, sbb);
    let rp = irb_phi(slow_ty, 2, "");
    phi_add_incoming(rp, fr, fbb);
    phi_add_incoming(rp, sr, sbb);
    // insertOperandRuntimeCheck
    bsd_irb_init(main, -1, dl);
    let op1 = if dshort { -1 } else { a };
    let op2 = if vshort { -1 } else { b };
    var orv: i32 = -1;
    if op1 >= 0 && op2 >= 0 { orv = irb_binop(OP_OR, op1, op2, "", false); }
    else { orv = if op1 >= 0 { op1 } else { op2 }; }
    let w = ty_bits(vals[orv].ty);
    let mask = c_int_ap(vals[orv].ty, ap_shl(ap_zext(ap_ones(w - short_bits), w), short_bits));
    let andv = irb_binop(OP_AND, orv, mask, "", false);
    let cmp = cgp_irb_icmp(P_EQ, andv, c_int(slow_ty, 0));
    bsd_irb_init(main, -1, dl);
    let br = create_inst(OP_CONDBR, T_VOID, [cmp, fbb, sbb]);
    irb_insert(br, "", false);
    let ups: DTUpdate[5] = [DTUpdate { kind: DT_INSERT, from: main, to: fbb }, DTUpdate { kind: DT_INSERT, from: main, to: sbb },
        DTUpdate { kind: DT_INSERT, from: fbb, to: succ }, DTUpdate { kind: DT_INSERT, from: sbb, to: succ },
        DTUpdate { kind: DT_DELETE, from: main, to: succ }];
    dtu_apply_updates(ups);
    let l = li_loop_for(main);
    if l >= 0 { loop_add_basic_block_to_loop(l, fbb); loop_add_basic_block_to_loop(l, sbb); }
    return true, qp, rp;
}

// createFastBB's body
fn bsd_fill_fast_bb(fbb: i32, succ: i32, a: i32, b: i32, bt: i32, slow_ty: i32, dl: i32) -> i32, i32 {
    bsd_irb_init(fbb, -1, dl);
    let sb = irb_cast(OP_TRUNC, b, bt, "", false);
    let sa = irb_cast(OP_TRUNC, a, bt, "", false);
    let q = irb_binop(OP_UDIV, sa, sb, "", false);
    let r = irb_binop(OP_UREM, sa, sb, "", false);
    let zq = irb_cast(OP_ZEXT, q, slow_ty, "", false);
    let zr = irb_cast(OP_ZEXT, r, slow_ty, "", false);
    irb_insert(create_inst(OP_BR, T_VOID, [succ]), "", false);
    return zq, zr;
}

// bypassSlowDivision(BB, BypassWidths, DTU, LI)
fn cgp_bypass_slow_division(bb: i32) -> bool {
    bsd_cache.clear();
    var made = false;
    var nx = block_first(bb);
    while nx >= 0 {
        let i = nx;
        nx = inst_next(nx);
        if vals[i].first_use < 0 { continue; }
        let o = iop(i);
        if !(o == OP_UDIV || o == OP_SDIV || o == OP_UREM || o == OP_SREM) { continue; }
        let t = vals[i].ty;
        if !ty_is_int(t) { continue; }
        let short = cgp_tl_bypass_width(ty_bits(t));
        if short == 0 { continue; }
        // getReplacement(Cache)
        let signed = o == OP_SDIV || o == OP_SREM;
        let a = op(i, 0);
        let b = op(i, 1);
        var e: i64 = -1;
        for k in bsd_cache.len { if bsd_cache[k].signed == signed && bsd_cache[k].a == a && bsd_cache[k].b == b { e = k; break; } }
        if e < 0 {
            let ok, q, r = bsd_insert_fast_div_and_rem(i, short);
            if !ok { continue; }
            bsd_cache.push(BsdEnt { signed: signed, a: a, b: b, q: q, r: r });
            e = bsd_cache.len - 1;
        }
        let repl = if o == OP_SDIV || o == OP_UDIV { bsd_cache[e].q } else { bsd_cache[e].r };
        rauw(i, repl);
        inst_erase_from_parent(i);
        made = true;
    }
    for c in bsd_cache {
        if is_inst(c.q) && !is_dead(c.q) { cu_recursively_delete_dead(c.q); }
        if is_inst(c.r) && !is_dead(c.r) { cu_recursively_delete_dead(c.r); }
    }
    bsd_cache.clear();
    return made;
}

// ---------------------------------------------------------------------------------------------
// Extension promotion

// hasSameExtUse
fn cgp_has_same_ext_use(v: i32) -> bool {
    let fu = uses[vals[v].first_use].user;
    let is_sext = iop(fu) == OP_SEXT;
    let ext_ty = vals[fu].ty;
    var u = vals[v].first_use;
    while u >= 0 {
        let ui = uses[u].user;
        if (is_sext && iop(ui) != OP_SEXT) || (!is_sext && iop(ui) != OP_ZEXT) { return false; }
        let cur = vals[ui].ty;
        if cur != ext_ty {
            if is_sext { return false; }
            let a = ty_bits(ty_scalar(ext_ty));
            let b = ty_bits(ty_scalar(cur));
            let narrow = if a > b { cur } else { ext_ty };
            let large = if a > b { ext_ty } else { cur };
            if !cgp_tl_is_zext_free(narrow, large) { return false; }
        }
        u = uses[u].next;
    }
    return true;
}

var cgp_xs: i32[>..<];
var cgp_pme: i32[>..<];
fn cgp_is_load(v: i32) -> bool { is_inst(v) && iop(v) == OP_LOAD }

// tryToPromoteExts(TPT, Exts = cgp_xs[at, at + n), ProfitablyMovedExts appended to cgp_pme, CreatedInstsCost)
recursive fn cgp_try_to_promote_exts(at: i64, n: i64, created: i64) -> bool {
    var promoted = false;
    for j in n {
        let i = cgp_xs[at + j];
        if cgp_is_load(op(i, 0)) { cgp_pme.push(i); continue; }
        // enableExtLdPromotion is true on X86
        if flag_bool("disable-cgp-ext-ld-promotion", false) { return false; }
        let act = cgp_tph_get_action(i);
        if act == 0 { cgp_pme.push(i); continue; }
        let lkg = cgp_tpt_point();
        let ext_cost: i64 = if cgp_tl_is_ext_free(i) { 0 } else { 1 };
        cgp_tph_exts.clear();
        cgp_tph_collect = true;
        let pv, new_cost = cgp_tph_run(act, i);
        cgp_tph_collect = false;
        let nat = cgp_xs.len;
        for x in cgp_tph_exts { cgp_xs.push(x); }
        let nn = cgp_xs.len - nat;
        var total = created + new_cost - ext_cost;
        if total < 0 { total = 0; }
        if total > 1 || !cgp_is_promoted_instruction_legal(pv) || (ext_cost == 0 && nn > 1) {
            cgp_tpt_rollback(lkg);
            cgp_xs.resize(nat);
            cgp_pme.push(i);
            continue;
        }
        let pm = cgp_pme.len;
        cgp_try_to_promote_exts(nat, nn, total);
        var w = pm;
        var new_promoted = false;
        let end = cgp_pme.len;
        var q = pm;
        while q < end {
            let e = cgp_pme[q];
            q++;
            let eo = op(e, 0);
            if cgp_is_load(eo) && !(new_cost <= ext_cost || cgp_one_use(eo) || cgp_has_same_ext_use(eo)) { continue; }
            cgp_pme[w] = e;
            w++;
            new_promoted = true;
        }
        cgp_pme.resize(w);
        cgp_xs.resize(nat);
        if !new_promoted {
            cgp_tpt_rollback(lkg);
            cgp_pme.push(i);
            continue;
        }
        promoted = true;
    }
    return promoted;
}

// TargetLowering::isExtLoad(Load, Ext, DL)
fn cgp_tl_is_ext_load(ld: i32, ext: i32) -> bool {
    let vt = x86_value_type(vals[ext].ty, false);
    let lvt = x86_value_type(vals[ld].ty, false);
    if !cgp_one_use(ld) && (tl_is_type_legal(lvt) || !tl_is_type_legal(vt)) && !cgp_tl_is_truncate_free(vals[ext].ty, vals[ld].ty) { return false; }
    // ISD::ZEXTLOAD = 3, SEXTLOAD = 2
    let lt: i32 = if iop(ext) == OP_ZEXT { 3 } else { 2 };
    return tl_load_legal(vt, lvt, lt);
}

// optimizeExt(Inst): (Inst after the promotion, changed)
fn cgp_optimize_ext(i: i32) -> i32, bool {
    // shouldConsiderAddressTypePromotion is false on X86
    cgp_acts.clear();
    cgp_act_pool.clear();
    let lkg = cgp_tpt_point();
    cgp_xs.clear();
    cgp_pme.clear();
    cgp_xs.push(i);
    let has_promoted = cgp_try_to_promote_exts(0, 1, 0);
    // canFormExtLd(SpeculativelyMovedExts, LI, ExtFedByLoad, HasPromoted)
    var ld: i32 = -1;
    var ext: i32 = -1;
    for m in cgp_pme {
        if cgp_is_load(op(m, 0)) { ld = op(m, 0); ext = m; break; }
    }
    var can = ld >= 0;
    if can && !has_promoted && inst_parent(ld) == inst_parent(ext) { can = false; }
    if can { can = cgp_tl_is_ext_load(ld, ext); }
    if can {
        cgp_tpt_commit();
        inst_move_after(ext, ld);
        cgp_xs.clear();
        cgp_pme.clear();
        return ext, true;
    }
    cgp_tpt_rollback(lkg);
    cgp_xs.clear();
    cgp_pme.clear();
    return i, false;
}

// optimizeExtUses
fn cgp_optimize_ext_uses(i: i32) -> bool {
    let def_bb = inst_parent(i);
    let src = op(i, 0);
    if cgp_one_use(src) { return false; }
    if !cgp_tl_is_truncate_free(vals[i].ty, vals[src].ty) { return false; }
    if !is_inst(src) || def_bb != inst_parent(src) { return false; }
    var live_out = false;
    var u = vals[i].first_use;
    while u >= 0 { if inst_parent(uses[u].user) != def_bb { live_out = true; break; } u = uses[u].next; }
    if !live_out { return false; }
    u = vals[src].first_use;
    while u >= 0 {
        let ui = uses[u].user;
        if inst_parent(ui) != def_bb {
            let o = iop(ui);
            if o == OP_PHI || o == OP_LOAD || o == OP_STORE { return false; }
        }
        u = uses[u].next;
    }
    var tb: i32[>..<] = [];
    var tt: i32[>..<] = [];
    var made = false;
    // for (Use &U : Src->uses()) { ... U = InsertedTrunc; }: the iterator then follows the use in the trunc's list
    u = vals[src].first_use;
    while u >= 0 {
        let user = uses[u].user;
        let ubb = inst_parent(user);
        if ubb == def_bb { u = uses[u].next; continue; }
        var k = cgp_pos(tb, ubb);
        if k < 0 {
            let ip = first_insertion_pt(ubb);
            let tr = create_inst(OP_TRUNC, vals[src].ty, [i]);
            inst_insert_before_head(tr, ip);
            cgp_mark_inserted(tr);
            tb.push(ubb);
            tt.push(tr);
            k = tt.len - 1;
        }
        use_set(u, tt[k]);
        made = true;
        u = uses[u].next;
    }
    if made { drop_poison_generating_flags(i); }
    return made;
}

// optimizeLoadExt
fn cgp_optimize_load_ext(ld: i32) -> bool {
    let ii = inst_of(ld);
    if insts[ii].ord != 0 || (insts[ii].bits & 1) != 0 { return false; }   // isSimple: not atomic, not volatile
    let t = vals[ld].ty;
    if !(ty_is_int(t) || ty_kind(t) == TK_PTR) { return false; }
    if cgp_one_use(ld) && cgp_is_inserted(uses[vals[ld].first_use].user) { return false; }
    var wl: i32[>..<] = [];
    var visited = hm_new();
    var ands: i32[>..<] = [];
    var drop: i32[>..<] = [];
    var u = vals[ld].first_use;
    while u >= 0 { wl.push(uses[u].user); u = uses[u].next; }
    let lrvt = x86_value_type(t, false);
    let bw = evt_bits(lrvt);
    if bw == 0 { return false; }
    var demand = ap_zero(bw);
    var widest = ap_zero(bw);
    while wl.len > 0 {
        let i = wl.pop();
        if hm_has(visited, i as u64) { continue; }
        hm_put(visited, i as u64, 1);
        if iop(i) == OP_PHI {
            var pu = vals[i].first_use;
            while pu >= 0 { wl.push(uses[pu].user); pu = uses[pu].next; }
            continue;
        }
        let o = iop(i);
        if o == OP_AND {
            let c = op(i, 1);
            if !is_cint(c) { return false; }
            let ab = ci_ap(c);
            demand = ap_or(demand, ab);
            if ap_ugt(ab, widest) { widest = ab; }
            if ap_eq(ab, widest) && op(i, 0) == ld { ands.push(i); }
        } else if o == OP_SHL {
            let c = op(i, 1);
            if !is_cint(c) { return false; }
            let lim = cgp_ap_limited(ci_ap(c));
            let sh = if lim > ((bw - 1) as u64) { bw - 1 } else { lim as i64 };
            demand = ap_or(demand, ap_low_bits(bw, bw - sh));
            drop.push(i);
        } else if o == OP_TRUNC {
            let tbw = evt_bits(x86_value_type(vals[i].ty, false));
            demand = ap_or(demand, ap_low_bits(bw, tbw));
            drop.push(i);
        } else {
            return false;
        }
    }
    let active = ap_active_bits(demand);
    if active <= 1 || !ap_eq(demand, ap_low_bits(bw, active)) || !ap_eq(widest, demand) { return false; }
    let truncvt = x86_value_type(ty_int(active), false);
    // EVT::isRound: a power of two of at least 8 bits
    let tb = evt_bits(truncvt);
    let is_round = tb >= 8 && (tb & (tb - 1)) == 0;
    if !(evt_bits(lrvt) > tb) || !is_round || !tl_load_legal(lrvt, truncvt, 3) { return false; }
    irb_set_prefix("");
    irb_set_before(inst_next(ld));
    let na = irb_binop(OP_AND, ld, c_int_ap(t, demand), "", false);
    cgp_mark_inserted(na);
    cgp_rauw(ld, na);
    set_op(na, 0, ld);
    for a in ands {
        if ap_eq(ci_ap(op(a, 1)), demand) {
            cgp_rauw(a, na);
            if cgp_cur == a { cgp_cur = inst_next(a); }
            inst_erase_from_parent(a);
        }
    }
    for x in drop { insts[inst_of(x)].flags = insts[inst_of(x)].flags & 0xFD; }
    return true;
}

// ---------------------------------------------------------------------------------------------
// optimizePhiTypes

var cgp_pt_visited = hm_new();
var cgp_pt_deleted: i32[>..<];
var cgp_pt_deleted_set = hm_new();
fn cgp_pt_delete(i: i32) { if !hm_has(cgp_pt_deleted_set, i as u64) { hm_put(cgp_pt_deleted_set, i as u64, 1); cgp_pt_deleted.push(i); } }

fn cgp_optimize_phi_types(fv: i32) -> bool {
    if !flag_bool("cgp-optimize-phi-types", true) { return false; }
    var changed = false;
    hm_clear(cgp_pt_visited);
    cgp_pt_deleted.clear();
    hm_clear(cgp_pt_deleted_set);
    var b = func_first_block(fv);
    while b >= 0 {
        var p = block_first(b);
        while p >= 0 && iop(p) == OP_PHI {
            if cgp_optimize_phi_type(p) { changed = true; }
            p = inst_next(p);
        }
        b = block_next(b);
    }
    for i in cgp_pt_deleted {
        cgp_rauw(i, c_poison(vals[i].ty));
        inst_erase_from_parent(i);
    }
    cgp_pt_deleted.clear();
    hm_clear(cgp_pt_deleted_set);
    return changed;
}

fn cgp_optimize_phi_type(i: i32) -> bool {
    let phi_ty = vals[i].ty;
    var conv: i32 = -1;
    if hm_has(cgp_pt_visited, i as u64) || (!ty_is_int(phi_ty) && !ty_is_fp(phi_ty)) { return false; }
    var wl: i32[>..<] = [];
    wl.push(i);
    var phis: i32[>..<] = [];
    var consts: i32[>..<] = [];
    var defs: i32[>..<] = [];
    var useset: i32[>..<] = [];
    phis.push(i);
    hm_put(cgp_pt_visited, i as u64, 1);
    var anchored = false;
    while wl.len > 0 {
        let ii = wl.pop();
        if iop(ii) == OP_PHI {
            for k in nops(ii) {
                let v = op(ii, k);
                if is_phi(v) {
                    if cgp_pos(phis, v) < 0 {
                        if hm_has(cgp_pt_visited, v as u64) { return false; }
                        hm_put(cgp_pt_visited, v as u64, 1);
                        phis.push(v);
                        wl.push(v);
                    }
                } else if cgp_is_load(v) {
                    let li = inst_of(v);
                    if insts[li].ord != 0 || (insts[li].bits & 1) != 0 { return false; }
                    if cgp_pos(defs, v) < 0 { defs.push(v); wl.push(v); }
                } else if is_inst(v) && iop(v) == OP_EXTRACTELEMENT {
                    if cgp_pos(defs, v) < 0 { defs.push(v); wl.push(v); }
                } else if is_inst(v) && iop(v) == OP_BITCAST {
                    let st = vals[op(v, 0)].ty;
                    if conv < 0 { conv = st; }
                    if st != conv { return false; }
                    if cgp_pos(defs, v) < 0 {
                        defs.push(v);
                        wl.push(v);
                        let s0 = op(v, 0);
                        anchored = anchored || (!cgp_is_load(s0) && !(is_inst(s0) && iop(s0) == OP_EXTRACTELEMENT));
                    }
                } else if cgp_is_constant_data(v) {
                    if cgp_pos(consts, v) < 0 { consts.push(v); }
                } else {
                    return false;
                }
            }
        }
        var u = vals[ii].first_use;
        while u >= 0 {
            let v = uses[u].user;
            if is_phi(v) {
                if cgp_pos(phis, v) < 0 {
                    if hm_has(cgp_pt_visited, v as u64) { return false; }
                    phis.push(v);
                    hm_put(cgp_pt_visited, v as u64, 1);
                    wl.push(v);
                }
            } else if iop(v) == OP_STORE {
                let si = inst_of(v);
                if insts[si].ord != 0 || (insts[si].bits & 1) != 0 || op(v, 0) != ii { return false; }
                if cgp_pos(useset, v) < 0 { useset.push(v); }
            } else if iop(v) == OP_BITCAST {
                if conv < 0 { conv = vals[v].ty; }
                if vals[v].ty != conv { return false; }
                if cgp_pos(useset, v) < 0 { useset.push(v); }
                var bu = vals[v].first_use;
                while bu >= 0 { if iop(uses[bu].user) != OP_STORE { anchored = true; } bu = uses[bu].next; }
            } else {
                return false;
            }
            u = uses[u].next;
        }
    }
    if conv < 0 || !anchored || phi_ty == conv || !cgp_tl_should_convert_phi_type(phi_ty, conv) { return false; }
    // PhiNodes, Defs and Uses are SmallPtrSet<_, 4>: in insertion order while they hold at most 4 elements, in
    // pointer-hash order beyond (which decides the creation order and so the uniqued names)
    if defs.len > 4 || phis.len > 4 || useset.len > 4 { cgp_np("optimizePhiType with more than 4 nodes of a kind (SmallPtrSet order)"); }
    // ValMap
    var vm_from: i32[>..<] = [];
    var vm_to: i32[>..<] = [];
    for c in consts { vm_from.push(c); vm_to.push(ce_cast(OP_BITCAST, c, conv)); }
    for d in defs {
        if iop(d) == OP_BITCAST {
            vm_from.push(d);
            vm_to.push(op(d, 0));
            cgp_pt_delete(d);
        } else {
            // new BitCastInst(D, ConvertTy, D->getName() + ".bc", std::next(D->getIterator()))
            let bc = create_inst(OP_BITCAST, conv, [d]);
            inst_insert_before(bc, inst_next(d));
            var nm: u8[>..] = [];
            nm.append(val_name(d));
            nm.append(".bc");
            set_name(bc, nm);
            vm_from.push(d);
            vm_to.push(bc);
        }
    }
    for p in phis {
        let np = new_inst(OP_PHI, conv, nops(p));
        vals[np].nops = 0;
        inst_insert_before(np, p);
        var nm: u8[>..] = [];
        nm.append(val_name(p));
        nm.append(".tc");
        set_name(np, nm);
        vm_from.push(p);
        vm_to.push(np);
    }
    for p in phis {
        let np = vm_to[cgp_pos(vm_from, p)];
        for k in nops(p) { phi_add_incoming(np, vm_to[cgp_pos(vm_from, phi_value(p, k))], phi_block(p, k)); }
        hm_put(cgp_pt_visited, np as u64, 1);
    }
    for u in useset {
        let mv = vm_to[cgp_pos(vm_from, op(u, 0))];
        if iop(u) == OP_BITCAST {
            cgp_pt_delete(u);
            cgp_rauw(u, mv);
        } else {
            let bc = create_inst(OP_BITCAST, phi_ty, [mv]);
            inst_insert_before(bc, u);
            set_name(bc, "bc");
            set_op(u, 0, bc);
        }
    }
    for p in phis { cgp_pt_delete(p); }
    return true;
}

// isa<ConstantData>
fn cgp_is_constant_data(v: i32) -> bool {
    let k = vals[v].kind;
    return k == VK_CINT || k == VK_CFP || k == VK_CNULL || k == VK_UNDEF || k == VK_POISON || k == VK_AGGZERO ||
        k == VK_CDVECTOR;
}

// ---------------------------------------------------------------------------------------------
// Selects

// TTI.isExpensiveToSpeculativelyExecute (X86: fdiv, else getInstructionCost(SizeAndLatency) >= TCC_Expensive)
fn cgp_tti_expensive_to_speculate(i: i32) -> bool {
    if iop(i) == OP_FDIV { return true; }
    return tti_instruction_cost(i, TCK_SIZE_AND_LATENCY) >= TCC_EXPENSIVE;
}

// sinkSelectOperand(TTI, V)
fn cgp_sink_select_operand(v: i32) -> bool {
    if !is_inst(v) || !cgp_one_use(v) { return false; }
    // isSafeToSpeculativelyExecute(I): no context, AC, DT or TLI
    if !spec_safe(v, -1, false) { return false; }
    return cgp_tti_expensive_to_speculate(v);
}

// isFormingBranchFromSelectProfitable
fn cgp_select_to_branch_profitable(si: i32) -> bool {
    if !cgp_tl_predictable_select_expensive() { return false; }
    var ws: u64[>..<] = [];
    if pd_extract(si, ws) && ws.len == 2 {
        let mx = if ws[0] > ws[1] { ws[0] } else { ws[1] };
        let sum = ws[0] + ws[1];
        if sum != 0 {
            if bp_get(mx, sum) > tti_predictable_branch_threshold() { return true; }
        }
    }
    let c = op(si, 0);
    if !(is_inst(c) && (iop(c) == OP_ICMP || iop(c) == OP_FCMP)) || !cgp_one_use(c) { return false; }
    if cgp_sink_select_operand(op(si, 1)) || cgp_sink_select_operand(op(si, 2)) { return true; }
    return false;
}

// optimizeSelectInst: (changed, ModifiedDT)
fn cgp_optimize_select_inst(si: i32) -> bool, i64 {
    if flag_bool("disable-cgp-select2branch", false) { return false, CGP_NOT_MODIFY_DT; }
    // -disable-select-optimize (default true) leaves the select to branch conversion to CodeGenPrepare
    var asi: i32[>..<] = [];
    asi.push(si);
    var it = inst_next(si);
    while it >= 0 {
        if iop(it) == OP_SELECT && op(it, 0) == op(si, 0) { asi.push(it); } else { break; }
        it = inst_next(it);
    }
    let last = asi[asi.len - 1];
    cgp_cur = inst_next(last);
    for k in 1..asi.len { cgp_fixup_dbg_records_on_inst(asi[k]); }
    let cond = op(si, 0);
    let vector_cond = !(ty_is_int(vals[cond].ty) && ty_bits(vals[cond].ty) == 1);
    if vector_cond || inst_get_md(si, MDK_UNPREDICTABLE) >= 0 { return false, CGP_NOT_MODIFY_DT; }
    // isSelectSupported: true
    if !cgp_select_to_branch_profitable(si) || should_optimize_for_size_bb(inst_parent(si), true, true) {
        return false, CGP_NOT_MODIFY_DT;
    }
    var tis: i32[>..<] = [];
    var fis: i32[>..<] = [];
    for x in asi {
        let tv = op(x, 1);
        if cgp_sink_select_operand(tv) { tis.push(tv); }
        let fv = op(x, 2);
        if cgp_sink_select_operand(fv) { fis.push(fv); }
    }
    let start = inst_parent(si);
    let split_pt = inst_next(last);
    // IRBuilder<> IB(SI); IB.CreateFreeze(SI->getCondition(), SI->getName() + ".frozen")
    irb_set_prefix("");
    irb_set_before(si);
    var fnm: u8[>..] = [];
    fnm.append(val_name(si));
    fnm.append(".frozen");
    let condfr = irb_insert(create_inst(OP_FREEZE, vals[cond].ty, [cond]), fnm, true);
    let want_t = tis.len > 0;
    let want_f = fis.len > 0 || tis.len == 0;
    let tb, fb, endb = cgp_split_block_and_insert_if_then_else(condfr, split_pt, want_t, want_f);
    set_name(endb, "select.end");
    if tb >= 0 { set_name(tb, "select.true.sink"); }
    if fb >= 0 { set_name(fb, if fis.len == 0 { "select.false" } else { "select.false.sink" }); }
    if tb >= 0 { cgp_fresh_insert(tb); }
    if fb >= 0 { cgp_fresh_insert(fb); }
    cgp_fresh_insert(endb);
    bfi_set_freq(endb, bfi_freq(start));
    // StartBlock->getTerminator()->copyMetadata(*SI, {prof, unpredictable, make_implicit, dbg})
    let st = block_terminator(start);
    for mk in [MDK_PROF, MDK_UNPREDICTABLE, MDK_MAKE_IMPLICIT] {
        let m = inst_get_md(si, mk);
        if m >= 0 { inst_set_md(st, mk, m); }
    }
    let sdl = inst_get_md(si, 0);
    inst_set_md(st, 0, sdl);
    for x in tis { inst_move_before(x, block_terminator(tb)); }
    for x in fis { inst_move_before(x, block_terminator(fb)); }
    let tbb = if tb >= 0 { tb } else { start };
    let fbb = if fb >= 0 { fb } else { start };
    var ins: i32[>..<] = [];
    for x in asi { ins.push(x); }
    var k = asi.len - 1;
    while k >= 0 {
        let x = asi[k];
        k--;
        let pn = new_inst(OP_PHI, vals[x].ty, 2);
        vals[pn].nops = 0;
        let f0 = block_first(endb);
        if f0 >= 0 { inst_insert_before_head(pn, f0); } else { block_append_inst(endb, pn); }
        if vals[x].name >= 0 {
            var nm: u8[>..] = [];
            nm.append(val_name(x));
            set_name(x, "");
            set_name(pn, nm);
        }
        phi_add_incoming(pn, cgp_true_or_false_value(x, true, ins), tbb);
        phi_add_incoming(pn, cgp_true_or_false_value(x, false, ins), fbb);
        let xdl = inst_get_md(x, 0);
        if xdl >= 0 { inst_set_md(pn, 0, xdl); }
        cgp_rauw(x, pn);
        inst_erase_from_parent(x);
        let p = cgp_pos(ins, x);
        if p >= 0 { ins[p] = -1; }
    }
    // CurInstIterator = StartBlock->end()
    cgp_cur = -1;
    return true, CGP_NOT_MODIFY_DT;
}
// getTrueOrFalseValue(SI, isTrue, Selects)
fn cgp_true_or_false_value(si: i32, is_true: bool, sel: const i32[:]) -> i32 {
    var v: i32 = -1;
    var d = si;
    while d >= 0 && cgp_pos_c(sel, d) >= 0 {
        v = if is_true { op(d, 1) } else { op(d, 2) };
        d = if is_inst(v) && iop(v) == OP_SELECT { v } else { -1 };
    }
    return v;
}
fn cgp_pos_c(xs: const i32[:], v: i32) -> i64 { for x, i in xs { if x == v { return i; } } return -1; }
// SplitBlockAndInsertIfThenElse(Cond, SplitBefore (head bit), ThenBlock?, ElseBlock?, false, false, nullptr, DTU, LI):
// (then block or -1, else block or -1, tail)
fn cgp_split_block_and_insert_if_then_else(cond: i32, split_before: i32, want_then: bool, want_else: bool) -> i32, i32, i32 {
    let head = inst_parent(split_before);
    var uniq: i32[>..<] = [];
    let ht = block_terminator(head);
    for k in term_nsucc(ht) { let sc = term_succ(ht, k); if cgp_pos(uniq, sc) < 0 { uniq.push(sc); } }
    let sdl = inst_get_md(split_before, 0);
    let tail = split_block_head(head, split_before, "");
    var tb = tail;
    var fb = tail;
    var then_b: i32 = -1;
    var else_b: i32 = -1;
    let fv = block_func(head);
    if want_then {
        then_b = create_block_after(fv, block_prev(tail), "");
        let br = create_inst(OP_BR, T_VOID, [tail]);
        block_append_inst(then_b, br);
        if sdl >= 0 { inst_set_md(br, 0, sdl); }
        tb = then_b;
    }
    if want_else {
        else_b = create_block_after(fv, block_prev(tail), "");
        let br = create_inst(OP_BR, T_VOID, [tail]);
        block_append_inst(else_b, br);
        if sdl >= 0 { inst_set_md(br, 0, sdl); }
        fb = else_b;
    }
    // ReplaceInstWithInst(HeadOldTerm, CondBr(Cond, TrueBlock, FalseBlock))
    let old = block_terminator(head);
    let nb = create_inst(OP_CONDBR, T_VOID, [cond, tb, fb]);
    let odl = inst_get_md(old, 0);
    inst_insert_before(nb, old);
    if odl >= 0 { inst_set_md(nb, 0, odl); }
    inst_erase_from_parent(old);
    var ups: DTUpdate[>..<] = [];
    ups.push(DTUpdate { kind: DT_INSERT, from: head, to: tb });
    ups.push(DTUpdate { kind: DT_INSERT, from: head, to: fb });
    if then_b >= 0 { ups.push(DTUpdate { kind: DT_INSERT, from: then_b, to: tail }); }
    if else_b >= 0 { ups.push(DTUpdate { kind: DT_INSERT, from: else_b, to: tail }); }
    for sc in uniq { ups.push(DTUpdate { kind: DT_INSERT, from: tail, to: sc }); }
    for sc in uniq { ups.push(DTUpdate { kind: DT_DELETE, from: head, to: sc }); }
    dtu_apply_updates(ups);
    let l = li_loop_for(head);
    if l >= 0 {
        if then_b >= 0 { loop_add_basic_block_to_loop(l, then_b); }
        if else_b >= 0 { loop_add_basic_block_to_loop(l, else_b); }
        loop_add_basic_block_to_loop(l, tail);
    }
    return then_b, else_b, tail;
}

// ---------------------------------------------------------------------------------------------
// Shifts, operand sinking, switches

// X86TTIImpl::isVectorShiftByScalarCheap
fn cgp_tti_vector_shift_by_scalar_cheap(t: i32) -> bool {
    let bits = ty_bits(ty_scalar(t));
    if xst_hasXOP() && (bits == 8 || bits == 16 || bits == 32 || bits == 64) { return false; }
    if x86_avx2() && (bits == 32 || bits == 64) { return false; }
    if xst_hasBWI() && bits == 16 { return false; }
    return true;
}

// optimizeShiftInst / optimizeFunnelShift: a vector shift by a one-use select of splats
fn cgp_optimize_shift_inst(sh: i32) -> bool {
    let t = vals[sh].ty;
    if !ty_is_vector(t) || !cgp_tti_vector_shift_by_scalar_cheap(t) { return false; }
    let s = op(sh, 1);
    if !(is_inst(s) && iop(s) == OP_SELECT && cgp_one_use(s)) { return false; }
    let c = op(s, 0);
    let tv = op(s, 1);
    let fv = op(s, 2);
    if !is_splat_value(tv, 0) || !is_splat_value(fv, 0) { return false; }
    irb_set_prefix("");
    irb_set_before(sh);
    let o = iop(sh);
    let x = op(sh, 0);
    let nt = irb_binop(o, x, tv, "", false);
    let nf = irb_binop(o, x, fv, "", false);
    let ns = cgp_irb_select(c, nt, nf);
    cgp_rauw(sh, ns);
    inst_erase_from_parent(sh);
    return true;
}
// IRBuilder<>::CreateSelect(C, T, F) (ConstantFolder; no MDFrom, no fast-math flags)
fn cgp_irb_select(c: i32, t: i32, f: i32) -> i32 {
    if is_constant(c) && is_constant(t) && is_constant(f) {
        let r = cf_select(c, t, f);
        if r >= 0 { return r; }
    }
    return irb_select(c, t, f, "", -1);
}
fn cgp_optimize_funnel_shift(f: i32) -> bool {
    let t = vals[f].ty as i32;
    if !ty_is_vector(t) || !cgp_tti_vector_shift_by_scalar_cheap(t) { return false; }
    let s = cb_arg(f, 2);
    if !(is_inst(s) && iop(s) == OP_SELECT && cgp_one_use(s)) { return false; }
    let c = op(s, 0);
    let tv = op(s, 1);
    let fv = op(s, 2);
    if !is_splat_value(tv, 0) || !is_splat_value(fv, 0) { return false; }
    irb_set_prefix("");
    irb_set_before(f);
    let id = inst_iid(f) as i64;
    let x = cb_arg(f, 0);
    let y = cb_arg(f, 1);
    let nt = irb_intrinsic_call(id, [t], [x, y, tv], []);
    let nf = irb_intrinsic_call(id, [t], [x, y, fv], []);
    let ns = cgp_irb_select(c, nt, nf);
    cgp_rauw(f, ns);
    inst_erase_from_parent(f);
    return true;
}

// m_SpecificInt(v): a ConstantInt, or a vector constant splatting one, equal to v (APInt::isSameValue)
fn cgp_specific_int(x: i32, v: u64) -> bool {
    var c = x;
    if !is_cint(c) {
        if !is_constant(x) || !ty_is_vector(vals[x].ty) { return false; }
        c = c_splat_value(x);
        if c < 0 || !is_cint(c) { return false; }
    }
    let a = ci_ap(c);
    return ap_active_bits(a) <= 64 && ap_zext64(a) == v;
}

// X86TTIImpl::isProfitableToSinkOperands + tryToSinkFreeOperands
fn cgp_try_to_sink_free_operands(i: i32) -> bool {
    let o = iop(i);
    let t = vals[i].ty;
    if o == OP_AND && (xst_hasBMI() || (ty_is_vector(t) && x86_sse2())) {
        for k in nops(i) {
            let x = op(i, k);
            if cgp_match_not(x) >= 0 && !(ty_is_int(t) && ty_bits(t) == 8) {
                var us: i32[>..<] = [];
                var ix: i32[>..<] = [];
                us.push(i); ix.push(k as i32);
                return cgp_sink_ops(i, us, ix);
            }
            // (and X, (splat (not Y))): shufflevector (insertelement _, (not Y), 0), _, zeroinitializer
            if is_inst(x) && iop(x) == OP_SHUFFLEVECTOR && cgp_zero_mask(x) {
                let ie = op(x, 0);
                if is_inst(ie) && iop(ie) == OP_INSERTELEMENT && cgp_is_zero_int(op(ie, 2)) && cgp_match_not(op(ie, 1)) >= 0 {
                    var us: i32[>..<] = [];
                    var ix: i32[>..<] = [];
                    us.push(ie); ix.push(1);
                    us.push(x); ix.push(0);
                    us.push(i); ix.push(k as i32);
                    return cgp_sink_ops(i, us, ix);
                }
            }
        }
    }
    if types[t].kind != TK_FVEC { return false; }
    if o == OP_MUL && ty_is_int(ty_scalar(t)) && ty_bits(ty_scalar(t)) == 64 {
        var us: i32[>..<] = [];
        var ix: i32[>..<] = [];
        for k in nops(i) {
            let x = op(i, k);
            // any_of(Ops, U->get() == Op)
            var seen = false;
            for j in us.len { if op(us[j], ix[j] as i64) == x { seen = true; } }
            if seen { continue; }
            if x86_sse41() && is_inst(x) && iop(x) == OP_ASHR && cgp_specific_int(op(x, 1), 32) {
                let sl = op(x, 0);
                if is_inst(sl) && iop(sl) == OP_SHL && cgp_specific_int(op(sl, 1), 32) {
                    us.push(x); ix.push(0);
                    us.push(i); ix.push(k as i32);
                    continue;
                }
            }
            if x86_sse2() && is_inst(x) && iop(x) == OP_AND && cgp_specific_int(op(x, 1), 0xffffffff) {
                us.push(i); ix.push(k as i32);
            }
        }
        if us.len == 0 { return false; }
        return cgp_sink_ops(i, us, ix);
    }
    var sh_op: i64 = -1;
    if o == OP_SHL || o == OP_LSHR || o == OP_ASHR { sh_op = 1; }
    else {
        let id = inst_iid(i);
        if id == IID_fshl || id == IID_fshr { sh_op = 2; }
    }
    if sh_op < 0 { return false; }
    let s = op(i, sh_op);
    if is_inst(s) && iop(s) == OP_SHUFFLEVECTOR {
        var m: i32[>..<] = [];
        ic::sv_mask(s, m);
        if ic::get_splat_index(m) >= 0 && cgp_tti_vector_shift_by_scalar_cheap(t) {
            var us: i32[>..<] = [];
            var ix: i32[>..<] = [];
            us.push(i); ix.push(sh_op as i32);
            return cgp_sink_ops(i, us, ix);
        }
    }
    return false;
}

// m_ZeroMask: every mask element is 0 or undef
fn cgp_zero_mask(sv: i32) -> bool {
    let ii = inst_of(sv);
    for k in insts[ii].naux { let m = ints[insts[ii].aux + k]; if m != 0 && m != -1 { return false; } }
    return true;
}

// tryToSinkFreeOperands(I) with OpsToSink = the uses (us[k], operand ix[k])
fn cgp_sink_ops(i: i32, us: i32[>..<]&, ix: i32[>..<]&) -> bool {
    let tbb = inst_parent(i);
    var ru: i32[>..<] = [];
    var ri: i32[>..<] = [];
    var ip = i;
    var k = us.len - 1;
    while k >= 0 {
        let ui = op(us[k], ix[k] as i64);
        k--;
        if iop(ui) == OP_PHI || inst_may_have_side_effects(ui) || inst_may_read_memory(ui) { continue; }
        if inst_parent(ui) == tbb {
            if comes_before(ui, ip) { ip = ui; }
            continue;
        }
        ru.push(us[k + 1]);
        ri.push(ix[k + 1]);
    }
    var maybe_dead: i32[>..<] = [];
    var from: i32[>..<] = [];
    var to: i32[>..<] = [];
    var changed = false;
    for j in ru.len {
        let ui = op(ru[j], ri[j] as i64);
        let ni = inst_clone(ui);
        // its operands' defs may sink to this block now
        if cgp_huge { for k in nops(ni) { let od = op(ni, k); if is_inst(od) { cgp_fresh_insert(inst_parent(od)); } } }
        from.push(ui);
        to.push(ni);
        if cgp_pos(maybe_dead, ui) < 0 { maybe_dead.push(ui); }
        inst_insert_before(ni, ip);
        ip = ni;
        cgp_mark_inserted(ni);
        let old = ru[j];
        let m = cgp_pos(from, old);
        if m >= 0 { set_op(to[m], ri[j] as i64, ni); } else { set_op(old, ri[j] as i64, ni); }
        changed = true;
    }
    for d in maybe_dead { if vals[d].first_use < 0 { inst_erase_from_parent(d); } }
    return changed;
}

// optimizeSwitchType
fn cgp_optimize_switch_type(si: i32) -> bool {
    let cond = op(si, 0);
    let old_ty = vals[cond].ty;
    let old_vt = x86_value_type(old_ty, false);
    let rw = cgp_tl_preferred_switch_cond_bits(old_vt);
    if rw <= ty_bits(old_ty) { return false; }
    let nt = ty_int(rw);
    // isSExtCheaperThanZExt is false on X86
    var ext = OP_ZEXT;
    if is_arg(cond) {
        let fv = args_parent[vals[cond].sub];
        let s = alist_param(func_attrs(fv), args_no[vals[cond].sub] as i64);
        if aset_has(s, AK_SExt) { ext = OP_SEXT; }
        if aset_has(s, AK_ZExt) { ext = OP_ZEXT; }
    }
    let e = create_inst(ext, nt, [cond]);
    inst_insert_before(e, si);
    let dl = inst_get_md(si, 0);
    if dl >= 0 { inst_set_md(e, 0, dl); }
    set_op(si, 0, e);
    for k in sw_ncases(si) {
        let c = sw_case_val(si, k);
        let wide = if ext == OP_ZEXT { ap_zext(ci_ap(c), rw) } else { ap_sext(ci_ap(c), rw) };
        set_op(si, 2 + 2 * k, c_int_ap(nt, wide));
    }
    return true;
}

// optimizeSwitchPhiConstants
fn cgp_optimize_switch_phi_constants(si: i32) -> bool {
    let cond = op(si, 0);
    if is_cint(cond) { return false; }
    var changed = false;
    let sbb = inst_parent(si);
    let cty = vals[cond].ty;
    for ci in sw_ncases(si) {
        let cv = sw_case_val(si, ci);
        let cbb = sw_case_dest(si, ci);
        var checked = false;
        var p = block_first(cbb);
        while p >= 0 && iop(p) == OP_PHI {
            let pty = vals[p].ty;
            let try_zext = ty_is_int(pty) && ty_bits(pty) > ty_bits(cty) && cgp_tl_is_zext_free(cty, pty);
            if pty == cty || try_zext {
                var skip = false;
                var repl: i32 = -1;
                for k in nops(p) {
                    let pv = op(p, k);
                    if pv != cv {
                        if !try_zext { continue; }
                        if !is_cint(pv) || !ap_eq(ci_ap(pv), ap_zext(ci_ap(cv), ty_bits(pty))) { continue; }
                    }
                    if phi_block(p, k) != sbb { continue; }
                    if !checked {
                        checked = true;
                        if sw_find_case_dest(si, cbb) < 0 { skip = true; break; }
                    }
                    if repl < 0 {
                        if pv == cv { repl = cond; }
                        else {
                            irb_set_prefix("");
                            irb_set_before(si);
                            repl = irb_cast(OP_ZEXT, cond, pty, "", false);
                        }
                    }
                    set_op(p, k, repl);
                    changed = true;
                }
                if skip { break; }
            }
            p = inst_next(p);
        }
    }
    return changed;
}

fn cgp_optimize_switch_inst(si: i32) -> bool {
    var c = cgp_optimize_switch_type(si);
    if cgp_optimize_switch_phi_constants(si) { c = true; }
    return c;
}
