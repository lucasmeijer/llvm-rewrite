// CodeGenPrepare's address mode sinking: port of llvm/lib/CodeGen/CodeGenPrepare.cpp (TypePromotionTransaction and
// its actions, TypePromotionHelper, ExtAddrMode, AddressingModeMatcher, SimplificationTracker / PhiNodeSet,
// AddressingModeCombiner, FindAllMemoryUses, optimizeMemoryInst) with X86TargetLowering::isLegalAddressingMode
// (tti_x86.goose) and addressingModeSupportsTLS.
// The transaction is a global action log (cgp_acts, payloads in cgp_act_pool); a restoration point is an index.
// The matcher is recursive (matchAddr -> matchOperationAddr -> matchAddr, and isProfitableToFoldIntoAddressingMode
// runs a second matcher with IgnoreProfitability), so its state is a frame (cgp_mf[0] = the outer matcher,
// cgp_mf[1] = the profitability check's); each frame's AddrModeInsts list is cgp_ami0 / cgp_ami1.
// Not ported (fail loudly): scalable vector GEPs.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import apint;
import pm;
import domtree;
import dtu;
import loopinfo;
import psi;
import bfi;
import datalayout;
import tti;
import tti_x86;
import x86_lower;
import gen_x86target;
import cfgutil;
import wvh;
import dinfo;
import salvage;
import vt;
import sroa;
import cfold;
import constfold;
import gen_iids;
import gen_attrs;
import instsimplify;
import autoupgrade;
import cgp;
import cgp_tl;
import cgp_inst;

// ---------------------------------------------------------------------------------------------
// PromotedInsts: instruction -> (original type, ExtType: 0 zero, 1 sign, 2 both)

var cgp_promoted_ty = hm_new();
var cgp_promoted_ext = hm_new();
fn cgp_promoted_clear() { hm_clear(cgp_promoted_ty); hm_clear(cgp_promoted_ext); }
// addPromotedInst
fn cgp_add_promoted_inst(i: i32, is_sext: bool) {
    var ext: i64 = if is_sext { 1 } else { 0 };
    if hm_has(cgp_promoted_ext, i as u64) {
        if hm_get(cgp_promoted_ext, i as u64, -1) == ext { return; }
        ext = 2;
    }
    hm_put(cgp_promoted_ty, i as u64, vals[i].ty as i64);
    hm_put(cgp_promoted_ext, i as u64, ext);
}
// getOrigType: -1 = none
fn cgp_get_orig_type(i: i32, is_sext: bool) -> i32 {
    let ext: i64 = if is_sext { 1 } else { 0 };
    if hm_has(cgp_promoted_ext, i as u64) && hm_get(cgp_promoted_ext, i as u64, -1) == ext {
        return hm_get(cgp_promoted_ty, i as u64, -1) as i32;
    }
    return -1;
}

// SunkAddrs: Addr -> WeakTrackingVH
var cgp_sunk = hm_new();
fn cgp_sunk_addrs_clear() { hm_clear(cgp_sunk); }

// LargeOffsetGEPMap / LargeOffsetGEPID / NewGEPBases: X86 says shouldConsiderGEPOffsetSplit() = false, so the map
// stays empty and only these queries remain
fn cgp_large_offset_gep_nonempty() -> bool { false }
fn cgp_large_offset_gep_clear() { }
fn cgp_large_offset_gep_erase(v: i32) { }
fn cgp_large_offset_gep_rauw(from: i32, to: i32) { }
fn cgp_new_gep_bases_clear() { }
fn cgp_split_large_gep_offsets() -> bool { false }

// ---------------------------------------------------------------------------------------------
// TypePromotionTransaction

let TPA_OPERAND_SET: u8 = 0;
let TPA_TRUNC: u8 = 1;
let TPA_SEXT: u8 = 2;
let TPA_ZEXT: u8 = 3;
let TPA_MUTATE: u8 = 4;
let TPA_USES_REPLACE: u8 = 5;
let TPA_REMOVE: u8 = 6;
// inst: the instruction; idx / val: OperandSetter's index and original value, a builder's built value, the
// mutator's original type, the replacer's new value; at / n: payload in cgp_act_pool (UsesReplacer: (user, idx)
// pairs; InstructionRemover: prev (or -1), block, the hidden operands, then the replacer's pairs at at2 / n2)
struct TpAct { kind: u8, inst: i32, idx: i32, val: i32, at: i32, n: i32, at2: i32, n2: i32, rnew: i32 }
var cgp_acts: TpAct[>..<];
var cgp_act_pool: i32[>..<];

fn cgp_tpt_point() -> i64 { cgp_acts.len }

// OperandSetter
fn cgp_tpt_set_operand(i: i32, idx: i64, nv: i32) {
    cgp_acts.push(TpAct { kind: TPA_OPERAND_SET, inst: i, idx: idx as i32, val: op(i, idx), at: 0, n: 0, at2: 0, n2: 0, rnew: -1 });
    set_op(i, idx, nv);
}
// UsesReplacer(Inst, New): records (user, operand number) in use-list order, then RAUW
fn cgp_tpt_record_uses(i: i32) -> i32, i32 {
    let at = cgp_act_pool.len as i32;
    var n: i32 = 0;
    var u = vals[i].first_use;
    while u >= 0 {
        let us = uses[u].user;
        cgp_act_pool.push(us);
        cgp_act_pool.push((u - vals[us].ops) as i32);
        n++;
        u = uses[u].next;
    }
    // the debug users (not in the use list; RAUW replaces them too): their count, then the records
    var dvrs: i32[>..<] = [];
    find_dbg_values(i, dvrs);
    cgp_act_pool.push(dvrs.len as i32);
    for r in dvrs { cgp_act_pool.push(r); }
    return at, n;
}
fn cgp_tpt_rauw(i: i32, nv: i32) {
    let at, n = cgp_tpt_record_uses(i);
    cgp_acts.push(TpAct { kind: TPA_USES_REPLACE, inst: i, idx: 0, val: nv, at: at, n: n, at2: 0, n2: 0, rnew: -1 });
    rauw(i, nv);
}
fn cgp_tpt_mutate_type(i: i32, t: i32) {
    cgp_acts.push(TpAct { kind: TPA_MUTATE, inst: i, idx: 0, val: vals[i].ty, at: 0, n: 0, at2: 0, n2: 0, rnew: -1 });
    vals[i].ty = t as TyId;
}
// TruncBuilder(Opnd, Ty): IRBuilder at Opnd without a debug location, named "promoted"
fn cgp_tpt_create_trunc(opnd: i32, t: i32) -> i32 {
    irb_set_prefix("");
    irb_set_before(opnd);
    irb_dl = -1;
    let v = irb_cast(OP_TRUNC, opnd, t, "promoted", true);
    cgp_acts.push(TpAct { kind: TPA_TRUNC, inst: opnd, idx: 0, val: v, at: 0, n: 0, at2: 0, n2: 0, rnew: -1 });
    return v;
}
// SExtBuilder(InsertPt, Opnd, Ty): the insertion point's debug location
fn cgp_tpt_create_sext(ip: i32, opnd: i32, t: i32) -> i32 {
    irb_set_prefix("");
    irb_set_before(ip);
    let v = irb_cast(OP_SEXT, opnd, t, "promoted", true);
    cgp_acts.push(TpAct { kind: TPA_SEXT, inst: ip, idx: 0, val: v, at: 0, n: 0, at2: 0, n2: 0, rnew: -1 });
    return v;
}
// ZExtBuilder(InsertPt, Opnd, Ty): no debug location
fn cgp_tpt_create_zext(ip: i32, opnd: i32, t: i32) -> i32 {
    irb_set_prefix("");
    irb_set_before(ip);
    irb_dl = -1;
    let v = irb_cast(OP_ZEXT, opnd, t, "promoted", true);
    cgp_acts.push(TpAct { kind: TPA_ZEXT, inst: ip, idx: 0, val: v, at: 0, n: 0, at2: 0, n2: 0, rnew: -1 });
    return v;
}
// InstructionRemover(Inst, RemovedInsts, New)
fn cgp_tpt_erase(i: i32, nv: i32) {
    // InsertionHandler
    let bb = inst_parent(i);
    let prev = inst_prev(i);
    // getDbgReinsertionPosition: the first record on the next marker (the next instruction's, or the block's
    // trailing records), -1 = none
    let nx = inst_next(i);
    let reins = if dbgrecs.len > 0 { marker_first(bb, nx) } else { -1 };
    let at = cgp_act_pool.len as i32;
    cgp_act_pool.push(prev);
    cgp_act_pool.push(bb);
    cgp_act_pool.push(reins);
    // OperandsHider
    let n = nops(i);
    for k in n { cgp_act_pool.push(op(i, k)); }
    for k in n { set_op(i, k, c_poison(vals[op(i, k)].ty)); }
    var at2: i32 = 0;
    var n2: i32 = 0;
    if nv >= 0 {
        let a2, m2 = cgp_tpt_record_uses(i);
        at2 = a2; n2 = m2;
        rauw(i, nv);
    }
    hm_put(cgp_removed, i as u64, 1);
    cgp_removed_list.push(i);
    inst_remove_from_parent(i);
    cgp_acts.push(TpAct { kind: TPA_REMOVE, inst: i, idx: 0, val: 0, at: at, n: n as i32, at2: at2, n2: n2, rnew: nv });
}

fn cgp_tpt_undo_uses(i: i32, nv: i32, at: i32, n: i32) {
    for k in n {
        let us = cgp_act_pool[at + 2 * k];
        let ix = cgp_act_pool[at + 2 * k + 1];
        set_op(us, ix as i64, i);
    }
    // DVR->replaceVariableLocationOp(New, Inst)
    let nd = cgp_act_pool[at + 2 * n];
    for k in nd {
        let r = cgp_act_pool[at + 2 * n + 1 + k];
        if dbgrecs[r].dead == 0 { sv_replace_location_op(r, nv, i); }
    }
}
// Instruction::insert at the recorded position, back in the function's symbol table, then
// BasicBlock::reinsertInstInDbgRecords(Inst, BeforeDbgRecord)
fn cgp_tpt_reinsert(i: i32, prev: i32, bb: i32, reins: i32) {
    if prev >= 0 {
        inst_insert_after(i, prev);
    } else {
        let p = first_insertion_pt(bb);
        if p >= 0 { inst_insert_before_head(i, p); } else { block_append_inst(bb, i); }
    }
    if dbgrecs.len > 0 {
        let nx = inst_next(i);
        if reins < 0 {
            // the records on the next marker fell down from Inst
            let list = marker_take(bb, nx);
            if list >= 0 { marker_absorb(bb, i, list, false); }
        } else {
            // the records in front of BeforeDbgRecord on its marker were Inst's
            let o = dbgrecs[reins].owner;
            let mpos = if o >= 0 { o } else { -1 };
            let mbb = if o >= 0 { inst_parent(o) } else { -2 - o };
            let first = marker_first(mbb, mpos);
            if first != reins {
                var p = first;
                while dbgrecs[p].next != reins { p = dbgrecs[p].next; }
                dbgrecs[p].next = -1;
                marker_set_first(mbb, mpos, reins);
                marker_absorb(bb, i, first, true);
            }
        }
    }
    if vals[i].name >= 0 {
        var nm: u8[>..] = [];
        nm.append(sbytes(vals[i].name));
        vals[i].name = -1;
        set_name(i, nm);
    }
}

fn cgp_tpt_undo(a: TpAct) {
    let k = a.kind;
    if k == TPA_OPERAND_SET { set_op(a.inst, a.idx as i64, a.val); }
    else if k == TPA_TRUNC || k == TPA_SEXT || k == TPA_ZEXT {
        if is_inst(a.val) { inst_erase_from_parent(a.val); }
    }
    else if k == TPA_MUTATE { vals[a.inst].ty = a.val as TyId; }
    else if k == TPA_USES_REPLACE { cgp_tpt_undo_uses(a.inst, a.val, a.at, a.n); }
    else if k == TPA_REMOVE {
        let prev = cgp_act_pool[a.at];
        let bb = cgp_act_pool[a.at + 1];
        let reins = cgp_act_pool[a.at + 2];
        cgp_tpt_reinsert(a.inst, prev, bb, reins);
        if a.rnew >= 0 { cgp_tpt_undo_uses(a.inst, a.rnew, a.at2, a.n2); }
        for j in a.n { set_op(a.inst, j as i64, cgp_act_pool[a.at + 3 + j]); }
        hm_del(cgp_removed, a.inst as u64);
    }
}
fn cgp_tpt_rollback(point: i64) {
    while cgp_acts.len > point {
        let a = cgp_acts.pop();
        cgp_tpt_undo(a);
    }
}
fn cgp_tpt_commit() -> bool {
    let m = cgp_acts.len > 0;
    cgp_acts.clear();
    cgp_act_pool.clear();
    return m;
}

// ---------------------------------------------------------------------------------------------
// TypePromotionHelper

// canGetThrough(Inst, ConsideredExtType, PromotedInsts, IsSExt)
fn cgp_can_get_through(i: i32, ext_ty: i32, is_sext: bool) -> bool {
    if ty_is_vector(vals[i].ty) { return false; }
    let o = iop(i);
    if o == OP_ZEXT { return true; }
    if is_sext && o == OP_SEXT { return true; }
    if o == OP_ADD || o == OP_SUB || o == OP_MUL || o == OP_SHL {
        let fl = insts[inst_of(i)].flags;
        // OverflowingBinaryOperator flags: bit 0 nuw, bit 1 nsw
        if (!is_sext && (fl & 1) != 0) || (is_sext && (fl & 2) != 0) { return true; }
    }
    if o == OP_AND || o == OP_OR { return true; }
    if o == OP_XOR {
        let c = op(i, 1);
        if is_cint(c) && !ap_is_all_ones(ci_ap(c)) { return true; }
    }
    if o == OP_LSHR && !is_sext { return true; }
    if o == OP_SHL && cgp_one_use(i) {
        let ext = uses[vals[i].first_use].user;
        if cgp_one_use(ext) {
            let andi = uses[vals[ext].first_use].user;
            if is_inst(andi) && iop(andi) == OP_AND {
                let c = op(andi, 1);
                if is_cint(c) && ap_is_int_n(ci_ap(c), ty_bits(vals[i].ty)) { return true; }
            }
        }
    }
    if o != OP_TRUNC { return false; }
    let ov = op(i, 0);
    if !ty_is_int(vals[ov].ty) || ty_bits(vals[ov].ty) > ty_bits(ext_ty) { return false; }
    if !is_inst(ov) { return false; }
    var ot = cgp_get_orig_type(ov, is_sext);
    if ot < 0 {
        if (is_sext && iop(ov) == OP_SEXT) || (!is_sext && iop(ov) == OP_ZEXT) { ot = vals[op(ov, 0)].ty; }
        else { return false; }
    }
    return ty_bits(vals[i].ty) >= ty_bits(ot);
}

// getAction: 0 = none, 1 = promoteOperandForTruncAndAnyExt, 2 = signExtendOperandForOther, 3 = zeroExtend...
fn cgp_tph_get_action(ext: i32) -> i64 {
    let eo = op(ext, 0);
    let ety = vals[ext].ty;
    let is_sext = iop(ext) == OP_SEXT;
    if !is_inst(eo) || !cgp_can_get_through(eo, ety, is_sext) { return 0; }
    if iop(eo) == OP_TRUNC && cgp_is_inserted(eo) { return 0; }
    if iop(eo) == OP_SEXT || iop(eo) == OP_TRUNC || iop(eo) == OP_ZEXT { return 1; }
    if !cgp_one_use(eo) && !cgp_tl_is_truncate_free(ety, vals[eo].ty) { return 0; }
    return if is_sext { 2 } else { 3 };
}

// The action: returns (promoted value, CreatedInstsCost). Exts / Truncs collect into cgp_tph_exts /
// cgp_tph_truncs when cgp_tph_collect is set.
var cgp_tph_collect: bool = false;
var cgp_tph_exts: i32[>..<];
var cgp_tph_truncs: i32[>..<];
fn cgp_tph_run(action: i64, ext: i32) -> i32, i64 {
    if action == 1 { return cgp_promote_operand_for_trunc_and_any_ext(ext); }
    return cgp_promote_operand_for_other(ext, action == 2);
}

fn cgp_promote_operand_for_trunc_and_any_ext(sext: i32) -> i32, i64 {
    let so = op(sext, 0);
    var extval = sext;
    var merged_non_free = false;
    if iop(so) == OP_ZEXT {
        merged_non_free = !cgp_tl_is_ext_free(so);
        let z = cgp_tpt_create_zext(sext, op(so, 0), vals[sext].ty);
        cgp_tpt_rauw(sext, z);
        cgp_tpt_erase(sext, -1);
        extval = z;
    } else {
        cgp_tpt_set_operand(sext, 0, op(so, 0));
    }
    var cost: i64 = 0;
    if vals[so].first_use < 0 { cgp_tpt_erase(so, -1); }
    let ei = if is_inst(extval) { extval } else { -1 };
    if ei < 0 || vals[ei].ty != vals[op(ei, 0)].ty {
        if ei >= 0 {
            if cgp_tph_collect { cgp_tph_exts.push(ei); }
            cost = if !cgp_tl_is_ext_free(ei) && !merged_non_free { 1 } else { 0 };
        }
        return extval, cost;
    }
    let nv = op(ei, 0);
    cgp_tpt_erase(ei, nv);
    return nv, cost;
}

// shouldExtOperand
fn cgp_should_ext_operand(i: i32, k: i64) -> bool { !(iop(i) == OP_SELECT && k == 0) }

fn cgp_promote_operand_for_other(ext: i32, is_sext: bool) -> i32, i64 {
    let eo = op(ext, 0);
    var cost: i64 = 0;
    if !cgp_one_use(eo) {
        let tr = cgp_tpt_create_trunc(ext, vals[eo].ty);
        if is_inst(tr) {
            inst_move_after(tr, eo);
            if cgp_tph_collect { cgp_tph_truncs.push(tr); }
        }
        cgp_tpt_rauw(eo, tr);
        cgp_tpt_set_operand(ext, 0, eo);
    }
    cgp_add_promoted_inst(eo, is_sext);
    cgp_tpt_mutate_type(eo, vals[ext].ty);
    cgp_tpt_rauw(ext, eo);
    let ety = vals[ext].ty;
    for k in nops(eo) {
        if vals[op(eo, k)].ty == ety || !cgp_should_ext_operand(eo, k) { continue; }
        let opnd = op(eo, k);
        if is_cint(opnd) {
            let bw = ty_bits(ety);
            let cv = if is_sext { ap_sext(ci_ap(opnd), bw) } else { ap_zext(ci_ap(opnd), bw) };
            cgp_tpt_set_operand(eo, k, c_int_ap(ety, cv));
            continue;
        }
        if cf_is_undef(opnd) {
            cgp_tpt_set_operand(eo, k, c_undef(ety));
            continue;
        }
        let ve = if is_sext { cgp_tpt_create_sext(eo, opnd, ety) } else { cgp_tpt_create_zext(eo, opnd, ety) };
        cgp_tpt_set_operand(eo, k, ve);
        if !is_inst(ve) { continue; }
        if cgp_tph_collect { cgp_tph_exts.push(ve); }
        if !cgp_tl_is_ext_free(ve) { cost += 1; }
    }
    cgp_tpt_erase(ext, -1);
    return eo, cost;
}

// isPromotedInstructionLegal
fn cgp_is_promoted_instruction_legal(v: i32) -> bool {
    if !is_inst(v) { return false; }
    let isd = x86_isd_of_opcode(iop(v));
    if isd == 0 { return true; }
    return tl_legal_or_custom(isd, x86_value_type(vals[v].ty, false));
}

// ---------------------------------------------------------------------------------------------
// ExtAddrMode and the matcher

struct CgpAM { gv: i32, offs: i64, has_base: bool, scale: i64, base: i32, scaled: i32, orig: i32, inbounds: bool }
fn cgp_am_new() -> CgpAM { CgpAM { gv: -1, offs: 0, has_base: false, scale: 0, base: -1, scaled: -1, orig: -1, inbounds: true } }

// FieldName
let AMF_NONE: i64 = 0;
let AMF_BASE_REG: i64 = 1;
let AMF_BASE_GV: i64 = 2;
let AMF_BASE_OFFS: i64 = 4;
let AMF_SCALED_REG: i64 = 8;
let AMF_SCALE: i64 = 16;
let AMF_MULTIPLE: i64 = 255;

fn cgp_am_compare(a: CgpAM, b: CgpAM) -> i64 {
    if a.base >= 0 && b.base >= 0 && vals[a.base].ty != vals[b.base].ty { return AMF_MULTIPLE; }
    if a.gv >= 0 && b.gv >= 0 && vals[a.gv].ty != vals[b.gv].ty { return AMF_MULTIPLE; }
    if a.scaled >= 0 && b.scaled >= 0 && vals[a.scaled].ty != vals[b.scaled].ty { return AMF_MULTIPLE; }
    if a.inbounds != b.inbounds { return AMF_MULTIPLE; }
    var r: i64 = 0;
    if a.base != b.base { r |= AMF_BASE_REG; }
    if a.gv != b.gv { r |= AMF_BASE_GV; }
    if a.offs != b.offs { r |= AMF_BASE_OFFS; }
    if a.scaled != b.scaled { r |= AMF_SCALED_REG; }
    if a.scale != 0 && b.scale != 0 && a.scale != b.scale { r |= AMF_SCALE; }
    var n: i64 = 0;
    var x = r;
    while x != 0 { n += x & 1; x = x >> 1; }
    if n > 1 { return AMF_MULTIPLE; }
    return r;
}
fn cgp_am_is_trivial(a: CgpAM) -> bool { a.offs == 0 && a.scale == 0 && !(a.gv >= 0 && a.base >= 0) }

// TLI.isLegalAddressingMode(DL, AM, AccessTy, AS)
fn cgp_am_legal(a: CgpAM) -> bool { x86_legal_addressing_mode(a.gv, a.offs, a.has_base, a.scale) }

struct CgpMF { access_ty: i32, as_: i64, mem: i32, am: CgpAM, ignore_profit: bool }
var cgp_mf: CgpMF[>..<];
var cgp_ami0: i32[>..<];
var cgp_ami1: i32[>..<];
recursive fn cgp_ami_len(f: i64) -> i64 { if f == 0 { cgp_ami0.len } else { cgp_ami1.len } }
recursive fn cgp_ami_push(f: i64, i: i32) { if f == 0 { cgp_ami0.push(i); } else { cgp_ami1.push(i); } }
recursive fn cgp_ami_resize(f: i64, n: i64) { if f == 0 { cgp_ami0.resize(n); } else { cgp_ami1.resize(n); } }

fn cgp_mf_init() {
    if cgp_mf.len == 0 {
        cgp_mf.push(CgpMF { access_ty: -1, as_: 0, mem: -1, am: cgp_am_new(), ignore_profit: false });
        cgp_mf.push(CgpMF { access_ty: -1, as_: 0, mem: -1, am: cgp_am_new(), ignore_profit: false });
    }
}

// matchScaledValue
recursive fn cgp_match_scaled_value(f: i64, sreg: i32, scale: i64, depth: i64) -> bool {
    if scale == 1 { return cgp_match_addr(f, sreg, depth); }
    if scale == 0 { return true; }
    let am = cgp_mf[f].am;
    if am.scale != 0 && am.scaled != sreg { return false; }
    var t = am;
    t.scale += scale;
    t.scaled = sreg;
    if !cgp_am_legal(t) { return false; }
    cgp_mf[f].am = t;
    // ScaleReg = X + C (an instruction, not an IV increment): fold C * Scale into the offset
    if is_inst(sreg) && iop(sreg) == OP_ADD && is_cint(op(sreg, 1)) && !cgp_is_iv_increment(sreg) &&
       ap_is_signed_int_n(ci_ap(op(sreg, 1)), 64) {
        var t2 = t;
        t2.inbounds = false;
        t2.scaled = op(sreg, 0);
        t2.offs += ap_sext64(ci_ap(op(sreg, 1))) * t2.scale;
        if cgp_am_legal(t2) {
            cgp_ami_push(f, sreg);
            cgp_mf[f].am = t2;
            return true;
        }
    }
    // GetConstantStep(ScaleReg): an IV PHI whose increment has no nuw / nsw and a ConstantInt step
    let cur = cgp_mf[f].am;
    if cur.offs != 0 && is_phi(sreg) {
        let inc, step = cgp_get_iv_increment(sreg);
        if inc >= 0 {
            let o = iop(inc);
            var flagged = false;
            if o == OP_ADD || o == OP_SUB || o == OP_MUL || o == OP_SHL { flagged = (insts[inst_of(inc)].flags & 3) != 0; }
            if !flagged && is_cint(step) {
                let st = ci_ap(step);
                let offv = ap_mul(st, cgp_ap_from_i64(cur.scale, st.w as i64));
                if ap_is_signed_int_n(offv, 64) {
                    var t3 = cur;
                    t3.inbounds = false;
                    t3.scaled = inc;
                    t3.offs -= cgp_ap_limited(offv) as! i64;
                    if cgp_am_legal(t3) {
                        dtu_get_dt();
                        if dt_value_dominates_inst(inc, cgp_mf[f].mem) {
                            cgp_ami_push(f, inc);
                            cgp_mf[f].am = t3;
                            return true;
                        }
                    }
                }
            }
        }
    }
    return true;
}

// APInt(BitWidth, V) of a signed 64-bit value (the scale)
fn cgp_ap_from_i64(v: i64, w: i64) -> AP { ap_sext_or_trunc(ap_u64(v as! u64, 64), w) }
// APInt::getLimitedValue()
fn cgp_ap_limited(a: AP) -> u64 { if ap_active_bits(a) > 64 { 0xFFFFFFFFFFFFFFFF } else { ap_zext64(a) } }

// MightBeFoldableInst
fn cgp_might_be_foldable(i: i32) -> bool {
    let o = iop(i);
    if o == OP_BITCAST || o == OP_ADDRSPACECAST {
        if vals[i].ty == vals[op(i, 0)].ty { return false; }
        let t = vals[i].ty;
        return ty_is_int(t) || ty_kind(t) == TK_PTR;
    }
    if o == OP_PTRTOINT || o == OP_INTTOPTR || o == OP_ADD || o == OP_GEP { return true; }
    if o == OP_MUL || o == OP_SHL { return is_cint(op(i, 1)); }
    return false;
}

fn cgp_is_int_or_ptr(t: i32) -> bool { ty_is_int(t) || ty_kind(t) == TK_PTR }
fn cgp_opcode_of(v: i32) -> i64 { if is_inst(v) { iop(v) } else { cexpr_op(v) } }

// matchOperationAddr: (matched, MovedAway)
recursive fn cgp_match_operation_addr(f: i64, ai: i32, o: i64, depth: i64) -> bool, bool {
    if depth >= 5 { return false, false; }
    if o == OP_PTRTOINT { return cgp_match_addr(f, op(ai, 0), depth), false; }
    if o == OP_INTTOPTR {
        let pas = ptr_as(vals[ai].ty);
        let pbits = dl_ptr(pas).bits;
        if x86_value_type(vals[op(ai, 0)].ty, false) == (mvt_int(pbits) as i64) { return cgp_match_addr(f, op(ai, 0), depth), false; }
        return false, false;
    }
    if o == OP_BITCAST {
        let st = vals[op(ai, 0)].ty;
        if cgp_is_int_or_ptr(st) && st != vals[ai].ty { return cgp_match_addr(f, op(ai, 0), depth), false; }
        return false, false;
    }
    if o == OP_ADDRSPACECAST {
        if cgp_tl_is_free_addrspace_cast(ptr_as(vals[op(ai, 0)].ty), ptr_as(vals[ai].ty)) { return cgp_match_addr(f, op(ai, 0), depth), false; }
        return false, false;
    }
    if o == OP_ADD {
        let backup = cgp_mf[f].am;
        let old = cgp_ami_len(f);
        let lkg = cgp_tpt_point();
        var first: i64 = 0;
        var second: i64 = 1;
        if is_cint(op(ai, 0)) && !is_cint(op(ai, 1)) { first = 1; second = 0; }
        cgp_mf[f].am.inbounds = false;
        if cgp_match_addr(f, op(ai, first), depth + 1) && cgp_match_addr(f, op(ai, second), depth + 1) { return true, false; }
        cgp_mf[f].am = backup;
        cgp_ami_resize(f, old);
        cgp_tpt_rollback(lkg);
        if cgp_match_addr(f, op(ai, second), depth + 1) && cgp_match_addr(f, op(ai, first), depth + 1) { return true, false; }
        cgp_mf[f].am = backup;
        cgp_ami_resize(f, old);
        cgp_tpt_rollback(lkg);
        return false, false;
    }
    if o == OP_MUL || o == OP_SHL {
        cgp_mf[f].am.inbounds = false;
        let rhs = op(ai, 1);
        if !is_cint(rhs) || ty_bits(vals[rhs].ty) > 64 { return false, false; }
        var scale: i64 = 0;
        if o == OP_SHL {
            let bw = ty_bits(vals[rhs].ty);
            let lim = cgp_ap_limited(ci_ap(rhs));
            let sh = if lim > ((bw - 1) as u64) { bw - 1 } else { lim as i64 };
            scale = (1 as i64) << (sh as u64);
        } else {
            scale = ap_sext64(ci_ap(rhs));
        }
        return cgp_match_scaled_value(f, op(ai, 0), scale, depth), false;
    }
    if o == OP_GEP {
        var var_op: i64 = -1;
        var var_scale: i64 = 0;
        var coff: i64 = 0;
        let src = gep_src_ty(ai);
        var cont: i32 = -1;
        for i in 1..nops(ai) {
            let ix = op(ai, i);
            var indexed: i32 = -1;
            if i == 1 {
                indexed = src;
            } else if ty_is_struct(cont) {
                let fi = ci_val(ix) as i64;
                coff += dl_struct_offset(cont, fi);
                cont = ty_field(cont, fi);
                continue;
            } else {
                indexed = types[cont].a;
            }
            let stride = if i == 1 { dl_alloc_size(src) } else { dl_gep_stride(cont, indexed) };
            if stride != 0 {
                if (i == 1 && types[src].kind == TK_SVEC) || (i > 1 && types[cont].kind == TK_SVEC) { return false, false; }
                if is_cint(ix) {
                    let cv = ci_ap(ix);
                    if ap_sig_bits(cv) <= 64 { coff += ap_sext64(cv) * stride; cont = indexed; continue; }
                }
                if var_op != -1 { return false, false; }
                var_op = i;
                var_scale = stride;
            }
            cont = indexed;
        }
        if var_op == -1 {
            cgp_mf[f].am.offs += coff;
            if cgp_match_addr(f, op(ai, 0), depth + 1) {
                if (op_flags(ai) & GEP_INBOUNDS) == 0 { cgp_mf[f].am.inbounds = false; }
                return true, false;
            }
            cgp_mf[f].am.offs -= coff;
            // -cgp-split-large-offset-gep needs shouldConsiderGEPOffsetSplit(): false on X86
            return false, false;
        }
        let backup = cgp_mf[f].am;
        let old = cgp_ami_len(f);
        cgp_mf[f].am.offs += coff;
        if (op_flags(ai) & GEP_INBOUNDS) == 0 { cgp_mf[f].am.inbounds = false; }
        if !cgp_match_addr(f, op(ai, 0), depth + 1) {
            if cgp_mf[f].am.has_base {
                cgp_mf[f].am = backup;
                cgp_ami_resize(f, old);
                return false, false;
            }
            cgp_mf[f].am.has_base = true;
            cgp_mf[f].am.base = op(ai, 0);
        }
        if !cgp_match_scaled_value(f, op(ai, var_op), var_scale, depth) {
            cgp_mf[f].am = backup;
            cgp_ami_resize(f, old);
            if cgp_mf[f].am.has_base { return false, false; }
            cgp_mf[f].am.has_base = true;
            cgp_mf[f].am.base = op(ai, 0);
            cgp_mf[f].am.offs += coff;
            if !cgp_match_scaled_value(f, op(ai, var_op), var_scale, depth) {
                cgp_mf[f].am = backup;
                cgp_ami_resize(f, old);
                return false, false;
            }
        }
        return true, false;
    }
    if o == OP_SEXT || o == OP_ZEXT {
        if !is_inst(ai) { return false, false; }
        let act = cgp_tph_get_action(ai);
        if act == 0 { return false, false; }
        let lkg = cgp_tpt_point();
        let ext_cost: i64 = if cgp_tl_is_ext_free(ai) { 0 } else { 1 };
        let sc = cgp_tph_collect;
        cgp_tph_collect = false;
        let promoted, created = cgp_tph_run(act, ai);
        cgp_tph_collect = sc;
        let backup = cgp_mf[f].am;
        let old = cgp_ami_len(f);
        if !cgp_match_addr(f, promoted, depth) ||
           !cgp_is_promotion_profitable(created, ext_cost + (cgp_ami_len(f) - old), promoted) {
            cgp_mf[f].am = backup;
            cgp_ami_resize(f, old);
            cgp_tpt_rollback(lkg);
            return false, true;
        }
        // replaceWith(Ext, PromotedOperand)
        if cgp_mf[f].am.scaled == ai { cgp_mf[f].am.scaled = promoted; }
        return true, true;
    }
    if o == OP_CALL {
        // X86TargetLowering::addressingModeSupportsTLS: on x86-64 ELF the local-exec and initial-exec models (the only
        // ones a non-PIC TargetMachine picks: getTLSModel) can use %fs in an address
        if is_inst(ai) && inst_iid(ai) == IID_threadlocal_address {
            if x86_pic { cgp_np("addressingModeSupportsTLS with a position-independent TargetMachine"); }
            return cgp_match_addr(f, op(ai, 0), depth), false;
        }
    }
    return false, false;
}

// isPromotionProfitable
fn cgp_is_promotion_profitable(new_cost: i64, old_cost: i64, promoted: i32) -> bool {
    if new_cost > old_cost { return false; }
    if new_cost < old_cost { return true; }
    return cgp_is_promoted_instruction_legal(promoted);
}

// matchAddr
recursive fn cgp_match_addr(f: i64, addr: i32, depth: i64) -> bool {
    let lkg = cgp_tpt_point();
    let k = vals[addr].kind;
    if k == VK_CINT {
        let cv = ci_ap(addr);
        if ap_is_signed_int_n(cv, 64) {
            let a = cgp_mf[f].am.offs;
            let b = ap_sext64(cv);
            let r = (a as! u64) + (b as! u64);
            let ri = r as! i64;
            let ovf = (a >= 0 && b >= 0 && ri < 0) || (a < 0 && b < 0 && ri >= 0);
            if !ovf {
                cgp_mf[f].am.offs = ri;
                if cgp_am_legal(cgp_mf[f].am) { return true; }
                cgp_mf[f].am.offs = cgp_mf[f].am.offs - b;
            }
        }
    } else if is_global(addr) {
        if cgp_mf[f].am.gv < 0 {
            cgp_mf[f].am.gv = addr;
            if cgp_am_legal(cgp_mf[f].am) { return true; }
            cgp_mf[f].am.gv = -1;
        }
    } else if is_inst(addr) {
        let backup = cgp_mf[f].am;
        let old = cgp_ami_len(f);
        let ok, moved = cgp_match_operation_addr(f, addr, iop(addr), depth);
        if ok {
            if moved { return true; }
            if cgp_one_use(addr) || cgp_is_profitable_to_fold(f, addr, backup, cgp_mf[f].am) {
                cgp_ami_push(f, addr);
                return true;
            }
            cgp_mf[f].am = backup;
            cgp_ami_resize(f, old);
            cgp_tpt_rollback(lkg);
        }
    } else if k == VK_CEXPR {
        let ok, moved = cgp_match_operation_addr(f, addr, cexpr_op(addr), depth);
        if ok { return true; }
        cgp_tpt_rollback(lkg);
    } else if k == VK_CNULL {
        return true;
    }
    if !cgp_mf[f].am.has_base {
        cgp_mf[f].am.has_base = true;
        cgp_mf[f].am.base = addr;
        if cgp_am_legal(cgp_mf[f].am) { return true; }
        cgp_mf[f].am.has_base = false;
        cgp_mf[f].am.base = -1;
    }
    if cgp_mf[f].am.scale == 0 {
        cgp_mf[f].am.scale = 1;
        cgp_mf[f].am.scaled = addr;
        if cgp_am_legal(cgp_mf[f].am) { return true; }
        cgp_mf[f].am.scale = 0;
        cgp_mf[f].am.scaled = -1;
    }
    cgp_tpt_rollback(lkg);
    return false;
}

// valueAlreadyLiveAtInst
fn cgp_value_already_live(f: i64, v: i32, k1: i32, k2: i32) -> bool {
    if v < 0 || v == k1 || v == k2 { return true; }
    if !is_inst(v) && !is_arg(v) { return true; }
    if is_inst(v) && iop(v) == OP_ALLOCA && is_static_alloca(v) { return true; }
    // Value::isUsedInBasicBlock(MemoryInst->getParent())
    let bb = inst_parent(cgp_mf[f].mem);
    var u = vals[v].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if is_inst(us) && inst_parent(us) == bb { return true; }
        u = uses[u].next;
    }
    return false;
}

// FindAllMemoryUses: true = a non-foldable use. Uses go to cgp_mu_use / cgp_mu_ty.
var cgp_mu_use: i32[>..<];
var cgp_mu_ty: i32[>..<];
var cgp_mu_considered = hm_new();
var cgp_mu_seen: i64 = 0;
recursive fn cgp_find_all_memory_uses(i: i32) -> bool {
    if hm_has(cgp_mu_considered, i as u64) { return false; }
    hm_put(cgp_mu_considered, i as u64, 1);
    if !cgp_might_be_foldable(i) { return true; }
    var u = vals[i].first_use;
    while u >= 0 {
        let nu = uses[u].next;
        let k = cgp_mu_seen;
        cgp_mu_seen = k + 1;
        if k >= flag_int("cgp-max-address-users-to-scan", 100) { return true; }
        let ui = uses[u].user;
        let opno = (u - vals[ui].ops) as i64;
        let o = iop(ui);
        if o == OP_LOAD { cgp_mu_use.push(u); cgp_mu_ty.push(vals[ui].ty); u = nu; continue; }
        if o == OP_STORE {
            if opno != 1 { return true; }
            cgp_mu_use.push(u); cgp_mu_ty.push(vals[op(ui, 0)].ty); u = nu; continue;
        }
        if o == OP_ATOMICRMW {
            if opno != 0 { return true; }
            cgp_mu_use.push(u); cgp_mu_ty.push(vals[op(ui, 1)].ty); u = nu; continue;
        }
        if o == OP_CMPXCHG {
            if opno != 0 { return true; }
            cgp_mu_use.push(u); cgp_mu_ty.push(vals[op(ui, 1)].ty); u = nu; continue;
        }
        if o == OP_CALL && inst_iid(ui) != 0 {
            // getAddrModeArguments: false on X86
            return true;
        }
        if o == OP_CALL {
            if call_has_fn_attr(ui, AK_Cold) {
                if !should_optimize_for_size_bb(inst_parent(ui), true, true) { u = nu; continue; }
            }
            if vals[cb_callee(ui)].kind != VK_INLINEASM { return true; }
            if !cgp_is_operand_a_memory_operand(ui, i) { return true; }
            u = nu;
            continue;
        }
        if cgp_find_all_memory_uses(ui) { return true; }
        u = nu;
    }
    return false;
}

// isProfitableToFoldIntoAddressingMode
recursive fn cgp_is_profitable_to_fold(f: i64, i: i32, before: CgpAM, after: CgpAM) -> bool {
    if cgp_mf[f].ignore_profit { return true; }
    var base = after.base;
    var scaled = after.scaled;
    if cgp_value_already_live(f, base, before.base, before.scaled) { base = -1; }
    if cgp_value_already_live(f, scaled, before.base, before.scaled) { scaled = -1; }
    if base < 0 && scaled < 0 { return true; }
    cgp_mu_use.clear();
    cgp_mu_ty.clear();
    hm_clear(cgp_mu_considered);
    cgp_mu_seen = 0;
    if cgp_find_all_memory_uses(i) { return false; }
    // the nested matcher (frame 1): IgnoreProfitability, its own AddrModeInsts
    let nmu = cgp_mu_use.len;
    for j in nmu {
        let u = cgp_mu_use[j];
        let address = uses[u].val;
        let ui = uses[u].user;
        cgp_mf[1] = CgpMF { access_ty: cgp_mu_ty[j], as_: ptr_as(vals[address].ty), mem: ui, am: cgp_am_new(), ignore_profit: true };
        cgp_ami1.clear();
        let lkg = cgp_tpt_point();
        cgp_match_addr(1, address, 0);
        cgp_tpt_rollback(lkg);
        var found = false;
        for x in cgp_ami1 { if x == i { found = true; break; } }
        if !found { return false; }
    }
    return true;
}

// AddressingModeMatcher::Match(V, AccessTy, AS, MemoryInst, AddrModeInsts, ...) into frame 0
fn cgp_am_match(v: i32, access_ty: i32, as_: i64, mem: i32) -> CgpAM {
    cgp_mf_init();
    cgp_mf[0] = CgpMF { access_ty: access_ty, as_: as_, mem: mem, am: cgp_am_new(), ignore_profit: false };
    cgp_ami0.clear();
    cgp_match_addr(0, v, 0);
    return cgp_mf[0].am;
}

// ---------------------------------------------------------------------------------------------
// AddressingModeCombiner

var cgp_ams: CgpAM[>..<];          // AddrModes
var cgp_amc_diff: i64 = 0;          // DifferentField
var cgp_amc_all_trivial: bool = true;
var cgp_amc_common_ty: i32 = -1;
var cgp_amc_orig: i32 = -1;
var cgp_amc_common: i32 = -1;       // CommonValue

fn cgp_amc_begin(orig: i32) {
    cgp_ams.clear();
    cgp_amc_diff = AMF_NONE;
    cgp_amc_all_trivial = true;
    cgp_amc_common_ty = -1;
    cgp_amc_orig = orig;
    cgp_amc_common = -1;
}
// ~AddressingModeCombiner: eraseCommonValueIfDead
fn cgp_amc_end() {
    let c = cgp_amc_common;
    if c >= 0 && !is_dead(c) && vals[c].first_use < 0 && is_inst(c) { inst_erase_from_parent(c); }
    cgp_amc_common = -1;
}

// addNewAddrMode
fn cgp_amc_add(am: CgpAM) -> bool {
    cgp_amc_all_trivial = cgp_amc_all_trivial && cgp_am_is_trivial(am);
    if cgp_ams.len == 0 { cgp_ams.push(am); return true; }
    let this_diff = cgp_am_compare(cgp_ams[0], am);
    if cgp_amc_diff == AMF_NONE { cgp_amc_diff = this_diff; }
    else if cgp_amc_diff != this_diff { cgp_amc_diff = AMF_MULTIPLE; }
    var can = cgp_amc_diff != AMF_MULTIPLE;
    can = can && cgp_amc_diff != AMF_SCALE;
    can = can && (cgp_amc_diff != AMF_BASE_OFFS || am.scaled < 0);
    can = can && (cgp_amc_diff != AMF_BASE_GV || !am.has_base);
    if can { cgp_ams.push(am); } else { cgp_ams.clear(); }
    return can;
}

// GetFieldAsValue
fn cgp_am_field_value(a: CgpAM, field: i64, intptr: i32) -> i32 {
    if field == AMF_BASE_REG { return a.base; }
    if field == AMF_BASE_GV { return a.gv; }
    if field == AMF_SCALED_REG { return a.scaled; }
    if field == AMF_BASE_OFFS { return c_int(intptr, a.offs); }
    return -1;
}

// combineAddrModes
fn cgp_amc_combine() -> bool {
    if cgp_ams.len == 0 { return false; }
    if cgp_ams.len == 1 || cgp_amc_diff == AMF_NONE { return true; }
    if cgp_amc_all_trivial { return false; }
    // addrModeCombiningAllowed (every -addr-sink-combine-* defaults to true)
    if flag_bool("disable-complex-addr-modes", false) { return false; }
    let d = cgp_amc_diff;
    if !(d == AMF_BASE_REG || d == AMF_BASE_GV || d == AMF_BASE_OFFS || d == AMF_SCALED_REG) { return false; }
    // initializeMap: Map lives in cgp_amc_map (original value -> field value)
    hm_clear(cgp_amc_map);
    var nulls: i32[>..<] = [];
    let intptr = sr_dl_intptr_type(vals[cgp_ams[0].orig].ty);
    for a in cgp_ams {
        let dv = cgp_am_field_value(a, d, intptr);
        if dv >= 0 {
            let t = vals[dv].ty;
            if cgp_amc_common_ty >= 0 && cgp_amc_common_ty != t { return false; }
            cgp_amc_common_ty = t;
            hm_put(cgp_amc_map, a.orig as u64, dv as i64);
        } else {
            nulls.push(a.orig);
        }
    }
    for v in nulls { hm_put(cgp_amc_map, v as u64, c_null(cgp_amc_common_ty) as i64); }
    cgp_amc_common = cgp_amc_find_common();
    if cgp_amc_common >= 0 { cgp_am_set_combined_field(d, cgp_amc_common); }
    return cgp_amc_common >= 0;
}

// SetCombinedField on AddrModes[0]
fn cgp_am_set_combined_field(field: i64, v: i32) {
    var a = cgp_ams[0];
    if field == AMF_BASE_REG { a.base = v; }
    else if field == AMF_BASE_GV { a.base = v; a.gv = -1; }
    else if field == AMF_SCALED_REG {
        a.scaled = v;
        if a.scale == 0 {
            for x in cgp_ams { if x.scale != 0 { a.scale = x.scale; break; } }
        }
    } else if field == AMF_BASE_OFFS {
        a.scaled = v;
        a.scale = 1;
        a.offs = 0;
    }
    cgp_ams[0] = a;
}

var cgp_amc_map = hm_new();
// SimplificationTracker: Storage, AllPhiNodes (a PhiNodeSet: insertion order, erasure in place), AllSelectNodes
var cgp_st_storage = hm_new();
var cgp_st_phis: i32[>..<];
var cgp_st_phi_live = hm_new();     // phi -> index in cgp_st_phis while it is in the set
var cgp_st_phi_first: i64 = 0;
var cgp_st_selects: i32[>..<];

fn cgp_st_get(v0: i32) -> i32 {
    var v = v0;
    while hm_has(cgp_st_storage, v as u64) { v = hm_get(cgp_st_storage, v as u64, -1) as i32; }
    return v;
}
fn cgp_st_phi_insert(p: i32) {
    if hm_has(cgp_st_phi_live, p as u64) { return; }
    hm_put(cgp_st_phi_live, p as u64, cgp_st_phis.len);
    cgp_st_phis.push(p);
}
fn cgp_st_phi_erase(p: i32) {
    if !hm_has(cgp_st_phi_live, p as u64) { return; }
    hm_del(cgp_st_phi_live, p as u64);
}
fn cgp_st_phi_count(p: i32) -> bool { hm_has(cgp_st_phi_live, p as u64) }
fn cgp_st_phi_size() -> i64 { cgp_st_phi_live.n }
// PhiNodeSet::begin
fn cgp_st_phi_first_valid() -> i32 {
    var k = cgp_st_phi_first;
    while k < cgp_st_phis.len {
        let p = cgp_st_phis[k];
        if hm_has(cgp_st_phi_live, p as u64) && hm_get(cgp_st_phi_live, p as u64, -1) == k { break; }
        k++;
    }
    cgp_st_phi_first = k;
    return if k < cgp_st_phis.len { cgp_st_phis[k] } else { -1 };
}
// ReplacePhi(From, To)
fn cgp_st_replace_phi(from0: i32, to0: i32) {
    var from = from0;
    var to = to0;
    var old = cgp_st_get(from);
    while old != from {
        from = to;
        to = if is_phi(old) { old } else { -1 };
        old = cgp_st_get(from);
    }
    hm_put(cgp_st_storage, from as u64, to as i64);
    rauw(from, to);
    cgp_st_phi_erase(from);
    inst_erase_from_parent(from);
}
// destroyNewNodes(CommonType)
fn cgp_st_destroy(ty: i32) {
    let dummy = c_poison(ty);
    for k in cgp_st_phis.len {
        let p = cgp_st_phis[k];
        if hm_has(cgp_st_phi_live, p as u64) && hm_get(cgp_st_phi_live, p as u64, -1) == k {
            rauw(p, dummy);
            inst_erase_from_parent(p);
        }
    }
    cgp_st_phis.clear();
    hm_clear(cgp_st_phi_live);
    cgp_st_phi_first = 0;
    for s in cgp_st_selects { rauw(s, dummy); inst_erase_from_parent(s); }
    cgp_st_selects.clear();
}

// findCommon(Map)
fn cgp_amc_find_common() -> i32 {
    hm_clear(cgp_st_storage);
    cgp_st_phis.clear();
    hm_clear(cgp_st_phi_live);
    cgp_st_phi_first = 0;
    cgp_st_selects.clear();
    var order: i32[>..<] = [];
    // InsertPlaceholders
    let dummy = c_poison(cgp_amc_common_ty);
    var wl: i32[>..<] = [];
    wl.push(cgp_amc_orig);
    while wl.len > 0 {
        let cur = wl.pop();
        if hm_has(cgp_amc_map, cur as u64) { continue; }
        order.push(cur);
        if iop(cur) == OP_SELECT {
            let s = create_inst(OP_SELECT, vals[dummy].ty, [op(cur, 0), dummy, dummy]);
            inst_insert_before(s, cur);
            set_name_from(s, cur);
            ic::inst_copy_metadata(s, cur);
            hm_put(cgp_amc_map, cur as u64, s as i64);
            cgp_st_selects.push(s);
            wl.push(op(cur, 1));
            wl.push(op(cur, 2));
        } else {
            let p = new_inst(OP_PHI, cgp_amc_common_ty, nops(cur));
            vals[p].nops = 0;
            inst_insert_before(p, cur);
            set_name(p, "sunk_phi");
            hm_put(cgp_amc_map, cur as u64, p as i64);
            cgp_st_phi_insert(p);
            for k in nops(cur) { wl.push(op(cur, k)); }
        }
    }
    // FillPlaceholders
    while order.len > 0 {
        let cur = order.pop();
        let v = hm_get(cgp_amc_map, cur as u64, -1) as i32;
        if iop(v) == OP_SELECT {
            set_op(v, 1, cgp_st_get(hm_get(cgp_amc_map, op(cur, 1) as u64, -1) as i32));
            set_op(v, 2, cgp_st_get(hm_get(cgp_amc_map, op(cur, 2) as u64, -1) as i32));
        } else {
            var ps: i32[>..<] = [];
            cu_preds(inst_parent(v), ps);
            for b in ps {
                let pv = phi_value_for_block(cur, b);
                phi_add_incoming(v, cgp_st_get(hm_get(cgp_amc_map, pv as u64, -1) as i32), b);
            }
        }
    }
    if !flag_bool("addr-sink-new-select", true) && cgp_st_selects.len > 0 {
        cgp_st_destroy(cgp_amc_common_ty);
        return -1;
    }
    // MatchPhiSet with AllowNewPhiNodes = -addr-sink-new-phis
    if !cgp_match_phi_set(flag_bool("addr-sink-new-phis", false)) {
        cgp_st_destroy(cgp_amc_common_ty);
        return -1;
    }
    return cgp_st_get(hm_get(cgp_amc_map, cgp_amc_orig as u64, -1) as i32);
}

// MatchPhiNode(PHI, Candidate, Matcher, PhiNodesToMatch): Matcher pairs in cgp_mp_a / cgp_mp_b (a SetVector)
var cgp_mp_a: i32[>..<];
var cgp_mp_b: i32[>..<];
fn cgp_mp_has(a: i32, b: i32) -> bool {
    for k in cgp_mp_a.len { if cgp_mp_a[k] == a && cgp_mp_b[k] == b { return true; } }
    return false;
}
fn cgp_mp_insert(a: i32, b: i32) { if !cgp_mp_has(a, b) { cgp_mp_a.push(a); cgp_mp_b.push(b); } }
fn cgp_match_phi_node(phi: i32, cand: i32) -> bool {
    var wa: i32[>..<] = [];
    var wb: i32[>..<] = [];
    cgp_mp_insert(phi, cand);
    var matched: i32[>..<] = [];
    matched.push(phi);
    wa.push(phi); wb.push(cand);
    var va: i32[>..<] = [];
    var vb: i32[>..<] = [];
    while wa.len > 0 {
        let x = wa.pop();
        let y = wb.pop();
        var seen = false;
        for k in va.len { if va[k] == x && vb[k] == y { seen = true; break; } }
        if seen { continue; }
        va.push(x); vb.push(y);
        for k in nops(x) {
            let b = phi_block(x, k);
            let fv = phi_value_for_block(x, b);
            let sv = phi_value_for_block(y, b);
            if fv == sv { continue; }
            if !is_phi(fv) || !is_phi(sv) || !cgp_st_phi_count(fv) || inst_parent(fv) != inst_parent(sv) { return false; }
            if cgp_mp_has(fv, sv) { continue; }
            if cgp_pos(matched, fv) < 0 { matched.push(fv); cgp_mp_insert(fv, sv); }
            wa.push(fv); wb.push(sv);
        }
    }
    return true;
}
// MatchPhiSet(ST, AllowNewPhiNodes, PhiNotMatchedCount)
fn cgp_match_phi_set(allow_new: bool) -> bool {
    cgp_mp_a.clear();
    cgp_mp_b.clear();
    var will_not: i32[>..<] = [];
    while cgp_st_phi_size() > 0 {
        let phi = cgp_st_phi_first_valid();
        will_not.clear();
        will_not.push(phi);
        var is_matched = false;
        var p = block_first(inst_parent(phi));
        while p >= 0 && iop(p) == OP_PHI {
            let np = inst_next(p);
            if cgp_st_phi_count(p) { p = np; continue; }
            is_matched = cgp_match_phi_node(phi, p);
            if is_matched { break; }
            for a in cgp_mp_a { if cgp_pos(will_not, a) < 0 { will_not.push(a); } }
            cgp_mp_a.clear();
            cgp_mp_b.clear();
            p = np;
        }
        if is_matched {
            for k in cgp_mp_a.len { cgp_st_replace_phi(cgp_mp_a[k], cgp_mp_b[k]); }
            cgp_mp_a.clear();
            cgp_mp_b.clear();
            continue;
        }
        if !allow_new { return false; }
        for w in will_not { cgp_st_phi_erase(w); }
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// optimizeMemoryInst

// findInsertPos(Addr, MemoryInst, SunkAddr)
fn cgp_find_insert_pos(addr: i32, mem: i32, sunk: i32) -> i32 {
    if cgp_one_use(addr) { return mem; }
    if sunk >= 0 && is_inst(sunk) { return inst_next(sunk); }
    var earliest = mem;
    var u = vals[addr].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if is_inst(us) && inst_parent(us) == inst_parent(mem) {
            let id = inst_iid(us);
            if iop(us) != OP_PHI && id != IID_pseudoprobe && id != IID_dbg_value && id != IID_dbg_declare && id != IID_dbg_label && id != IID_dbg_assign {
                if comes_before(us, earliest) { earliest = us; }
            }
        }
        u = uses[u].next;
    }
    return earliest;
}

fn cgp_irb_pointer_cast(v: i32, t: i32, name: const u8[:]) -> i32 {
    if vals[v].ty == t { return v; }
    let o = if ptr_as(vals[v].ty) != ptr_as(t) { OP_ADDRSPACECAST } else { OP_BITCAST };
    return irb_cast(o, v, t, name, true);
}
fn cgp_irb_int_cast(v: i32, t: i32, signed: bool, name: const u8[:]) -> i32 {
    let a = ty_bits(vals[v].ty);
    let b = ty_bits(t);
    if a == b { return v; }
    let o = if a > b { OP_TRUNC } else if signed { OP_SEXT } else { OP_ZEXT };
    return irb_cast(o, v, t, name, true);
}
fn cgp_irb_ptr_add(p: i32, off: i32, name: const u8[:], inbounds: bool) -> i32 {
    let fl: u8 = if inbounds { GEP_INBOUNDS | GEP_NUSW } else { 0 };
    return irb_gep(T_I8, p, [off], fl, name, true);
}

// IRBuilder::CreateThreadLocalAddress(GV): the call gets align attributes from the global's alignment
fn cgp_irb_threadlocal_address(gv: i32) -> i32 {
    let c = irb_intrinsic_call(IID_threadlocal_address as i64, [vals[gv].ty as i32], [gv], []);
    let al = globs[glob_of(gv)].align as i64;
    if al > 0 {
        let a = attr_int(AK_Alignment, ((1 as i64) << (al - 1)) as u64);
        let l = insts[inst_of(c)].attrs;
        var sets: i32[>..<] = [];
        let n = if l == 0 { 0 } else { alists[l].n as i64 };
        for j in 0..max(n, 3) {
            var s: i32 = 0;
            if j < n { s = alist_runs[alists[l].at + j]; }
            if j == 1 || j == 2 { s = aset_with(s, a); }
            sets.push(s);
        }
        insts[inst_of(c)].attrs = alist_get(sets);
    }
    return c;
}

// optimizeMemoryInst(MemoryInst, Addr, AccessTy, AddrSpace)
fn cgp_optimize_memory_inst(mem: i32, addr: i32, access_ty: i32, as_: i64) -> bool {
    let repl = addr;
    var wl: i32[>..<] = [];
    var visited = hm_new();
    wl.push(addr);
    var phi_or_select = false;
    cgp_amc_begin(addr);
    cgp_acts.clear();
    cgp_act_pool.clear();
    let lkg = cgp_tpt_point();
    var last_ami: i32[>..<] = [];
    while wl.len > 0 {
        let v = wl.pop();
        if hm_has(visited, v as u64) { continue; }
        hm_put(visited, v as u64, 1);
        if is_phi(v) {
            for k in nops(v) { wl.push(op(v, k)); }
            phi_or_select = true;
            continue;
        }
        if is_inst(v) && iop(v) == OP_SELECT {
            wl.push(op(v, 2));
            wl.push(op(v, 1));
            phi_or_select = true;
            continue;
        }
        var am = cgp_am_match(v, access_ty, as_, mem);
        last_ami.clear();
        for x in cgp_ami0 { last_ami.push(x); }
        am.orig = v;
        if !cgp_amc_add(am) { break; }
    }
    if !cgp_amc_combine() {
        cgp_tpt_rollback(lkg);
        cgp_amc_end();
        return false;
    }
    let modified = cgp_tpt_commit();
    var am = cgp_ams[0];
    var nonlocal = false;
    for x in last_ami { if is_inst(x) && inst_parent(x) != inst_parent(mem) { nonlocal = true; break; } }
    if !phi_or_select && !nonlocal { cgp_amc_end(); return modified; }
    // SunkAddrs[Addr]
    var sunk: i32 = -1;
    if hm_has(cgp_sunk, addr as u64) {
        let h = hm_get(cgp_sunk, addr as u64, -1) as i32;
        let sv = wvh_get(h);
        if sv >= 0 && !is_dead(sv) { sunk = sv; }
    }
    let intptr = sr_dl_intptr_type(vals[addr].ty);
    let ipos = cgp_find_insert_pos(addr, mem, sunk);
    if sunk < 0 {
        dtu_get_dt();
        if (am.base >= 0 && !dt_value_dominates_inst(am.base, ipos)) || (am.scaled >= 0 && !dt_value_dominates_inst(am.scaled, ipos)) {
            cgp_amc_end();
            return modified;
        }
    }
    irb_set_prefix("");
    irb_dl = -1;
    irb_set_at(inst_parent(mem), ipos, false);
    if sunk >= 0 {
        if vals[sunk].ty != vals[addr].ty {
            if ptr_as(vals[sunk].ty) != ptr_as(vals[addr].ty) && !dl_is_nonintegral_as(ptr_as(vals[addr].ty)) {
                sunk = irb_cast(OP_PTRTOINT, sunk, intptr, "sunkaddr", true);
                sunk = irb_cast(OP_INTTOPTR, sunk, vals[addr].ty, "sunkaddr", true);
            } else {
                sunk = cgp_irb_pointer_cast(sunk, vals[addr].ty, "");
            }
        }
    } else if flag_bool("addr-sink-using-gep", true) {
        // (AddrSinkUsingGEPs || (!given && SubtargetInfo->addrSinkUsingGEPs())): the flag defaults to true
        // -addr-sink-using-gep (default on): the GEP form
        var rptr: i32 = -1;
        var ridx: i32 = -1;
        if am.base >= 0 && ty_kind(vals[am.base].ty) == TK_PTR { rptr = am.base; am.base = -1; }
        if am.scale != 0 && ty_kind(vals[am.scaled].ty) == TK_PTR {
            if rptr >= 0 || am.scale != 1 { cgp_amc_end(); return modified; }
            rptr = am.scaled;
            am.scale = 0;
        }
        if am.scale != 0 {
            if ty_bits(intptr) > ty_bits(vals[am.scaled].ty) { cgp_amc_end(); return modified; }
        }
        if am.gv >= 0 {
            if rptr >= 0 { cgp_amc_end(); return modified; }
            if globs[glob_of(am.gv)].tls != 0 { rptr = cgp_irb_threadlocal_address(am.gv); } else { rptr = am.gv; }
        }
        if !dl_is_nonintegral_as(ptr_as(vals[addr].ty)) {
            if rptr < 0 && am.base >= 0 {
                rptr = irb_cast(OP_INTTOPTR, am.base, vals[addr].ty, "sunkaddr", true);
                am.base = -1;
            } else if rptr < 0 && am.scale == 1 {
                rptr = irb_cast(OP_INTTOPTR, am.scaled, vals[addr].ty, "sunkaddr", true);
                am.scale = 0;
            }
        }
        if rptr < 0 && am.base < 0 && am.scale == 0 && am.offs == 0 {
            sunk = c_null(vals[addr].ty);
        } else if rptr < 0 {
            cgp_amc_end();
            return modified;
        } else {
            let i8p = ty_ptr(ptr_as(vals[addr].ty));
            if am.base >= 0 {
                var v = am.base;
                if vals[v].ty != intptr { v = cgp_irb_int_cast(v, intptr, true, "sunkaddr"); }
                ridx = v;
            }
            if am.scale != 0 {
                var v = am.scaled;
                if vals[v].ty != intptr { v = irb_cast(OP_TRUNC, v, intptr, "sunkaddr", true); }
                if am.scale != 1 { v = irb_binop(OP_MUL, v, c_int(intptr, am.scale), "sunkaddr", true); }
                if ridx >= 0 { ridx = irb_binop(OP_ADD, ridx, v, "sunkaddr", true); } else { ridx = v; }
            }
            if am.offs != 0 {
                let v = c_int(intptr, am.offs);
                if ridx >= 0 {
                    if vals[rptr].ty != i8p { rptr = cgp_irb_pointer_cast(rptr, i8p, ""); }
                    rptr = cgp_irb_ptr_add(rptr, ridx, "sunkaddr", am.inbounds);
                }
                ridx = v;
            }
            if ridx < 0 {
                if is_inst(rptr) && inst_parent(rptr) != inst_parent(mem) { cgp_amc_end(); return modified; }
                sunk = rptr;
            } else {
                if vals[rptr].ty != i8p { rptr = cgp_irb_pointer_cast(rptr, i8p, ""); }
                sunk = cgp_irb_ptr_add(rptr, ridx, "sunkaddr", am.inbounds);
            }
            if vals[sunk].ty != vals[addr].ty {
                if ptr_as(vals[sunk].ty) != ptr_as(vals[addr].ty) && !dl_is_nonintegral_as(ptr_as(vals[addr].ty)) {
                    sunk = irb_cast(OP_PTRTOINT, sunk, intptr, "sunkaddr", true);
                    sunk = irb_cast(OP_INTTOPTR, sunk, vals[addr].ty, "sunkaddr", true);
                } else {
                    sunk = cgp_irb_pointer_cast(sunk, vals[addr].ty, "");
                }
            }
        }
    } else {
        // -addr-sink-using-gep=false: ptrtoint / integer math / inttoptr
        if dl_is_nonintegral_as(ptr_as(vals[addr].ty)) ||
           (am.base >= 0 && ty_kind(vals[am.base].ty) == TK_PTR && dl_is_nonintegral_as(ptr_as(vals[am.base].ty))) ||
           (am.scale != 0 && ty_kind(vals[am.scaled].ty) == TK_PTR && dl_is_nonintegral_as(ptr_as(vals[am.scaled].ty))) ||
           (am.gv >= 0 && dl_is_nonintegral_as(ptr_as(vals[am.gv].ty))) {
            cgp_amc_end();
            return modified;
        }
        var result: i32 = -1;
        if am.base >= 0 {
            var v = am.base;
            if ty_kind(vals[v].ty) == TK_PTR { v = irb_cast(OP_PTRTOINT, v, intptr, "sunkaddr", true); }
            if vals[v].ty as i32 != intptr { v = cgp_irb_int_cast(v, intptr, true, "sunkaddr"); }
            result = v;
        }
        if am.scale != 0 {
            var v = am.scaled;
            if vals[v].ty as i32 == intptr {
            } else if ty_kind(vals[v].ty) == TK_PTR {
                v = irb_cast(OP_PTRTOINT, v, intptr, "sunkaddr", true);
            } else if ty_bits(intptr) < ty_bits(vals[v].ty) {
                v = irb_cast(OP_TRUNC, v, intptr, "sunkaddr", true);
            } else {
                if result >= 0 && is_inst(result) && result != am.base { inst_erase_from_parent(result); }
                cgp_amc_end();
                return modified;
            }
            if am.scale != 1 { v = irb_binop(OP_MUL, v, c_int(intptr, am.scale), "sunkaddr", true); }
            result = if result >= 0 { irb_binop(OP_ADD, result, v, "sunkaddr", true) } else { v };
        }
        if am.gv >= 0 {
            let gp = if globs[glob_of(am.gv)].tls != 0 { cgp_irb_threadlocal_address(am.gv) } else { am.gv };
            let v = irb_cast(OP_PTRTOINT, gp, intptr, "sunkaddr", true);
            result = if result >= 0 { irb_binop(OP_ADD, result, v, "sunkaddr", true) } else { v };
        }
        if am.offs != 0 {
            let v = c_int(intptr, am.offs);
            result = if result >= 0 { irb_binop(OP_ADD, result, v, "sunkaddr", true) } else { v };
        }
        sunk = if result < 0 { c_null(vals[addr].ty as i32) } else { irb_cast(OP_INTTOPTR, result, vals[addr].ty as i32, "sunkaddr", true) };
    }
    // MemoryInst->replaceUsesOfWith(Repl, SunkAddr)
    for k in nops(mem) { if op(mem, k) == repl { set_op(mem, k, sunk); } }
    hm_put(cgp_sunk, addr as u64, wvh_new(sunk, WVH_WEAK_TRACKING) as i64);
    if vals[repl].first_use < 0 {
        let h = cgp_iter_handle();
        cgp_large_offset_gep_erase(repl);
        cu_recursively_delete_dead(repl);
        cgp_iter_check(h, cgp_cur_bb);
    }
    cgp_amc_end();
    return true;
}
