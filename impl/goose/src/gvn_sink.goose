// GVNSink: port of llvm/lib/Transforms/Scalar/GVNSink.cpp (GVNSinkPass::run, GVNSink::run, sinkBB,
// analyzeInstructionForSinking, analyzeInitialPHIs, sinkLastInstruction, foldPointlessPHINodes,
// shouldAvoidSinkingInstruction, isMemoryInst; ValueTable / InstructionUseExpr; ModelledPHI and
// SinkingInstructionCandidate) with LockstepReverseIterator<false> (llvm/include/llvm/Transforms/Utils/
// LockstepReverseIterator.h).
//
// ValueTable numbers an instruction by the hash of (opcode, type, memory-use order, volatile, shuffle mask, the
// numbers of its users): ExpressionNumbering is keyed by Expression pointer, so only HashNumbering ever matches.
// The users are sorted by pointer before hashing: an instruction whose users have different numbers fails loudly. VNums is a DenseMap<unsigned, unsigned>: a tie for the
// most frequent number fails loudly.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import flags;
import cfgutil;
import loopsimplify;
import simplifycfg;
import scev;
import gvn;
import ic;

var gs_vn: i64[>..];          // ValueNumbering, by value id (0 = none)
var gs_hash = hm_new();       // HashNumbering: interned expression key -> number
var gs_next: i64 = 1;
var gs_stk: i64[>..<];        // lookupOrAdd's users, then their numbers
var gs_reach: bool[>..];      // ReachableBBs, by value id of the block
var gs_rpo: i64[>..];         // RPOTOrder, by value id of the block (0 = none)

fn gs_vn_get(v: i32) -> i64 { if (v as i64) < gs_vn.len { gs_vn[v] } else { 0 } }
fn gs_vn_set(v: i32, n: i64) { while gs_vn.len <= (v as i64) { gs_vn.push(0); } gs_vn[v] = n; }
fn gs_rpo_of(b: i32) -> i64 { if (b as i64) < gs_rpo.len { gs_rpo[b] } else { 0 } }
fn gs_reachable(b: i32) -> bool { (b as i64) < gs_reach.len && gs_reach[b] }

// isMemoryInst
fn gs_is_memory_inst(i: i32) -> bool {
    let o = iop(i);
    if o == OP_LOAD || o == OP_STORE { return true; }
    if (o == OP_INVOKE || o == OP_CALL) && !call_does_not_access_memory(i) { return true; }
    return false;
}

let GS_NONE: i64 = 0xFFFFFFFF;    // ~0U

fn gs_expr_opcode(o: i64) -> bool {
    return o == OP_CALL || o == OP_INVOKE || o == OP_FNEG || o == OP_ADD || o == OP_FADD || o == OP_SUB ||
        o == OP_FSUB || o == OP_MUL || o == OP_FMUL || o == OP_UDIV || o == OP_SDIV || o == OP_FDIV ||
        o == OP_UREM || o == OP_SREM || o == OP_FREM || o == OP_SHL || o == OP_LSHR || o == OP_ASHR ||
        o == OP_AND || o == OP_OR || o == OP_XOR || o == OP_ICMP || o == OP_FCMP || o == OP_TRUNC ||
        o == OP_ZEXT || o == OP_SEXT || o == OP_FPTOUI || o == OP_FPTOSI || o == OP_UITOFP || o == OP_SITOFP ||
        o == OP_FPTRUNC || o == OP_FPEXT || o == OP_PTRTOINT || o == OP_PTRTOADDR || o == OP_INTTOPTR ||
        o == OP_BITCAST || o == OP_ADDRSPACECAST || o == OP_SELECT || o == OP_EXTRACTELEMENT ||
        o == OP_INSERTELEMENT || o == OP_SHUFFLEVECTOR || o == OP_INSERTVALUE || o == OP_GEP;
}

// ValueTable::lookupOrAdd(V)
recursive fn gs_lookup_or_add(v: i32) -> i64 {
    let e0 = gs_vn_get(v);
    if e0 != 0 { return e0; }
    if !is_inst(v) { gs_vn_set(v, gs_next); gs_next += 1; return gs_next - 1; }
    if !gs_reachable(inst_parent(v)) { return GS_NONE; }
    let o = iop(v);
    var is_expr = false;
    var volatile = false;
    if o == OP_LOAD || o == OP_STORE {
        // createMemoryExpr: nothing for an atomic access
        if insts[inst_of(v)].ord == 0 { is_expr = true; volatile = (insts[inst_of(v)].bits & 1) != 0; }
    } else if gs_expr_opcode(o) {
        is_expr = true;
    }
    if !is_expr { gs_vn_set(v, gs_next); gs_next += 1; return gs_next - 1; }
    // the expression key: opcode (<< 8 | predicate for compares), type, memory-use order, volatile, shuffle
    // mask, then the numbers of the users (sorted by user); the users wait on gs_stk during the recursion
    var muo: i64 = GS_NONE;
    if gs_is_memory_inst(v) { muo = gs_memory_use_order(v); }
    let mark = gs_stk.len;
    var u = vals[v].first_use;
    while u >= 0 { gs_stk.push(uses[u].user as i64); u = uses[u].next; }
    let end = gs_stk.len;
    var a = mark + 1;
    while a < end {
        var b = a;
        while b > mark && gs_stk[b - 1] > gs_stk[b] { let t = gs_stk[b]; gs_stk[b] = gs_stk[b - 1]; gs_stk[b - 1] = t; b -= 1; }
        a += 1;
    }
    for k in mark..end { let n = gs_lookup_or_add(gs_stk[k] as i32); gs_stk[k] = n; }
    // the users' pointer order decides the key once their numbers differ
    for k in mark..end {
        if gs_stk[k] != gs_stk[mark] { fatal("GVNSink: an instruction whose users have different value numbers (users sorted by pointer) is not supported"); }
    }
    var opc: i64 = o;
    if o == OP_ICMP || o == OP_FCMP { opc = (o << 8) | inst_pred(v); }
    var key: u8[>..] = [];
    key.append(str(opc, ",", vals[v].ty as i64, ",", muo, ",", if volatile { 1 } else { 0 }, ":"));
    if o == OP_SHUFFLEVECTOR {
        let x = insts[inst_of(v)];
        for k in x.naux as i64 { key.append(str(ints[x.aux + k], ",")); }
    }
    key.push(';');
    for k in mark..end { key.append(str(gs_stk[k], ",")); }
    gs_stk.resize(mark);
    let kid = intern(key) as u64;
    var e = hm_get(gs_hash, kid, 0);
    if e == 0 {
        e = gs_next;
        hm_put(gs_hash, kid, e);
        gs_next += 1;
    }
    gs_vn_set(v, e);
    return e;
}

// getMemoryUseOrder(Inst)
recursive fn gs_memory_use_order(i0: i32) -> i64 {
    var i = inst_next(i0);
    while i >= 0 && !is_terminator(i) {
        if gs_is_memory_inst(i) {
            let o = iop(i);
            var skip = o == OP_LOAD;
            if (o == OP_CALL || o == OP_INVOKE) && call_only_reads_memory(i) { skip = true; }
            if !skip { return gs_lookup_or_add(i); }
        }
        i = inst_next(i);
    }
    return 0;
}

// ---------------------------------------------------------------------------------------------
// ModelledPHI: (values, blocks) runs in pools; a ModelledPHISet is a list of ids (a SetVector)

var mp_at: i64[>..<];
var mp_n: i64[>..<];
var mp_v: i32[>..<];
var mp_b: i32[>..<];

fn mp_new() -> i64 { mp_at.push(mp_v.len); mp_n.push(0); return mp_at.len - 1; }
fn mp_push(m: i64, v: i32, b: i32) { mp_v.push(v); mp_b.push(b); mp_n[m] += 1; }
fn mp_eq(a: i64, b: i64) -> bool {
    if mp_n[a] != mp_n[b] { return false; }
    for k in mp_n[a] {
        if mp_v[mp_at[a] + k] != mp_v[mp_at[b] + k] || mp_b[mp_at[a] + k] != mp_b[mp_at[b] + k] { return false; }
    }
    return true;
}
fn mp_set_find(set: const i64[:], m: i64) -> i64 { for x, k in set { if mp_eq(x, m) { return k as i64; } } return -1; }
fn mp_set_insert(set: i64[>..<]&, m: i64) { if mp_set_find(set, m) < 0 { set.push(m); } }

// ModelledPHI(PN, BlockOrder)
fn mp_from_phi(pn: i32) -> i64 {
    var bs: i32[>..<] = [];
    var vs: i32[>..<] = [];
    for k in nops(pn) { bs.push(phi_block(pn, k)); vs.push(op(pn, k)); }
    var a: i64 = 1;
    while a < bs.len {
        var b = a;
        while b > 0 && gs_rpo_of(bs[b]) < gs_rpo_of(bs[b - 1]) {
            let t = bs[b]; bs[b] = bs[b - 1]; bs[b - 1] = t;
            let t2 = vs[b]; vs[b] = vs[b - 1]; vs[b - 1] = t2;
            b -= 1;
        }
        a += 1;
    }
    let m = mp_new();
    for k in bs.len { mp_push(m, vs[k], bs[k]); }
    return m;
}
// ModelledPHI(Insts, Blocks) / ModelledPHI(Insts, OpNum, Blocks)
fn mp_from_insts(insts_: const i32[:], blocks: const i32[:], opnum: i64) -> i64 {
    let m = mp_new();
    for k in blocks.len {
        let i = insts_[k];
        mp_push(m, if opnum < 0 { i } else { op(i, opnum) }, blocks[k]);
    }
    return m;
}
// restrictToBlocks (a copy)
fn mp_restrict(m: i64, blocks: const i32[:]) -> i64 {
    let r = mp_new();
    for k in mp_n[m] {
        let b = mp_b[mp_at[m] + k];
        var keep = false;
        for x in blocks { if x == b { keep = true; } }
        if keep { mp_push(r, mp_v[mp_at[m] + k], b); }
    }
    return r;
}
fn mp_all_same(m: i64) -> bool { for k in mp_n[m] { if mp_v[mp_at[m] + k] != mp_v[mp_at[m]] { return false; } } return true; }
fn mp_all_same_type(m: i64) -> bool { for k in mp_n[m] { if vals[mp_v[mp_at[m] + k]].ty != vals[mp_v[mp_at[m]]].ty { return false; } } return true; }
fn mp_any_constant(m: i64) -> bool { for k in mp_n[m] { if is_constant(mp_v[mp_at[m] + k]) { return true; } } return false; }

// ---------------------------------------------------------------------------------------------
// sinkBB

var gs_lri_insts: i32[>..<];
var gs_active: i32[>..<];
var gs_lri_fail: bool = false;
var gs_needed: i64[>..<];
var gs_contents: i32[>..<];

fn gs_contains(xs: const i32[:], x: i32) -> bool { for y in xs { if y == x { return true; } } return false; }
fn gs_remove_at(xs: i32[>..<]&, k: i64) {
    var j = k;
    while j + 1 < xs.len { xs[j] = xs[j + 1]; j += 1; }
    xs.resize(xs.len - 1);
}
fn gs_remove(xs: i32[>..<]&, x: i32) {
    var k: i64 = 0;
    while k < xs.len { if xs[k] == x { gs_remove_at(xs, k); return; } k += 1; }
}
fn gs_remove_at64(xs: i64[>..<]&, k: i64) {
    var j = k;
    while j + 1 < xs.len { xs[j] = xs[j + 1]; j += 1; }
    xs.resize(xs.len - 1);
}

fn gs_lri_reset(blocks: const i32[:]) {
    gs_lri_fail = false;
    gs_active.clear();
    for b in blocks { gs_active.push(b); }
    gs_lri_insts.clear();
    for b in blocks {
        let p = inst_prev(block_terminator(b));
        if p < 0 { gs_remove(gs_active, b); continue; }
        gs_lri_insts.push(p);
    }
    if gs_lri_insts.len == 0 { gs_lri_fail = true; }
}
fn gs_lri_dec() {
    if gs_lri_fail { return; }
    var ni: i32[>..<] = [];
    for i in gs_lri_insts {
        let p = inst_prev(i);
        if p < 0 { gs_remove(gs_active, inst_parent(i)); } else { ni.push(p); }
    }
    if ni.len == 0 { gs_lri_fail = true; } else { gs_lri_insts.clear(); for x in ni { gs_lri_insts.push(x); } }
}
fn gs_lri_restrict(blocks: const i32[:]) {
    var k: i64 = 0;
    while k < gs_lri_insts.len {
        let b = inst_parent(gs_lri_insts[k]);
        if !gs_contains(blocks, b) { gs_remove(gs_active, b); gs_remove_at(gs_lri_insts, k); } else { k += 1; }
    }
}

fn gs_rebuild_contents() {
    gs_contents.clear();
    for m in gs_needed { for k in mp_n[m] { let v = mp_v[mp_at[m] + k]; if !gs_contains(gs_contents, v) { gs_contents.push(v); } } }
}

// analyzeInstructionForSinking: (ok, NumInstructions, NumBlocks, NumPHIs, blocks run in gs_cand_blocks)
var gs_inst_num: i64 = 0;
var gs_mem_num: i64 = 0;
var gs_cand_blocks: i32[>..<];

fn gs_analyze() -> bool {
    var ins: i32[>..<] = [];
    for i in gs_lri_insts { ins.push(i); }
    var vn_keys: i64[>..<] = [];
    var vn_cnt: i64[>..<] = [];
    for i in ins {
        let n = gs_lookup_or_add(i);
        if n == GS_NONE { return false; }
        var f: i64 = -1;
        for x, k in vn_keys { if x == n { f = k as i64; } }
        if f < 0 { vn_keys.push(n); vn_cnt.push(1); } else { vn_cnt[f] += 1; }
    }
    var best: i64 = 0;
    for k in vn_keys.len { if vn_cnt[k] > vn_cnt[best] { best = k as i64; } }
    if vn_cnt[best] == 1 { return false; }
    for k in vn_keys.len {
        if k as i64 != best && vn_cnt[k] == vn_cnt[best] { fatal("GVNSink: a tie for the most frequent value number (DenseMap order) is not supported"); }
    }
    let to_sink = vn_keys[best];
    let initial = gs_active.len;
    var newi: i32[>..<] = [];
    for i in ins {
        if gs_vn_get(i) != to_sink { gs_remove(gs_active, inst_parent(i)); } else { newi.push(i); }
    }
    for i in newi {
        let o = iop(i);
        if o == OP_PHI || inst_is_eh_pad(i) || o == OP_ALLOCA || vals[i].ty == T_TOKEN { return false; }
    }
    var recompute = false;
    if gs_active.len != initial {
        var nn: i64[>..<] = [];
        for p in gs_needed { mp_set_insert(nn, mp_restrict(p, gs_active)); }
        gs_needed.clear();
        for p in nn { gs_needed.push(p); }
        var ab: i32[>..<] = [];
        for b in gs_active { ab.push(b); }
        gs_lri_restrict(ab);
        recompute = true;
    }
    let np = mp_from_insts(newi, gs_active, -1);
    let f = mp_set_find(gs_needed, np);
    if f >= 0 { gs_remove_at64(gs_needed, f); recompute = true; }
    if recompute { gs_rebuild_contents(); }
    for k in mp_n[np] { if gs_contains(gs_contents, mp_v[mp_at[np] + k]) { return false; } }
    let i0 = newi[0];
    for i in newi { if !cu_same_operation_as(i0, i, 0) { return false; } }
    let e = nops(i0);
    for opn in e {
        let phi = mp_from_insts(newi, gs_active, opn);
        if mp_all_same(phi) { continue; }
        if !cu_can_replace_operand_with_variable(i0, opn) { return false; }
        if mp_set_find(gs_needed, phi) >= 0 { continue; }
        if !mp_all_same_type(phi) { return false; }
        if (iop(i0) == OP_CALL || iop(i0) == OP_INVOKE) && opn == e - 1 && mp_any_constant(phi) { return false; }
        gs_needed.push(phi);
        for k in mp_n[phi] { let v = mp_v[mp_at[phi] + k]; if !gs_contains(gs_contents, v) { gs_contents.push(v); } }
    }
    if gs_is_memory_inst(newi[0]) { gs_mem_num += 1; }
    gs_inst_num += 1;
    gs_cand_blocks.clear();
    for b in gs_active { gs_cand_blocks.push(b); }
    return true;
}

// calculateCost(NumOrigPHIs, NumOrigBlocks) in unsigned 32-bit arithmetic, then int
fn gs_cost(ninst: i64, nblocks: i64, nphis: i64, norig_phis: i64, norig_blocks: i64) -> i64 {
    let m: u64 = 0xFFFFFFFF;
    let extra = ((nphis - norig_phis) as! u64) & m;
    let split: u64 = if norig_blocks > nblocks { 2 } else { 0 };
    let c = ((((ninst as! u64) * (((nblocks - 1) as! u64) & m)) & m) - ((extra * extra) & m) - split) & m;
    return (c as u32) as! i32 as i64;
}

fn gs_sink_bb(bb_end: i32) -> i64 {
    var preds: i32[>..<] = [];
    var bail = false;
    each_pred(bb_end) { b =>
        if !bail {
            if gs_rpo_of(b) == 0 { bail = true; }
            else {
                let o = iop(block_terminator(b));
                if o == OP_BR || o == OP_CONDBR || o == OP_SWITCH { preds.push(b); } else { bail = true; }
            }
        }
    };
    if bail || preds.len < 2 { return 0; }
    var a: i64 = 1;
    while a < preds.len {
        var b = a;
        while b > 0 && gs_rpo_of(preds[b]) < gs_rpo_of(preds[b - 1]) { let t = preds[b]; preds[b] = preds[b - 1]; preds[b - 1] = t; b -= 1; }
        a += 1;
    }
    let norig = preds.len;
    var k: i64 = 0;
    while k < preds.len { if block_nsucc(preds[k]) != 1 { gs_remove_at(preds, k); } else { k += 1; } }
    gs_lri_reset(preds);
    gs_inst_num = 0;
    gs_mem_num = 0;
    gs_needed.clear();
    gs_contents.clear();
    // analyzeInitialPHIs
    var p = block_first(bb_end);
    while p >= 0 && iop(p) == OP_PHI {
        let m = mp_from_phi(p);
        mp_set_insert(gs_needed, m);
        for j in mp_n[m] { let v = mp_v[mp_at[m] + j]; if !gs_contains(gs_contents, v) { gs_contents.push(v); } }
        p = inst_next(p);
    }
    let norig_phis = gs_needed.len;
    var c_cost: i64[>..<] = [];
    var c_ninst: i64[>..<] = [];
    var c_bat: i64[>..<] = [];
    var c_bn: i64[>..<] = [];
    var c_blocks: i32[>..<] = [];
    while !gs_lri_fail {
        if !gs_analyze() { break; }
        c_cost.push(gs_cost(gs_inst_num, gs_cand_blocks.len, gs_needed.len, norig_phis, preds.len));
        c_ninst.push(gs_inst_num);
        c_bat.push(c_blocks.len);
        c_bn.push(gs_cand_blocks.len);
        for b in gs_cand_blocks { c_blocks.push(b); }
        gs_lri_dec();
    }
    if c_cost.len == 0 { return 0; }
    // stable_sort by Cost descending: the first of the highest cost
    var best: i64 = 0;
    for j in c_cost.len { if c_cost[j] > c_cost[best] { best = j as i64; } }
    if c_cost[best] <= 0 { return 0; }
    var blocks: i32[>..<] = [];
    for j in c_bn[best] { blocks.push(c_blocks[c_bat[best] + j]); }
    var insert_bb = bb_end;
    if blocks.len < norig {
        insert_bb = split_block_predecessors(bb_end, blocks, ".gvnsink.split", false, false, false);
        if insert_bb < 0 { return 0; }
    }
    for j in c_ninst[best] { gs_sink_last_instruction(blocks, insert_bb); }
    return c_ninst[best];
}

// sinkLastInstruction(Blocks, BBEnd)
fn gs_sink_last_instruction(blocks: const i32[:], bb_end: i32) {
    var ins: i32[>..<] = [];
    for b in blocks { ins.push(inst_prev(block_terminator(b))); }
    let i0 = ins[0];
    var newops: i32[>..<] = [];
    for o in nops(i0) {
        var need = false;
        for i in ins { if op(i, o) != op(i0, o) { need = true; } }
        if !need { newops.push(op(i0, o)); continue; }
        let v = op(i0, o);
        if vals[v].ty == T_TOKEN { fatal("internal: GVNSink: can't PHI tokens"); }
        let pn = new_inst(OP_PHI, vals[v].ty, ins.len);
        vals[pn].nops = 0;
        inst_insert_before_head(pn, block_first(bb_end));
        var nm: u8[>..] = [];
        nm.append(val_name(v));
        nm.append(".sink");
        set_name(pn, nm);
        for i in ins { phi_add_incoming(pn, op(i, o), inst_parent(i)); }
        newops.push(pn);
    }
    for o in nops(i0) { set_op(i0, o, newops[o]); }
    inst_move_before_head(i0, ic::first_insertion_pt(bb_end));
    for i in ins { if i != i0 { combine_metadata_for_cse(i0, i, true); and_ir_flags(i0, i); } }
    for i in ins {
        if i != i0 {
            rauw(i, i0);
            apply_merged_location(i0, inst_get_md(i0, MDK_DBG), inst_get_md(i, MDK_DBG));
        }
    }
    // foldPointlessPHINodes(BBEnd)
    var p = block_first(bb_end);
    while p >= 0 && iop(p) == OP_PHI {
        let next = inst_next(p);
        var all = true;
        for k in nops(p) { if op(p, k) != op(p, 0) { all = false; } }
        if all {
            if op(p, 0) != p { rauw(p, op(p, 0)); } else { rauw(p, c_poison(vals[p].ty)); }
            inst_erase_from_parent(p);
        }
        p = next;
    }
    for i in ins { if i != i0 { inst_erase_from_parent(i); } }
}

fn gvn_sink_run(fv: i32) -> u32 {
    // GVNSink::run: the RPOT, the reachable blocks, RPOTOrder
    gs_vn.clear();
    hm_clear(gs_hash);
    gs_next = 1;
    gs_reach.clear();
    gs_rpo.clear();
    var rpo: i32[>..<] = [];
    gvn_rpo(fv, rpo);
    for b in rpo { while gs_reach.len <= (b as i64) { gs_reach.push(false); } gs_reach[b] = true; }
    var ord: i64 = 0;
    fn set_rpo(b: i32, n: i64) { while gs_rpo.len <= (b as i64) { gs_rpo.push(0); } gs_rpo[b] = n; }
    ord += 1;
    set_rpo(rpo[0], ord);
    for b in rpo { if pred_count(b) > 0 { ord += 1; set_rpo(b, ord); } }
    var sunk: i64 = 0;
    for b in rpo { sunk += gs_sink_bb(b); }
    if sunk == 0 { return PA_ALL; }
    return PA_NONE;
}
