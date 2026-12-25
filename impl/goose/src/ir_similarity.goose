// IRSimilarityIdentifier: port of llvm/lib/Analysis/IRSimilarityIdentifier.cpp (IRInstructionData, the
// IRInstructionMapper and its InstructionClassification, IRSimilarityCandidate with compareStructure and the
// canonical numberings, findCandidates / findCandidateStructures / CheckLargerCands,
// IRSimilarityAnalysisPrinterPass) and llvm/lib/Support/SuffixTree.cpp (Ukkonen's construction and the
// RepeatedSubstring iterator, OutlinerLeafDescendants = false).
//
// The IRInstructionData records are indexed by their position in the InstrList, which is also the order of the
// IRInstructionDataList, so a candidate is the position range [start, start + len). The DenseMaps whose iteration
// order decides something (the SuffixTree children, the GVN -> GVN-set mappings, StructuralGroups, the canonical
// numberings) are llvm_densemap.goose tables with LLVM's bucket layout. Where LLVM iterates a pointer-keyed set
// in a way that can change the result, the port checks that the order cannot matter and fails loudly otherwise.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import cfgutil;
import instident;
import flags;
import scev;
import llvm_densemap;

fn sim_not_ported(what: const u8[:]) { fatal(str("IRSimilarityIdentifier: ", what, " is not ported yet")); }

// ---------------------------------------------------------------------------------------------
// IRInstructionData, by InstrList position

var sd_inst: i32[>..<];        // the instruction, -1 for the end-of-function marker
var sd_legal: bool[>..<];
var sd_pred: i64[>..<];        // getPredicate() of a compare (the revised one if set), -1 otherwise
var sd_callee: i32[>..<];      // CalleeName (interned), -1 when unset
var sd_op_off: i64[>..<];      // OperVals: sd_ops[off .. off + n]
var sd_op_n: i64[>..<];
var sd_ops: i32[>..<];
var sd_rel_off: i64[>..<];     // RelativeBlockLocations: sd_rel[off .. off + n]
var sd_rel_n: i64[>..<];
var sd_rel: i64[>..<];
var sd_int: u32[>..<];         // the IntegerMapping (by InstrList position; the records the outliner adds have none)
// the IRInstructionDataList: simple_ilist links over the records, with the sentinel IDL_SENT and -1 for a null
// link. populateMapper builds it with LLVM's exact pointer updates (a function that ends on an illegal instruction
// pushes the list's tail again, which links that record to itself); the outliner inserts and erases records.
let IDL_SENT: i64 = -2;
var sd_next: i64[>..<];
var sd_prev: i64[>..<];
var idl_sent_next: i64 = -2;
var idl_sent_prev: i64 = -2;

// the mapper
var sm_legal_num: u32 = 0;
var sm_illegal_num: u32 = 0xFFFFFFFD;
var sm_added_illegal_last = false;
var sm_can_combine = false;
var sm_bbnum = hm_new();       // BasicBlockToInteger
var sm_imap = hm_new();        // InstructionIntegerMap: hash -> first entry of a chain
var sm_ie_pos: i64[>..<];
var sm_ie_num: u32[>..<];
var sm_ie_next: i32[>..<];

// the options (IRSimilarityIdentifier's Enable* members, InstClassifier's)
var sim_en_branches = true;
var sim_en_indirect = true;
var sim_by_name = false;
var sim_en_intrinsics = true;
var sim_en_musttail = false;

fn sd_nops(p: i64) -> i64 { sd_op_n[p] }
fn sd_opv(p: i64, k: i64) -> i32 { sd_ops[sd_op_off[p] + k] }
fn sd_is_cmp(p: i64) -> bool { let i = sd_inst[p]; i >= 0 && (iop(i) == OP_ICMP || iop(i) == OP_FCMP) }
fn sd_is_br(p: i64) -> bool { let i = sd_inst[p]; i >= 0 && (iop(i) == OP_BR || iop(i) == OP_CONDBR) }

// IRInstructionData::predicateForConsistency
fn sim_pred_for_consistency(i: i32) -> i64 {
    let p = inst_pred(i);
    if p == 2 || p == 10 || p == 3 || p == 11 || p == 34 || p == 35 || p == 38 || p == 39 { return swapped_pred(p); }
    return p;
}

// IRInstructionData(I, Legality, IDL) with initializeInstruction
fn sim_new_data(i: i32, legal: bool) -> i64 {
    let p = sd_inst.len;
    sd_inst.push(i);
    sd_legal.push(legal);
    sd_callee.push(-1);
    sd_op_off.push(sd_ops.len);
    sd_rel_off.push(sd_rel.len);
    sd_rel_n.push(0);
    sd_next.push(-1);
    sd_prev.push(-1);
    if i < 0 { sd_pred.push(-1); sd_op_n.push(0); return p; }
    var revised = false;
    if iop(i) == OP_ICMP || iop(i) == OP_FCMP {
        let pr = sim_pred_for_consistency(i);
        revised = pr != inst_pred(i);
        sd_pred.push(pr);
    } else {
        sd_pred.push(-1);
    }
    let n = nops(i);
    if revised {
        // the operands are inserted at the front: reversed
        var k = n - 1;
        while k >= 0 { sd_ops.push(op(i, k)); k--; }
    } else {
        for k in n { sd_ops.push(op(i, k)); }
    }
    var cnt = n;
    if iop(i) == OP_PHI { for k in n { sd_ops.push(phi_block(i, k)); } cnt += n; }
    sd_op_n.push(cnt);
    return p;
}
// IRInstructionData(IDL): the end marker
fn sim_new_end_data() -> i64 { sim_new_data(-1, false) }

fn idl_get_next(x: i64) -> i64 { if x == IDL_SENT { idl_sent_next } else { sd_next[x] } }
fn idl_get_prev(x: i64) -> i64 { if x == IDL_SENT { idl_sent_prev } else { sd_prev[x] } }
fn idl_set_next(x: i64, v: i64) { if x == IDL_SENT { idl_sent_next = v; } else { sd_next[x] = v; } }
fn idl_set_prev(x: i64, v: i64) { if x == IDL_SENT { idl_sent_prev = v; } else { sd_prev[x] = v; } }
// ilist_base::insertBeforeImpl(Next, N) (simple_ilist::insert(Before, N); push_back is Before = the sentinel)
fn idl_insert_before(next: i64, n: i64) {
    if next == -1 { fatal("internal: IRInstructionDataList: insert before a null link"); }
    let prev = idl_get_prev(next);
    idl_set_next(n, next);
    idl_set_prev(n, prev);
    idl_set_next(prev, n);
    idl_set_prev(next, n);
}
fn idl_push_back(n: i64) { idl_insert_before(IDL_SENT, n); }
// ilist_base::removeRangeImpl(First, Last) (simple_ilist::erase(First, Last))
fn idl_erase_range(first: i64, last: i64) {
    if first == last { return; }
    let prev = idl_get_prev(first);
    let final_ = idl_get_prev(last);
    idl_set_prev(last, prev);
    idl_set_next(prev, last);
    idl_set_prev(first, -1);
    idl_set_next(final_, -1);
}

// getBlockOperVals: (first index into OperVals, count)
fn sd_block_opers(p: i64) -> i64, i64 {
    let i = sd_inst[p];
    if iop(i) == OP_BR { return 0, sd_op_n[p]; }
    if iop(i) == OP_CONDBR { return 1, sd_op_n[p] - 1; }
    let ninc = nops(i);
    return ninc, sd_op_n[p] - ninc;
}

fn sim_bb_number(bb: i32) -> i64 { hm_get(sm_bbnum, bb as u64, -1) }

// setBranchSuccessors / setPHIPredecessors
fn sim_set_relative_locations(p: i64) {
    let i = sd_inst[p];
    let cur = sim_bb_number(inst_parent(i));
    sd_rel_off[p] = sd_rel.len;
    if iop(i) == OP_PHI {
        for k in nops(i) { sd_rel.push(sim_bb_number(phi_block(i, k)) - cur); }
        sd_rel_n[p] = nops(i);
        return;
    }
    let s, n = sd_block_opers(p);
    for k in n { sd_rel.push(sim_bb_number(sd_opv(p, s + k)) - cur); }
    sd_rel_n[p] = n;
}

// setCalleeName(MatchByName)
fn sim_set_callee_name(p: i64, by_name: bool) {
    let i = sd_inst[p];
    sd_callee[p] = intern("");
    let id = inst_iid(i);
    if sim_is_intrinsic(i) {
        // an unknown intrinsic: Intrinsic::getName(not_intrinsic)
        if id == 0 { sd_callee[p] = intern("not_intrinsic"); return; }
        // Intrinsic::getName(ID, FT->params(), M, FT) for an overloaded intrinsic: only compared for equality,
        // and the declaration's name is equal for equal parameter types
        if intr_is_overloaded(id as i64) { sd_callee[p] = intern(val_name(cb_callee(i))); }
        else { sd_callee[p] = intern(intr_name(id as i64)); }
        return;
    }
    if !sim_is_indirect_call(i) && by_name { sd_callee[p] = intern(val_name(called_function(i))); }
}

// isa<IntrinsicInst>: a call whose callee is a Function with an llvm. name (Function::isIntrinsic)
fn sim_is_intrinsic(i: i32) -> bool {
    if iop(i) != OP_CALL { return false; }
    let c = cb_callee(i);
    return vals[c].kind == VK_FUNC && sim_starts_with(val_name(c), "llvm.");
}

// CallBase::isIndirectCall
fn sim_is_indirect_call(i: i32) -> bool {
    let c = cb_callee(i);
    if vals[c].kind == VK_FUNC || is_constant(c) { return false; }
    return vals[c].kind != VK_INLINEASM;
}

// isClose
fn sim_is_close(a: i64, b: i64) -> bool {
    if !sd_legal[a] || !sd_legal[b] { return false; }
    let ia = sd_inst[a];
    let ib = sd_inst[b];
    if !cu_same_operation_as(ia, ib, 0) {
        if sd_is_cmp(a) && sd_is_cmp(b) {
            if sd_pred[a] != sd_pred[b] { return false; }
            var n = sd_op_n[a];
            if sd_op_n[b] < n { n = sd_op_n[b]; }
            for k in n { if vals[sd_opv(a, k)].ty != vals[sd_opv(b, k)].ty { return false; } }
            return true;
        }
        return false;
    }
    if iop(ia) == OP_GEP {
        if ((op_flags(ia) & GEP_INBOUNDS) != 0) != ((op_flags(ib) & GEP_INBOUNDS) != 0) { return false; }
        // the indices after the first must be the same values. Without indices LLVM's drop_begin of the empty
        // zip walks past the operand lists (undefined behaviour); observed: such GEPs are never close
        if nops(ia) == 1 || nops(ib) == 1 { return false; }
        var k: i64 = 2;
        while k < nops(ia) && k < nops(ib) { if op(ia, k) != op(ib, k) { return false; } k++; }
        return true;
    }
    if iop(ia) == OP_CALL && iop(ib) == OP_CALL {
        if sd_callee[a] != sd_callee[b] { return false; }
    }
    if sd_is_br(a) && sd_is_br(b) && sd_rel_n[a] != sd_rel_n[b] { return false; }
    return true;
}

// hash_value(IRInstructionData): the equality is isClose, so any hash that equal-under-isClose records share
// gives the same numbering (the map is only searched)
fn sim_data_hash(p: i64) -> u64 {
    let i = sd_inst[p];
    var h: u64 = (iop(i) as u64) * 0x9E3779B97F4A7C15;
    h = (h ^ ((vals[i].ty as i64) as u64)) * 0x100000001B3;
    if sd_is_cmp(p) { h = (h ^ (sd_pred[p] as u64)) * 0x100000001B3; }
    else if iop(i) == OP_CALL { h = (h ^ ((sd_callee[p] as i64) as u64)) * 0x100000001B3; }
    for k in sd_op_n[p] { h = (h ^ ((vals[sd_opv(p, k)].ty as i64) as u64)) * 0x100000001B3; }
    return h & 0x7FFFFFFFFFFFFFFF;
}

// InstrType of InstructionClassification::visit: 0 = Legal, 1 = Illegal
fn sim_classify(i: i32) -> i64 {
    let o = iop(i);
    if o == OP_BR || o == OP_CONDBR || o == OP_PHI { return if sim_en_branches { 0 } else { 1 }; }
    if o == OP_ALLOCA || o == OP_VAARG || o == OP_LANDINGPAD || o == OP_CATCHPAD || o == OP_CLEANUPPAD { return 1; }
    if o == OP_CALL {
        let id = inst_iid(i);
        // visitIntrinsicInst (InstVisitor dispatches on the intrinsic ID: an unknown llvm.* call is a plain call)
        if sim_is_intrinsic(i) && id != 0 {
            if id == IID_assume || id == IID_sideeffect || id == IID_pseudoprobe || id == IID_dbg_assign ||
               id == IID_dbg_declare || id == IID_dbg_value || id == IID_dbg_label || id == IID_invariant_start ||
               id == IID_invariant_end || id == IID_lifetime_start || id == IID_lifetime_end ||
               id == IID_experimental_noalias_scope_decl || id == IID_objectsize || id == IID_ptr_annotation ||
               id == IID_var_annotation { return 1; }
            return if sim_en_intrinsics { 0 } else { 1 };
        }
        let f = called_function(i);
        let indirect = sim_is_indirect_call(i);
        if indirect && !sim_en_indirect { return 1; }
        if f < 0 && !indirect { return 1; }
        let cc = insts[inst_of(i)].cc as i64;
        if (cc == 20 || cc == 18) && !sim_en_musttail { return 1; }
        if insts[inst_of(i)].pred == 2 && !sim_en_musttail { return 1; }
        return 0;
    }
    if o == OP_INVOKE || o == OP_CALLBR { return 1; }
    if is_terminator_op(o) { return 1; }
    return 0;
}


fn sim_starts_with(s: const u8[:], p: const u8[:]) -> bool { s.len >= p.len && s[..p.len] == p }

// mapToLegalUnsigned
fn sim_map_legal(i: i32) {
    sm_added_illegal_last = false;
    sm_can_combine = true;
    let p = sim_new_data(i, true);
    if iop(i) == OP_BR || iop(i) == OP_CONDBR { sim_set_relative_locations(p); }
    if iop(i) == OP_CALL { sim_set_callee_name(p, sim_by_name); }
    if iop(i) == OP_PHI { sim_set_relative_locations(p); }
    let h = sim_data_hash(p);
    var e = hm_get(sm_imap, h, -1);
    var num: u32 = sm_legal_num;
    var found = false;
    while e >= 0 {
        if sim_is_close(sm_ie_pos[e], p) { num = sm_ie_num[e]; found = true; break; }
        e = sm_ie_next[e] as i64;
    }
    if !found {
        sm_ie_pos.push(p);
        sm_ie_num.push(sm_legal_num);
        sm_ie_next.push(hm_get(sm_imap, h, -1) as i32);
        hm_put(sm_imap, h, (sm_ie_pos.len - 1) as i64);
        sm_legal_num += 1;
    }
    sd_int.push(num);
}
// mapToIllegalUnsigned
fn sim_map_illegal(i: i32, end: bool) {
    sm_can_combine = false;
    if sm_added_illegal_last { return; }
    if end { sim_new_end_data(); } else { sim_new_data(i, false); }
    sm_added_illegal_last = true;
    sd_int.push(sm_illegal_num);
    sm_illegal_num -= 1;
}

// populateMapper(Module)
fn sim_populate_mapper(m: i32) {
    var bbn: i64 = 0;
    var f = modules[m].first_func;
    while f >= 0 {
        var b = func_first_block(f);
        while b >= 0 { hm_put(sm_bbnum, b as u64, bbn); bbn++; b = block_next(b); }
        f = globs[glob_of(f)].next;
    }
    f = modules[m].first_func;
    while f >= 0 {
        if !func_is_decl(f) {
            var b = func_first_block(f);
            while b >= 0 {
                // convertToUnsignedVec: the block's records go onto the IDL at the end
                let first = sd_inst.len;
                var i = block_first(b);
                while i >= 0 {
                    if sim_classify(i) == 0 { sim_map_legal(i); } else { sim_map_illegal(i, false); }
                    i = inst_next(i);
                }
                for p in first..sd_inst.len { idl_push_back(p); }
                b = block_next(b);
            }
            sim_map_illegal(-1, true);
            // IDL->push_back(*InstrListForModule.back()): the end marker, or the last record again
            if sd_inst.len > 0 { idl_push_back(sd_inst.len - 1); }
        }
        f = globs[glob_of(f)].next;
    }
}

// ---------------------------------------------------------------------------------------------
// SuffixTree (SuffixTree.cpp)

let ST_EMPTY: i64 = 0xFFFFFFFF;
var st_start: i64[>..<];
var st_end: i64[>..<];          // internal nodes; leaves end at st_leaf_end
var st_leaf: bool[>..<];
var st_children: i32[>..<];     // internal nodes: DenseMap<unsigned, SuffixTreeNode *> (values: node ids)
var st_link: i32[>..<];
var st_concat: i64[>..<];
var st_suffix: i64[>..<];
var st_leaf_end: i64 = 0;
var st_root: i32 = -1;
var st_act_node: i32 = -1;
var st_act_idx: i64 = 0;
var st_act_len: i64 = 0;

fn st_new_node(start: i64, end: i64, leaf: bool) -> i32 {
    st_start.push(start); st_end.push(end); st_leaf.push(leaf);
    st_children.push(if leaf { -1 } else { ldm_new() });
    st_link.push(st_root);
    st_concat.push(0); st_suffix.push(ST_EMPTY);
    return (st_start.len - 1) as i32;
}
fn st_is_root(n: i32) -> bool { !st_leaf[n] && st_start[n] == ST_EMPTY }
fn st_end_idx(n: i32) -> i64 { if st_leaf[n] { st_leaf_end } else { st_end[n] } }
fn st_num_elements(n: i32) -> i64 { if st_is_root(n) { 0 } else { st_end_idx(n) - st_start[n] + 1 } }

fn st_insert_leaf(parent: i32, start: i64, edge: u32) -> i32 {
    let n = st_new_node(start, ST_EMPTY, true);
    ldm_set(st_children[parent], edge, n as i64);
    return n;
}
fn st_insert_internal(parent: i32, start: i64, end: i64, edge: u32) -> i32 {
    let n = st_new_node(start, end, false);
    if parent >= 0 { ldm_set(st_children[parent], edge, n as i64); }
    return n;
}

// SuffixTree::extend
fn st_extend(end_idx: i64, todo0: i64) -> i64 {
    var todo = todo0;
    var needs_link: i32 = -1;
    while todo > 0 {
        if st_act_len == 0 { st_act_idx = end_idx; }
        let first_char = sd_int[st_act_idx];
        let found, b = ldm_lookup(st_children[st_act_node], first_char);
        if !found {
            st_insert_leaf(st_act_node, end_idx, first_char);
            if needs_link >= 0 { st_link[needs_link] = st_act_node; needs_link = -1; }
        } else {
            let next = ldp_val[ldm_off[st_children[st_act_node]] + b] as i32;
            let sub_len = st_num_elements(next);
            if st_act_len >= sub_len {
                st_act_idx += sub_len;
                st_act_len -= sub_len;
                st_act_node = next;
                continue;
            }
            let last_char = sd_int[end_idx];
            if sd_int[st_start[next] + st_act_len] == last_char {
                if needs_link >= 0 && !st_is_root(st_act_node) { st_link[needs_link] = st_act_node; needs_link = -1; }
                st_act_len++;
                break;
            }
            let split = st_insert_internal(st_act_node, st_start[next], st_start[next] + st_act_len - 1, first_char);
            st_insert_leaf(split, end_idx, last_char);
            st_start[next] += st_act_len;
            ldm_set(st_children[split], sd_int[st_start[next]], next as i64);
            if needs_link >= 0 { st_link[needs_link] = split; }
            needs_link = split;
        }
        todo--;
        if st_is_root(st_act_node) {
            if st_act_len > 0 {
                st_act_len--;
                st_act_idx = end_idx - todo + 1;
            }
        } else {
            st_act_node = st_link[st_act_node];
        }
    }
    return todo;
}

fn st_build() {
    st_start.clear(); st_end.clear(); st_leaf.clear(); st_children.clear(); st_link.clear();
    st_concat.clear(); st_suffix.clear();
    st_root = -1;
    st_leaf_end = ST_EMPTY;
    st_root = st_insert_internal(-1, ST_EMPTY, ST_EMPTY, 0);
    st_link[st_root] = -1;
    st_act_node = st_root;
    st_act_idx = ST_EMPTY;
    st_act_len = 0;
    var todo: i64 = 0;
    for k in sd_int.len {
        todo++;
        st_leaf_end = k;
        todo = st_extend(k, todo);
    }
    // setSuffixIndices
    var stack_n: i32[>..<] = [];
    var stack_l: i64[>..<] = [];
    stack_n.push(st_root);
    stack_l.push(0);
    while stack_n.len > 0 {
        let n = stack_n.pop();
        let l = stack_l.pop();
        st_concat[n] = l;
        if !st_leaf[n] {
            let t = st_children[n];
            var at = ldm_first(t);
            while at >= 0 {
                let c = ldp_val[at] as i32;
                stack_n.push(c);
                stack_l.push(l + st_num_elements(c));
                at = ldm_next(t, at);
            }
        } else {
            st_suffix[n] = sd_int.len - l;
        }
    }
}

// the RepeatedSubstrings, in iteration order: rs_len[r], starts rs_starts[rs_off[r] .. rs_off[r] + rs_n[r]]
var rs_len: i64[>..<];
var rs_off: i64[>..<];
var rs_n: i64[>..<];
var rs_starts: i64[>..<];

fn st_collect_repeated() {
    rs_len.clear(); rs_off.clear(); rs_n.clear(); rs_starts.clear();
    var todo: i32[>..<] = [];
    todo.push(st_root);
    while todo.len > 0 {
        let cur = todo.pop();
        let l = st_concat[cur];
        let t = st_children[cur];
        var at = ldm_first(t);
        while at >= 0 {
            let c = ldp_val[at] as i32;
            if !st_leaf[c] { todo.push(c); }
            at = ldm_next(t, at);
        }
        if l < 2 { continue; }
        if st_is_root(cur) { continue; }
        let off = rs_starts.len;
        at = ldm_first(t);
        while at >= 0 {
            let c = ldp_val[at] as i32;
            if st_leaf[c] { rs_starts.push(st_suffix[c]); }
            at = ldm_next(t, at);
        }
        if rs_starts.len - off < 2 { rs_starts.resize(off); continue; }
        rs_len.push(l);
        rs_off.push(off);
        rs_n.push(rs_starts.len - off);
    }
}

// ---------------------------------------------------------------------------------------------
// IRSimilarityCandidate

var cd_start: i64[>..<];
var cd_len: i64[>..<];
var cd_first: i64[>..<];        // FirstInst / LastInst: records (the IDL walk from one to the other is the candidate)
var cd_last: i64[>..<];
var cd_nv: i64[>..<];           // ValueToNumber.size()
var cd_v_off: i64[>..<];        // NumberToValue: number k is cd_vals[off + k - 1]
var cd_vals: i32[>..<];
var cd_n2c: i32[>..<];          // NumberToCanonNum
var cd_c2n: i32[>..<];          // CanonNumToNumber
var cd_group: i64[>..<];        // the SimilarityCandidates group (CandToGroup), -1
// the canonical numbering depends on an order LLVM takes from addresses (it does not change the groups, only the
// numbering the outliner uses: the outliner fails loudly on such candidates)
var cd_amb: bool[>..<];
var sim_v2n = hm_new();         // ValueToNumber: (candidate, value) -> number

fn cd_end(c: i32) -> i64 { cd_start[c] + cd_len[c] - 1 }
fn cd_gvn(c: i32, v: i32) -> i64 { hm_get(sim_v2n, hk2(c, v), -1) }
fn cd_from_gvn(c: i32, n: i64) -> i32 { if n < 1 || n > cd_nv[c] { -1 } else { cd_vals[cd_v_off[c] + n - 1] } }
fn cd_canon(c: i32, n: i64) -> i64 {
    let f, b = ldm_lookup(cd_n2c[c], n as u32);
    if !f { return -1; }
    return ldp_val[ldm_off[cd_n2c[c]] + b];
}
fn cd_from_canon(c: i32, n: i64) -> i64 {
    let f, b = ldm_lookup(cd_c2n[c], n as u32);
    if !f { return -1; }
    return ldp_val[ldm_off[cd_c2n[c]] + b];
}
fn cd_front_inst(c: i32) -> i32 { sd_inst[cd_first[c]] }
fn cd_back_inst(c: i32) -> i32 { sd_inst[cd_last[c]] }
fn cd_start_bb(c: i32) -> i32 { inst_parent(cd_front_inst(c)) }
fn cd_end_bb(c: i32) -> i32 { inst_parent(cd_back_inst(c)) }
fn cd_function(c: i32) -> i32 { block_func(cd_start_bb(c)) }

fn cd_number(c: i32, v: i32) {
    let k = hk2(c, v);
    if hm_has(sim_v2n, k) { return; }
    cd_nv[c] += 1;
    hm_put(sim_v2n, k, cd_nv[c]);
    cd_vals.push(v);
}

// getBasicBlocks(BBSet, BBList): the blocks in first-appearance order
fn cd_blocks(c: i32, out_bbs: i32[>..<]&) {
    out_bbs.clear();
    for p in cd_start[c]..cd_start[c] + cd_len[c] {
        let bb = inst_parent(sd_inst[p]);
        var seen = false;
        for x in out_bbs { if x == bb { seen = true; break; } }
        if !seen { out_bbs.push(bb); }
    }
}
fn cd_contains_block(c: i32, bb: i32) -> bool {
    for p in cd_start[c]..cd_start[c] + cd_len[c] { if inst_parent(sd_inst[p]) == bb { return true; } }
    return false;
}

// IRSimilarityCandidate(StartIdx, Len, FirstInst, LastInst)
fn cd_new(start: i64, len: i64) -> i32 {
    let c = cd_start.len as i32;
    cd_start.push(start); cd_len.push(len); cd_nv.push(0); cd_v_off.push(cd_vals.len);
    cd_first.push(start); cd_last.push(start + len - 1);
    cd_n2c.push(ldm_new()); cd_c2n.push(ldm_new()); cd_group.push(-1); cd_amb.push(false);
    for p in start..start + len {
        for k in sd_op_n[p] { cd_number(c, sd_opv(p, k)); }
        cd_number(c, sd_inst[p]);
    }
    // the blocks are numbered in DenseSet<BasicBlock *> order; with several blocks only the blocks' own
    // canonical numbers depend on it (see sim_bb_order_matters)
    var bbs: i32[>..<] = [];
    cd_blocks(c, bbs);
    for bb in bbs { cd_number(c, bb); }
    return c;
}

// createCanonicalMappingFor: canonical numbers in NumberToValue's bucket order
fn cd_create_canonical_mapping(c: i32) {
    let t = ldm_new();
    for k in cd_nv[c] { ldm_insert(t, (k + 1) as u32, 0); }
    var canon: i64 = 0;
    var at = ldm_first(t);
    while at >= 0 {
        let num = ldp_key[at];
        ldm_insert(cd_n2c[c], num, canon);
        ldm_insert(cd_c2n[c], canon as u32, num as i64);
        canon++;
        at = ldm_next(t, at);
    }
    ldm_destroy(t);
}

// the value sets of the GVN mappings: DenseMap<unsigned, DenseSet<unsigned>> is a table whose values are set ids
fn vm_destroy_sets(m: i32) {
    var at = ldm_first(m);
    while at >= 0 { ldm_destroy(ldp_val[at] as i32); at = ldm_next(m, at); }
}
fn vm_clear(m: i32) { vm_destroy_sets(m); ldm_clear(m); }
fn vm_set_of(m: i32, k: u32) -> i32 {
    let f, b = ldm_lookup(m, k);
    if !f { return -1; }
    return ldp_val[ldm_off[m] + b] as i32;
}
fn lds_first_key(s: i32) -> u32 { ldp_key[ldm_first(s)] }

// createCanonicalRelationFrom(SourceCand, ToSourceMapping, FromSourceMapping)
fn cd_relation_from_mapping(c: i32, src: i32, to_src: i32, from_src: i32) {
    let used = ldm_new();
    var at = ldm_first(to_src);
    while at >= 0 {
        let sgvn = ldp_key[at];
        let set = ldp_val[at] as i32;
        var result: u32 = 0;
        if ldm_size(set) > 1 {
            var found = false;
            var sa = ldm_first(set);
            while sa >= 0 {
                let v = ldp_key[sa];
                sa = ldm_next(set, sa);
                if ldm_contains(used, v) { continue; }
                let fs = vm_set_of(from_src, v);
                if fs < 0 { sim_not_ported("a GVN without a reverse mapping"); }
                if !ldm_contains(fs, sgvn) { continue; }
                found = true;
                result = v;
                break;
            }
            if !found { fatal("IRSimilarityIdentifier: could not find matching value for source GVN"); }
        } else {
            result = lds_first_key(set);
        }
        ldm_insert(used, result, 0);
        let canon = cd_canon(src, result as i64);
        ldm_insert(cd_c2n[c], canon as u32, sgvn as i64);
        ldm_insert(cd_n2c[c], sgvn, canon);
        at = ldm_next(to_src, at);
    }
    ldm_destroy(used);
    var bbs: i32[>..<] = [];
    cd_blocks(c, bbs);
    var added = 0;
    for bb in bbs {
        let bgvn = cd_gvn(c, bb);
        if ldm_contains(cd_n2c[c], bgvn as u32) { continue; }
        let first = if bb == cd_start_bb(c) { cd_front_inst(c) } else { block_first(bb) };
        let fgvn = cd_gvn(c, first);
        if fgvn < 0 { sim_not_ported("a candidate block whose first instruction is outside the candidate"); }
        let fcanon = cd_canon(c, fgvn);
        let sgvn = cd_from_canon(src, fcanon);
        let sv = cd_from_gvn(src, sgvn);
        let sbb = inst_parent(sv);
        let sbgvn = cd_gvn(src, sbb);
        let scanon = cd_canon(src, sbgvn);
        // the blocks come in DenseSet<BasicBlock *> order: it matters only when two claim one canonical number
        let ins, at = ldm_insert(cd_c2n[c], scanon as u32, bgvn);
        if !ins && ldp_val[at] != bgvn { cd_amb[c] = true; }
        ldm_insert(cd_n2c[c], bgvn as u32, scanon);
        added++;
    }
    if cd_amb[src] { cd_amb[c] = true; }
}

// createCanonicalRelationFrom(SourceCand, SourceCandLarge, TargetCandLarge)
fn cd_relation_from_larger(c: i32, src: i32, src_large: i32, tgt_large: i32) {
    for k in cd_nv[c] {
        let tgvn = (k + 1) as i64;
        let v = cd_from_gvn(c, tgvn);
        let lt = cd_gvn(tgt_large, v);
        let tcanon = cd_canon(tgt_large, lt);
        let lsg = cd_from_canon(src_large, tcanon);
        let lsv = cd_from_gvn(src_large, lsg);
        let sg = cd_gvn(src, lsv);
        let scanon = cd_canon(src, sg);
        if lt < 0 || tcanon < 0 || lsg < 0 || lsv < 0 || sg < 0 || scanon < 0 {
            fatal("IRSimilarityIdentifier: missing number in createCanonicalRelationFrom");
        }
        // LLVM visits ValueToNumber in pointer-hash order: the canonical maps are only looked up, so the order only
        // matters when two values claim one canonical number (the first insert wins)
        let ins, at = ldm_insert(cd_c2n[c], scanon as u32, tgvn);
        if !ins && ldp_val[at] != tgvn { cd_amb[c] = true; }
        ldm_insert(cd_n2c[c], tgvn as u32, scanon);
    }
    if cd_amb[src] || cd_amb[src_large] || cd_amb[tgt_large] { cd_amb[c] = true; }
}

// createCanonicalRelationFrom(SourceCand, SourceCandLarge, TargetCandLarge) for another choice of the larger
// candidates: does it give c the numbering it has?
fn cd_relation_from_larger_same(c: i32, src: i32, src_large: i32, tgt_large: i32) -> bool {
    for k in cd_nv[c] {
        let tgvn = (k + 1) as i64;
        let v = cd_from_gvn(c, tgvn);
        let lt = cd_gvn(tgt_large, v);
        if lt < 0 { return false; }
        let tcanon = cd_canon(tgt_large, lt);
        if tcanon < 0 { return false; }
        let lsg = cd_from_canon(src_large, tcanon);
        if lsg < 0 { return false; }
        let lsv = cd_from_gvn(src_large, lsg);
        if lsv < 0 { return false; }
        let sg = cd_gvn(src, lsv);
        if sg < 0 { return false; }
        let scanon = cd_canon(src, sg);
        if scanon < 0 || scanon != cd_canon(c, tgvn) { return false; }
    }
    return !cd_amb[src_large] && !cd_amb[tgt_large];
}

// checkNumberingAndReplaceCommutative
fn sim_check_numbering_replace_commutative(c: i32, m: i32, ops_p: i64, tgt: i32) -> bool {
    let n = sd_op_n[ops_p];
    for k in n {
        let v = sd_opv(ops_p, k);
        let argval = cd_gvn(c, v) as u32;
        var cur = vm_set_of(m, argval);
        if cur < 0 {
            cur = ldm_copy(tgt);
            ldm_insert(m, argval, cur as i64);
        }
        let ns = ldm_new();
        var at = ldm_first(cur);
        while at >= 0 {
            let x = ldp_key[at];
            if ldm_contains(tgt, x) { ldm_insert(ns, x, 0); }
            at = ldm_next(cur, at);
        }
        if ldm_size(ns) == 0 { ldm_destroy(ns); return false; }
        if ldm_size(ns) != ldm_size(cur) { ldm_swap(cur, ns); }
        ldm_destroy(ns);
        if ldm_size(cur) != 1 { continue; }
        let rm = lds_first_key(cur);
        for k2 in n {
            let iv = sd_opv(ops_p, k2);
            if iv == v { continue; }
            let inner = cd_gvn(c, iv) as u32;
            let s = vm_set_of(m, inner);
            if s < 0 { continue; }
            ldm_erase(s, rm);
            if ldm_size(s) == 0 { return false; }
        }
    }
    return true;
}

// checkNumberingAndReplace
fn sim_check_numbering_replace(m: i32, s: u32, t: u32) -> bool {
    let set = vm_set_of(m, s);
    if set < 0 {
        ldm_insert(m, s, lds_new1(t) as i64);
        return true;
    }
    if ldm_size(set) > 1 && ldm_contains(set, t) {
        ldm_clear(set);
        ldm_insert(set, t, 0);
        return true;
    }
    return ldm_contains(set, t);
}

// compareAssignmentMapping
fn sim_compare_assignment(a: u32, b: u32, ma: i32) -> bool {
    var set = vm_set_of(ma, a);
    if set >= 0 {
        if !ldm_contains(set, b) { return false; }
    } else {
        set = lds_new1(b);
        ldm_insert(ma, a, set as i64);
    }
    if ldm_size(set) != 1 {
        var others: u32[>..<] = [];
        ldm_keys(set, others);
        for o in others {
            if o == b { continue; }
            let os = vm_set_of(ma, o);
            if os < 0 { continue; }
            ldm_erase(os, a);
        }
        ldm_destroy(vm_set_of(ma, a));
        ldm_erase(ma, a);
        ldm_insert(ma, a, lds_new1(b) as i64);
    }
    return true;
}

// checkRelativeLocations
fn sim_check_relative(ca: i32, rel_a: i64, va: i32, cb: i32, rel_b: i64, vb: i32) -> bool {
    let ina = cd_contains_block(ca, va);
    let inb = cd_contains_block(cb, vb);
    if ina != inb { return false; }
    if ina { return rel_a == rel_b; }
    return true;
}

// compareStructure(A, B, ValueNumberMappingA, ValueNumberMappingB)
fn sim_compare_structure(ca: i32, cb: i32, ma: i32, mb: i32) -> bool {
    if cd_len[ca] != cd_len[cb] { return false; }
    if cd_nv[ca] != cd_nv[cb] { return false; }
    for k in cd_len[ca] {
        let pa = cd_start[ca] + k;
        let pb = cd_start[cb] + k;
        if !sim_is_close(pa, pb) { return false; }
        let ia = sd_inst[pa];
        let ib = sd_inst[pb];
        if !sd_legal[pa] || !sd_legal[pb] { return false; }
        let va = cd_gvn(ca, ia) as u32;
        let vb = cd_gvn(cb, ib) as u32;
        if !sim_compare_assignment(va, vb, ma) { return false; }
        if !sim_compare_assignment(vb, va, mb) { return false; }
        if ii_is_commutative(ia) && !is_fp_math_operator(ia) && !sim_is_intrinsic(ia) {
            let sa = ldm_new();
            let sb = ldm_new();
            for j in sd_op_n[pa] {
                ldm_insert(sa, cd_gvn(ca, sd_opv(pa, j)) as u32, 0);
                ldm_insert(sb, cd_gvn(cb, sd_opv(pb, j)) as u32, 0);
            }
            let ok = sim_check_numbering_replace_commutative(ca, ma, pa, sb) &&
                     sim_check_numbering_replace_commutative(cb, mb, pb, sa);
            ldm_destroy(sa);
            ldm_destroy(sb);
            if !ok { return false; }
            continue;
        }
        for j in sd_op_n[pa] {
            let oa = cd_gvn(ca, sd_opv(pa, j)) as u32;
            let ob = cd_gvn(cb, sd_opv(pb, j)) as u32;
            if !sim_check_numbering_replace(ma, oa, ob) { return false; }
            if !sim_check_numbering_replace(mb, ob, oa) { return false; }
        }
        let o = iop(ia);
        if !(o == OP_BR || o == OP_CONDBR || o == OP_PHI) || o != iop(ib) { continue; }
        let sa, na = sd_block_opers(pa);
        let sb, nb = sd_block_opers(pb);
        if sd_rel_n[pa] != sd_rel_n[pb] && na != nb { return false; }
        var n = sd_rel_n[pa];
        if sd_rel_n[pb] < n { n = sd_rel_n[pb]; }
        if na < n { n = na; }
        if nb < n { n = nb; }
        for j in n {
            if !sim_check_relative(ca, sd_rel[sd_rel_off[pa] + j], sd_opv(pa, sa + j),
                                   cb, sd_rel[sd_rel_off[pb] + j], sd_opv(pb, sb + j)) { return false; }
        }
    }
    return true;
}

// ---------------------------------------------------------------------------------------------
// findCandidates

// SimilarityCandidates: group g is sg_cands[sg_off[g] .. sg_off[g] + sg_n[g]]
var sg_off: i64[>..<];
var sg_n: i64[>..<];
var sg_cands: i32[>..<];
// IndexToIncludedCand: per InstrList index, a list of candidates (ix_head / ixe_next)
var ix_head: i32[>..<];
var ixe_cand: i32[>..<];
var ixe_next: i32[>..<];

// CheckLargerCands: (found, larger candidate for A, larger candidate for B, other picks are possible). LLVM walks
// DenseSet<IRSimilarityCandidate *> (address order): which candidate of a group comes first, and with colliding
// group numbers which group of the intersection comes first, depend on addresses. The possible picks are left in
// sim_opt_a / sim_opt_b.
var sim_opt_a: i32[>..<];
var sim_opt_b: i32[>..<];
fn sim_check_larger(ca: i32, cb: i32) -> bool, i32, i32, bool {
    var ag: i64[>..<] = [];
    var am: i32[>..<] = [];
    var bg: i64[>..<] = [];
    var bm: i32[>..<] = [];
    if !sim_qualifying(ca, ag, am) { return false, -1, -1, false; }
    if !sim_qualifying(cb, bg, bm) { return false, -1, -1, false; }
    let ga = ldm_new();
    let gb = ldm_new();
    let gca = ldm_new();
    let gcb = ldm_new();
    for k in ag.len { ldm_insert(gca, ag[k] as u32, am[k] as i64); ldm_insert(ga, ag[k] as u32, 0); }
    for k in bg.len { ldm_insert(gcb, bg[k] as u32, bm[k] as i64); ldm_insert(gb, bg[k] as u32, 0); }
    let indep = ldm_order_independent(ga);
    ldm_remove_not_in(ga, gb);
    var ok = ldm_size(ga) > 0;
    var ra: i32 = -1;
    var rb: i32 = -1;
    sim_opt_a.clear();
    sim_opt_b.clear();
    if ok {
        let g = lds_first_key(ga);
        ra = ldm_get(gca, g, -1) as i32;
        rb = ldm_get(gcb, g, -1) as i32;
        var gopts: u32[>..<] = [];
        if !indep && ldm_size(ga) > 1 && !ldm_order_independent(ga) { ldm_keys(ga, gopts); } else { gopts.push(g); }
        for x in gopts {
            for i in am.len {
                if ag[i] != x as i64 { continue; }
                for j in bm.len { if bg[j] == x as i64 { sim_opt_a.push(am[i]); sim_opt_b.push(bm[j]); } }
            }
        }
    }
    ldm_destroy(ga); ldm_destroy(gb); ldm_destroy(gca); ldm_destroy(gcb);
    return ok, ra, rb, sim_opt_a.len > 1;
}
// the included candidates (with their groups) that contain all of c; false when IndexToIncludedCand has no entry
fn sim_qualifying(c: i32, out_g: i64[>..<]&, out_m: i32[>..<]&) -> bool {
    out_g.clear();
    out_m.clear();
    let s = cd_start[c];
    var e = ix_head[s];
    if e < 0 { return false; }
    while e >= 0 {
        let m = ixe_cand[e];
        e = ixe_next[e];
        if cd_start[m] > s || cd_end(m) < cd_end(c) { continue; }
        out_g.push(cd_group[m]);
        out_m.push(m);
    }
    return true;
}

fn sim_group_push(g_head: i32[>..<]&, g_tail: i32[>..<]&, g_size: i64[>..<]&, m_next: i32[>..<]&, g: i64, ci: i32) {
    if g_tail[g] < 0 { g_head[g] = ci; } else { m_next[g_tail[g]] = ci; }
    g_tail[g] = ci;
    g_size[g] += 1;
}
// findCandidates
fn sim_find_candidates() {
    st_build();
    st_collect_repeated();
    // stable_sort by decreasing length
    var order: i64[>..<] = [];
    for r in rs_len.len { order.push(r); }
    var k: i64 = 1;
    while k < order.len {
        let x = order[k];
        var j = k - 1;
        while j >= 0 && rs_len[order[j]] < rs_len[x] { order[j + 1] = order[j]; j--; }
        order[j + 1] = x;
        k++;
    }
    ix_head.clear();
    ix_head.resize(sd_int.len, -1);
    ixe_cand.clear(); ixe_next.clear();
    // StructuralGroups (one table over all RepeatedSubstrings: clear() keeps or shrinks its buckets)
    let structural = ldm_new();
    var cands: i32[>..<] = [];
    var groups: i32[>..<] = [];
    var members: i32[>..<] = [];
    var gsize: i64[>..<] = [];
    for r in order {
        let len = rs_len[r];
        // CandsForRepSubstring is only cleared after a RepeatedSubstring that had two candidates: a single
        // candidate stays for the next one
        if len >= 2 {
            for s in rs_n[r] {
                let start = rs_starts[rs_off[r] + s];
                var illegal = false;
                for p in start..start + len { if sd_int[p] > sm_illegal_num { illegal = true; break; } }
                if illegal { continue; }
                cands.push(cd_new(start, len));
            }
        }
        if cands.len < 2 { continue; }
        sim_find_structures_in(cands, structural, groups, members, gsize);
        var mo: i64 = 0;
        for gi in groups.len {
            let n = gsize[gi];
            if n > 1 {
                let g = sg_off.len;
                sg_off.push(sg_cands.len);
                sg_n.push(n);
                for q in n {
                    let c = members[mo + q];
                    sg_cands.push(c);
                    cd_group[c] = g;
                    for idx in cd_start[c]..cd_end(c) + 1 {
                        ixe_cand.push(c);
                        ixe_next.push(ix_head[idx]);
                        ix_head[idx] = (ixe_cand.len - 1) as i32;
                    }
                }
            }
            mo += n;
        }
        cands.clear();
        ldm_clear(structural);
    }
    ldm_destroy(structural);
}

// findCandidateStructures with the StructuralGroups table of findCandidates (its bucket count carries over the
// clear() between RepeatedSubstrings, so its iteration order is LLVM's)
fn sim_find_structures_in(cands: const i32[:], structural: i32, groups_out: i32[>..<]&, members_out: i32[>..<]&, gsize_out: i64[>..<]&) {
    var c2g: i64[>..<] = [];
    c2g.resize(cands.len, -1);
    var cur_group: i64 = 0;
    var g_head: i32[>..<] = [];
    var g_tail: i32[>..<] = [];
    var g_size: i64[>..<] = [];
    var m_next: i32[>..<] = [];
    m_next.resize(cands.len, -1);
    let ma = ldm_new();
    let mb = ldm_new();
    for ci in cands.len {
        if c2g[ci] < 0 { c2g[ci] = cur_group; cur_group++; g_head.push(-1); g_tail.push(-1); g_size.push(0); }
        let outer = c2g[ci];
        let ca = cands[ci];
        if !ldm_contains(structural, outer as u32) {
            cd_create_canonical_mapping(ca);
            ldm_insert(structural, outer as u32, 0);
            sim_group_push(g_head, g_tail, g_size, m_next, outer, ci as i32);
        }
        for cj in ci + 1..cands.len {
            if c2g[cj] >= 0 { continue; }
            let cb = cands[cj];
            let found, la, lb, lamb = sim_check_larger(ca, cb);
            if found {
                cd_relation_from_larger(cb, ca, la, lb);
                // the numbering must not depend on which larger pair LLVM finds first
                if lamb {
                    for q in sim_opt_a.len {
                        if !cd_relation_from_larger_same(cb, ca, sim_opt_a[q], sim_opt_b[q]) { cd_amb[cb] = true; break; }
                    }
                }
                c2g[cj] = outer;
                sim_group_push(g_head, g_tail, g_size, m_next, outer, cj as i32);
                continue;
            }
            vm_clear(ma);
            vm_clear(mb);
            if !sim_compare_structure(ca, cb, ma, mb) { continue; }
            cd_relation_from_mapping(cb, ca, ma, mb);
            c2g[cj] = outer;
            sim_group_push(g_head, g_tail, g_size, m_next, outer, cj as i32);
        }
    }
    vm_clear(ma); vm_clear(mb);
    ldm_destroy(ma); ldm_destroy(mb);
    groups_out.clear(); members_out.clear(); gsize_out.clear();
    var at = ldm_first(structural);
    while at >= 0 {
        let g = ldp_key[at] as i64;
        groups_out.push(g as i32);
        gsize_out.push(g_size[g]);
        var x = g_head[g];
        while x >= 0 { members_out.push(cands[x]); x = m_next[x]; }
        at = ldm_next(structural, at);
    }
}

// ---------------------------------------------------------------------------------------------
// IRSimilarityAnalysis: findSimilarity(M) with the cl::opt defaults

fn sim_reset() {
    sd_inst.clear(); sd_legal.clear(); sd_pred.clear(); sd_callee.clear();
    sd_op_off.clear(); sd_op_n.clear(); sd_ops.clear();
    sd_rel_off.clear(); sd_rel_n.clear(); sd_rel.clear(); sd_int.clear();
    sd_next.clear(); sd_prev.clear(); idl_sent_next = IDL_SENT; idl_sent_prev = IDL_SENT;
    sm_legal_num = 0;
    sm_illegal_num = 0xFFFFFFFD;
    sm_added_illegal_last = false;
    sm_can_combine = false;
    hm_clear(sm_bbnum);
    hm_clear(sm_imap);
    sm_ie_pos.clear(); sm_ie_num.clear(); sm_ie_next.clear();
    cd_start.clear(); cd_len.clear(); cd_first.clear(); cd_last.clear(); cd_nv.clear(); cd_v_off.clear(); cd_vals.clear();
    cd_n2c.clear(); cd_c2n.clear(); cd_group.clear(); cd_amb.clear();
    hm_clear(sim_v2n);
    sg_off.clear(); sg_n.clear(); sg_cands.clear();
    ix_head.clear(); ixe_cand.clear(); ixe_next.clear();
    ldm_reset_all();
}

fn sim_find_similarity(m: i32) {
    sim_reset();
    sim_en_branches = !flag_bool("no-ir-sim-branch-matching", false);
    sim_en_indirect = !flag_bool("no-ir-sim-indirect-calls", false);
    sim_by_name = flag_bool("ir-sim-calls-by-name", false);
    sim_en_intrinsics = !flag_bool("no-ir-sim-intrinsics", false);
    sim_en_musttail = false;
    sim_populate_mapper(m);
    if flag_bool("goose-sim-debug", false) {
        for k in sd_int.len { errs(str(k, ": ", sd_int[k] as i64, " legal=", if sd_legal[k] { 1 } else { 0 }, "\n")); }
    }
    sim_find_candidates();
    if flag_bool("goose-sim-debug", false) {
        for r in rs_len.len { errs(str("RS len ", rs_len[r], " n ", rs_n[r], "\n")); }
        errs(str("groups ", sg_off.len, "\n"));
    }
}

// IRSimilarityAnalysisPrinterPass::run
fn ir_similarity_print(m: i32) {
    sim_find_similarity(m);
    for g in sg_off.len {
        let n = sg_n[g];
        let c0 = sg_cands[sg_off[g]];
        errs(str(n, " candidates of length ", cd_len[c0], ".  Found in: \n"));
        for q in n {
            let c = sg_cands[sg_off[g] + q];
            let fi = cd_front_inst(c);
            let fv = inst_func(fi);
            errs("  Function: ");
            errs(val_name(fv));
            errs(", Basic Block: ");
            let bn = val_name(inst_parent(fi));
            if bn.len == 0 { errs("(unnamed)"); } else { errs(bn); }
            errs("\n    Start Instruction: ");
            errs_inst(fi, fv);
            errs("\n      End Instruction: ");
            errs_inst(cd_back_inst(c), fv);
            errs("\n");
        }
    }
}
