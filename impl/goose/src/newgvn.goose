// NewGVN: port of llvm/lib/Transforms/Scalar/NewGVN.cpp (the whole pass: TarjanSCC, CongruenceClass, the
// expression creators, performSymbolicEvaluation and its load / store / call / phi / cmp / predicate parts,
// phi-of-ops (makePossiblePHIOfOps, findLeaderForInst, OpIsSafeForPHIOfOps), congruence finding and class
// moves, reachability, iterateTouchedInstructions, runGVN, eliminateInstructions with ValueDFS, the ranking
// functions) and the expression classes of llvm/include/llvm/Transforms/Scalar/GVNExpression.h. PredicateInfo is
// predinfo.goose. The debug-only verifiers are not ported (they do nothing in a release build).
//
// Layout: expressions are ids into nx (operands in nx_ops / nx_ints); ExpressionToClass and ExpressionToPhiOfOps
// are open hash tables keyed by the expression's structural hash (equality is Expression::operator==).
// Congruence classes are ids into ncc; their value members are intrusive lists with SmallPtrSet<_, 4>'s
// small-mode order (insertion order, an erase moves the last member into the hole). Once a set had more than 4
// members LLVM iterates it in pointer-hash order, so the order-dependent uses of such a set fail loudly.
// Memory accesses (memoryssa.goose ids) are keyed separately from values; DFSToInstr holds a value id, or
// -2 - access for a MemoryPhi.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import flags;
import gen_iids;
import gen_attrs;
import domtree;
import datalayout;
import pm;
import vt;
import local;
import instsimplify;
import cfold;
import constfold;
import poison;
import memoryssa;
import mssaupdater;
import memloc;
import aa;
import tli;
import vncoerce;
import memorybuiltins;
import predinfo;
import salvage;
import knowledge;
import gvn;
import dinfo;
import assume;
import misc_util;
import slp_util;
import instident;

fn ng_not_ported(what: const u8[:]) { fatal(str("NewGVN: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// Expressions (GVNExpression.h)

let ET_BASE: u8 = 0;
let ET_CONSTANT: u8 = 1;
let ET_VARIABLE: u8 = 2;
let ET_DEAD: u8 = 3;
let ET_UNKNOWN: u8 = 4;
let ET_BASIC: u8 = 6;
let ET_AGGREGATE: u8 = 7;
let ET_PHI: u8 = 8;
let ET_CALL: u8 = 10;
let ET_LOAD: u8 = 11;
let ET_STORE: u8 = 12;

fn ng_is_basic_et(et: u8) -> bool { et >= ET_BASIC && et <= ET_STORE }
fn ng_is_memory_et(et: u8) -> bool { et >= ET_CALL && et <= ET_STORE }

// value: VariableValue / ConstantValue; inst: Call / Load / Store / Unknown instruction; bb: a PHIExpression's
// block; mem: a MemoryExpression's leader; stored: a StoreExpression's value.
struct NExpr { et: u8, opcode: i64, ty: i32, ops: i32, nops: i32, ints: i32, nints: i32, value: i32, inst: i32,
               bb: i32, mem: i32, stored: i32, hash: u64 }
var nx: NExpr[>..<];
var nx_ops: i32[>..<];
var nx_ints: i64[>..<];

fn nx_new(et: u8, opcode: i64) -> i32 {
    nx.push(NExpr { et: et, opcode: opcode, ty: -1, ops: nx_ops.len as i32, nops: 0, ints: 0, nints: 0, value: -1, inst: -1,
                    bb: -1, mem: -1, stored: -1, hash: 0 });
    return (nx.len - 1) as i32;
}
// op_push_back: the operands of an expression are contiguous (pushed right after it is made)
fn nx_push_op(e: i32, v: i32) {
    if (nx[e].ops + nx[e].nops) as i64 != nx_ops.len { fatal("internal: NewGVN: expression operands not contiguous"); }
    nx_ops.push(v);
    nx[e].nops += 1;
}
fn nx_op(e: i32, k: i64) -> i32 { nx_ops[(nx[e].ops as i64) + k] }
fn nx_set_op(e: i32, k: i64, v: i32) { nx_ops[(nx[e].ops as i64) + k] = v; }
fn nx_swap_ops(e: i32, a: i64, b: i64) { let t = nx_op(e, a); nx_set_op(e, a, nx_op(e, b)); nx_set_op(e, b, t); }

fn nx_mix(h: u64, x: u64) -> u64 {
    var k = h ^ (x + 0x9E3779B97F4A7C15 + (h << 6) + (h >> 2));
    k = k * 0xBF58476D1CE4E5B9;
    return k ^ (k >> 31);
}
// getComputedHash: consistent with Expression::operator== (loads and stores hash alike)
fn nx_hash(e: i32) -> u64 {
    if nx[e].hash != 0 { return nx[e].hash; }
    let x = nx[e];
    var h: u64 = nx_mix(0x1234, x.opcode as! u64);
    if x.et == ET_VARIABLE || x.et == ET_CONSTANT {
        h = nx_mix(h, (vals[x.value].ty as i64) as u64);
        h = nx_mix(h, (x.value as i64) as u64);
    } else if x.et == ET_UNKNOWN {
        h = nx_mix(h, (x.inst as i64) as u64);
    } else if ng_is_basic_et(x.et) {
        h = nx_mix(h, (x.ty as i64) as u64);
        for k in x.nops as i64 { h = nx_mix(h, (nx_op(e, k) as i64) as u64); }
        if ng_is_memory_et(x.et) { h = nx_mix(h, (x.mem as i64) as u64); }
        if x.et == ET_AGGREGATE { for k in x.nints as i64 { h = nx_mix(h, nx_ints[(x.ints as i64) + k] as u64); } }
        if x.et == ET_PHI { h = nx_mix(h, (x.bb as i64) as u64); }
    }
    if h == 0 { h = 1; }
    nx[e].hash = h;
    return h;
}

// BasicExpression::equals (opcode, type, operands)
fn nx_basic_equals(a: i32, b: i32) -> bool {
    if nx[a].opcode != nx[b].opcode { return false; }
    if nx[a].ty != nx[b].ty || nx[a].nops != nx[b].nops { return false; }
    for k in nx[a].nops as i64 { if nx_op(a, k) != nx_op(b, k) { return false; } }
    return true;
}
fn nx_memory_equals(a: i32, b: i32) -> bool { nx_basic_equals(a, b) && nx[a].mem == nx[b].mem }

// virtual equals(Other), dispatched on a
fn nx_equals(a: i32, b: i32) -> bool {
    let et = nx[a].et;
    let ot = nx[b].et;
    if et == ET_VARIABLE || et == ET_CONSTANT { return nx[a].value == nx[b].value; }
    if et == ET_UNKNOWN { return nx[a].inst == nx[b].inst; }
    if et == ET_DEAD || et == ET_BASE { return true; }
    if et == ET_BASIC { return nx_basic_equals(a, b); }
    if et == ET_AGGREGATE {
        if !nx_basic_equals(a, b) { return false; }
        if nx[a].nints != nx[b].nints { return false; }
        for k in nx[a].nints as i64 { if nx_ints[(nx[a].ints as i64) + k] != nx_ints[(nx[b].ints as i64) + k] { return false; } }
        return true;
    }
    if et == ET_PHI { return nx_basic_equals(a, b) && nx[a].bb == nx[b].bb; }
    if et == ET_CALL {
        if !nx_memory_equals(a, b) { return false; }
        if ot != ET_CALL { return false; }
        return ng_call_attrs_intersect(nx[a].inst, nx[b].inst);
    }
    if et == ET_LOAD {
        if ot != ET_LOAD && ot != ET_STORE { return false; }
        return nx_memory_equals(a, b);
    }
    if et == ET_STORE {
        if ot != ET_LOAD && ot != ET_STORE { return false; }
        if !nx_memory_equals(a, b) { return false; }
        if ot == ET_STORE && nx[a].stored != nx[b].stored { return false; }
        return true;
    }
    return false;
}
// Expression::operator==
fn nx_eq(a: i32, b: i32) -> bool {
    if a == b { return true; }
    if nx[a].opcode != nx[b].opcode { return false; }
    let et = nx[a].et;
    if et != ET_LOAD && et != ET_STORE && et != nx[b].et { return false; }
    return nx_equals(a, b);
}
// exactlyEquals
fn nx_exactly_equals(a: i32, b: i32) -> bool {
    if nx[a].et != nx[b].et || !nx_equals(a, b) { return false; }
    let et = nx[a].et;
    if et == ET_CALL || et == ET_LOAD || et == ET_STORE { return nx[a].inst == nx[b].inst; }
    return true;
}

// AttributeList::intersectWith(Other).has_value() for two calls
fn ng_call_attrs_intersect(a: i32, b: i32) -> bool {
    let ok, l = ii_alist_intersect(insts[inst_of(a)].attrs, insts[inst_of(b)].attrs);
    return ok;
}

// ---------------------------------------------------------------------------------------------
// Expression-keyed hash tables (DenseMap<const Expression *, ...>): ExpressionToClass (table 0) and
// ExpressionToPhiOfOps (table 1, values: a chain head in ng_set) share one open hash table

let NT_CLASS: i32 = 0;
let NT_PHIOFOPS: i32 = 1;
var nt_heads: i32[>..<];
var nt_keys: i32[>..<];
var nt_vals: i32[>..<];
var nt_tab: i32[>..<];
var nt_next: i32[>..<];
var nt_live: bool[>..<];
var nt_n: i64 = 0;

fn nt_reset() {
    nt_heads.clear();
    for k in 1024 { nt_heads.push(-1); }
    nt_keys.clear(); nt_vals.clear(); nt_tab.clear(); nt_next.clear(); nt_live.clear();
    nt_n = 0;
}
fn nt_bucket(e: i32, t: i32) -> i64 { let tt = (t as i64) as u64; return ((nx_hash(e) ^ tt) % (nt_heads.len as u64)) as i64; }
fn nt_grow() {
    if nt_n * 2 < nt_heads.len { return; }
    let nb = nt_heads.len * 2;
    nt_heads.clear();
    for k in nb { nt_heads.push(-1); }
    for k in nt_keys.len {
        if !nt_live[k] { nt_next[k] = -1; continue; }
        let b = nt_bucket(nt_keys[k], nt_tab[k]);
        nt_next[k] = nt_heads[b];
        nt_heads[b] = k as i32;
    }
}
// find(E) by Expression equality: the entry index or -1
fn nt_find(t: i32, e: i32) -> i32 {
    var k = nt_heads[nt_bucket(e, t)];
    let h = nx_hash(e);
    while k >= 0 {
        if nt_live[k] && nt_tab[k] == t {
            let ke = nt_keys[k];
            if ke == e || (nx_hash(ke) == h && nx_eq(e, ke)) { return k; }
        }
        k = nt_next[k];
    }
    return -1;
}
// find_as(ExactEqualsExpression(E))
fn nt_find_exact(t: i32, e: i32) -> i32 {
    var k = nt_heads[nt_bucket(e, t)];
    let h = nx_hash(e);
    while k >= 0 {
        if nt_live[k] && nt_tab[k] == t {
            let ke = nt_keys[k];
            if nx_hash(ke) == h && nx_exactly_equals(e, ke) { return k; }
        }
        k = nt_next[k];
    }
    return -1;
}
fn nt_insert(t: i32, e: i32, v: i32) -> i32 {
    nt_grow();
    let b = nt_bucket(e, t);
    let k = nt_keys.len as i32;
    nt_keys.push(e); nt_vals.push(v); nt_tab.push(t); nt_live.push(true);
    nt_next.push(nt_heads[b]);
    nt_heads[b] = k;
    nt_n += 1;
    return k;
}
fn nt_erase(k: i32) { nt_live[k] = false; nt_n -= 1; }

// ---------------------------------------------------------------------------------------------
// Small sets of values keyed by a value / access / table entry (SmallPtrSet<_, 2> maps): chains in one pool

struct NSet { v: i32, next: i32 }
var ng_set: NSet[>..<];
fn ns_has(head: i32, v: i32) -> bool { var k = head; while k >= 0 { if ng_set[k].v == v { return true; } k = ng_set[k].next; } return false; }
// insert v; the new head
fn ns_add(head: i32, v: i32) -> i32 {
    if ns_has(head, v) { return head; }
    ng_set.push(NSet { v: v, next: head });
    return (ng_set.len - 1) as i32;
}

// ---------------------------------------------------------------------------------------------
// Congruence classes

struct NCC { id: i32, leader: i32, leader_dfs: u32, next_leader: i32, next_leader_dfs: u32, stored: i32, mem_leader: i32,
             def_expr: i32, store_count: i64, first: i32, last: i32, size: i64, ever_large: bool,
             mfirst: i32, mlast: i32, msize: i64 }
var ncc: NCC[>..<];
let NG_NO_DFS: u32 = 0xFFFFFFFF;

// Value -> class, its position in the class's member list (prev / next), value-id indexed with an epoch
var ng_epoch: i32 = 0;
var nv_stamp: i32[>..<];
var nv_class: i32[>..<];
var nv_expr: i32[>..<];      // ValueToExpression
var nv_prev: i32[>..<];
var nv_next: i32[>..<];
var nv_dfs: u32[>..<];       // InstrDFS (0 = dead / none)
var nv_cycle: u8[>..<];      // InstCycleState
var nv_phinode_use: bool[>..<];
var nv_leader_change: bool[>..<];
var nv_temp_block: i32[>..<];   // TempToBlock
var nv_real_to_temp: i32[>..<]; // RealToTemp
var nv_temp_mem: i32[>..<];     // TempToMemory
var nv_temp: bool[>..<];        // AllTempInstructions
var nv_to_erase: bool[>..<];    // InstructionsToErase
var nv_add_users: i32[>..<];    // AdditionalUsers: a chain head in ng_set
var nv_pred_users: i32[>..<];   // PredicateToUsers
var nv_swap_choice: i32[>..<];  // PredicateSwapChoice (-1 none, -2 nullptr)
var nv_reachable: bool[>..<];   // ReachableBlocks
var nv_range_lo: u32[>..<];     // BlockInstRange
var nv_range_hi: u32[>..<];
var nv_rpo: u32[>..<];          // RPOOrdering of a block's DT node
var nv_revisit: i32[>..<];      // RevisitOnReachabilityChange: a chain head in ng_set (entries may be stale: see ng_rev_has)

fn nv_ensure(v: i32) {
    let vi = v as i64;
    while nv_stamp.len <= vi {
        nv_stamp.push(-1); nv_class.push(-1); nv_expr.push(-1); nv_prev.push(-1); nv_next.push(-1); nv_dfs.push(0);
        nv_cycle.push(0); nv_phinode_use.push(false); nv_leader_change.push(false); nv_temp_block.push(-1);
        nv_real_to_temp.push(-1); nv_temp_mem.push(-1); nv_temp.push(false); nv_to_erase.push(false); nv_add_users.push(-1);
        nv_pred_users.push(-1); nv_swap_choice.push(-1); nv_reachable.push(false); nv_range_lo.push(0); nv_range_hi.push(0);
        nv_rpo.push(0); nv_revisit.push(-1);
    }
    if nv_stamp[vi] != ng_epoch {
        nv_stamp[vi] = ng_epoch;
        nv_class[vi] = -1; nv_expr[vi] = -1; nv_prev[vi] = -1; nv_next[vi] = -1; nv_dfs[vi] = 0; nv_cycle[vi] = 0;
        nv_phinode_use[vi] = false; nv_leader_change[vi] = false; nv_temp_block[vi] = -1; nv_real_to_temp[vi] = -1;
        nv_temp_mem[vi] = -1; nv_temp[vi] = false; nv_to_erase[vi] = false; nv_add_users[vi] = -1; nv_pred_users[vi] = -1;
        nv_swap_choice[vi] = -1; nv_reachable[vi] = false; nv_range_lo[vi] = 0; nv_range_hi[vi] = 0; nv_rpo[vi] = 0;
        nv_revisit[vi] = -1;
    }
}
fn ng_class_of(v: i32) -> i32 { if v < 0 { return -1; } nv_ensure(v); return nv_class[v]; }

// Memory access -> class, phi state, DFS number, MemoryToUsers, position in a class's memory member list
var na_stamp: i32[>..<];
var na_class: i32[>..<];
var na_phi_state: u8[>..<];
var na_dfs: u32[>..<];
var na_users: i32[>..<];
var na_prev: i32[>..<];
var na_next: i32[>..<];
fn na_ensure(a: i32) {
    let ai = a as i64;
    while na_stamp.len <= ai { na_stamp.push(-1); na_class.push(-1); na_phi_state.push(0); na_dfs.push(0); na_users.push(-1); na_prev.push(-1); na_next.push(-1); }
    if na_stamp[ai] != ng_epoch {
        na_stamp[ai] = ng_epoch;
        na_class[ai] = -1; na_phi_state[ai] = 0; na_dfs[ai] = 0; na_users[ai] = -1; na_prev[ai] = -1; na_next[ai] = -1;
    }
}

let MPS_INVALID: u8 = 0;
let MPS_TOP: u8 = 1;
let MPS_EQUIVALENT: u8 = 2;
let MPS_UNIQUE: u8 = 3;
let ICS_UNKNOWN: u8 = 0;
let ICS_CYCLE_FREE: u8 = 1;
let ICS_CYCLE: u8 = 2;

// CongruenceClass member set (SmallPtrSet<Value *, 4>)
fn cc_insert(c: i32, v: i32) {
    nv_ensure(v);
    nv_prev[v] = ncc[c].last;
    nv_next[v] = -1;
    if ncc[c].last >= 0 { nv_next[ncc[c].last] = v; } else { ncc[c].first = v; }
    ncc[c].last = v;
    ncc[c].size += 1;
    if ncc[c].size > 4 { ncc[c].ever_large = true; }
}
fn cc_unlink(c: i32, v: i32) {
    let p = nv_prev[v];
    let n = nv_next[v];
    if p >= 0 { nv_next[p] = n; } else { ncc[c].first = n; }
    if n >= 0 { nv_prev[n] = p; } else { ncc[c].last = p; }
    nv_prev[v] = -1;
    nv_next[v] = -1;
}
// erase: the last member takes the erased one's place
fn cc_erase(c: i32, v: i32) {
    let last = ncc[c].last;
    if last < 0 { fatal(str("internal: NewGVN: erasing value ", v, " from empty class ", c)); }
    if last == v { cc_unlink(c, v); ncc[c].size -= 1; return; }
    // put last where v was (v's neighbours read after last left the list)
    cc_unlink(c, last);
    let p = nv_prev[v];
    let n = nv_next[v];
    nv_prev[last] = p;
    nv_next[last] = n;
    if p >= 0 { nv_next[p] = last; } else { ncc[c].first = last; }
    if n >= 0 { nv_prev[n] = last; } else { ncc[c].last = last; }
    nv_prev[v] = -1;
    nv_next[v] = -1;
    ncc[c].size -= 1;
}
fn cc_members(c: i32, out: i32[>..<]&) {
    out.clear();
    var m = ncc[c].first;
    while m >= 0 { out.push(m); m = nv_next[m]; }
}
// CC->swap(MembersLeft) with MembersLeft made by inserting `keep` in order
fn cc_replace_members(c: i32, keep: const i32[:]) {
    var m = ncc[c].first;
    while m >= 0 { let n = nv_next[m]; nv_prev[m] = -1; nv_next[m] = -1; m = n; }
    ncc[c].first = -1; ncc[c].last = -1; ncc[c].size = 0; ncc[c].ever_large = false;
    for v in keep { cc_insert(c, v); }
}

// memory members (SmallPtrSet<const MemoryPhi *, 2>)
fn cc_memory_insert(c: i32, a: i32) {
    na_ensure(a);
    na_prev[a] = ncc[c].mlast;
    na_next[a] = -1;
    if ncc[c].mlast >= 0 { na_next[ncc[c].mlast] = a; } else { ncc[c].mfirst = a; }
    ncc[c].mlast = a;
    ncc[c].msize += 1;
}
fn cc_memory_erase(c: i32, a: i32) {
    let p = na_prev[a];
    let n = na_next[a];
    if p >= 0 { na_next[p] = n; } else { ncc[c].mfirst = n; }
    if n >= 0 { na_prev[n] = p; } else { ncc[c].mlast = p; }
    na_prev[a] = -1;
    na_next[a] = -1;
    ncc[c].msize -= 1;
}

fn cc_empty(c: i32) -> bool { ncc[c].size == 0 }
fn cc_is_dead(c: i32) -> bool { ncc[c].size == 0 && ncc[c].msize == 0 }
fn cc_defines_no_memory(c: i32) -> bool { ncc[c].store_count == 0 && ncc[c].msize == 0 }
fn cc_reset_next_leader(c: i32) { ncc[c].next_leader = -1; ncc[c].next_leader_dfs = NG_NO_DFS; }
// addPossibleLeader
fn cc_add_possible_leader(c: i32, v: i32, d: u32) -> bool {
    if d < ncc[c].leader_dfs {
        ncc[c].next_leader = ncc[c].leader;
        ncc[c].next_leader_dfs = ncc[c].leader_dfs;
        ncc[c].leader = v;
        ncc[c].leader_dfs = d;
        return true;
    } else if d < ncc[c].next_leader_dfs {
        ncc[c].next_leader = v;
        ncc[c].next_leader_dfs = d;
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// The pass state (one function at a time)

var ng_fn: i32 = -1;
var ng_num_args: u32 = 0;
var ng_top: i32 = -1;                 // TOPClass
var ng_dead_expr: i32 = -1;           // SingletonDeadExpression
var ng_dfs_to: i32[>..<];             // DFSToInstr: value id, -2 - access for a MemoryPhi, -1 at 0
var ng_reach_edges = hm_new();        // ReachableEdges: (from << 32) | to
var ng_reach_pred_n = hm_new();       // (eliminate) ReachablePredCount
var ng_op_safe = hm_new();            // OpSafeForPHIOfOps: (value << 32) | CacheIdx -> 1 true, 2 false
var ng_cache_idx: i64 = 0;
var ng_erase_list: i32[>..<];         // InstructionsToErase in insertion order
var ng_temp_list: i32[>..<];          // every temporary instruction ever made (cleanupTables deletes them)
var ng_revisit_blocks: i32[>..<];     // the blocks with a RevisitOnReachabilityChange set
var ng_rev = hm_new();                // (block << 32) | dfs -> 1 set, 0 reset

fn ng_edge_key(a: i32, b: i32) -> u64 { let x = (a as i64) as u64; let y = ((b as i64) as u64) & 0xFFFFFFFF; return (x << 32) | y; }
fn ng_edge_reachable(a: i32, b: i32) -> bool { hm_has(ng_reach_edges, ng_edge_key(a, b)) }

// RevisitOnReachabilityChange[BB].set(n) / .reset(n) / iteration
fn ng_rev_set(bb: i32, n: u32) {
    let k = ng_edge_key(bb, n as i32);
    if !hm_has(ng_rev, k) {
        nv_ensure(bb);
        if nv_revisit[bb] < 0 { ng_revisit_blocks.push(bb); }
        nv_revisit[bb] = ns_add(nv_revisit[bb], n as i32);
    }
    hm_put(ng_rev, k, 1);
}
fn ng_rev_reset(bb: i32, n: u32) {
    let k = ng_edge_key(bb, n as i32);
    if hm_has(ng_rev, k) { hm_put(ng_rev, k, 0); }
}
fn ng_rev_has(bb: i32, n: i32) -> bool { hm_get(ng_rev, ng_edge_key(bb, n), 0) == 1 }

// TouchedInstructions (a BitVector)
var ng_touch: u64[>..<];
var ng_touch_bits: i64 = 0;
fn tb_resize(n: i64) {
    ng_touch.clear();
    for k in (n + 63) / 64 { ng_touch.push(0); }
    ng_touch_bits = n;
}
fn tb_set(i: i64) { ng_touch[i >> 6] |= (1 as u64) << ((i & 63) as u64); }
fn tb_reset(i: i64) { ng_touch[i >> 6] &= ~((1 as u64) << ((i & 63) as u64)); }
fn tb_set_range(a: i64, b: i64) { var i = a; while i < b { tb_set(i); i++; } }
fn tb_reset_range(a: i64, b: i64) { var i = a; while i < b { tb_reset(i); i++; } }
fn tb_any() -> bool { for w in ng_touch { if w != 0 { return true; } } return false; }
// find_next(i): the first set bit >= i, -1 if none
fn tb_find_from(i0: i64) -> i64 {
    var i = i0;
    if i < 0 { i = 0; }
    while i < ng_touch_bits {
        let w = ng_touch[i >> 6] >> ((i & 63) as u64);
        if w == 0 { i = ((i >> 6) + 1) << 6; continue; }
        return i + ctz(w);
    }
    return -1;
}

// InstrToDFSNum / MemoryToDFSNum
fn ng_dfs(v: i32) -> u32 { if v < 0 { return 0; } nv_ensure(v); return nv_dfs[v]; }
fn ng_mem_dfs(a: i32) -> u32 {
    if macc[a].kind == MAK_PHI { na_ensure(a); return na_dfs[a]; }
    return ng_dfs(macc[a].inst);
}
fn ng_from_dfs(n: i64) -> i32 { ng_dfs_to[n] }

// getMemoryAccess(I): MSSA's, or a temporary's
fn ng_mem_access(i: i32) -> i32 {
    let a = mssa_access_of(i);
    if a >= 0 { return a; }
    nv_ensure(i);
    return nv_temp_mem[i];
}
fn ng_block_phi_access(bb: i32) -> i32 { mssa_access_of(bb) }
// getBlockForValue (an instruction, fake or real; a MemoryPhi as -2 - access)
fn ng_block_of(v: i32) -> i32 {
    if v <= -2 { return macc[-2 - v].bb; }
    let p = insts[inst_of(v)].parent;
    if p >= 0 { return p; }
    nv_ensure(v);
    return nv_temp_block[v];
}

fn ng_is_phi(v: i32) -> bool { is_inst(v) && iop(v) == OP_PHI }
// getCopyOf / isCopyOfPHI / isCopyOfAPHI
fn ng_copy_of(v: i32) -> i32 {
    if is_inst(v) && iop(v) == OP_BITCAST && vals[v].ty == vals[op(v, 0)].ty { return op(v, 0); }
    return -1;
}
fn ng_is_copy_of_phi(v: i32, pn: i32) -> bool { v == pn || ng_copy_of(v) == pn }
fn ng_is_copy_of_a_phi(v: i32) -> bool { let c = ng_copy_of(v); return c >= 0 && ng_is_phi(c); }
// alwaysAvailable: constants and arguments
fn ng_always_available(v: i32) -> bool { v >= 0 && (is_constant(v) || vals[v].kind == VK_ARG) }

// isBackedge(From, To)
fn ng_is_backedge(from: i32, to: i32) -> bool {
    if from == to { return true; }
    return ng_rpo_of(from) >= ng_rpo_of(to);
}
fn ng_rpo_of(bb: i32) -> u32 { if bb < 0 || !dt_has_node(DT_DOM, bb) { return 0; } nv_ensure(bb); return nv_rpo[bb]; }

// getRank / shouldSwapOperands. Ties (same rank: constants) are ordered by address in LLVM; here by value id.
fn ng_rank(v: i32) -> u64 {
    let k = vals[v].kind;
    if is_constant(v) {
        if k == VK_CEXPR { return 3; }
        if k == VK_POISON { return 1; }
        if k == VK_UNDEF { return 2; }
        return 0;
    }
    if k == VK_ARG { return 4 + (args_no[vals[v].sub] as u64); }
    let d = ng_dfs(v);
    if d > 0 { return 5 + (ng_num_args as u64) + (d as u64); }
    return 0xFFFFFFFF;
}
fn ng_should_swap(a: i32, b: i32) -> bool {
    let ra = ng_rank(a);
    let rb = ng_rank(b);
    if ra != rb { return ra > rb; }
    return a > b;
}
// shouldSwapOperandsForPredicate(A, B, I)
fn ng_should_swap_for_predicate(a: i32, b: i32, i: i32) -> bool {
    nv_ensure(i);
    // the swap picks the value of an EQ copy: between two different constants (same rank) LLVM decides by address.
    // Constant expressions this run folded are allocated in evaluation order, which the value ids follow; other
    // constants (some made lazily by anything, like i1 true / false) have no order we can reproduce.
    if a != b && ng_rank(a) == ng_rank(b) {
        let made_here = vals[a].kind == VK_CEXPR && vals[b].kind == VK_CEXPR && a >= ng_id_mark && b >= ng_id_mark;
        if !made_here { ng_not_ported("predicate operands of equal rank (LLVM orders them by address)"); }
    }
    if ng_should_swap(a, b) {
        nv_swap_choice[i] = b;
        return true;
    }
    let seen = nv_swap_choice[i];
    if seen != -1 {
        if seen >= 0 {
            if seen == b { return true; }
            nv_swap_choice[i] = -2;
        }
    }
    return false;
}

// lookupOperandLeader(V)
fn ng_lookup_leader(v: i32) -> i32 {
    let c = ng_class_of(v);
    if c >= 0 {
        if c == ng_top { return c_poison(vals[v].ty); }
        return if ncc[c].stored >= 0 { ncc[c].stored } else { ncc[c].leader };
    }
    return v;
}
fn ng_memory_class(a: i32) -> i32 {
    na_ensure(a);
    let c = na_class[a];
    if c < 0 { fatal("internal: NewGVN: should have found memory class"); }
    return c;
}
fn ng_lookup_memory_leader(a: i32) -> i32 { ncc[ng_memory_class(a)].mem_leader }
fn ng_is_memory_top(a: i32) -> bool { ng_memory_class(a) == ng_top }

// createCongruenceClass(Leader, E)
fn ng_new_class(leader: i32, e: i32) -> i32 {
    var ld: u32 = 0;
    if leader < 0 { ld = NG_NO_DFS; } else if is_inst(leader) { ld = ng_dfs(leader); }
    let id = ncc.len as i32;
    ncc.push(NCC { id: id, leader: leader, leader_dfs: ld, next_leader: -1, next_leader_dfs: NG_NO_DFS, stored: -1, mem_leader: -1,
                   def_expr: e, store_count: 0, first: -1, last: -1, size: 0, ever_large: false, mfirst: -1, mlast: -1, msize: 0 });
    return id;
}
fn ng_new_memory_class(a: i32) -> i32 { let c = ng_new_class(-1, -1); ncc[c].mem_leader = a; return c; }
fn ng_ensure_leader_of_memory_class(a: i32) -> i32 {
    var c = ng_memory_class(a);
    if ncc[c].mem_leader != a { c = ng_new_memory_class(a); }
    return c;
}
fn ng_new_singleton_class(m: i32) -> i32 {
    let c = ng_new_class(m, -1);
    cc_insert(c, m);
    nv_class[m] = c;
    return c;
}

// ---------------------------------------------------------------------------------------------
// Expression creation

// ExprResult: the expression, an extra dependency (value), a predicate dependency (info)
var er_extra: i32 = -1;
var er_pred: i32 = -1;
fn er_clear() { er_extra = -1; er_pred = -1; }

fn ng_dead_expression() -> i32 { ng_dead_expr }
fn ng_variable_expression(v: i32) -> i32 {
    let e = nx_new(ET_VARIABLE, 1000 + vals[v].kind as i64);
    nx[e].value = v;
    return e;
}
fn ng_constant_expression(c: i32) -> i32 {
    let e = nx_new(ET_CONSTANT, 1000 + vals[c].kind as i64);
    nx[e].value = c;
    return e;
}
fn ng_variable_or_constant(v: i32) -> i32 { if is_constant(v) { ng_constant_expression(v) } else { ng_variable_expression(v) } }
fn ng_unknown_expression(i: i32) -> i32 {
    let e = nx_new(ET_UNKNOWN, iop(i));
    nx[e].inst = i;
    return e;
}

// setBasicExpressionInfo(I, E): true if all operand leaders are constants
fn ng_set_basic_info(i: i32, e: i32) -> bool {
    var all_const = true;
    nx[e].ty = if iop(i) == OP_GEP { insts[inst_of(i)].ty2 } else { vals[i].ty as i32 };
    nx[e].opcode = iop(i);
    for k in nops(i) {
        let o = ng_lookup_leader(op(i, k));
        all_const = all_const && is_constant(o);
        nx_push_op(e, o);
    }
    return all_const;
}

// The SimplifyQuery of NewGVN: UseInstrInfo = false, CanUseUndef = false, with DT / AC / TLI
fn ng_sq(i: i32) -> SQ { sq_without_undef(sq_new(i)) }

// checkExprResults(E, I, V): the simpler expression (er_extra set), or -1
fn ng_check_results(e: i32, i: i32, v: i32) -> i32 {
    if v < 0 { return -1; }
    if is_constant(v) { return ng_constant_expression(v); }
    if vals[v].kind == VK_ARG || vals[v].kind == VK_GVAR { return ng_variable_expression(v); }
    let c = ng_class_of(v);
    if c >= 0 {
        if ncc[c].leader >= 0 && ncc[c].leader != i { er_extra = v; return ng_variable_or_constant(ncc[c].leader); }
        if ncc[c].def_expr >= 0 { er_extra = v; return ncc[c].def_expr; }
    }
    return -1;
}

fn ng_simplify_begin() { iiq_off = true; }
fn ng_simplify_end() { iiq_off = false; }

// createBinaryExpression(Opcode, T, Arg1, Arg2, I)
fn ng_binary_expression(opc: i64, t: i32, a0: i32, b0: i32, i: i32) -> i32 {
    let e = nx_new(ET_BASIC, opc);
    nx[e].ty = t;
    var a = a0;
    var b = b0;
    if is_commutative(opc) && ng_should_swap(a, b) { let x = a; a = b; b = x; }
    nx_push_op(e, ng_lookup_leader(a));
    nx_push_op(e, ng_lookup_leader(b));
    ng_simplify_begin();
    let v = simplify_binop(opc, nx_op(e, 0), nx_op(e, 1), ng_sq(i), RECURSION_LIMIT);
    ng_simplify_end();
    er_clear();
    let s = ng_check_results(e, i, v);
    if s >= 0 {
        ng_add_additional_users_res(i);
        return s;
    }
    er_clear();
    return e;
}

// createExpression(I): the expression; er_extra / er_pred set for the caller
fn ng_create_expression(i: i32) -> i32 {
    er_clear();
    let e = nx_new(ET_BASIC, 0);
    let all_const = ng_set_basic_info(i, e);
    let o = iop(i);
    if is_commutative(o) {
        if nx[e].nops != 2 { fatal("internal: NewGVN: unsupported commutative instruction"); }
        if ng_should_swap(nx_op(e, 0), nx_op(e, 1)) { nx_swap_ops(e, 0, 1); }
    }
    let q = ng_sq(i);
    var v: i32 = -1;
    var tried = false;
    if o == OP_ICMP || o == OP_FCMP {
        var pred = inst_pred(i);
        if ng_should_swap(nx_op(e, 0), nx_op(e, 1)) { nx_swap_ops(e, 0, 1); pred = pred_swap_any(pred); }
        nx[e].opcode = (o << 8) | pred;
        ng_simplify_begin();
        v = simplify_cmp(pred, nx_op(e, 0), nx_op(e, 1), q, RECURSION_LIMIT);
        ng_simplify_end();
        tried = true;
    } else if o == OP_SELECT {
        if is_constant(nx_op(e, 0)) || nx_op(e, 1) == nx_op(e, 2) {
            ng_simplify_begin();
            v = simplify_select(nx_op(e, 0), nx_op(e, 1), nx_op(e, 2), 0, q, RECURSION_LIMIT);
            ng_simplify_end();
            tried = true;
        }
    } else if is_binary_op(o) {
        ng_simplify_begin();
        v = simplify_binop(o, nx_op(e, 0), nx_op(e, 1), q, RECURSION_LIMIT);
        ng_simplify_end();
        tried = true;
    } else if is_cast_op(o) {
        ng_simplify_begin();
        v = simplify_cast(o, nx_op(e, 0), vals[i].ty as i32, q, RECURSION_LIMIT);
        ng_simplify_end();
        tried = true;
    } else if o == OP_GEP {
        let mark = is_ops.len;
        for k in 1..(nx[e].nops as i64) { is_ops.push(nx_op(e, k)); }
        ng_simplify_begin();
        v = simplify_gep(insts[inst_of(i)].ty2, nx_op(e, 0), mark, (nx[e].nops - 1) as i64, gep_flags(i), q, RECURSION_LIMIT);
        ng_simplify_end();
        is_ops.resize(mark);
        tried = true;
    } else if all_const {
        let mark = is_ops.len;
        for k in nx[e].nops as i64 { is_ops.push(nx_op(e, k)); }
        v = cf_fold_inst_operands(i, mark, nx[e].nops as i64, false);
        is_ops.resize(mark);
        tried = true;
    }
    if tried {
        let s = ng_check_results(e, i, v);
        if s >= 0 { return s; }
        er_clear();
    }
    return e;
}

// createAggregateValueExpression(I)
fn ng_aggregate_expression(i: i32) -> i32 {
    let e = nx_new(ET_AGGREGATE, 0);
    ng_set_basic_info(i, e);
    let ii = inst_of(i);
    nx[e].ints = nx_ints.len as i32;
    for k in insts[ii].naux as i64 { nx_ints.push(ints[insts[ii].aux + k] as i64); }
    nx[e].nints = insts[ii].naux as i32;
    return e;
}

// createCallExpression(CI, MA)
fn ng_call_expression(ci: i32, ma: i32) -> i32 {
    let e = nx_new(ET_CALL, 0);
    nx[e].inst = ci;
    nx[e].mem = ma;
    ng_set_basic_info(ci, e);
    let id = inst_iid(ci);
    if id != 0 && slp_intrinsic_is_commutative(id) {
        if nx[e].nops < 2 { fatal("internal: NewGVN: unsupported commutative intrinsic"); }
        if ng_should_swap(nx_op(e, 0), nx_op(e, 1)) { nx_swap_ops(e, 0, 1); }
    }
    return e;
}

// createLoadExpression(LoadType, PointerOp, LI, MA)
fn ng_load_expression(lty: i32, ptr: i32, li: i32, ma: i32) -> i32 {
    let e = nx_new(ET_LOAD, 0);
    nx[e].inst = li;
    nx[e].mem = ng_lookup_memory_leader(ma);
    nx[e].ty = lty;
    nx_push_op(e, ptr);
    return e;
}
// createStoreExpression(SI, MA)
fn ng_store_expression(si: i32, ma: i32) -> i32 {
    let sv = ng_lookup_leader(op(si, 0));
    let e = nx_new(ET_STORE, 0);
    nx[e].inst = si;
    nx[e].stored = sv;
    nx[e].mem = ma;
    nx[e].ty = vals[op(si, 0)].ty as i32;
    nx_push_op(e, ng_lookup_leader(op(si, 1)));
    return e;
}

// ---------------------------------------------------------------------------------------------
// Symbolic evaluation

fn ng_is_simple(i: i32) -> bool { !inst_is_atomic(i) && !inst_is_volatile(i) }
fn ng_must_alias(a: i32, b: i32) -> bool { aa_alias_simple(ml_before_or_after(a), ml_before_or_after(b)).k as i64 == AR_MUST }
fn ng_clobbering(ma: i32) -> i32 {
    let q = aq_push(CA_SIMPLE);
    let r = mssa_get_clobbering(ma, q);
    aq_pop(q);
    return r;
}
fn ng_is_mem_intrinsic(i: i32) -> bool {
    let id = inst_iid(i);
    return id == IID_memcpy || id == IID_memcpy_inline || id == IID_memmove || id == IID_memset || id == IID_memset_inline;
}

// performSymbolicStoreEvaluation(I)
fn ng_symbolic_store(i: i32) -> i32 {
    let sa = ng_mem_access(i);
    var rhs = ma_def(sa);
    if flag_bool("enable-store-refinement", false) { rhs = ng_clobbering(sa); }
    rhs = ng_lookup_memory_leader(rhs);
    if rhs != ma_def(sa) { ng_add_memory_users(rhs, sa); }
    if rhs == sa { rhs = mssa_live(); }
    if ng_is_simple(i) {
        let last = ng_store_expression(i, rhs);
        let k = nt_find(NT_CLASS, last);
        let lcc = if k >= 0 { nt_vals[k] } else { -1 };
        if lcc >= 0 && ncc[lcc].stored == nx[last].stored { return last; }
        let sv = nx[last].stored;
        if is_inst(sv) && iop(sv) == OP_LOAD {
            if ng_lookup_leader(op(sv, 0)) == nx_op(last, 0) && ng_lookup_memory_leader(ma_def(ng_mem_access(sv))) == rhs {
                return last;
            }
        }
    }
    return ng_store_expression(i, sa);
}

// performSymbolicLoadCoercion(LoadType, LoadPtr, LI, DepInst, DefiningAccess)
fn ng_load_coercion(lty: i32, lptr: i32, li: i32, dep: i32) -> i32 {
    let o = iop(dep);
    if o == OP_STORE {
        if (inst_is_atomic(li) && !inst_is_atomic(dep)) || lty == vals[op(dep, 0)].ty as i32 { return -1; }
        let off = vnc_analyze_from_store(lty, lptr, dep);
        if off >= 0 {
            let c = ng_lookup_leader(op(dep, 0));
            if is_constant(c) {
                let r = vnc_get_constant_value_for_load(c, off, lty);
                if r >= 0 { return ng_constant_expression(r); }
            }
        }
    } else if o == OP_LOAD {
        if inst_is_atomic(li) && !inst_is_atomic(dep) { return -1; }
        let off = vnc_analyze_from_load(lty, lptr, dep);
        if off >= 0 {
            let c = ng_lookup_leader(dep);
            if is_constant(c) {
                let r = vnc_get_constant_value_for_load(c, off, lty);
                if r >= 0 { return ng_constant_expression(r); }
            }
        }
    } else if o == OP_CALL && ng_is_mem_intrinsic(dep) {
        let off = vnc_analyze_from_mem_inst(lty, lptr, dep);
        if off >= 0 {
            let r = vnc_get_constant_mem_inst_value_for_load(dep, off, lty);
            if r >= 0 { return ng_constant_expression(r); }
        }
    }
    if inst_iid(dep) == IID_lifetime_start {
        let lp = op(dep, 0);
        if lptr == ng_lookup_leader(lp) || ng_must_alias(lptr, lp) { return ng_constant_expression(c_undef(lty)); }
    }
    if ty_kind(vals[dep].ty) != TK_PTR || (lptr != ng_lookup_leader(dep) && !ng_must_alias(lptr, dep)) { return -1; }
    if iop(dep) == OP_ALLOCA { return ng_constant_expression(c_undef(lty)); }
    let iv = mb_initial_value_of_allocation(dep, lty);
    if iv >= 0 { return ng_constant_expression(iv); }
    return -1;
}

// performSymbolicLoadEvaluation(I)
fn ng_symbolic_load(i: i32) -> i32 {
    if !ng_is_simple(i) { return -1; }
    let lal = ng_lookup_leader(op(i, 0));
    if vals[lal].kind == VK_UNDEF || vals[lal].kind == VK_POISON { return ng_constant_expression(c_poison(vals[i].ty)); }
    let orig = ng_mem_access(i);
    let def = ng_clobbering(orig);
    if !mssa_is_live(def) && macc[def].kind == MAK_DEF {
        let di = macc[def].inst;
        nv_ensure(inst_parent(di));
        if !nv_reachable[inst_parent(di)] { return ng_constant_expression(c_poison(vals[i].ty)); }
        let r = ng_load_coercion(vals[i].ty as i32, lal, i, di);
        if r >= 0 { return r; }
    }
    let le = ng_load_expression(vals[i].ty as i32, lal, i, def);
    if nx[le].mem != def { ng_add_memory_users(nx[le].mem, orig); }
    return le;
}

// performSymbolicPredicateInfoEvaluation(I): er_extra / er_pred set
fn ng_symbolic_predicate(i: i32) -> i32 {
    let p = pi_info_for(i);
    if p < 0 { return -1; }
    let ok, pred0, other = pi_constraint(p);
    if !ok { return -1; }
    // only ICMP_EQ and FCMP_OEQ make an expression; the swap choice below is only consulted for them
    if pred0 != 32 && pred0 != 1 { return -1; }
    var pred = pred0;
    let cmp0 = op(i, 0);
    var first = ng_lookup_leader(cmp0);
    var second = ng_lookup_leader(other);
    var used = cmp0;
    if ng_should_swap_for_predicate(first, second, i) {
        let t = first; first = second; second = t;
        pred = pred_swap_any(pred);
        used = other;
    }
    if pred == 32 {
        er_extra = used;
        er_pred = p;
        return ng_variable_or_constant(first);
    }
    // FCMP_OEQ with a non-zero ConstantFP
    if pred == 1 && vals[first].kind == VK_CFP && !cfp_is_zero(first) {
        er_extra = used;
        er_pred = p;
        return ng_constant_expression(first);
    }
    return -1;
}

// performSymbolicCallEvaluation(I)
fn ng_symbolic_call(i: i32) -> i32 {
    if func_has_fn_attr(ng_fn, AK_PresplitCoroutine) { return -1; }
    if call_has_fn_attr(i, AK_Convergent) { return -1; }
    let me = aa_call_me_simple(i);
    if me_none(me) { return ng_call_expression(i, ncc[ng_top].mem_leader); }
    if me_only_reads(me) {
        let ma = mssa_access_of(i);
        if ma >= 0 { return ng_call_expression(i, ng_clobbering(ma)); }
        return ng_call_expression(i, ncc[ng_top].mem_leader);
    }
    return -1;
}

// TarjanSCC (over instruction operands) and isCycleFree
var ts_dfs_num: u32 = 1;
var ts_root: u32[>..<];          // value-id indexed, with nv epoch (0 = not visited)
var ts_in_comp: bool[>..<];
var ts_comp_of: i32[>..<];
var ts_stack: i32[>..<];
var ts_comp_first: i32[>..<];    // component k: members ts_comp_members[first .. first + n]
var ts_comp_n: i32[>..<];
var ts_comp_members: i32[>..<];
var ts_stamp: i32[>..<];
fn ts_ensure(v: i32) {
    while ts_root.len <= (v as i64) { ts_root.push(0); ts_in_comp.push(false); ts_comp_of.push(0); ts_stamp.push(-1); }
    if ts_stamp[v] != ng_epoch { ts_stamp[v] = ng_epoch; ts_root[v] = 0; ts_in_comp[v] = false; ts_comp_of[v] = 0; }
}
fn ts_reset() {
    ts_dfs_num = 1;
    ts_stack.clear();
    ts_comp_first.clear(); ts_comp_n.clear(); ts_comp_members.clear();
    ts_comp_first.push(0); ts_comp_n.push(0);
}
recursive fn ts_find_scc(i: i32) {
    ts_ensure(i);
    ts_dfs_num += 1;
    ts_root[i] = ts_dfs_num;
    let our = ts_dfs_num;
    for k in nops(i) {
        let o = op(i, k);
        if o < 0 || !is_inst(o) { continue; }
        ts_ensure(o);
        if ts_root[o] == 0 { ts_find_scc(o); }
        if !ts_in_comp[o] { ts_root[i] = min(ts_root[i], ts_root[o]); }
    }
    if ts_root[i] == our {
        let id = ts_comp_first.len as i32;
        let first = ts_comp_members.len as i32;
        ts_comp_members.push(i);
        ts_in_comp[i] = true;
        ts_comp_of[i] = id;
        while ts_stack.len > 0 && ts_root[ts_stack[ts_stack.len - 1]] >= our {
            let m = ts_stack.pop();
            ts_comp_members.push(m);
            ts_in_comp[m] = true;
            ts_comp_of[m] = id;
        }
        ts_comp_first.push(first);
        ts_comp_n.push((ts_comp_members.len as i32) - first);
    } else {
        ts_stack.push(i);
    }
}
fn ng_is_cycle_free(i: i32) -> bool {
    nv_ensure(i);
    var ics = nv_cycle[i];
    if ics == ICS_UNKNOWN {
        ts_ensure(i);
        if ts_root[i] == 0 { ts_find_scc(i); }
        let c = ts_comp_of[i];
        let first = ts_comp_first[c] as i64;
        let n = ts_comp_n[c] as i64;
        if n == 1 { nv_cycle[i] = ICS_CYCLE_FREE; }
        else {
            var all_phis = true;
            for k in n { let m = ts_comp_members[first + k]; if !ng_is_phi(m) && !ng_is_copy_of_a_phi(m) { all_phis = false; } }
            ics = if all_phis { ICS_CYCLE_FREE } else { ICS_CYCLE };
            for k in n { let m = ts_comp_members[first + k]; if ng_is_phi(m) { nv_ensure(m); if nv_cycle[m] == ICS_UNKNOWN { nv_cycle[m] = ics; } } }
        }
    }
    return ics != ICS_CYCLE;
}

// someEquivalentDominates(Inst, U)
fn ng_some_equivalent_dominates(inst: i32, u: i32) -> bool {
    let c = ng_class_of(inst);
    if c < 0 { return false; }
    let l = ncc[c].leader;
    if ng_always_available(l) { return true; }
    if dt_value_dominates_inst(l, u) { return true; }
    let nl = ncc[c].next_leader;
    if nl >= 0 && dt_value_dominates_inst(nl, u) { return true; }
    var m = ncc[c].first;
    while m >= 0 {
        if m != l && dt_value_dominates_inst(m, u) { return true; }
        m = nv_next[m];
    }
    return false;
}

// sortPHIOps: by the RPO start of the incoming block
fn ng_sort_phi_ops(vs: i32[>..<]&, bs: i32[>..<]&) {
    // llvm::sort with unique keys per distinct block; equal blocks keep no particular order in LLVM, but their
    // values are filtered identically
    let n = vs.len;
    var a: i64 = 1;
    while a < n {
        var b = a;
        while b > 0 && ng_range_lo(bs[b - 1]) > ng_range_lo(bs[b]) {
            let tv = vs[b]; vs[b] = vs[b - 1]; vs[b - 1] = tv;
            let tb = bs[b]; bs[b] = bs[b - 1]; bs[b - 1] = tb;
            b--;
        }
        a++;
    }
}
fn ng_range_lo(bb: i32) -> u32 { nv_ensure(bb); return nv_range_lo[bb]; }

// createPHIExpression(PHIOperands, I, PHIBlock, HasBackedge, OriginalOpsConstant)
fn ng_phi_expression(vs: const i32[:], bs: const i32[:], i: i32, phib: i32, has_backedge: bool&, orig_const: bool&) -> i32 {
    let e = nx_new(ET_PHI, OP_PHI);
    nx[e].bb = phib;
    nx[e].ty = vals[vs[0]].ty as i32;
    for k in vs.len {
        let v = vs[k];
        let bb = bs[k];
        if ng_is_phi(i) && ng_is_copy_of_phi(v, i) { continue; }
        if !ng_edge_reachable(bb, phib) { continue; }
        if ng_class_of(v) == ng_top { continue; }
        orig_const = orig_const && is_constant(v);
        has_backedge = has_backedge || ng_is_backedge(bb, phib);
        let l = ng_lookup_leader(v);
        if l == i { continue; }
        nx_push_op(e, l);
    }
    return e;
}

// performSymbolicPHIEvaluation(PHIOps, I, PHIBlock)
fn ng_symbolic_phi(vs: const i32[:], bs: const i32[:], i: i32, phib: i32) -> i32 {
    var has_backedge = false;
    var orig_const = true;
    let e = ng_phi_expression(vs, bs, i, phib, has_backedge, orig_const);
    var has_undef = false;
    var has_poison = false;
    var first: i32 = -1;
    var all_same = true;
    var nf = 0;
    for k in nx[e].nops as i64 {
        let a = nx_op(e, k);
        if vals[a].kind == VK_POISON { has_poison = true; continue; }
        if vals[a].kind == VK_UNDEF { has_undef = true; continue; }
        if nf == 0 { first = a; } else if a != first { all_same = false; }
        nf++;
    }
    if nf == 0 {
        if has_undef { return ng_constant_expression(c_undef(vals[i].ty)); }
        if has_poison { return ng_constant_expression(c_poison(vals[i].ty)); }
        return ng_dead_expression();
    }
    if all_same {
        if has_undef && !is_guaranteed_not_to_be_poison(first, -1, 0) { return e; }
        if has_poison || has_undef {
            if has_backedge && !orig_const && vals[first].kind != VK_UNDEF && !ng_is_cycle_free(i) { return e; }
            if is_inst(first) && !ng_some_equivalent_dominates(first, i) { return e; }
        }
        if is_inst(first) && ng_dfs(first) > ng_dfs(i) { return e; }
        return ng_variable_or_constant(first);
    }
    return e;
}

// performSymbolicAggrValueEvaluation(I)
fn ng_symbolic_aggr(i: i32) -> i32 {
    if iop(i) == OP_EXTRACTVALUE {
        let wo = op(i, 0);
        let id = inst_iid(wo);
        let is_wo = id == IID_sadd_with_overflow || id == IID_uadd_with_overflow || id == IID_ssub_with_overflow ||
                    id == IID_usub_with_overflow || id == IID_smul_with_overflow || id == IID_umul_with_overflow;
        if is_wo && insts[inst_of(i)].naux == 1 && ints[insts[inst_of(i)].aux] == 0 {
            let bo = if id == IID_sadd_with_overflow || id == IID_uadd_with_overflow { OP_ADD }
                     else if id == IID_ssub_with_overflow || id == IID_usub_with_overflow { OP_SUB } else { OP_MUL };
            return ng_binary_expression(bo, vals[i].ty as i32, cb_arg(wo, 0), cb_arg(wo, 1), i);
        }
    }
    return ng_aggregate_expression(i);
}

// performSymbolicCmpEvaluation(I): er_extra / er_pred set
fn ng_symbolic_cmp(i: i32) -> i32 {
    er_clear();
    var op0 = ng_lookup_leader(op(i, 0));
    var op1 = ng_lookup_leader(op(i, 1));
    var our = inst_pred(i);
    if ng_should_swap(op0, op1) { let t = op0; op0 = op1; op1 = t; our = pred_swap_any(our); }
    var last_pi: i32 = -1;
    let cmp_pi = pi_info_for(i);
    if cmp_pi >= 0 && (pis[cmp_pi].kind == PT_COND_ASSUME || pis[cmp_pi].kind == PT_BUNDLE_ASSUME) {
        return ng_constant_expression(c_bool_ty(vals[i].ty, true));
    }
    if op0 == op1 {
        if pred_true_when_eq(inst_pred(i)) { return ng_constant_expression(c_bool_ty(vals[i].ty, true)); }
        if pred_false_when_eq(inst_pred(i)) { return ng_constant_expression(c_bool_ty(vals[i].ty, false)); }
    }
    for k in 2 {
        let pi = pi_info_for(op(i, k));
        if pi < 0 || pis[pi].kind != PT_BRANCH { continue; }
        if pi == last_pi { continue; }
        last_pi = pi;
        if !dt_dominates_block(DT_DOM, pis[pi].to, inst_parent_or_temp(i)) { continue; }
        let bc = pis[pi].cond;
        if !(is_inst(bc) && (iop(bc) == OP_ICMP || iop(bc) == OP_FCMP)) { continue; }
        var b0 = ng_lookup_leader(op(bc, 0));
        var b1 = ng_lookup_leader(op(bc, 1));
        var bp = inst_pred(bc);
        if ng_should_swap(b0, b1) { let t = b0; b0 = b1; b1 = t; bp = pred_swap_any(bp); }
        if b0 == op0 && b1 == op1 {
            if pis[pi].true_edge {
                let has, r = ng_implied_by_matching_cmp(bp, our);
                if has { er_pred = pi; return ng_constant_expression(c_bool_ty(vals[i].ty, r)); }
            } else {
                if bp == our { er_pred = pi; return ng_constant_expression(c_bool_ty(vals[i].ty, false)); }
                if bp == pred_inverse_any(our) { er_pred = pi; return ng_constant_expression(c_bool_ty(vals[i].ty, true)); }
            }
        }
    }
    return ng_create_expression(i);
}
fn inst_parent_or_temp(i: i32) -> i32 { ng_block_of(i) }
// ICmpInst::isImpliedByMatchingCmp(Pred1, Pred2) on plain predicates: (known, value)
fn ng_implied_by_matching_cmp(a: i64, b: i64) -> bool, bool {
    let r = implied_by_matching_cmp(cp(a, false), cp(b, false));
    return r >= 0, r == 1;
}

// ---------------------------------------------------------------------------------------------
// Users and touching

fn ng_touch_value(v: i32) { let d = ng_dfs(v); tb_set(d as i64); }
// addAdditionalUsers(To, User)
fn ng_add_additional_users(to: i32, user: i32) {
    if is_inst(to) { nv_ensure(to); nv_add_users[to] = ns_add(nv_add_users[to], user); }
}
// addAdditionalUsers(ExprResult &Res, User): consumes er_extra / er_pred
fn ng_add_additional_users_res(user: i32) {
    if er_extra >= 0 && er_extra != user { ng_add_additional_users(er_extra, user); }
    er_extra = -1;
    if er_pred >= 0 {
        let k = pis[er_pred].kind;
        if k == PT_BRANCH || k == PT_COND_ASSUME {
            let c = pis[er_pred].cond;
            nv_ensure(c);
            nv_pred_users[c] = ns_add(nv_pred_users[c], user);
        }
    }
    er_pred = -1;
}
// touchAndErase(AdditionalUsers, V) and markUsersTouched(V)
fn ng_mark_users_touched(v: i32) {
    var u = vals[v].first_use;
    while u >= 0 {
        let user = uses[u].user;
        if !is_inst(user) { fatal("internal: NewGVN: use of value not within an instruction"); }
        ng_touch_value(user);
        u = uses[u].next;
    }
    nv_ensure(v);
    var k = nv_add_users[v];
    while k >= 0 { ng_touch_value(ng_set[k].v); k = ng_set[k].next; }
    nv_add_users[v] = -1;
}
// addMemoryUsers(To, U)
fn ng_add_memory_users(to: i32, u: i32) { na_ensure(to); na_users[to] = ns_add(na_users[to], u); }
fn ng_mark_memory_def_touched(a: i32) { tb_set(ng_mem_dfs(a) as i64); }
// markMemoryUsersTouched(MA)
fn ng_mark_memory_users_touched(a: i32) {
    if macc[a].kind == MAK_USE { return; }
    var u = mssa_first_use(a);
    while u >= 0 { tb_set(ng_mem_dfs(mssa_use_user(u)) as i64); u = mssa_use_next(u); }
    na_ensure(a);
    var k = na_users[a];
    while k >= 0 { tb_set(ng_mem_dfs(ng_set[k].v) as i64); k = ng_set[k].next; }
    na_users[a] = -1;
}
// markPredicateUsersTouched(I)
fn ng_mark_predicate_users_touched(i: i32) {
    nv_ensure(i);
    var k = nv_pred_users[i];
    while k >= 0 { ng_touch_value(ng_set[k].v); k = ng_set[k].next; }
    nv_pred_users[i] = -1;
}
fn ng_mark_memory_leader_change_touched(c: i32) {
    var a = ncc[c].mfirst;
    while a >= 0 { ng_mark_memory_def_touched(a); a = na_next[a]; }
}
fn ng_mark_value_leader_change_touched(c: i32) {
    var m = ncc[c].first;
    while m >= 0 {
        if is_inst(m) { ng_touch_value(m); }
        nv_leader_change[m] = true;
        m = nv_next[m];
    }
}
// markPhiOfOpsChanged(E): touchAndErase(ExpressionToPhiOfOps, E)
fn ng_mark_phi_of_ops_changed(e: i32) {
    let k = nt_find(NT_PHIOFOPS, e);
    if k < 0 { return; }
    var s = nt_vals[k];
    while s >= 0 { ng_touch_value(ng_set[s].v); s = ng_set[s].next; }
    nt_erase(k);
}

// ---------------------------------------------------------------------------------------------
// Leaders and class moves

// getNextMemoryLeader(CC)
fn ng_next_memory_leader(c: i32) -> i32 {
    if cc_defines_no_memory(c) { fatal("internal: NewGVN: no next memory leader"); }
    if ncc[c].store_count > 0 {
        let nl = ncc[c].next_leader;
        if nl >= 0 && is_inst(nl) && iop(nl) == OP_STORE { return ng_mem_access(nl); }
        var best: i32 = -1;
        var bd: u32 = NG_NO_DFS;
        var m = ncc[c].first;
        while m >= 0 {
            if is_inst(m) && iop(m) == OP_STORE { let d = ng_dfs(m); if d < bd { bd = d; best = m; } }
            m = nv_next[m];
        }
        return ng_mem_access(best);
    }
    if ncc[c].msize == 1 { return ncc[c].mfirst; }
    var best: i32 = -1;
    var bd: u32 = NG_NO_DFS;
    var a = ncc[c].mfirst;
    while a >= 0 { let d = ng_mem_dfs(a); if d < bd { bd = d; best = a; } a = na_next[a]; }
    return best;
}
// getNextValueLeader(CC)
fn ng_next_value_leader(c: i32) -> i32 {
    if ncc[c].size == 1 || c == ng_top {
        if ncc[c].size > 1 && ncc[c].ever_large { ng_not_ported("the first member of a large TOP class (pointer order)"); }
        return ncc[c].first;
    }
    if ncc[c].next_leader >= 0 { return ncc[c].next_leader; }
    var best: i32 = -1;
    var bd: u32 = NG_NO_DFS;
    var m = ncc[c].first;
    while m >= 0 { let d = ng_dfs(m); if d < bd { bd = d; best = m; } m = nv_next[m]; }
    return best;
}
// setMemoryClass(From, NewClass): true if it changed
fn ng_set_memory_class(from: i32, nc: i32) -> bool {
    na_ensure(from);
    let oc = na_class[from];
    if oc < 0 { return false; }
    if oc == nc { return false; }
    if macc[from].kind == MAK_PHI {
        cc_memory_erase(oc, from);
        cc_memory_insert(nc, from);
        if ncc[oc].mem_leader == from {
            if cc_defines_no_memory(oc) { ncc[oc].mem_leader = -1; }
            else {
                ncc[oc].mem_leader = ng_next_memory_leader(oc);
                ng_mark_memory_leader_change_touched(oc);
            }
        }
    }
    na_class[from] = nc;
    return true;
}
// moveMemoryToNewCongruenceClass(I, InstMA, OldClass, NewClass)
fn ng_move_memory(i: i32, ma: i32, oc: i32, nc: i32) {
    if ncc[nc].mem_leader < 0 {
        ncc[nc].mem_leader = ma;
        ng_mark_memory_leader_change_touched(nc);
    }
    ng_set_memory_class(ma, nc);
    if ncc[oc].mem_leader == ma {
        if !cc_defines_no_memory(oc) {
            ncc[oc].mem_leader = ng_next_memory_leader(oc);
            ng_mark_memory_leader_change_touched(oc);
        } else {
            ncc[oc].mem_leader = -1;
        }
    }
}
// moveValueToNewCongruenceClass(I, E, OldClass, NewClass)
fn ng_move_value(i: i32, e: i32, oc: i32, nc: i32) {
    if i == ncc[oc].next_leader { cc_reset_next_leader(oc); }
    cc_erase(oc, i);
    cc_insert(nc, i);
    if ncc[nc].leader != i && cc_add_possible_leader(nc, i, ng_dfs(i)) { ng_mark_value_leader_change_touched(nc); }
    if iop(i) == OP_STORE {
        ncc[oc].store_count -= 1;
        if ncc[nc].store_count == 0 && ncc[nc].stored < 0 {
            if nx[e].et == ET_STORE {
                ncc[nc].stored = nx[e].stored;
                ng_mark_value_leader_change_touched(nc);
                ncc[nc].leader = i;
                ncc[nc].leader_dfs = ng_dfs(i);
            }
        }
        ncc[nc].store_count += 1;
    }
    let ma = ng_mem_access(i);
    if ma >= 0 && macc[ma].kind == MAK_DEF { ng_move_memory(i, ma, oc, nc); }
    nv_class[i] = nc;
    if cc_empty(oc) && oc != ng_top {
        let de = ncc[oc].def_expr;
        if de >= 0 {
            let k = nt_find_exact(NT_CLASS, de);
            if k >= 0 { nt_erase(k); }
        }
    } else if ncc[oc].leader == i {
        if ncc[oc].store_count == 0 && ncc[oc].stored >= 0 { ncc[oc].stored = -1; }
        let nl = ng_next_value_leader(oc);
        ncc[oc].leader = nl;
        ncc[oc].leader_dfs = ng_dfs(nl);
        cc_reset_next_leader(oc);
        ng_mark_value_leader_change_touched(oc);
    }
}

// performCongruenceFinding(I, E)
fn ng_congruence_finding(i: i32, e: i32) {
    let ic = ng_class_of(i);
    if ic < 0 { fatal("internal: NewGVN: should have found a class"); }
    var ec: i32 = -1;
    if nx[e].et == ET_VARIABLE { ec = ng_class_of(nx[e].value); }
    else if nx[e].et == ET_DEAD { ec = ng_top; }
    if ec < 0 {
        let k = nt_find(NT_CLASS, e);
        if k < 0 {
            let c = ng_new_class(-1, e);
            nt_insert(NT_CLASS, e, c);
            if nx[e].et == ET_CONSTANT { ncc[c].leader = nx[e].value; ncc[c].leader_dfs = 0; }
            else if nx[e].et == ET_STORE {
                let si = nx[e].inst;
                ncc[c].leader = si;
                ncc[c].leader_dfs = ng_dfs(si);
                ncc[c].stored = nx[e].stored;
            } else {
                ncc[c].leader = i;
                ncc[c].leader_dfs = ng_dfs(i);
            }
            ec = c;
        } else {
            ec = nt_vals[k];
        }
    }
    let class_changed = ic != ec;
    nv_ensure(i);
    let leader_changed = nv_leader_change[i];
    nv_leader_change[i] = false;
    if class_changed || leader_changed {
        if class_changed {
            ng_move_value(i, e, ic, ec);
            ng_mark_phi_of_ops_changed(e);
        }
        ng_mark_users_touched(i);
        let ma = ng_mem_access(i);
        if ma >= 0 { ng_mark_memory_users_touched(ma); }
        if iop(i) == OP_ICMP || iop(i) == OP_FCMP { ng_mark_predicate_users_touched(i); }
    }
    if class_changed && iop(i) == OP_STORE {
        let old = nv_expr[i];
        if old >= 0 && nx[old].et == ET_STORE && !nx_eq(e, old) {
            let k = nt_find_exact(NT_CLASS, old);
            if k >= 0 { nt_erase(k); }
        }
    }
    nv_expr[i] = e;
}

// ---------------------------------------------------------------------------------------------
// Reachability

// updateReachableEdge(From, To)
fn ng_update_reachable_edge(from: i32, to: i32) {
    let k = ng_edge_key(from, to);
    if hm_has(ng_reach_edges, k) { return; }
    hm_put(ng_reach_edges, k, 1);
    nv_ensure(to);
    if !nv_reachable[to] {
        nv_reachable[to] = true;
        tb_set_range(nv_range_lo[to] as i64, nv_range_hi[to] as i64);
    } else {
        let mp = ng_block_phi_access(to);
        if mp >= 0 { tb_set(ng_mem_dfs(mp) as i64); }
        var s = nv_revisit[to];
        while s >= 0 { let n = ng_set[s].v; if ng_rev_has(to, n) { tb_set(n as i64); } s = ng_set[s].next; }
    }
}
// findConditionEquivalence(Cond)
fn ng_find_condition_equivalence(c: i32) -> i32 { let r = ng_lookup_leader(c); return if is_constant(r) { r } else { -1 }; }

// processOutgoingEdges(TI, B)
fn ng_process_outgoing_edges(ti: i32, b: i32) {
    let o = iop(ti);
    if o == OP_CONDBR {
        let cond = op(ti, 0);
        let ts = term_succ(ti, 0);
        let fs = term_succ(ti, 1);
        var ce = ng_find_condition_equivalence(cond);
        if ce < 0 {
            if is_inst(cond) {
                let e = ng_symbolic_evaluation(cond);
                if e >= 0 && nx[e].et == ET_CONSTANT {
                    ce = nx[e].value;
                    ng_add_additional_users_res(cond);
                } else {
                    er_clear();
                }
            } else if vals[cond].kind == VK_CINT {
                ce = cond;
            }
        }
        if ce >= 0 && vals[ce].kind == VK_CINT && !ty_is_vector(vals[ce].ty) {
            if ap_is_one(ci_ap(ce)) { ng_update_reachable_edge(b, ts); }
            else if ap_is_zero(ci_ap(ce)) { ng_update_reachable_edge(b, fs); }
        } else {
            ng_update_reachable_edge(b, ts);
            ng_update_reachable_edge(b, fs);
        }
    } else if o == OP_SWITCH {
        let sc = op(ti, 0);
        let ce = ng_find_condition_equivalence(sc);
        if ce >= 0 && vals[ce].kind == VK_CINT {
            // findCaseValue: the case with this value, or the default
            var target = op(ti, 1);
            for k in (nops(ti) - 2) / 2 { if op(ti, 2 + 2 * k) == ce { target = op(ti, 3 + 2 * k); break; } }
            ng_update_reachable_edge(b, target);
        } else {
            for k in term_nsucc(ti) { ng_update_reachable_edge(b, term_succ(ti, k)); }
        }
    } else {
        for k in term_nsucc(ti) { ng_update_reachable_edge(b, term_succ(ti, k)); }
        let ma = ng_mem_access(ti);
        if ma >= 0 && macc[ma].kind != MAK_USE {
            let c = ng_ensure_leader_of_memory_class(ma);
            if ng_set_memory_class(ma, c) { ng_mark_memory_users_touched(ma); }
        }
    }
}

// ---------------------------------------------------------------------------------------------
// PHI of ops

// PHINode::getIncomingValueForBlock
fn ng_phi_incoming_for(p: i32, b: i32) -> i32 { for k in nops(p) { if phi_block(p, k) == b { return op(p, k); } } return -1; }

// removePhiOfOps(I, PHITemp)
fn ng_remove_phi_of_ops(i: i32, phi: i32) {
    nv_ensure(phi);
    nv_dfs[phi] = 0;
    nv_temp_block[phi] = -1;
    nv_real_to_temp[i] = -1;
}
// addPhiOfOps(Op, BB, ExistingValue)
fn ng_add_phi_of_ops(phi: i32, bb: i32, existing: i32) {
    nv_ensure(phi);
    nv_dfs[phi] = ng_dfs(existing);
    if !nv_temp[phi] { nv_temp[phi] = true; ng_temp_list.push(phi); }
    nv_temp_block[phi] = bb;
    nv_real_to_temp[existing] = phi;
    var u = vals[existing].first_use;
    while u >= 0 {
        let user = uses[u].user;
        if is_inst(user) { nv_ensure(user); nv_phinode_use[user] = true; }
        u = uses[u].next;
    }
}
// okayForPHIOfOps(I)
fn ng_okay_for_phi_of_ops(i: i32) -> bool {
    if !flag_bool("enable-phi-of-ops", true) { return false; }
    let o = iop(i);
    return is_binary_op(o) || o == OP_SELECT || o == OP_ICMP || o == OP_FCMP || o == OP_LOAD;
}
fn ng_op_safe_key(v: i32) -> u64 { let x = (v as i64) as u64; return (x << 32) | ((ng_cache_idx as u64) & 0xFFFFFFFF); }
// OpIsSafeForPHIOfOps(V, PHIBlock, Visited)
fn ng_op_is_safe_for_phi_of_ops(v: i32, phib: i32, visited: i32[>..<]&) -> bool {
    var wl: i32[>..<] = [v];
    while wl.len > 0 {
        let i = wl.pop();
        if !is_inst(i) { continue; }
        let c = hm_get(ng_op_safe, ng_op_safe_key(i), 0);
        if c != 0 { return c == 1; }
        let ib = ng_block_of(i);
        if dt_properly_dominates_block(DT_DOM, ib, phib) {
            if !hm_has(ng_op_safe, ng_op_safe_key(i)) { hm_put(ng_op_safe, ng_op_safe_key(i), 1); }
            continue;
        }
        if ng_is_phi(i) && ib == phib {
            if !hm_has(ng_op_safe, ng_op_safe_key(i)) { hm_put(ng_op_safe, ng_op_safe_key(i), 2); }
            return false;
        }
        if inst_may_read_memory(i) { return false; }
        for k in nops(i) {
            let o = op(i, k);
            if o < 0 || !is_inst(o) { continue; }
            let oc = hm_get(ng_op_safe, ng_op_safe_key(i), 0);
            if oc != 0 {
                if oc == 2 {
                    if !hm_has(ng_op_safe, ng_op_safe_key(i)) { hm_put(ng_op_safe, ng_op_safe_key(i), 2); }
                    return false;
                }
                continue;
            }
            var seen = false;
            for x in visited { if x == o { seen = true; break; } }
            if seen { continue; }
            visited.push(o);
            wl.push(o);
        }
    }
    if !hm_has(ng_op_safe, ng_op_safe_key(v)) { hm_put(ng_op_safe, ng_op_safe_key(v), 1); }
    return true;
}

// findPHIOfOpsLeader(E, OrigInst, BB)
fn ng_find_phi_of_ops_leader(e: i32, orig: i32, bb: i32) -> i32 {
    if nx[e].et == ET_CONSTANT { return nx[e].value; }
    if nx[e].et == ET_VARIABLE {
        let v = nx[e].value;
        if ng_always_available(v) || dt_dominates_block(DT_DOM, ng_block_of(v), bb) { return v; }
    }
    let c = ng_class_for_expression(e);
    if c < 0 { return -1; }
    if ng_always_available(ncc[c].leader) { return ncc[c].leader; }
    var found: i32 = -1;
    var nfound = 0;
    var m = ncc[c].first;
    while m >= 0 {
        if m != orig {
            if !is_inst(m) || dt_dominates_block(DT_DOM, ng_block_of(m), bb) {
                if found < 0 { found = m; }
                nfound++;
                if !ncc[c].ever_large { break; }
            }
        }
        m = nv_next[m];
    }
    if nfound > 1 { ng_not_ported("a phi-of-ops leader among several candidates of a large class (pointer order)"); }
    return found;
}
// getClassForExpression(E)
fn ng_class_for_expression(e: i32) -> i32 {
    if nx[e].et == ET_VARIABLE { return ng_class_of(nx[e].value); }
    if nx[e].et == ET_DEAD { return ng_top; }
    let k = nt_find(NT_CLASS, e);
    return if k >= 0 { nt_vals[k] } else { -1 };
}

// findLeaderForInst(TransInst, Visited, MemAccess, OrigInst, PredBB)
fn ng_find_leader_for_inst(ti: i32, visited: i32[>..<]&, mem: i32, orig: i32, pred_bb: i32) -> i32 {
    let idfs = ng_dfs(orig);
    nv_ensure(ti);
    nv_temp[ti] = true;
    nv_temp_block[ti] = pred_bb;
    nv_dfs[ti] = idfs;
    let e = ng_symbolic_evaluation_v(ti, visited);
    ng_add_additional_users_res(orig);
    nv_dfs[ti] = 0;
    nv_temp[ti] = false;
    nv_temp_block[ti] = -1;
    if mem >= 0 { nv_temp_mem[ti] = -1; }
    if e < 0 { return -1; }
    var fv = ng_find_phi_of_ops_leader(e, orig, pred_bb);
    if fv < 0 {
        var k = nt_find(NT_PHIOFOPS, e);
        if k < 0 { k = nt_insert(NT_PHIOFOPS, e, -1); }
        nt_vals[k] = ns_add(nt_vals[k], orig);
        return -1;
    }
    if is_inst(fv) && iop(fv) == OP_STORE { fv = op(fv, 0); }
    return fv;
}

// makePossiblePHIOfOps(I, Visited)
fn ng_make_possible_phi_of_ops(i: i32, visited: i32[>..<]&) -> i32 {
    if !ng_okay_for_phi_of_ops(i) { return -1; }
    for x in visited { if x == i { return -1; } }
    visited.push(i);
    if !ng_is_cycle_free(i) { return -1; }
    let mem = ng_mem_access(i);
    if mem >= 0 {
        let d = ma_def(mem);
        if macc[d].kind != MAK_PHI && macc[d].bb == inst_parent(i) { return -1; }
    }
    var same_block: i32 = -1;
    var op_phi: i32 = -1;
    for k in nops(i) {
        var o = op(i, k);
        if !ng_is_phi(o) {
            nv_ensure(o);
            let vp = if is_inst(o) { nv_real_to_temp[o] } else { -1 };
            if vp < 0 { continue; }
            o = vp;
        }
        op_phi = o;
        if same_block < 0 { same_block = ng_block_of(op_phi); }
        else if same_block != ng_block_of(op_phi) { return -1; }
        if nops(op_phi) == 1 { return -1; }
    }
    if op_phi < 0 { return -1; }
    var pvs: i32[>..<] = [];
    var pbs: i32[>..<] = [];
    var deps: i32[>..<] = [];
    let phib = ng_block_of(op_phi);
    ng_rev_reset(phib, ng_dfs(i));
    var visited_ops: i32[>..<] = [];
    for pn in nops(op_phi) {
        let pred_bb = phi_block(op_phi, pn);
        var found: i32 = -1;
        var cur_deps: i32[>..<] = [];
        if ng_edge_reachable(pred_bb, phib) {
            let vo = inst_clone(i);
            inst_insert_before(vo, block_terminator(pred_bb));
            if mem >= 0 { nv_ensure(vo); nv_temp_mem[vo] = mem; }
            var safe = true;
            visited_ops.clear();
            for k in nops(vo) {
                let orig_op = op(vo, k);
                var nop = orig_op;
                if ng_is_phi(orig_op) {
                    // DoPHITranslation(PHIBlock, PredBB)
                    if inst_parent(orig_op) == phib { nop = ng_phi_incoming_for(orig_op, pred_bb); }
                    if nop != orig_op && nop != i {
                        var dup = false;
                        for x in cur_deps { if x == nop { dup = true; } }
                        if !dup { cur_deps.push(nop); }
                    }
                } else if is_inst(orig_op) {
                    nv_ensure(orig_op);
                    let vp = nv_real_to_temp[orig_op];
                    if vp >= 0 && ng_block_of(vp) == phib { nop = ng_phi_incoming_for(vp, pred_bb); }
                }
                if nop != orig_op { set_op(vo, k, nop); }
                safe = safe && (nop != orig_op || ng_op_is_safe_for_phi_of_ops(nop, phib, visited_ops));
            }
            found = if !safe { -1 } else { ng_find_leader_for_inst(vo, visited, mem, i, pred_bb) };
            inst_erase_from_parent(vo);
            if found < 0 {
                if safe { for d in cur_deps { ng_add_additional_users(d, i); } }
                return -1;
            }
            for d in cur_deps {
                var dup = false;
                for x in deps { if x == d { dup = true; } }
                if !dup { deps.push(d); }
            }
        } else {
            found = c_poison(vals[i].ty);
            ng_rev_set(phib, ng_dfs(i));
        }
        pvs.push(found);
        pbs.push(pred_bb);
    }
    for d in deps { ng_add_additional_users(d, i); }
    ng_sort_phi_ops(pvs, pbs);
    let e = ng_symbolic_phi(pvs, pbs, i, phib);
    if nx[e].et == ET_CONSTANT || nx[e].et == ET_VARIABLE {
        for v in pvs { ng_add_additional_users(v, i); }
        return e;
    }
    nv_ensure(i);
    var vphi = nv_real_to_temp[i];
    var new_phi = false;
    if vphi < 0 {
        // PHINode::Create(..., "phiofops"): the name goes into the function when the phi is inserted
        vphi = create_inst(OP_PHI, vals[i].ty, []);
        ng_add_phi_of_ops(vphi, phib, i);
        new_phi = true;
    }
    if new_phi {
        for k in pvs.len { phi_add_incoming(vphi, pvs[k], pbs[k]); }
    } else {
        nv_temp_block[vphi] = phib;
        for k in pvs.len { set_op(vphi, k, pvs[k]); phi_set_block(vphi, k, pbs[k]); }
    }
    ng_rev_set(phib, ng_dfs(i));
    return e;
}

// ---------------------------------------------------------------------------------------------
// Value numbering

// performSymbolicEvaluation(I, Visited): an expression or -1; er_extra / er_pred set
fn ng_symbolic_evaluation(i: i32) -> i32 {
    var visited: i32[>..<] = [];
    return ng_symbolic_evaluation_v(i, visited);
}
fn ng_symbolic_evaluation_v(i: i32, visited: i32[>..<]&) -> i32 {
    er_clear();
    let o = iop(i);
    if o == OP_EXTRACTVALUE || o == OP_INSERTVALUE { return ng_symbolic_aggr(i); }
    if o == OP_PHI {
        var vs: i32[>..<] = [];
        var bs: i32[>..<] = [];
        for k in nops(i) { vs.push(op(i, k)); bs.push(phi_block(i, k)); }
        ng_sort_phi_ops(vs, bs);
        return ng_symbolic_phi(vs, bs, i, ng_block_of(i));
    }
    if o == OP_CALL { return ng_symbolic_call(i); }
    if o == OP_STORE { return ng_symbolic_store(i); }
    if o == OP_LOAD { return ng_symbolic_load(i); }
    if o == OP_BITCAST {
        if vals[i].ty == vals[op(i, 0)].ty {
            let r = ng_symbolic_predicate(i);
            if r >= 0 { return r; }
            er_clear();
        }
        return ng_create_expression(i);
    }
    if o == OP_ADDRSPACECAST || o == OP_FREEZE { return ng_create_expression(i); }
    if o == OP_ICMP || o == OP_FCMP { return ng_symbolic_cmp(i); }
    if o == OP_FNEG || is_binary_op(o) || o == OP_TRUNC || o == OP_ZEXT || o == OP_SEXT || o == OP_FPTOUI || o == OP_FPTOSI ||
       o == OP_UITOFP || o == OP_SITOFP || o == OP_FPTRUNC || o == OP_FPEXT || o == OP_PTRTOINT || o == OP_PTRTOADDR ||
       o == OP_INTTOPTR || o == OP_SELECT || o == OP_EXTRACTELEMENT || o == OP_INSERTELEMENT || o == OP_GEP {
        return ng_create_expression(i);
    }
    return -1;
}

// valueNumberMemoryPhi(MP)
fn ng_value_number_memory_phi(mp: i32) {
    let phib = macc[mp].bb;
    var first: i32 = -1;
    var all_equal = true;
    var any = false;
    for k in mphi_n(mp) {
        let a = mphi_val(mp, k);
        if a == mp || ng_is_memory_top(a) || !ng_edge_reachable(mphi_blk(mp, k), phib) { continue; }
        let l = ng_lookup_memory_leader(a);
        if !any { first = l; any = true; } else if l != first { all_equal = false; }
    }
    if !any {
        if ng_set_memory_class(mp, ng_top) { ng_mark_memory_users_touched(mp); }
        return;
    }
    let c = if all_equal { ng_memory_class(first) } else { ng_ensure_leader_of_memory_class(mp) };
    na_ensure(mp);
    let old_state = na_phi_state[mp];
    let new_state = if all_equal { MPS_EQUIVALENT } else { MPS_UNIQUE };
    na_phi_state[mp] = new_state;
    if ng_set_memory_class(mp, c) || old_state != new_state { ng_mark_memory_users_touched(mp); }
}

// valueNumberInstruction(I)
fn ng_value_number_instruction(i: i32) {
    if !is_terminator_op(iop(i)) {
        var visited: i32[>..<] = [];
        var sym = ng_symbolic_evaluation_v(i, visited);
        ng_add_additional_users_res(i);
        nv_ensure(i);
        if sym >= 0 && nx[sym].et != ET_CONSTANT && nx[sym].et != ET_VARIABLE && nv_phinode_use[i] {
            let pe = ng_make_possible_phi_of_ops(i, visited);
            if pe >= 0 { sym = pe; }
            else {
                let t = nv_real_to_temp[i];
                if t >= 0 { ng_remove_phi_of_ops(i, t); }
            }
        }
        if sym < 0 { sym = ng_unknown_expression(i); }
        ng_congruence_finding(i, sym);
    } else {
        if vals[i].ty != T_VOID { ng_congruence_finding(i, ng_unknown_expression(i)); }
        ng_process_outgoing_edges(i, inst_parent(i));
    }
}

// ---------------------------------------------------------------------------------------------
// The main loop and setup

// iterateTouchedInstructions()
fn ng_iterate() {
    let first = tb_find_from(0);
    if first < 0 { return; }
    var last_block = ng_block_of(ng_from_dfs(first));
    while tb_any() {
        var n = tb_find_from(0);
        while n >= 0 {
            if n == 0 { tb_reset(0); n = tb_find_from(1); continue; }
            let v = ng_from_dfs(n);
            let cur = ng_block_of(v);
            if cur != last_block {
                last_block = cur;
                nv_ensure(cur);
                if !nv_reachable[cur] {
                    tb_reset_range(nv_range_lo[cur] as i64, nv_range_hi[cur] as i64);
                    n = tb_find_from(n + 1);
                    continue;
                }
                ng_cache_idx = (ng_rpo_of(cur) as i64) - 1;
            }
            tb_reset(n);
            if v <= -2 { ng_value_number_memory_phi(-2 - v); } else { ng_value_number_instruction(v); }
            n = tb_find_from(n + 1);
        }
    }
}

// assignDFSNumbers(B, Start): (start, end)
fn ng_assign_dfs_numbers(b: i32, start: u32) -> u32 {
    var end = start;
    let mp = ng_block_phi_access(b);
    if mp >= 0 {
        na_ensure(mp);
        na_dfs[mp] = end;
        end++;
        ng_dfs_to.push(-2 - mp);
    }
    var i = block_first(b);
    while i >= 0 {
        let next = inst_next(i);
        nv_ensure(i);
        if is_instruction_trivially_dead(i) {
            nv_dfs[i] = 0;
            salvage_debug_info(i);
            ng_mark_for_deletion(i);
            i = next;
            continue;
        }
        if iop(i) == OP_PHI { ng_rev_set(b, end); }
        nv_dfs[i] = end;
        end++;
        ng_dfs_to.push(i);
        i = next;
    }
    return end;
}

// initializeCongruenceClasses(F)
fn ng_init_classes(fv: i32) {
    ncc.clear();
    ng_top = ng_new_class(-1, -1);
    ncc[ng_top].mem_leader = mssa_live();
    na_ensure(mssa_live());
    na_class[mssa_live()] = ng_new_memory_class(mssa_live());
    // nodes(DT): by block number
    var bbs: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 { if dt_has_node(DT_DOM, b) { bbs.push(b); } b = block_next(b); }
    var x: i64 = 1;
    while x < bbs.len {
        var y = x;
        while y > 0 && block_number(bbs[y - 1]) > block_number(bbs[y]) { let t = bbs[y]; bbs[y] = bbs[y - 1]; bbs[y - 1] = t; y--; }
        x++;
    }
    for bb in bbs {
        // the block's MemoryPhi and MemoryDefs
        var a = mb_dfirst(bb);
        while a >= 0 {
            na_ensure(a);
            na_class[a] = ng_top;
            if macc[a].kind == MAK_PHI {
                cc_memory_insert(ng_top, a);
                na_phi_state[a] = MPS_TOP;
            } else if iop(macc[a].inst) == OP_STORE {
                ncc[ng_top].store_count += 1;
            }
            a = macc[a].dnext;
        }
        var i = block_first(bb);
        while i >= 0 {
            if iop(i) == OP_PHI {
                var u = vals[i].first_use;
                while u >= 0 {
                    let us = uses[u].user;
                    if is_inst(us) && ng_dfs(us) != 0 && ng_okay_for_phi_of_ops(us) { nv_phinode_use[us] = true; }
                    u = uses[u].next;
                }
            }
            if !(is_terminator_op(iop(i)) && vals[i].ty == T_VOID) {
                cc_insert(ng_top, i);
                nv_class[i] = ng_top;
            }
            i = inst_next(i);
        }
    }
    for k in func_nargs(fv) { let a = func_arg(fv, k); nv_ensure(a); ng_new_singleton_class(a); }
}

fn ng_mark_for_deletion(i: i32) {
    nv_ensure(i);
    if !nv_to_erase[i] { nv_to_erase[i] = true; ng_erase_list.push(i); }
}
// replaceInstruction(I, V)
fn ng_replace_instruction(i: i32, v: i32) {
    gvn_patch_replacement(i, v);
    rauw(i, v);
    ng_mark_for_deletion(i);
}

// deleteInstructionsInBlock(BB)
fn ng_delete_instructions_in_block(bb: i32) {
    let t = block_terminator(bb);
    var i = inst_prev(t);
    while i >= 0 {
        let p = inst_prev(i);
        if vals[i].first_use >= 0 { rauw(i, c_poison(vals[i].ty)); }
        if iop(i) != OP_LANDINGPAD {
            salvage_knowledge(i, true);
            inst_erase_from_parent(i);
        }
        i = p;
    }
    let st = create_inst(OP_STORE, T_VOID, [c_poison(T_I8), c_null(ty_ptr(0))]);
    sr_set_inst_align(st, 1);
    inst_insert_before(st, block_terminator(bb));
}

// ---------------------------------------------------------------------------------------------
// Elimination

struct NVD { dfs_in: u32, dfs_out: u32, local: u32, def: i32, from_store: bool, u: i32 }
fn nvd_less(a: NVD, b: NVD) -> bool {
    if a.dfs_in != b.dfs_in { return a.dfs_in < b.dfs_in; }
    if a.dfs_out != b.dfs_out { return a.dfs_out < b.dfs_out; }
    if a.local != b.local { return a.local < b.local; }
    // PointerIntPair<Value *, 1, bool> Def, then Use *U: by address in LLVM
    let ad = a.def >= 0;
    let bd = b.def >= 0;
    if ad != bd { return !ad; }
    if ad && a.def != b.def {
        ng_not_ported("two definitions at the same elimination position (LLVM orders them by address)");
    }
    if a.from_store != b.from_store { return !a.from_store; }
    return a.u < b.u;
}
fn nvd_sort(xs: NVD[>..<]&) {
    // llvm::sort: the keys are distinct
    let n = xs.len;
    var a: i64 = 1;
    while a < n {
        var b = a;
        let x = xs[a];
        while b > 0 && nvd_less(x, xs[b - 1]) { xs[b] = xs[b - 1]; b--; }
        xs[b] = x;
        a++;
    }
}

var nu_count: u32[>..<];      // UseCounts (value-id indexed, with nu_stamp)
var nu_stamp: i32[>..<];
var nu_has: bool[>..<];
fn nu_ensure(v: i32) {
    while nu_count.len <= (v as i64) { nu_count.push(0); nu_stamp.push(-1); nu_has.push(false); }
    if nu_stamp[v] != ng_epoch { nu_stamp[v] = ng_epoch; nu_count[v] = 0; nu_has[v] = false; }
}

let NG_PHI_USE_LOCAL: u32 = 0x7FFFFFF0;

fn ng_dfs_in(bb: i32) -> u32 { dt_dfs_in(ng_fn, DT_DOM, bb) }
fn ng_dfs_out(bb: i32) -> u32 { dt_dfs_out(ng_fn, DT_DOM, bb) }

// convertClassToDFSOrdered(Dense, DFSOrderedSet, UseCounts, ProbablyDead)
fn ng_class_to_dfs_ordered(c: i32, set: NVD[>..<]&, probably_dead: i32[>..<]&) {
    var ms: i32[>..<] = [];
    cc_members(c, ms);
    for d in ms {
        let bb = ng_block_of(d);
        var vd = NVD { dfs_in: ng_dfs_in(bb), dfs_out: ng_dfs_out(bb), local: ng_dfs(d), def: d, from_store: false, u: -1 };
        if iop(d) == OP_STORE {
            let l = ng_lookup_leader(op(d, 0));
            if ng_always_available(l) { vd.def = l; } else { vd.def = op(d, 0); vd.from_store = true; }
        }
        set.push(vd);
        nv_ensure(d);
        let pn = nv_real_to_temp[d];
        if pn >= 0 {
            let e = nv_expr[d];
            if e >= 0 && nx[e].et == ET_PHI {
                set.push(NVD { dfs_in: vd.dfs_in, dfs_out: vd.dfs_out, local: 0, def: pn, from_store: false, u: -1 });
            }
        }
        // the uses
        var uc: u32 = 0;
        var u = vals[d].first_use;
        while u >= 0 {
            let user = uses[u].user;
            let cur = u;
            u = uses[u].next;
            if !is_inst(user) { continue; }
            nv_ensure(user);
            if nv_to_erase[user] { continue; }
            var ib: i32 = -1;
            var local: u32 = 0;
            if iop(user) == OP_PHI { ib = phi_block(user, (cur - vals[user].ops) as i64); local = NG_PHI_USE_LOCAL; }
            else { ib = ng_block_of(user); local = ng_dfs(user); }
            nv_ensure(ib);
            if !nv_reachable[ib] { continue; }
            uc++;
            set.push(NVD { dfs_in: ng_dfs_in(ib), dfs_out: ng_dfs_out(ib), local: local, def: -1, from_store: false, u: cur });
        }
        nu_ensure(d);
        if uc == 0 {
            var dup = false;
            for x in probably_dead { if x == d { dup = true; } }
            if !dup { probably_dead.push(d); }
        } else {
            nu_count[d] = uc;
            nu_has[d] = true;
        }
    }
}

// eliminateInstructions(F)
fn ng_eliminate(fv: i32) -> bool {
    var any_replaced = false;
    dt_update_dfs_numbers(fv, DT_DOM);
    // replace the phi arguments of unreachable edges
    for bb in ng_revisit_blocks {
        var s = nv_revisit[bb];
        while s >= 0 {
            let n = ng_set[s].v;
            s = ng_set[s].next;
            if !ng_rev_has(bb, n) { continue; }
            let inst = ng_from_dfs(n as i64);
            if inst <= -2 { continue; }
            var phi = if ng_is_phi(inst) { inst } else { -1 };
            if phi < 0 { nv_ensure(inst); let t = nv_real_to_temp[inst]; if t >= 0 && ng_is_phi(t) { phi = t; } }
            if phi < 0 { continue; }
            if hm_get(ng_reach_pred_n, (bb as i64) as u64, 0) != nops(phi) {
                for k in nops(phi) {
                    if !ng_edge_reachable(phi_block(phi, k), bb) { set_op(phi, k, c_poison(vals[phi].ty)); }
                }
            }
        }
    }
    var dfs_set: NVD[>..<] = [];
    var probably_dead: i32[>..<] = [];
    var ms: i32[>..<] = [];
    var st_v: i32[>..<] = [];
    var st_in: u32[>..<] = [];
    var st_out: u32[>..<] = [];
    var ci = ncc.len - 1;
    while ci >= 0 {
        let c = ci as i32;
        ci--;
        probably_dead.clear();
        if cc_is_dead(c) || cc_empty(c) { continue; }
        if c == ng_top {
            cc_members(c, ms);
            for m in ms {
                let e = nv_expr[m];
                if e >= 0 && nx[e].et == ET_DEAD { ng_mark_for_deletion(m); }
            }
            continue;
        }
        let leader = if ncc[c].stored >= 0 { ncc[c].stored } else { ncc[c].leader };
        if ng_always_available(leader) {
            cc_members(c, ms);
            if ncc[c].ever_large && ms.len > 1 {
                // the replacement order only orders the leader's use list
            }
            var left: i32[>..<] = [];
            for m in ms {
                if m == leader || !is_inst(m) || vals[m].ty == T_VOID { left.push(m); continue; }
                ng_replace_instruction(m, leader);
                any_replaced = true;
            }
            cc_replace_members(c, left);
        } else {
            nv_ensure(leader);
            if ncc[c].size != 1 || (is_inst(leader) && nv_real_to_temp[leader] >= 0) {
                st_v.clear(); st_in.clear(); st_out.clear();
                dfs_set.clear();
                ng_class_to_dfs_ordered(c, dfs_set, probably_dead);
                nvd_sort(dfs_set);
                for vd in dfs_set {
                    var def = vd.def;
                    let u = vd.u;
                    if def >= 0 && vals[def].ty == T_VOID { continue; }
                    if def >= 0 && is_inst(def) {
                        nv_ensure(def);
                        if nv_temp[def] {
                            nv_temp[def] = false;
                            let db = ng_block_of(def);
                            inst_insert_before(def, block_first(db));
                            set_name(def, "phiofops");
                        }
                    }
                    // OutOfScope / ShouldPush
                    let in_scope = st_v.len > 0 && vd.dfs_in >= st_in[st_in.len - 1] && vd.dfs_out <= st_out[st_out.len - 1];
                    if !in_scope || (def >= 0 && st_v.len == 0) {
                        while st_v.len > 0 && !(vd.dfs_in >= st_in[st_in.len - 1] && vd.dfs_out <= st_out[st_out.len - 1]) {
                            st_v.pop(); st_in.pop(); st_out.pop();
                        }
                        if def >= 0 && st_v.len == 0 { st_v.push(def); st_in.push(vd.dfs_in); st_out.push(vd.dfs_out); }
                    }
                    if def >= 0 {
                        if st_v.len > 0 && is_inst(def) && !vd.from_store {
                            let dl = st_v[st_v.len - 1];
                            if dl != def {
                                gvn_patch_replacement(def, dl);
                                var drs: i32[>..<] = [];
                                find_dbg_users(def, drs);
                                for r in drs { ng_replace_location_op(r, def, dl); }
                                ng_mark_for_deletion(def);
                            }
                        }
                        continue;
                    }
                    let used = uses[u].val;
                    let inst_use = uses[u].user;
                    nv_ensure(inst_use);
                    if nv_to_erase[inst_use] {
                        nu_ensure(used);
                        nu_has[used] = true;
                        nu_count[used] -= 1;
                        if nu_count[used] == 0 { var dup = false; for x in probably_dead { if x == used { dup = true; } } if !dup { probably_dead.push(used); } }
                    }
                    if st_v.len == 0 { continue; }
                    var dl = st_v[st_v.len - 1];
                    var ssa_copy: i32 = -1;
                    if is_inst(dl) && iop(dl) == OP_BITCAST && vals[dl].ty == vals[op(dl, 0)].ty && pi_info_for(dl) >= 0 {
                        ssa_copy = dl;
                        dl = op(dl, 0);
                    }
                    if used == dl { continue; }
                    let pi = pi_info_for(used);
                    if pi < 0 || dl != pis[pi].orig { gvn_patch_replacement(used, dl); }
                    use_set(u, dl);
                    if is_inst(dl) {
                        nu_ensure(dl);
                        if !nu_has[dl] { nu_has[dl] = true; nu_count[dl] = 0; }
                        if nu_count[dl] == 0 {
                            var w: i64 = 0;
                            for x in probably_dead { if x != dl { probably_dead[w] = x; w++; } }
                            probably_dead.resize(w);
                        }
                    } else {
                        nu_ensure(dl);
                        nu_has[dl] = true;
                    }
                    if ssa_copy >= 0 {
                        nu_ensure(ssa_copy);
                        if nu_has[ssa_copy] {
                            nu_count[ssa_copy] -= 1;
                            if nu_count[ssa_copy] == 0 { var dup = false; for x in probably_dead { if x == ssa_copy { dup = true; } } if !dup { probably_dead.push(ssa_copy); } }
                        }
                    }
                    nu_count[dl] += 1;
                    any_replaced = true;
                }
            }
        }
        for d in probably_dead { if would_be_trivially_dead(d) { ng_mark_for_deletion(d); } }
        cc_members(c, ms);
        var left: i32[>..<] = [];
        for m in ms { nv_ensure(m); if !is_inst(m) || !nv_to_erase[m] { left.push(m); } }
        cc_replace_members(c, left);
        if ncc[c].store_count > 0 {
            cc_members(c, ms);
            var ls: NVD[>..<] = [];
            for d in ms {
                if !(is_inst(d) && (iop(d) == OP_LOAD || iop(d) == OP_STORE)) { continue; }
                let bb = ng_block_of(d);
                ls.push(NVD { dfs_in: ng_dfs_in(bb), dfs_out: ng_dfs_out(bb), local: ng_dfs(d), def: d, from_store: false, u: -1 });
            }
            nvd_sort(ls);
            st_v.clear(); st_in.clear(); st_out.clear();
            for vd in ls {
                let m = vd.def;
                if st_v.len == 0 || !(vd.dfs_in >= st_in[st_in.len - 1] && vd.dfs_out <= st_out[st_out.len - 1]) {
                    while st_v.len > 0 && !(vd.dfs_in >= st_in[st_in.len - 1] && vd.dfs_out <= st_out[st_out.len - 1]) {
                        st_v.pop(); st_in.pop(); st_out.pop();
                    }
                    if st_v.len == 0 { st_v.push(m); st_in.push(vd.dfs_in); st_out.push(vd.dfs_out); continue; }
                }
                if iop(m) == OP_LOAD { continue; }
                ng_mark_for_deletion(m);
                cc_erase(c, m);
            }
        }
    }
    return any_replaced;
}

// DbgVariableRecord::replaceVariableLocationOp(Old, New)
fn ng_replace_location_op(r: i32, old: i32, nv: i32) {
    // a dbg_assign's address is replaced too
    if dbgrecs[r].kind as i64 == DR_ASSIGN {
        let a = dbgrecs[r].addr;
        if a >= 0 && mds[a].kind == MK_VALUE && mds[a].extra == old { dbg_set_addr(r, md_value(nv)); }
    }
    let l = dbgrecs[r].loc;
    if l < 0 { return; }
    if mds[l].kind == MK_VALUE { if mds[l].extra == old { dbg_set_loc(r, md_value(nv)); } return; }
    if mds[l].kind != MK_DIARGLIST { return; }
    var ops: i32[>..<] = [];
    var changed = false;
    for k in mds[l].nops as i64 {
        let o = md_op(l, k);
        if o >= 0 && mds[o].kind == MK_VALUE && mds[o].extra == old { ops.push(md_value(nv)); changed = true; } else { ops.push(o); }
    }
    if changed { dbg_set_loc(r, md_get(MK_DIARGLIST, -1, ops, false)); }
}

// ---------------------------------------------------------------------------------------------
// runGVN

// MetadataAsValue operands naming an instruction are not tracked (dinfo.goose): erasing or replacing that
// instruction would leave the operand naming a dead value, where LLVM's ~Instruction makes it poison
fn ng_check_local_metadata_operands(fv: i32) {
    each_inst(fv) { i =>
        for k in nops(i) {
            let o = op(i, k);
            if o >= 0 && vals[o].kind == VK_MDVAL {
                let m = vals[o].sub;
                if m >= 0 && mds[m].kind == MK_VALUE && is_inst(mds[m].extra) {
                    ng_not_ported("metadata-as-value operands naming an instruction (untracked MetadataAsValue)");
                }
            }
        }
    };
}

var ng_id_mark: i32 = 0;   // the first value id made by this run

fn ng_run_function(fv: i32) -> bool {
    ng_check_local_metadata_operands(fv);
    ng_id_mark = vals.len as i32;
    ng_fn = fv;
    ng_epoch += 1;
    ng_num_args = func_nargs(fv) as u32;
    nx.clear(); nx_ops.clear(); nx_ints.clear();
    ng_set.clear();
    nt_reset();
    ncc.clear();
    hm_clear(ng_reach_edges);
    hm_clear(ng_reach_pred_n);
    hm_clear(ng_op_safe);
    hm_clear(ng_rev);
    ng_dfs_to.clear();
    ng_erase_list.clear();
    ng_temp_list.clear();
    ng_revisit_blocks.clear();
    ts_reset();
    er_clear();
    tli_cur_fn = fv;
    local_have_tli = true;
    dt_get(fv, DT_DOM);
    aa_begin(fv);
    mssa_get(fv);
    vt_invalidate_assumes();
    // PredicateInfo(F, *DT, *AC, ...)
    pi_reset();
    pi_build(fv);
    ng_dead_expr = nx_new(ET_DEAD, 0xFFFFFFFD);
    ng_dfs_to.push(-1);
    // RPO, then the dominator tree's children sorted into RPO
    var rpo: i32[>..<] = [];
    mu_rpo(fv, rpo);
    var cnt: u32 = 0;
    for b in rpo { nv_ensure(b); cnt++; nv_rpo[b] = cnt; }
    dt_focus(fv, DT_DOM);
    var kids: i32[>..<] = [];
    for b in rpo {
        kids.clear();
        var c = dt_first_child(fv, DT_DOM, b);
        while c >= 0 { kids.push(c); c = dt_next_sibling(DT_DOM, c); }
        if kids.len < 2 { continue; }
        dt_focus(fv, DT_DOM);
        for k in kids { t_remove_child(b, k); }
        var x: i64 = 1;
        while x < kids.len {
            var y = x;
            while y > 0 && nv_rpo[kids[y - 1]] > nv_rpo[kids[y]] { let t = kids[y]; kids[y] = kids[y - 1]; kids[y - 1] = t; y--; }
            x++;
        }
        for k in kids { t_add_child(b, k); }
    }
    // depth_first over the dominator tree
    var icount: u32 = 1;
    var stack: i32[>..<] = [];
    let root = dt_root(fv, DT_DOM);
    if root >= 0 { stack.push(root); }
    while stack.len > 0 {
        let b = stack.pop();
        let end = ng_assign_dfs_numbers(b, icount);
        nv_ensure(b);
        nv_range_lo[b] = icount;
        nv_range_hi[b] = end;
        icount = end;
        let mark = stack.len;
        var c = dt_first_child(fv, DT_DOM, b);
        while c >= 0 { stack.push(c); c = dt_next_sibling(DT_DOM, c); }
        reverse(stack[mark..]);
    }
    ng_init_classes(fv);
    tb_resize(icount as i64);
    let entry = func_entry(fv);
    nv_ensure(entry);
    tb_set_range(nv_range_lo[entry] as i64, nv_range_hi[entry] as i64);
    nv_reachable[entry] = true;
    ng_cache_idx = 0;
    ng_iterate();
    // ReachablePredCount (eliminateInstructions): the reachable edges (distinct (from, to) pairs) into each block
    for b in rpo {
        var seen: i32[>..<] = [];
        var n: i64 = 0;
        each_pred(b) { p =>
            var d = false;
            for x in seen { if x == p { d = true; } }
            if !d { seen.push(p); if ng_edge_reachable(p, b) { n++; } }
        };
        hm_put(ng_reach_pred_n, (b as i64) as u64, n);
    }
    var changed = ng_eliminate(fv);
    for i in ng_erase_list {
        if vals[i].first_use >= 0 { rauw(i, c_poison(vals[i].ty)); }
        inst_erase_from_parent(i);
    }
    if ng_erase_list.len > 0 { changed = true; }
    var b = func_first_block(fv);
    while b >= 0 {
        nv_ensure(b);
        if !nv_reachable[b] { ng_delete_instructions_in_block(b); changed = true; }
        b = block_next(b);
    }
    // cleanupTables: the temporaries left
    for t in ng_temp_list { nv_ensure(t); if nv_temp[t] { drop_all_refs(t); } }
    pi_reset();
    mssa_invalidate(fv);
    return changed;
}

// NewGVNPass::run(F)
fn newgvn_run(fv: i32) -> u32 {
    if ng_run_function(fv) { return PA_NONE; }
    return PA_ALL;
}
