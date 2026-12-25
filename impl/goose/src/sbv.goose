// SandboxVectorizer infrastructure: the parts of SandboxIR the vectorizer uses, and its analyses. Ports of
//   llvm/lib/SandboxIR/Context.cpp         registerValue, the create / erase / move / set-use callbacks
//   llvm/lib/SandboxIR/Tracker.cpp         UseSet, EraseFromParent, MoveInstr, CreateAndInsertInst; save / accept / revert
//   llvm/lib/SandboxIR/Instruction.cpp     the create() functions on the Context's IRBuilder<ConstantFolder>,
//                                          eraseFromParent, moveBefore
//   llvm/lib/SandboxIR/Value.cpp, User.cpp replaceAllUsesWith, setOperand (llvm/lib/SandboxIR/User.cpp)
//   llvm/lib/SandboxIR/Region.cpp          !sandboxvec / !sandboxaux metadata
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/RegionWithScore.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/DependencyGraph.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Scheduler.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Interval.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/SeedCollector.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/VecUtils.cpp
// The passes are in sbv_pass.goose.
//
// SandboxIR values are the IR values themselves (the Context's map is the identity); an erased instruction that the
// tracker may bring back is unlinked and keeps its id until accept() deletes it. Callbacks are not a registry: the
// listeners that can exist (live regions, the seed collector, one dependency graph and its scheduler) are flags,
// called in the order LLVM registers them.
import std;
import ir;
import irutil;
import instinfo;
import flags;
import datalayout;
import apint;
import constfold;
import cfold;
import pm;
import vt;
import memloc;
import aa;
import scev;
import tti;
import tti_x86_vec;
import dinfo;
import laa;
import ic_common;

fn sbv_unported(what: const u8[:]) { fatal(str("SandboxVectorizer: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// Instruction::comesBefore: positions per block, renumbered when the block changed (an epoch per block)

var sbv_ord_pos: i64[>..<];
var sbv_ord_ep: i64[>..<];
var sbv_bb_ep = hm_new();
var sbv_ep_ctr: i64 = 1;
fn sbv_touch(bb: i32) { hm_put(sbv_bb_ep, bb as u64, sbv_ep_ctr); sbv_ep_ctr++; }
fn sbv_pos(i: i32) -> i64 {
    let bb = inst_parent(i);
    var e = hm_get(sbv_bb_ep, bb as u64, 0);
    if e == 0 { sbv_touch(bb); e = sbv_ep_ctr - 1; }
    while sbv_ord_pos.len < vals.len { sbv_ord_pos.push(0); sbv_ord_ep.push(0); }
    if sbv_ord_ep[i] != e {
        var k: i64 = 0;
        var x = block_first(bb);
        while x >= 0 { sbv_ord_pos[x] = k; sbv_ord_ep[x] = e; k++; x = inst_next(x); }
    }
    return sbv_ord_pos[i];
}
fn sbv_before(a: i32, b: i32) -> bool { sbv_pos(a) < sbv_pos(b) }

// ---------------------------------------------------------------------------------------------
// Tracker

let SBT_DISABLED: i64 = 0;
let SBT_RECORD: i64 = 1;
let SBT_REVERTING: i64 = 2;
let SBC_USE_SET: i64 = 0;    // a = use, b = original value
let SBC_ERASE: i64 = 1;      // a = instruction, b = next instruction (-1: end of c), c = block, operands in the pool
let SBC_MOVE: i64 = 2;       // a = instruction, b = next instruction (-1: end of c), c = block
let SBC_CREATE: i64 = 3;     // a = instruction

var sbt_state: i64 = 0;
var sbt_k: i64[>..<];
var sbt_a: i32[>..<];
var sbt_b: i32[>..<];
var sbt_c: i32[>..<];
var sbt_ps: i64[>..<];
var sbt_pn: i64[>..<];
var sbt_pool: i32[>..<];
var sbt_snaps: i64[>..<];
fn sbt_tracking() -> bool { sbt_state == SBT_RECORD }
fn sbt_push(k: i64, a: i32, b: i32, c: i32, ps: i64, pn: i64) {
    sbt_k.push(k); sbt_a.push(a); sbt_b.push(b); sbt_c.push(c); sbt_ps.push(ps); sbt_pn.push(pn);
}
fn sbt_empty() -> bool { sbt_k.len == 0 }
// Tracker::save
fn sbt_save() { sbt_state = SBT_RECORD; sbt_snaps.push(sbt_k.len); }
// Tracker::revert(RevertAll)
fn sbt_revert(all: bool) {
    sbt_state = SBT_REVERTING;
    let until = if all { 0 } else { sbt_snaps[sbt_snaps.len - 1] };
    var k = sbt_k.len;
    while k > until {
        k--;
        sbt_revert_change(k);
    }
    sbt_k.resize(until, 0); sbt_a.resize(until, 0); sbt_b.resize(until, 0); sbt_c.resize(until, 0);
    sbt_ps.resize(until, 0); sbt_pn.resize(until, 0);
    if all { sbt_snaps.clear(); } else { sbt_snaps.pop(); }
    sbt_state = if sbt_snaps.len == 0 { SBT_DISABLED } else { SBT_RECORD };
}
// Tracker::accept(AcceptAll)
fn sbt_accept(all: bool) {
    if !all && sbt_snaps.len > 1 { sbt_snaps.pop(); return; }
    sbt_state = SBT_DISABLED;
    for k in sbt_k.len {
        if sbt_k[k] == SBC_ERASE {
            // EraseFromParent::accept: deleteValue
            let i = sbt_a[k];
            if i < val_vam.len && val_vam[i] >= 0 { vam_handle_deletion(i); }
            val_set_dead(i);
        }
    }
    sbt_k.clear(); sbt_a.clear(); sbt_b.clear(); sbt_c.clear(); sbt_ps.clear(); sbt_pn.clear(); sbt_pool.clear();
    sbt_snaps.clear();
}
fn sbt_revert_change(k: i64) {
    let o = sbt_k[k];
    let a = sbt_a[k];
    if o == SBC_USE_SET {
        // UseSet::revert: Use::set(OrigV) (no set-use callbacks)
        use_set(a, sbt_b[k]);
        let u = uses[a].user;
        if is_inst(u) && inst_parent(u) >= 0 { sbv_touch(inst_parent(u)); }
    } else if o == SBC_ERASE {
        // EraseFromParent::revert: back before the next instruction (or at the end), operands set again, the
        // name reinserted into the symbol table, registered (create callbacks)
        let bb = sbt_c[k];
        inst_insert_at(a, bb, sbt_b[k], false);
        sbv_touch(bb);
        ic::ic_register_name(a);
        for x in sbt_pn[k] { set_op(a, x, sbt_pool[sbt_ps[k] + x]); }
        sbv_register(a);
    } else if o == SBC_MOVE {
        // MoveInstr::revert: MovedI->moveBefore(NextI) / moveBefore(*BB, BB->end())
        sbv_move_before(a, sbt_c[k], sbt_b[k]);
    } else if o == SBC_CREATE {
        // CreateAndInsertInst::revert: NewI->eraseFromParent()
        sbv_erase(a);
    }
}

// ---------------------------------------------------------------------------------------------
// Callbacks (Context::run*Callbacks), in registration order: the seed collector, then the live regions, then the
// dependency graph, then its scheduler

var sbv_sc_live: bool = false;
var sbv_dag_live: bool = false;
var sbv_sched_live: bool = false;
var sbr_live: i32[>..<];   // live regions in registration order

fn sbv_run_create_cbs(i: i32) {
    for r in sbr_live { sbr_add_raw(r, i); }
    if sbv_dag_live { dag_notify_create(i); }
    if sbv_sched_live { sch_notify_create(i); }
}
fn sbv_run_erase_cbs(i: i32) {
    if sbv_sc_live { ssc_erase(i); }
    for r in sbr_live { sbr_on_erase(r, i); }
    if sbv_dag_live { dag_notify_erase(i); }
}
fn sbv_run_move_cbs(i: i32, bb: i32, pos: i32) { if sbv_dag_live { dag_notify_move(i, bb, pos); } }
fn sbv_run_set_use_cbs(u: i32, nv: i32) { if sbv_dag_live { dag_notify_set_use(u, nv); } }

// Context::registerValue for an instruction: CreateAndInsertInst, then the create callbacks
fn sbv_register(i: i32) {
    if sbt_tracking() { sbt_push(SBC_CREATE, i, -1, -1, 0, 0); }
    sbv_run_create_cbs(i);
}

// ---------------------------------------------------------------------------------------------
// Instruction / Value / User mutations

// Instruction::eraseFromParent
fn sbv_erase(i: i32) {
    sbv_run_erase_cbs(i);
    let bb = inst_parent(i);
    if sbt_tracking() {
        let nx = inst_next(i);
        let ps = sbt_pool.len;
        let n = nops(i);
        for k in n { sbt_pool.push(op(i, k)); }
        sbt_push(SBC_ERASE, i, nx, bb, ps, n);
        inst_remove_from_parent(i);
        drop_all_refs(i);
    } else {
        inst_erase_from_parent(i);
    }
    sbv_touch(bb);
}
// Instruction::moveBefore(BB, WhereIt); pos = -1 is BB->end()
fn sbv_move_before(i: i32, bb: i32, pos: i32) {
    if inst_parent(i) == bb && inst_next(i) == pos { return; }
    sbv_run_move_cbs(i, bb, pos);
    if sbt_tracking() { sbt_push(SBC_MOVE, i, inst_next(i), inst_parent(i), 0, 0); }
    let ob = inst_parent(i);
    inst_move_impl(i, bb, pos, false, false);
    sbv_touch(ob);
    sbv_touch(bb);
}
// User::setOperand
fn sbv_set_operand(user: i32, k: i64, v: i32) {
    let u = vals[user].ops + k as i32;
    if sbt_tracking() { sbt_push(SBC_USE_SET, u, uses[u].val, -1, 0, 0); }
    sbv_run_set_use_cbs(u, v);
    set_op(user, k, v);
}
// Value::replaceAllUsesWith
fn sbv_rauw(old: i32, nv: i32) {
    var u = vals[old].first_use;
    while u >= 0 {
        sbv_run_set_use_cbs(u, nv);
        if sbt_tracking() { sbt_push(SBC_USE_SET, u, old, -1, 0, 0); }
        u = uses[u].next;
    }
    var t = vals[old].first_use;
    while t >= 0 {
        let us = uses[t].user;
        if is_inst(us) && inst_parent(us) >= 0 { sbv_touch(inst_parent(us)); }
        t = uses[t].next;
    }
    rauw(old, nv);
}
// Value::hasNUses(0) / hasNUsesOrMore(N) over the uses (every user of an instruction is a SandboxIR user)
fn sbv_num_uses(v: i32) -> i64 {
    var n: i64 = 0;
    var u = vals[v].first_use;
    while u >= 0 { n++; u = uses[u].next; }
    return n;
}

// ---------------------------------------------------------------------------------------------
// The Context's IRBuilder<ConstantFolder>: Instruction::setInsertPos(Pos) takes the debug location of the
// instruction at Pos; the builder keeps it afterwards

var sbb_bb: i32 = -1;
var sbb_pos: i32 = -1;
var sbb_dl: i32 = -1;
fn sbb_set(bb: i32, pos: i32) {
    if pos < 0 { sbv_unported("inserting at the end of a block (the builder's stale debug location)"); }
    sbb_bb = bb;
    sbb_pos = pos;
    sbb_dl = inst_get_md(pos, 0);
}
// IRBuilder::Insert(I, Name), then Context::registerValue
fn sbb_insert(iv: i32, name: const u8[:]) -> i32 {
    inst_insert_at(iv, sbb_bb, sbb_pos, false);
    if name.len > 0 && vals[iv].ty as i32 != T_VOID { set_name(iv, name); }
    if sbb_dl >= 0 { inst_set_md(iv, 0, sbb_dl); }
    sbv_touch(sbb_bb);
    sbv_register(iv);
    return iv;
}
// CastInst::create
fn sbv_create_cast(o: i64, ty: i32, v: i32, bb: i32, pos: i32, name: const u8[:]) -> i32 {
    sbb_set(bb, pos);
    if vals[v].ty as i32 == ty { return v; }
    if is_constant(v) { let r = ce_cast(o, v, ty); if r >= 0 { return r; } }
    return sbb_insert(create_inst(o, ty, [v]), name);
}
// CmpInst::create
fn sbv_create_cmp(p: i64, a: i32, b: i32, bb: i32, pos: i32, name: const u8[:]) -> i32 {
    sbb_set(bb, pos);
    if is_constant(a) && is_constant(b) { let r = cf_compare(p, a, b); if r >= 0 { return r; } }
    let o = if p < 32 { OP_FCMP } else { OP_ICMP };
    let i = create_inst(o, cmp_result_ty(vals[a].ty as i32), [a, b]);
    insts[inst_of(i)].pred = p as u8;
    return sbb_insert(i, name);
}
// SelectInst::create
fn sbv_create_select(c: i32, t: i32, f: i32, bb: i32, pos: i32, name: const u8[:]) -> i32 {
    sbb_set(bb, pos);
    if is_constant(c) && is_constant(t) && is_constant(f) { let r = cf_select(c, t, f); if r >= 0 { return r; } }
    return sbb_insert(create_inst(OP_SELECT, vals[t].ty as i32, [c, t, f]), name);
}
// UnaryOperator::createWithCopiedFlags(FNeg, ...)
fn sbv_create_fneg(a: i32, from: i32, bb: i32, pos: i32, name: const u8[:]) -> i32 {
    sbb_set(bb, pos);
    if is_constant(a) { let r = cf_fold_unary(OP_FNEG, a); if r >= 0 { return r; } }
    let i = sbb_insert(create_inst(OP_FNEG, vals[a].ty as i32, [a]), name);
    ic::copy_ir_flags(i, from);
    return i;
}
// BinaryOperator::createWithCopiedFlags
fn sbv_create_binop(o: i64, a: i32, b: i32, from: i32, bb: i32, pos: i32, name: const u8[:]) -> i32 {
    sbb_set(bb, pos);
    if is_constant(a) && is_constant(b) {
        let r = if is_desirable_binop(o) { ce_binop(o, a, b, 0) } else { cf_binop(o, a, b) };
        if r >= 0 { return r; }
    }
    let i = sbb_insert(create_inst(o, vals[a].ty as i32, [a, b]), name);
    ic::copy_ir_flags(i, from);
    return i;
}
fn sbv_align_code(al: i64) -> u8 { if al <= 0 { 0 } else { (log2_exact(al) + 1) as u8 } }
// LoadInst::create(Ty, Ptr, Align, Pos, IsVolatile = false, Ctx, Name)
fn sbv_create_load(ty: i32, p: i32, al: i64, bb: i32, pos: i32, name: const u8[:]) -> i32 {
    sbb_set(bb, pos);
    let l = create_inst(OP_LOAD, ty, [p]);
    insts[inst_of(l)].align = sbv_align_code(al);
    return sbb_insert(l, name);
}
// StoreInst::create(V, Ptr, Align, Pos, IsVolatile = false, Ctx)
fn sbv_create_store(v: i32, p: i32, al: i64, bb: i32, pos: i32) -> i32 {
    sbb_set(bb, pos);
    let s = create_inst(OP_STORE, T_VOID, [v, p]);
    insts[inst_of(s)].align = sbv_align_code(al);
    return sbb_insert(s, "");
}
// InsertElementInst::create
fn sbv_create_insert(vec: i32, elt: i32, idx: i32, bb: i32, pos: i32, name: const u8[:]) -> i32 {
    sbb_set(bb, pos);
    if is_constant(vec) && is_constant(elt) && is_constant(idx) { let f = ce_insertelement(vec, elt, idx); if f >= 0 { return f; } }
    return sbb_insert(create_inst(OP_INSERTELEMENT, vals[vec].ty as i32, [vec, elt, idx]), name);
}
// ExtractElementInst::create
fn sbv_create_extract(vec: i32, idx: i32, bb: i32, pos: i32, name: const u8[:]) -> i32 {
    sbb_set(bb, pos);
    if is_constant(vec) && is_constant(idx) { let f = ce_extractelement(vec, idx); if f >= 0 { return f; } }
    return sbb_insert(create_inst(OP_EXTRACTELEMENT, ty_elem(vals[vec].ty), [vec, idx]), name);
}
// ShuffleVectorInst::create(V1, V2, ArrayRef<int> Mask, ...)
fn sbv_create_shuffle(v1: i32, v2: i32, mask: const i32[:], bb: i32, pos: i32, name: const u8[:]) -> i32 {
    sbb_set(bb, pos);
    if is_constant(v1) && is_constant(v2) { let f = ce_shufflevector(v1, v2, mask); if f >= 0 { return f; } }
    let t = vals[v1].ty as i32;
    let rt = ty_vector(ty_elem(t), mask.len, false);
    let s = create_inst(OP_SHUFFLEVECTOR, rt, [v1, v2]);
    let at = ints.len as i32;
    for m in mask { ints.push(m); }
    insts[inst_of(s)].aux = at;
    insts[inst_of(s)].naux = mask.len as i32;
    return sbb_insert(s, name);
}
// ConstantInt::getSigned(Int32Ty, V) / ConstantInt::get(Int32Ty, V)
fn sbv_i32(v: i64) -> i32 { c_int(T_I32, v) }

// ---------------------------------------------------------------------------------------------
// InstructionCost: TTI_INVALID is the invalid state (it propagates)

fn sbv_cost_add(a: i64, b: i64) -> i64 { if a >= TTI_INVALID || b >= TTI_INVALID { TTI_INVALID } else { a + b } }
fn sbv_cost_sub(a: i64, b: i64) -> i64 { if a >= TTI_INVALID || b >= TTI_INVALID { TTI_INVALID } else { a - b } }
// ScoreBoard::getCost: TTI.getInstructionCost(I, operands, TCK_RecipThroughput)
fn sbv_inst_cost(i: i32) -> i64 {
    let c = tti_instruction_cost(i, TCK_RECIP_THROUGHPUT);
    return if c >= TTI_INVALID { TTI_INVALID } else { c };
}

// ---------------------------------------------------------------------------------------------
// Region / RegionWithScore

var sbr_md: i32[>..<];          // RegionMDN: distinct !{!"sandboxregion"}
var sbr_score: bool[>..<];      // a RegionWithScore
var sbr_before: i64[>..<];
var sbr_after: i64[>..<];
// Insts (a SetVector): entries in insertion order
var rge_r: i32[>..<];
var rge_i: i32[>..<];
var rge_live: bool[>..<];
var rge_map = hm_new();        // (region, instruction) -> live entry
// Aux: entries ordered by their index
var rga_r: i32[>..<];
var rga_i: i32[>..<];
var rga_idx: i64[>..<];
var rga_live: bool[>..<];

fn sbr_key(r: i32, i: i32) -> u64 { ((r as u64) << 32) | (i as u32 as u64) }
fn sbr_kind() -> i32 { md_kind_id("sandboxvec") }
fn sbr_aux_kind() -> i32 { md_kind_id("sandboxaux") }
// Region(Ctx): registers its create / erase callbacks
fn sbr_new(score: bool) -> i32 {
    let r = sbr_md.len as i32;
    sbr_md.push(md_get(MK_TUPLE, -1, [md_string("sandboxregion")], true));
    sbr_score.push(score);
    sbr_before.push(0);
    sbr_after.push(0);
    sbr_live.push(r);
    return r;
}
// ~Region: unregisters the callbacks (the metadata stays)
fn sbr_destroy(r: i32) {
    var w: i64 = 0;
    for k in sbr_live.len { if sbr_live[k] != r { sbr_live[w] = sbr_live[k]; w++; } }
    sbr_live.resize(w, 0);
    for k in rge_r.len { if rge_r[k] == r && rge_live[k] { rge_live[k] = false; hm_del(rge_map, sbr_key(r, rge_i[k])); } }
    for k in rga_r.len { if rga_r[k] == r { rga_live[k] = false; } }
}
fn sbr_contains(r: i32, i: i32) -> bool { hm_has(rge_map, sbr_key(r, i)) }
// Region::addRaw
fn sbr_add_raw(r: i32, i: i32) {
    if !sbr_contains(r, i) {
        hm_put(rge_map, sbr_key(r, i), rge_r.len);
        rge_r.push(r); rge_i.push(i); rge_live.push(true);
    }
    inst_set_md(i, sbr_kind(), sbr_md[r]);
}
// RegionWithScore::add (Region::add for a plain region)
fn sbr_add(r: i32, i: i32) {
    sbr_add_raw(r, i);
    if sbr_score[r] { sbr_after[r] = sbv_cost_add(sbr_after[r], sbv_inst_cost(i)); }
}
// Region::remove
fn sbr_remove(r: i32, i: i32) {
    let e = hm_get(rge_map, sbr_key(r, i), -1);
    if e >= 0 { rge_live[e] = false; hm_del(rge_map, sbr_key(r, i)); }
    inst_set_md(i, sbr_kind(), -1);
}
// the erase callback: remove (with ScoreBoard::remove first for a RegionWithScore), then removeFromAux
fn sbr_on_erase(r: i32, i: i32) {
    if sbr_score[r] {
        let c = sbv_inst_cost(i);
        if sbr_contains(r, i) { sbr_after[r] = sbv_cost_sub(sbr_after[r], c); } else { sbr_before[r] = sbv_cost_add(sbr_before[r], c); }
    }
    sbr_remove(r, i);
    sbr_remove_from_aux(r, i);
}
fn sbr_insts(r: i32, out: i32[>..<]&) {
    out.clear();
    for k in rge_r.len { if rge_r[k] == r && rge_live[k] { out.push(rge_i[k]); } }
}
fn sbr_empty(r: i32) -> bool {
    for k in rge_r.len { if rge_r[k] == r && rge_live[k] { return false; } }
    return true;
}
// Region::setAux(ArrayRef)
fn sbr_set_aux(r: i32, list: const i32[:]) {
    for k in list.len {
        let i = list[k];
        inst_set_md(i, sbr_aux_kind(), md_get(MK_TUPLE, -1, [md_value(c_int(T_I32, k))], false));
        rga_r.push(r); rga_i.push(i); rga_idx.push(k); rga_live.push(true);
        sbr_add_raw(r, i);
    }
}
// Region::setAux(Idx, I) (createRegionsFromMD)
fn sbr_set_aux_at(r: i32, idx: i64, i: i32) {
    for k in rga_r.len { if rga_r[k] == r && rga_live[k] && rga_idx[k] == idx { sbv_unported("two instructions at one aux index"); } }
    rga_r.push(r); rga_i.push(i); rga_idx.push(idx); rga_live.push(true);
    sbr_add_raw(r, i);
}
fn sbr_aux(r: i32, out: i32[>..<]&) {
    out.clear();
    var ks: i64[>..<] = [];
    for k in rga_r.len { if rga_r[k] == r && rga_live[k] { ks.push(k); } }
    // by index (insertion sort: aux vectors are short)
    var a: i64 = 1;
    while a < ks.len {
        let x = ks[a];
        var j = a - 1;
        while j >= 0 && rga_idx[ks[j]] > rga_idx[x] { ks[j + 1] = ks[j]; j--; }
        ks[j + 1] = x;
        a++;
    }
    for k in ks { out.push(rga_i[k]); }
}
// Region::removeFromAux
fn sbr_remove_from_aux(r: i32, i: i32) {
    var best: i64 = -1;
    for k in rga_r.len {
        if rga_r[k] == r && rga_live[k] && rga_i[k] == i && (best < 0 || rga_idx[k] < rga_idx[best]) { best = k; }
    }
    if best < 0 { return; }
    inst_set_md(i, sbr_aux_kind(), -1);
    rga_live[best] = false;
}
// Region::clearAux
fn sbr_clear_aux(r: i32) {
    var l: i32[>..<] = [];
    sbr_aux(r, l);
    for i in l { inst_set_md(i, sbr_aux_kind(), -1); }
    for k in rga_r.len { if rga_r[k] == r { rga_live[k] = false; } }
}

// ---------------------------------------------------------------------------------------------
// Utils / VecUtils

// Utils::getExpectedType: a store's value type, a ret's value type (void without a value), else the type
fn sbv_expected_ty(v: i32) -> i32 {
    if is_inst(v) {
        if iop(v) == OP_STORE { return vals[op(v, 0)].ty as i32; }
        if iop(v) == OP_RET { return if nops(v) > 0 { vals[op(v, 0)].ty as i32 } else { vals[v].ty as i32 }; }
    }
    return vals[v].ty as i32;
}
fn sbv_elem_ty(t: i32) -> i32 { if ty_kind(t) == TK_FVEC { ty_elem(t) } else { t } }
fn sbv_lanes_ty(t: i32) -> i64 {
    if ty_kind(t) == TK_SVEC { sbv_unported("scalable vectors"); }
    return if ty_kind(t) == TK_FVEC { ty_count(t) } else { 1 };
}
fn sbv_lanes(v: i32) -> i64 { sbv_lanes_ty(sbv_expected_ty(v)) }
fn sbv_lanes_of(l: const i32[:]) -> i64 { var n: i64 = 0; for v in l { n += sbv_lanes(v); } return n; }
// VecUtils::getWideType
fn sbv_wide_ty(t: i32, n: i64) -> i32 {
    if ty_kind(t) == TK_FVEC { return ty_vector(ty_elem(t), ty_count(t) * n, false); }
    return ty_vector(t, n, false);
}
// Utils::getNumBits(Instruction / Value)
fn sbv_num_bits(v: i32) -> i64 { dl_size_bits(sbv_expected_ty(v)) }
fn sbv_ptr(i: i32) -> i32 { if iop(i) == OP_LOAD { op(i, 0) } else { op(i, 1) } }
// Utils::getPointerDiffInBytes (a different underlying object gives 0, not None)
fn sbv_ptr_diff(i0: i32, i1: i32) -> bool, i64 {
    let p0 = sbv_ptr(i0);
    let p1 = sbv_ptr(i1);
    if get_underlying_object(p0, 10) != get_underlying_object(p1, 10) { return true, 0; }
    let ok, d = laa_get_pointers_diff(T_I8, p0, T_I8, p1, false, false);
    if !ok { return false, 0; }
    // (std::optional<int>)
    return true, (d as i32) as i64;
}
// Utils::atLowerAddress
fn sbv_at_lower_address(i0: i32, i1: i32) -> bool { let ok, d = sbv_ptr_diff(i0, i1); return ok && d > 0; }
// VecUtils::areConsecutive(I1, I2)
fn sbv_consecutive2(a: i32, b: i32) -> bool {
    let ok, d = sbv_ptr_diff(a, b);
    if !ok { return false; }
    return d == ((sbv_num_bits(a) / 8) as i32) as i64;
}
fn sbv_consecutive(l: const i32[:]) -> bool {
    for k in 1..l.len { if !sbv_consecutive2(l[k - 1], l[k]) { return false; } }
    return true;
}
// VecUtils::getLowest(Instrs) / getHighest
fn sbv_lowest(l: const i32[:]) -> i32 { var x = l[0]; for k in 1..l.len { if sbv_before(x, l[k]) { x = l[k]; } } return x; }
fn sbv_highest(l: const i32[:]) -> i32 { var x = l[0]; for k in 1..l.len { if sbv_before(l[k], x) { x = l[k]; } } return x; }
// VecUtils::getLowest(Vals, BB): the lowest instruction of BB, or -1
fn sbv_lowest_in(l: const i32[:], bb: i32) -> i32 {
    var x: i32 = -1;
    for v in l {
        if !is_inst(v) || inst_parent(v) != bb { continue; }
        if x < 0 || sbv_before(x, v) { x = v; }
    }
    return x;
}
// VecUtils::getLastPHIOrSelf
fn sbv_last_phi_or_self(i0: i32) -> i32 {
    var i = i0;
    var last = i0;
    while i >= 0 && iop(i) == OP_PHI { last = i; i = inst_next(i); }
    return last;
}
// VecUtils::getFloorPowerOf2
fn sbv_floor_pow2(n: i64) -> i64 {
    if n == 0 { return 0; }
    var p: i64 = 1;
    while p * 2 <= n { p *= 2; }
    return p;
}
fn sbv_is_pow2(x: i64) -> bool { x > 0 && (x & (x - 1)) == 0 }

// ---------------------------------------------------------------------------------------------
// SeedCollector: per block, the store (and load) seeds keyed by (underlying object, element type, opcode), in
// bundles of at most -sbvec-seed-bundle-size-limit sorted by address

var ssb_cap: i64 = 32;
var ssb_at: i64[>..<];           // the bundle's slots in ssb_pool / ssb_usedv
var ssb_n: i64[>..<];
var ssb_used_len: i64[>..<];     // UsedLanes.size()
var ssb_used_cnt: i64[>..<];
var ssb_unused_bits: i64[>..<];
var ssb_next: i64[>..<];         // the next bundle of the same key
var ssb_pool: i32[>..<];
var ssb_usedv: bool[>..<];
var sck_ptr: i32[>..<];         // keys (MapVector order) of both containers
var sck_ty: i32[>..<];
var sck_op: i64[>..<];
var sck_store: bool[>..<];
var sck_first: i64[>..<];
var sck_last: i64[>..<];
var ssc_lookup = hm_new();       // SeedLookupMap
fn ssc_clear() {
    ssb_at.clear(); ssb_n.clear(); ssb_used_len.clear(); ssb_used_cnt.clear(); ssb_unused_bits.clear(); ssb_next.clear();
    ssb_pool.clear(); ssb_usedv.clear();
    sck_ptr.clear(); sck_ty.clear(); sck_op.clear(); sck_store.clear(); sck_first.clear(); sck_last.clear();
    hm_clear(ssc_lookup);
}
fn ssb_new(i: i32) -> i64 {
    let b = ssb_at.len;
    ssb_at.push(ssb_pool.len);
    for k in ssb_cap { ssb_pool.push(-1); ssb_usedv.push(false); }
    ssb_n.push(1);
    ssb_pool[ssb_at[b]] = i;
    ssb_used_len.push(0);
    ssb_used_cnt.push(0);
    ssb_unused_bits.push(sbv_num_bits(i));
    ssb_next.push(-1);
    return b;
}
fn ssb_seed(b: i64, k: i64) -> i32 { ssb_pool[ssb_at[b] + k] }
fn ssb_is_used(b: i64, k: i64) -> bool { k < ssb_used_len[b] && ssb_usedv[ssb_at[b] + k] }
fn ssb_all_used(b: i64) -> bool { ssb_used_cnt[b] == ssb_n[b] }
fn ssb_first_unused(b: i64) -> i64 { for k in ssb_n[b] { if !ssb_is_used(b, k) { return k; } } return ssb_n[b]; }
// MemSeedBundle::insert: at llvm::upper_bound(Seeds, I, atLowerAddress)
fn ssb_insert(b: i64, i: i32) {
    var first: i64 = 0;
    var len = ssb_n[b];
    while len > 0 {
        let half = len >> 1;
        let mid = first + half;
        if sbv_at_lower_address(i, ssb_seed(b, mid)) { len = half; } else { first = mid + 1; len = len - half - 1; }
    }
    var k = ssb_n[b];
    while k > first { ssb_pool[ssb_at[b] + k] = ssb_pool[ssb_at[b] + k - 1]; k--; }
    ssb_pool[ssb_at[b] + first] = i;
    ssb_n[b] = ssb_n[b] + 1;
    ssb_unused_bits[b] = ssb_unused_bits[b] + sbv_num_bits(i);
}
// SeedBundle::setUsed(ElementIdx, Sz = 1, VerifyUnused)
fn ssb_set_used(b: i64, k: i64) {
    if k + 1 >= ssb_used_len[b] { ssb_used_len[b] = k + 1; }
    ssb_usedv[ssb_at[b] + k] = true;
    ssb_used_cnt[b] = ssb_used_cnt[b] + 1;
    ssb_unused_bits[b] = ssb_unused_bits[b] - sbv_num_bits(ssb_seed(b, k));
}
// SeedBundle::getSlice(StartIdx, MaxVecRegBits, ForcePowerOf2): (start, count) or count 0
fn ssb_get_slice(b: i64, start: i64, maxbits: i64, pow2: bool) -> i64 {
    var bits: i64 = 0;
    var n: i64 = 0;
    var n2: i64 = 0;
    for k in start..ssb_n[b] {
        if ssb_is_used(b, start + n) { break; }
        let ib = sbv_num_bits(ssb_seed(b, k));
        if (bits + ib) as u32 as i64 > maxbits { break; }
        n++;
        bits += ib;
        if pow2 && sbv_is_pow2(bits as u32 as i64) { n2 = n; }
    }
    if pow2 { n = n2; }
    return if n > 1 { n } else { 0 };
}
// isValidMemSeed
fn ssc_valid_seed(i: i32) -> bool {
    if insts[inst_of(i)].ord != 0 || (insts[inst_of(i)].bits & 1) != 0 { return false; }
    let t = sbv_expected_ty(i);
    let e = sbv_elem_ty(t);
    if ty_kind(t) == TK_SVEC { return false; }
    let k = ty_kind(e);
    if k == TK_X86_FP80 || k == TK_PPC_FP128 { return false; }
    return ty_is_int(e) || ty_is_fp(e) || k == TK_PTR || k == TK_BYTE;
}
// SeedContainer::insert
fn ssc_insert(i: i32, store: bool, diff_types: bool) {
    let p = get_underlying_object(sbv_ptr(i), 10);
    let t = if diff_types { -1 } else { sbv_elem_ty(sbv_expected_ty(i)) };
    let o = iop(i);
    var key: i64 = -1;
    for k in sck_ptr.len { if sck_store[k] == store && sck_ptr[k] == p && sck_ty[k] == t && sck_op[k] == o { key = k; break; } }
    if key < 0 {
        key = sck_ptr.len;
        sck_ptr.push(p); sck_ty.push(t); sck_op.push(o); sck_store.push(store); sck_first.push(-1); sck_last.push(-1);
    }
    let last = sck_last[key];
    var b: i64 = -1;
    if last < 0 || ssb_n[last] == ssb_cap {
        b = ssb_new(i);
        if last < 0 { sck_first[key] = b; } else { ssb_next[last] = b; }
        sck_last[key] = b;
    } else {
        b = last;
        ssb_insert(b, i);
    }
    hm_put(ssc_lookup, i as u64, b);
}
// the SeedCollector's erase callback (SeedContainer::erase)
fn ssc_erase(i: i32) {
    if !is_inst(i) || (iop(i) != OP_LOAD && iop(i) != OP_STORE) { return; }
    let b = hm_get(ssc_lookup, i as u64, -1);
    if b < 0 { return; }
    for k in ssb_n[b] { if ssb_seed(b, k) == i { ssb_set_used(b, k); return; } }
}
fn ssc_num_groups() -> i64 { sck_ptr.len }
// SeedCollector(BB, SE, CollectStores, CollectLoads, AllowDiffTypes)
fn ssc_collect(bb: i32, stores: bool, loads: bool, diff_types: bool, groups_limit: i64) {
    ssc_clear();
    if !stores && !loads { return; }
    sbv_sc_live = true;
    var x = block_first(bb);
    while x >= 0 {
        if iop(x) == OP_STORE && stores && ssc_valid_seed(x) { ssc_insert(x, true, diff_types); }
        if iop(x) == OP_LOAD && loads && ssc_valid_seed(x) { ssc_insert(x, false, diff_types); }
        if ssc_num_groups() > groups_limit { break; }
        x = inst_next(x);
    }
}
// SeedContainer::iterator: (key, bundle) of one container, skipping fully used bundles; key -1 is end()
fn ssc_skip_used(store: bool, k0: i64, b0: i64) -> i64, i64 {
    var k = k0;
    var b = b0;
    while k >= 0 && b >= 0 && ssb_all_used(b) {
        let k2, b2 = ssc_step(store, k, b);
        k = k2;
        b = b2;
    }
    return k, b;
}
fn ssc_step(store: bool, k: i64, b: i64) -> i64, i64 {
    if ssb_next[b] >= 0 { return k, ssb_next[b]; }
    var nk = k + 1;
    while nk < sck_ptr.len && sck_store[nk] != store { nk++; }
    if nk >= sck_ptr.len { return -1, -1; }
    return nk, sck_first[nk];
}
fn ssc_begin(store: bool) -> i64, i64 {
    var k: i64 = 0;
    while k < sck_ptr.len && sck_store[k] != store { k++; }
    if k >= sck_ptr.len { return -1, -1; }
    return ssc_skip_used(store, k, sck_first[k]);
}
fn ssc_next(store: bool, k: i64, b: i64) -> i64, i64 {
    let k2, b2 = ssc_step(store, k, b);
    return ssc_skip_used(store, k2, b2);
}

// ---------------------------------------------------------------------------------------------
// DependencyGraph

// DGNode::isMemDepCandidate / isFenceLike / isStackSaveOrRestoreIntrinsic / isMemDepNodeCandidate
fn sbv_iid(i: i32) -> i32 { if iop(i) == OP_CALL { call_iid(i) } else { 0 } }
fn sbv_not_mem_intrinsic(i: i32) -> bool { let id = sbv_iid(i); return id == IID_sideeffect as i32 || id == IID_pseudoprobe as i32; }
fn sbv_is_stack_save_restore(i: i32) -> bool { let id = sbv_iid(i); return id == IID_stackrestore as i32 || id == IID_stacksave as i32; }
fn sbv_is_mem_dep_candidate(i: i32) -> bool { inst_may_read_or_write_memory(i) && !sbv_not_mem_intrinsic(i) }
fn sbv_is_fence_like(i: i32) -> bool {
    let o = iop(i);
    let fl = o == OP_FENCE || o == OP_CATCHPAD || o == OP_CATCHRET || o == OP_CALL || o == OP_INVOKE;
    return fl && !sbv_not_mem_intrinsic(i);
}
fn sbv_is_mem_dep_node_candidate(i: i32) -> bool {
    if sbv_is_mem_dep_candidate(i) { return true; }
    if iop(i) == OP_ALLOCA && (insts[inst_of(i)].bits & 1) != 0 { return true; }
    return sbv_is_stack_save_restore(i) || sbv_is_fence_like(i);
}

// nodes; the unscheduled counters are std::optional (dn_*_ok), and incrementing a disengaged one still changes the
// stored value (as LLVM's release build does)
var dn_map = hm_new();          // InstrToNodeMap
var dn_i: i32[>..<];
var dn_mem: bool[>..<];
var dn_us: i64[>..<];
var dn_us_ok: bool[>..<];
var dn_up: i64[>..<];
var dn_up_ok: bool[>..<];
var dn_sched: bool[>..<];
var dn_sb: i64[>..<];
var dn_prevm: i64[>..<];
var dn_nextm: i64[>..<];
// MemPreds / MemSuccs: edges, listed per node (dead edges stay in the lists)
var me_from: i64[>..<];
var me_to: i64[>..<];
var me_live: bool[>..<];
var me_np: i64[>..<];           // next edge in me_to's pred list
var me_ns: i64[>..<];           // next edge in me_from's succ list
var dn_ph: i64[>..<];
var dn_sh: i64[>..<];
var me_map = hm_new();          // (from, to) -> live edge
// DAGInterval
var dag_top: i32 = -1;
var dag_bot: i32 = -1;

fn dag_clear() {
    hm_clear(dn_map);
    dn_i.clear(); dn_mem.clear(); dn_us.clear(); dn_us_ok.clear(); dn_up.clear(); dn_up_ok.clear(); dn_sched.clear();
    dn_sb.clear(); dn_prevm.clear(); dn_nextm.clear(); dn_ph.clear(); dn_sh.clear();
    me_from.clear(); me_to.clear(); me_live.clear(); me_np.clear(); me_ns.clear();
    hm_clear(me_map);
    dag_top = -1;
    dag_bot = -1;
}
fn dag_node(i: i32) -> i64 { if i < 0 { -1 } else { hm_get(dn_map, i as u64, -1) } }
fn dag_get_or_create(i: i32) -> i64 {
    let n0 = dag_node(i);
    if n0 >= 0 { return n0; }
    let n = dn_i.len;
    dn_i.push(i); dn_mem.push(sbv_is_mem_dep_node_candidate(i));
    dn_us.push(0); dn_us_ok.push(true); dn_up.push(0); dn_up_ok.push(true); dn_sched.push(false);
    dn_sb.push(-1); dn_prevm.push(-1); dn_nextm.push(-1); dn_ph.push(-1); dn_sh.push(-1);
    hm_put(dn_map, i as u64, n);
    return n;
}
fn dn_incr_succs(n: i64) { dn_us[n] = dn_us[n] + 1; }
fn dn_decr_succs(n: i64) { dn_us[n] = dn_us[n] - 1; }
fn dn_incr_preds(n: i64) { dn_up[n] = dn_up[n] + 1; }
fn dn_decr_preds(n: i64) { dn_up[n] = dn_up[n] - 1; }
fn dn_ready(n: i64) -> bool { dn_us_ok[n] && dn_us[n] == 0 }
fn dn_set_scheduled(n: i64) { dn_sched[n] = true; dn_us_ok[n] = false; dn_up_ok[n] = false; }
fn dn_reset(n: i64) { dn_us[n] = 0; dn_us_ok[n] = true; dn_up[n] = 0; dn_up_ok[n] = true; dn_sched[n] = false; }
fn me_key(a: i64, b: i64) -> u64 { ((a as u64) << 32) | (b as u64) }
// MemDGNode::addMemPred / removeMemPred
fn dn_add_mem_pred(n: i64, p: i64) {
    if !hm_has(me_map, me_key(p, n)) {
        let e = me_from.len;
        me_from.push(p); me_to.push(n); me_live.push(true);
        me_np.push(dn_ph[n]); dn_ph[n] = e;
        me_ns.push(dn_sh[p]); dn_sh[p] = e;
        hm_put(me_map, me_key(p, n), e);
    }
    if !dn_sched[n] && !dn_sched[p] { dn_incr_succs(p); dn_incr_preds(n); }
}
fn dn_remove_mem_pred(n: i64, p: i64) {
    let e = hm_get(me_map, me_key(p, n), -1);
    if e >= 0 { me_live[e] = false; hm_del(me_map, me_key(p, n)); }
    if !dn_sched[n] && !dn_sched[p] { dn_decr_succs(p); dn_decr_preds(n); }
}
// DGNode::preds(DAG): operand nodes (one per use), then (for a MemDGNode) the memory predecessors
fn dn_preds(n: i64, out: i64[>..<]&) {
    out.clear();
    let i = dn_i[n];
    for k in nops(i) {
        let o = op(i, k);
        if !is_inst(o) { continue; }
        let m = dag_node(o);
        if m >= 0 { out.push(m); }
    }
    if dn_mem[n] {
        var e = dn_ph[n];
        while e >= 0 { if me_live[e] { out.push(me_from[e]); } e = me_np[e]; }
    }
}
// DGNode::succs(DAG): user nodes (one per use), then the memory successors
fn dn_succs(n: i64, out: i64[>..<]&) {
    out.clear();
    let i = dn_i[n];
    var u = vals[i].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if is_inst(us) { let m = dag_node(us); if m >= 0 { out.push(m); } }
        u = uses[u].next;
    }
    if dn_mem[n] {
        var e = dn_sh[n];
        while e >= 0 { if me_live[e] { out.push(me_to[e]); } e = me_ns[e]; }
    }
}
fn dn_set_next_mem(n: i64, m: i64) { dn_nextm[n] = m; if m >= 0 { dn_prevm[m] = n; } }
fn dn_set_prev_mem(n: i64, m: i64) { dn_prevm[n] = m; if m >= 0 { dn_nextm[m] = n; } }
fn dn_detach_from_chain(n: i64) {
    let p = dn_prevm[n];
    let x = dn_nextm[n];
    if p >= 0 { dn_nextm[p] = x; }
    if x >= 0 { dn_prevm[x] = p; }
    dn_prevm[n] = -1;
    dn_nextm[n] = -1;
}

// Interval<Instruction> helpers ((-1, -1) is empty)
fn iv_contains(t: i32, b: i32, i: i32) -> bool {
    if t < 0 { return false; }
    return (t == i || sbv_before(t, i)) && (i == b || sbv_before(i, b));
}
fn iv_disjoint(t1: i32, b1: i32, t2: i32, b2: i32) -> bool {
    if t2 < 0 || t1 < 0 { return true; }
    return sbv_before(b2, t1) || sbv_before(b1, t2);
}
fn iv_union(t1: i32, b1: i32, t2: i32, b2: i32) -> i32, i32 {
    if t1 < 0 { return t2, b2; }
    if t2 < 0 { return t1, b1; }
    let t = if sbv_before(t1, t2) { t1 } else { t2 };
    let b = if sbv_before(b1, b2) { b2 } else { b1 };
    return t, b;
}
// Interval::getSingleDiff (operator- with exactly one result)
fn iv_single_diff(t1: i32, b1: i32, t2: i32, b2: i32) -> i32, i32 {
    if iv_disjoint(t1, b1, t2, b2) { return t1, b1; }
    if t1 == t2 && b1 == b2 { return -1, -1; }
    // intersection
    let it = if sbv_before(t1, t2) { t2 } else { t1 };
    let ib = if sbv_before(b1, b2) { b1 } else { b2 };
    var n: i64 = 0;
    var rt: i32 = -1;
    var rb: i32 = -1;
    if t1 != it { rt = t1; rb = inst_prev(it); n++; }
    if ib != b1 { rt = inst_next(ib); rb = b1; n++; }
    if n != 1 { sbv_unported("an interval difference that is not a single interval"); }
    return rt, rb;
}
fn iv_comes_before(t1: i32, b1: i32, t2: i32, b2: i32) -> bool { sbv_before(b1, t2) }

// MemDGNodeIntervalBuilder::getTopMemDGNode / getBotMemDGNode / make
fn mdg_top(t: i32, b: i32) -> i64 {
    var i = t;
    while !sbv_is_mem_dep_node_candidate(i) && i != b { i = inst_next(i); }
    if !sbv_is_mem_dep_node_candidate(i) { return -1; }
    return dag_node(i);
}
fn mdg_bot(t: i32, b: i32) -> i64 {
    var i = b;
    while !sbv_is_mem_dep_node_candidate(i) && i != t { i = inst_prev(i); }
    if !sbv_is_mem_dep_node_candidate(i) { return -1; }
    return dag_node(i);
}
fn mdg_make(t: i32, b: i32) -> i64, i64 {
    if t < 0 { return -1, -1; }
    let tn = mdg_top(t, b);
    if tn < 0 { return -1, -1; }
    return tn, mdg_bot(t, b);
}

// DependencyGraph::getRoughDepType / alias / hasDep
let DT_RAW: i64 = 0;
let DT_WAW: i64 = 1;
let DT_WAR: i64 = 2;
let DT_CONTROL: i64 = 3;
let DT_OTHER: i64 = 4;
let DT_NONE: i64 = 5;
fn dag_rough_dep_type(from: i32, to: i32) -> i64 {
    if inst_may_write_memory(from) {
        if inst_may_read_memory(to) { return DT_RAW; }
        if inst_may_write_memory(to) { return DT_WAW; }
    } else if inst_may_read_memory(from) {
        if inst_may_write_memory(to) { return DT_WAR; }
    }
    if iop(from) == OP_PHI || iop(to) == OP_PHI { return DT_CONTROL; }
    if is_terminator_op(iop(to)) { return DT_CONTROL; }
    if sbv_is_stack_save_restore(from) || sbv_is_stack_save_restore(to) { return DT_OTHER; }
    return DT_NONE;
}
fn sbv_is_ordered(i: i32) -> bool {
    let o = iop(i);
    if o == OP_LOAD || o == OP_STORE {
        // !isUnordered(): volatile, or atomic stronger than unordered
        let ii = inst_of(i);
        return (insts[ii].bits & 1) != 0 || (insts[ii].ord != 0 && insts[ii].ord != 1);
    }
    return sbv_is_fence_like(i);
}
fn dag_alias(src: i32, dst: i32, dt: i64) -> bool {
    let loc = ml_get_or_none(dst);
    if ml_is_none(loc) { return true; }
    let mr = if sbv_is_ordered(src) { MR_MODREF } else { aa_inst_loc_mr_simple(src, loc) };
    if dt == DT_RAW || dt == DT_WAW { return mr_is_mod(mr); }
    return mr_is_ref(mr);
}
fn dag_has_dep(src: i32, dst: i32) -> bool {
    let t = dag_rough_dep_type(src, dst);
    if t == DT_RAW || t == DT_WAW || t == DT_WAR { return dag_alias(src, dst, t); }
    return t == DT_OTHER;
}
// scanAndAddDeps(DstN, SrcScanRange): the range walked bottom to top
fn dag_scan_and_add_deps(dn: i64, st: i64, sb: i64) {
    if st < 0 { return; }
    if sb < 0 { sbv_unported("a memory interval without a bottom node"); }
    let di = dn_i[dn];
    var s = sb;
    loop {
        if dag_has_dep(dn_i[s], di) { dn_add_mem_pred(dn, s); }
        if s == st { break; }
        s = dn_prevm[s];
        if s < 0 { sbv_unported("a broken memory dependency chain"); }
    }
}
// setDefUseUnscheduledSuccs(NewInterval)
fn dag_set_def_use_unscheduled_succs(nt: i32, nb: i32) {
    var i = nt;
    loop {
        var cnt: i64 = 0;
        for k in nops(i) {
            let o = op(i, k);
            if !is_inst(o) { continue; }
            if inst_parent(o) != inst_parent(i) { continue; }
            if !iv_contains(nt, nb, o) { continue; }
            let on = dag_node(o);
            if on < 0 { continue; }
            dn_incr_succs(on);
            if !dn_sched[on] { cnt++; }
        }
        let n = dag_node(i);
        dn_up[n] = cnt;
        dn_up_ok[n] = true;
        if i == nb { break; }
        i = inst_next(i);
    }
    let new_above = dag_top < 0 || iv_comes_before(nt, nb, dag_top, dag_bot);
    let tt = if new_above { nt } else { dag_top };
    let tb = if new_above { nb } else { dag_bot };
    let bt = if new_above { dag_top } else { nt };
    let bb = if new_above { dag_bot } else { nb };
    if bt < 0 { return; }
    var x = bt;
    loop {
        let bn = dag_node(x);
        if !dn_sched[bn] {
            var cnt: i64 = 0;
            for k in nops(x) {
                let o = op(x, k);
                if !is_inst(o) { continue; }
                let on = dag_node(o);
                if on < 0 { continue; }
                if !iv_contains(tt, tb, o) { continue; }
                if !dn_sched[on] { dn_incr_succs(on); cnt++; }
            }
            dn_up[bn] = dn_up[bn] + cnt;
        }
        if x == bb { break; }
        x = inst_next(x);
    }
}
// createNewNodes(NewInterval)
fn dag_create_new_nodes(nt: i32, nb: i32) {
    let ln = dag_get_or_create(nt);
    var lmem: i64 = if dn_mem[ln] { ln } else { -1 };
    if nt != nb {
        var i = inst_next(nt);
        loop {
            let n = dag_get_or_create(i);
            if dn_mem[n] { dn_set_prev_mem(n, lmem); lmem = n; }
            if i == nb { break; }
            i = inst_next(i);
        }
    }
    if dag_top >= 0 {
        let new_above = iv_comes_before(nt, nb, dag_top, dag_bot);
        let tt = if new_above { nt } else { dag_top };
        let tb = if new_above { nb } else { dag_bot };
        let bt = if new_above { dag_top } else { nt };
        let bb = if new_above { dag_bot } else { nb };
        let link_top = mdg_bot(tt, tb);
        let link_bot = mdg_top(bt, bb);
        if link_top >= 0 && link_bot >= 0 { dn_set_next_mem(link_top, link_bot); }
    }
    dag_set_def_use_unscheduled_succs(nt, nb);
}
// getMemDGNodeBefore / getMemDGNodeAfter(N, IncludingN, SkipN)
fn dag_mem_before(n: i64, including: bool, skip: i64) -> i64 {
    let i = dn_i[n];
    var p = if including { i } else { inst_prev(i) };
    while p >= 0 {
        let pn = dag_node(p);
        if pn < 0 { return -1; }
        if dn_mem[pn] && pn != skip { return pn; }
        p = inst_prev(p);
    }
    return -1;
}
fn dag_mem_after(n: i64, including: bool, skip: i64) -> i64 {
    let i = dn_i[n];
    var p = if including { i } else { inst_next(i) };
    while p >= 0 {
        let pn = dag_node(p);
        if pn < 0 { return -1; }
        if dn_mem[pn] && pn != skip { return pn; }
        p = inst_next(p);
    }
    return -1;
}
fn dag_notify_create(i: i32) {
    if sbt_state == SBT_REVERTING { return; }
    // Interval::touches (an empty interval touches the first and the last instruction of a block)
    let touches = dag_top == inst_next(i) || dag_bot == inst_prev(i);
    if !(iv_contains(dag_top, dag_bot, i) || touches) { return; }
    let t, b = iv_union(dag_top, dag_bot, i, i);
    dag_top = t;
    dag_bot = b;
    let n = dag_get_or_create(i);
    if !dn_mem[n] { return; }
    let pm = dag_mem_before(n, false, -1);
    if pm >= 0 { dn_nextm[pm] = n; dn_prevm[n] = pm; }
    let nm = dag_mem_after(n, false, -1);
    if nm >= 0 { dn_prevm[nm] = n; dn_nextm[n] = nm; }
    if sbv_before(dag_top, i) {
        let st, sb = mdg_make(dag_top, inst_prev(i));
        dag_scan_and_add_deps(n, st, sb);
    }
    if sbv_before(i, dag_bot) {
        let bt, bb = mdg_make(inst_next(i), dag_bot);
        if bt >= 0 {
            var m = bt;
            loop {
                dag_scan_and_add_deps(m, n, n);
                if m == bb { break; }
                m = dn_nextm[m];
            }
        }
    }
}
// Interval::notifyMoveInstr(I, BeforeIt)
fn iv_notify_move(i: i32, pos: i32) {
    if inst_next(i) == pos { return; }
    let nt = if dag_top == pos { i } else if i == dag_top { inst_next(dag_top) } else { dag_top };
    let nb = if inst_next(dag_bot) == pos { i } else if i == dag_bot { inst_prev(dag_bot) } else { dag_bot };
    dag_top = nt;
    dag_bot = nb;
}
fn dag_notify_move(i: i32, bb: i32, pos: i32) {
    if sbt_state == SBT_REVERTING { return; }
    if bb != inst_parent(i) { sbv_unported("moving an instruction across blocks"); }
    let ob = dag_bot;
    iv_notify_move(i, pos);
    let n = dag_node(i);
    if n < 0 || !dn_mem[n] { return; }
    dn_detach_from_chain(n);
    if pos < 0 || pos == inst_next(ob) {
        let after = if pos < 0 { block_last(bb) } else { inst_prev(pos) };
        let an = dag_node(after);
        if an < 0 { sbv_unported("a move after an instruction outside the dependency graph"); }
        dn_set_prev_mem(n, dag_mem_before(an, true, n));
    } else {
        let tn = dag_node(pos);
        if tn < 0 { sbv_unported("a move before an instruction outside the dependency graph"); }
        dn_set_prev_mem(n, dag_mem_before(tn, false, n));
        dn_set_next_mem(n, dag_mem_after(tn, true, n));
    }
}
fn dag_notify_erase(i: i32) {
    if sbt_state == SBT_REVERTING { return; }
    let n = dag_node(i);
    if n < 0 { return; }
    if dn_mem[n] {
        let pm = dag_mem_before(n, false, -1);
        let nm = dag_mem_after(n, false, -1);
        if pm >= 0 { dn_nextm[pm] = nm; }
        if nm >= 0 { dn_prevm[nm] = pm; }
        var ps: i64[>..<] = [];
        var e = dn_ph[n];
        while e >= 0 { if me_live[e] { ps.push(me_from[e]); } e = me_np[e]; }
        for p in ps { dn_remove_mem_pred(n, p); }
        var ss: i64[>..<] = [];
        e = dn_sh[n];
        while e >= 0 { if me_live[e] { ss.push(me_to[e]); } e = me_ns[e]; }
        for s in ss { dn_remove_mem_pred(s, n); }
    } else if !dn_sched[n] {
        var l: i64[>..<] = [];
        dn_preds(n, l);
        for p in l { dn_decr_succs(p); }
        dn_succs(n, l);
        for s in l { dn_decr_preds(s); }
    }
    // ~DGNode: out of its bundle
    if dn_sb[n] >= 0 { bd_erase_node(dn_sb[n], n); }
    hm_del(dn_map, i as u64);
}
fn dag_notify_set_use(u: i32, nv: i32) {
    let us = uses[u].user;
    if !is_inst(us) { return; }
    let un = dag_node(us);
    if un < 0 || dn_sched[un] { return; }
    let cur = uses[u].val;
    if cur >= 0 && is_inst(cur) {
        let cn = dag_node(cur);
        if cn >= 0 && !dn_sched[cn] { dn_decr_succs(cn); dn_decr_preds(un); }
    }
    if is_inst(nv) {
        let nn = dag_node(nv);
        if nn >= 0 && !dn_sched[nn] { dn_incr_succs(nn); dn_incr_preds(un); }
    }
}
// DependencyGraph::extend(Instrs): the new interval (or empty)
fn dag_extend(l: const i32[:]) -> i32, i32 {
    if l.len == 0 { return -1, -1; }
    var it = l[0];
    var ib = l[0];
    for k in 1..l.len {
        if sbv_before(l[k], it) { it = l[k]; } else if sbv_before(ib, l[k]) { ib = l[k]; }
    }
    let ut, ub = iv_union(dag_top, dag_bot, it, ib);
    let nt, nb = iv_single_diff(ut, ub, dag_top, dag_bot);
    if nt < 0 { return -1, -1; }
    dag_create_new_nodes(nt, nb);
    let mt, mb = mdg_make(dag_top, dag_bot);
    if mt < 0 {
        dag_full_scan(nt, nb);
    } else if sbv_before(dag_bot, nt) {
        let dt, db = mdg_make(nt, nb);
        // SrcRangeFull = MemDAGInterval ∪ DstRange
        if dt >= 0 {
            var d = dt;
            loop {
                dag_scan_and_add_deps(d, mt, dn_prevm[d]);
                if d == db { break; }
                d = dn_nextm[d];
            }
        }
    } else if sbv_before(nb, dag_top) {
        dag_full_scan(nt, nb);
        let st, sb = mdg_make(nt, nb);
        var d = mt;
        loop {
            dag_scan_and_add_deps(d, st, sb);
            if d == mb { break; }
            d = dn_nextm[d];
        }
    } else {
        sbv_unported("extending the dependency graph in both directions");
    }
    dag_top = ut;
    dag_bot = ub;
    return nt, nb;
}
fn dag_full_scan(t: i32, b: i32) {
    let dt, db = mdg_make(t, b);
    if dt < 0 || dt == db { return; }
    var d = dn_nextm[dt];
    loop {
        dag_scan_and_add_deps(d, dt, dn_prevm[d]);
        if d == db { break; }
        d = dn_nextm[d];
    }
}

// ---------------------------------------------------------------------------------------------
// Scheduler (bottom-up only: every user of it in the vectorizer schedules bottom-up)

// SchedBundle
var bd_at: i64[>..<];
var bd_n: i64[>..<];
var bd_alive: bool[>..<];
var bd_pool: i64[>..<];
fn bd_new(nodes: const i64[:]) -> i64 {
    let b = bd_at.len;
    bd_at.push(bd_pool.len);
    bd_n.push(nodes.len);
    bd_alive.push(true);
    for n in nodes { bd_pool.push(n); }
    for n in nodes {
        if dn_sb[n] >= 0 { bd_erase_node(dn_sb[n], n); }
        dn_sb[n] = b;
    }
    return b;
}
fn bd_node(b: i64, k: i64) -> i64 { bd_pool[bd_at[b] + k] }
// SchedBundle::eraseFromBundle (llvm::erase)
fn bd_erase_node(b: i64, n: i64) {
    var w: i64 = 0;
    for k in bd_n[b] { let x = bd_node(b, k); if x != n { bd_pool[bd_at[b] + w] = x; w++; } }
    bd_n[b] = w;
}
// eraseBundle / ~SchedBundle
fn bd_destroy(b: i64) {
    for k in bd_n[b] { dn_sb[bd_node(b, k)] = -1; }
    bd_alive[b] = false;
}
fn bd_top(b: i64) -> i64 {
    var t = bd_node(b, 0);
    for k in 1..bd_n[b] { let n = bd_node(b, k); if sbv_before(dn_i[n], dn_i[t]) { t = n; } }
    return t;
}
fn bd_ready(b: i64) -> bool {
    for k in bd_n[b] { if !dn_ready(bd_node(b, k)) { return false; } }
    return true;
}
// SchedBundle::cluster(Where)
fn bd_cluster(b: i64, bb: i32, pos0: i32) {
    var pos = pos0;
    var l: i64[>..<] = [];
    for k in bd_n[b] { l.push(bd_node(b, k)); }
    for n in l {
        let i = dn_i[n];
        if i == pos { pos = inst_next(pos); }
        sbv_move_before(i, bb, pos);
    }
}

// ReadyListContainer: a max-priority queue under PriorityCmp (a strict total order, so a scan finds the same top)
var sch_ready: i64[>..<];
fn sch_less(a: i64, b: i64) -> bool {
    let i1 = dn_i[a];
    let i2 = dn_i[b];
    let t1 = is_terminator_op(iop(i1));
    let t2 = is_terminator_op(iop(i2));
    if t1 != t2 { return t1 && !t2; }
    let p1 = iop(i1) == OP_PHI;
    let p2 = iop(i2) == OP_PHI;
    if p1 != p2 { return !p1 && p2; }
    return sbv_before(i2, i1);
}
fn sch_ready_insert(n: i64) { sch_ready.push(n); }
fn sch_ready_pop() -> i64 {
    var bi: i64 = 0;
    for k in 1..sch_ready.len { if sch_less(sch_ready[bi], sch_ready[k]) { bi = k; } }
    let n = sch_ready[bi];
    var w: i64 = 0;
    for k in sch_ready.len { if k != bi { sch_ready[w] = sch_ready[k]; w++; } }
    sch_ready.resize(w, 0);
    return n;
}
// ReadyListContainer::remove: one occurrence
fn sch_ready_remove(n: i64) {
    for k in sch_ready.len {
        if sch_ready[k] == n {
            var w = k;
            for j in (k + 1)..sch_ready.len { sch_ready[w] = sch_ready[j]; w++; }
            sch_ready.resize(w, 0);
            return;
        }
    }
}

var sch_top_set: bool = false;   // ScheduleTopItOpt
var sch_top_bb: i32 = -1;
var sch_top_pos: i32 = -1;       // -1: end()
var sch_bb: i32 = -1;            // ScheduledBB
fn sch_clear() {
    for b in bd_at.len { if bd_alive[b] { bd_destroy(b); } }
    bd_at.clear(); bd_n.clear(); bd_alive.clear(); bd_pool.clear();
    dag_clear();
    sch_ready.clear();
    sch_top_set = false;
    sch_bb = -1;
}
// Scheduler(AA, Ctx, BottomUp): the graph's callbacks, then the scheduler's
fn sch_begin() {
    sch_clear();
    sbv_dag_live = true;
    sbv_sched_live = true;
}
fn sch_end() {
    sbv_dag_live = false;
    sbv_sched_live = false;
    sch_clear();
}
fn sch_create_bundle(l: const i32[:]) -> i64 {
    var nodes: i64[>..<] = [];
    for i in l { nodes.push(dag_node(i)); }
    for n in nodes { if n < 0 { sbv_unported("a bundle with an instruction outside the dependency graph"); } }
    return bd_new(nodes);
}
// scheduleAndUpdateReadyList(Bndl)
fn sch_schedule_and_update(b: i64) {
    bd_cluster(b, sch_top_bb, sch_top_pos);
    let t = bd_top(b);
    sch_top_bb = inst_parent(dn_i[t]);
    sch_top_pos = dn_i[t];
    var l: i64[>..<] = [];
    for k in bd_n[b] { l.push(bd_node(b, k)); }
    var ps: i64[>..<] = [];
    for n in l {
        dn_preds(n, ps);
        for d in ps {
            dn_decr_succs(d);
            if dn_ready(d) && !dn_sched[d] { sch_ready_insert(d); }
        }
        dn_set_scheduled(n);
    }
}
// Scheduler::notifyCreateInstr
fn sch_notify_create(i: i32) {
    let n = dag_node(i);
    if n < 0 { return; }
    let is_sched = sch_top_set && sch_top_pos >= 0 && sbv_before(sch_top_pos, i);
    if is_sched { dn_set_scheduled(n); return; }
    var ps: i64[>..<] = [];
    dn_preds(n, ps);
    for p in ps { sch_ready_remove(p); dn_incr_succs(p); }
}
// tryScheduleUntil(Instrs). Retry is a SmallVector walked with make_early_inc_range while elements are erased
// from it: an erase shifts the tail under the iterator (the stale end stays)
let TSR_SUCCESS: i64 = 0;
let TSR_FAILURE: i64 = 1;
let TSR_FINISHED: i64 = 2;
fn sch_try_schedule_bndl(n: i64, target: i64) -> i64 {
    let b = dn_sb[n];
    if b < 0 {
        let s = sch_create_bundle([dn_i[n]]);
        sch_schedule_and_update(s);
        return TSR_SUCCESS;
    }
    if bd_ready(b) {
        var l: i64[>..<] = [];
        for k in bd_n[b] { l.push(bd_node(b, k)); }
        for m in l { if m != n { sch_ready_remove(m); } }
        sch_schedule_and_update(b);
        if b == target { return TSR_FINISHED; }
        return TSR_SUCCESS;
    }
    return TSR_FAILURE;
}
fn sch_try_schedule_until(l: const i32[:]) -> bool {
    let target = sch_create_bundle(l);
    var rb: i64[>..<] = [];   // Retry's storage
    var rn: i64 = 0;          // Retry.size()
    var keep = true;
    while keep {
        while sch_ready.len > 0 {
            let n = sch_ready_pop();
            let r = sch_try_schedule_bndl(n, target);
            if r == TSR_FINISHED { return true; }
            if r == TSR_FAILURE {
                if rn < rb.len { rb[rn] = n; } else { rb.push(n); }
                rn++;
            }
        }
        keep = false;
        let end = rn;
        var it: i64 = 0;
        while it != end {
            if it >= rn { sbv_unported("the scheduler's retry list walked past its end"); }
            let n = rb[it];
            it++;
            let r = sch_try_schedule_bndl(n, target);
            if r == TSR_SUCCESS {
                var j: i64 = 0;
                while j < rn && rb[j] != n { j++; }
                if j == rn { sbv_unported("erasing a missing element of the scheduler's retry list"); }
                for t in j..(rn - 1) { rb[t] = rb[t + 1]; }
                rn--;
                keep = true;
            }
        }
    }
    bd_destroy(target);
    return false;
}
let BSS_NONE: i64 = 0;
let BSS_ALREADY: i64 = 1;
let BSS_TEMPORARILY: i64 = 2;
let BSS_FULLY: i64 = 3;
fn sch_bundle_of(i: i32) -> i64 { let n = dag_node(i); return if n >= 0 { dn_sb[n] } else { -1 }; }
fn bd_singleton(b: i64) -> bool { bd_n[b] == 1 }
// getBndlSchedState
fn sch_bndl_state(l: const i32[:]) -> i64 {
    let sb0 = sch_bundle_of(l[0]);
    var all_unsched = sb0 < 0;
    var fully = sb0 >= 0 && !bd_singleton(sb0);
    for k in 1..l.len {
        let sb = sch_bundle_of(l[k]);
        if sb >= 0 {
            all_unsched = false;
            if bd_singleton(sb) { fully = false; }
        }
        if sb != sb0 {
            fully = false;
            if (sb >= 0 && !bd_singleton(sb)) || (sb0 >= 0 && !bd_singleton(sb0)) { return BSS_ALREADY; }
        }
    }
    return if all_unsched { BSS_NONE } else if fully { BSS_FULLY } else { BSS_TEMPORARILY };
}
// trimSchedule(Instrs)
fn sch_trim(l: const i32[:]) {
    if !sch_top_set || sch_top_pos < 0 { sbv_unported("trimming a schedule whose top is the end of the block"); }
    let top = sch_top_pos;
    let low = sbv_lowest(l);
    if !(top == low || sbv_before(top, low)) { sbv_unported("trimming a schedule below the bundle"); }
    var i = top;
    loop {
        let n = dag_node(i);
        if n >= 0 {
            let sb = dn_sb[n];
            if sb < 0 { sbv_unported("trimming an unscheduled instruction"); }
            if bd_singleton(sb) { bd_destroy(sb); }
            dn_reset(n);
        }
        if i == low { break; }
        i = inst_next(i);
    }
    var ps: i64[>..<] = [];
    i = top;
    loop {
        let n = dag_node(i);
        if n < 0 { sbv_unported("trimming an instruction outside the dependency graph"); }
        dn_preds(n, ps);
        for p in ps { dn_incr_succs(p); }
        if i == low { break; }
        i = inst_next(i);
    }
    sch_ready.clear();
    i = dag_top;
    loop {
        let n = dag_node(i);
        if dn_ready(n) { sch_ready_insert(n); }
        if i == low { break; }
        i = inst_next(i);
    }
}
// Scheduler::trySchedule(Instrs)
fn sch_try_schedule(l: const i32[:]) -> bool {
    if dag_top >= 0 {
        let bb = inst_parent(dag_top);
        for i in l { if inst_parent(i) != bb { return false; } }
    }
    if sch_bb < 0 { sch_bb = inst_parent(l[0]); }
    for i in l { if inst_parent(i) != sch_bb { return false; } }
    let st = sch_bndl_state(l);
    if st == BSS_FULLY { return true; }
    if st == BSS_ALREADY { return false; }
    if st == BSS_TEMPORARILY {
        dag_extend(l);
        sch_trim(l);
        let low = sbv_lowest(l);
        sch_top_set = true;
        sch_top_bb = inst_parent(low);
        sch_top_pos = inst_next(low);
        return sch_try_schedule_until(l);
    }
    if !sch_top_set {
        let low = sbv_lowest(l);
        sch_top_set = true;
        sch_top_bb = inst_parent(low);
        sch_top_pos = inst_next(low);
    }
    let et, eb = dag_extend(l);
    if et >= 0 {
        var i = et;
        loop {
            let n = dag_node(i);
            if dn_ready(n) { sch_ready_insert(n); }
            if i == eb { break; }
            i = inst_next(i);
        }
    }
    return sch_try_schedule_until(l);
}
