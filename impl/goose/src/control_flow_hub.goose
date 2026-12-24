// ControlFlowHub: port of llvm/lib/Transforms/Utils/ControlFlowUtils.cpp (redirectToHub, setupBranchForGuard,
// calcPredicateUsingInteger, calcPredicateUsingBooleans, convertToGuardPredicates, reconnectPhis,
// ControlFlowHub::finalize) and Local.cpp's invertCondition. One hub at a time: cfh_* holds its Branches.
import std;
import ir;
import irutil;
import instinfo;
import cfold;
import domtree;
import dtu;
import cfgutil;
import loopsimplify;
import clone_function;

struct CfhBranch { bb: i32, s0: i32, s1: i32 }
var cfh_branches: CfhBranch[>..<];

fn cfh_begin() { cfh_branches.clear(); }
// ControlFlowHub::addBranch(BB, Succ0, Succ1)
fn cfh_add_branch(bb: i32, s0: i32, s1: i32) { cfh_branches.push(CfhBranch { bb: bb, s0: s0, s1: s1 }); }

fn cfh_index_of(xs: i32[>..<]&, v: i32) -> i64 { for k in xs.len { if xs[k] == v { return k; } } return -1; }

// m_Not(m_Value(X)): xor X, -1 (either operand order); returns X or -1
fn cfh_match_not(v: i32) -> i32 {
    if !(is_inst(v) || vals[v].kind == VK_CEXPR) || iop(v) != OP_XOR { return -1; }
    let a = op(v, 0);
    let b = op(v, 1);
    if is_constant(b) && is_all_ones_value(b) { return a; }
    if is_constant(a) && is_all_ones_value(a) { return b; }
    return -1;
}

// invertCondition(Condition)
fn cfh_invert_condition(c: i32) -> i32 {
    if is_constant(c) {
        let r = cf_binop(OP_XOR, c, c_int(vals[c].ty, -1));
        if r < 0 { fatal("internal: invertCondition: constant did not fold"); }
        return r;
    }
    let nc = cfh_match_not(c);
    if nc >= 0 { return nc; }
    var parent: i32 = -1;
    if is_inst(c) { parent = inst_parent(c); }
    else if is_arg(c) { parent = func_entry(args_parent[vals[c].sub]); }
    else { fatal("invertCondition: unsupported condition"); }
    var u = vals[c].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if is_inst(us) && inst_parent(us) == parent && cfh_match_not(us) == c { return us; }
        u = uses[u].next;
    }
    let inv = create_inst(OP_XOR, vals[c].ty, [c, c_int(vals[c].ty, -1)]);
    // insertAfter(Inst) keeps the next instruction's debug records after the new one; getFirstInsertionPt()
    // carries the head bit: both insert in front of the debug records
    if is_inst(c) && iop(c) != OP_PHI {
        let nx = inst_next(c);
        if nx >= 0 { inst_insert_before_head(inv, nx); } else { block_append_inst(inst_parent(c), inv); }
    } else {
        inst_insert_before_head(inv, first_insertion_pt_cfh(parent));
    }
    var nm: u8[>..] = [];
    nm.append(val_name(c));
    nm.append(".inv");
    set_name(inv, nm);
    return inv;
}
// BasicBlock::getFirstInsertionPt
fn first_insertion_pt_cfh(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && (iop(i) == OP_PHI || inst_is_eh_pad(i)) { i = inst_next(i); }
    return i;
}

// redirectToHub(BB, Succ0, Succ1, FirstGuardBlock): the branch condition, or -1
fn cfh_redirect_to_hub(bb: i32, s0: i32, s1: i32, first: i32) -> i32 {
    let br = block_terminator(bb);
    if iop(br) == OP_BR { set_op(br, 0, first); return -1; }
    let c = op(br, 0);
    if s0 >= 0 && s1 < 0 { term_set_succ(br, 0, first); }
    else if s1 >= 0 && s0 < 0 { term_set_succ(br, 1, first); }
    else {
        inst_erase_from_parent(br);
        block_append_inst(bb, create_inst(OP_BR, T_VOID, [first]));
    }
    return c;
}

fn cfh_new_phi_at_end(bb: i32, t: i32, n: i64, name: const u8[:]) -> i32 {
    let p = new_inst(OP_PHI, t, n);
    vals[p].nops = 0;
    block_append_inst(bb, p);
    set_name(p, name);
    return p;
}

// ControlFlowHub::finalize(DTU, GuardBlocks, Prefix, MaxControlFlowBooleans): (first guard block or the single
// outgoing block, changed). max_bools < 0 = std::nullopt.
fn cfh_finalize(fv: i32, use_dtu: bool, guards: i32[>..<]&, prefix: const u8[:], max_bools: i64) -> i32, bool {
    var outgoing: i32[>..<] = [];
    for b in cfh_branches {
        if b.s0 >= 0 && cfh_index_of(outgoing, b.s0) < 0 { outgoing.push(b.s0); }
        if b.s1 >= 0 && cfh_index_of(outgoing, b.s1) < 0 { outgoing.push(b.s1); }
    }
    if outgoing.len == 0 { fatal("internal: ControlFlowHub: no outgoing edges"); }
    if outgoing.len < 2 { return outgoing[0], false; }
    for b in cfh_branches {
        if iop(block_terminator(b.bb)) == OP_CALLBR { fatal("ControlFlowHub: callbr incoming blocks are not ported yet"); }
    }
    var ups: DTUpdate[>..<] = [];
    if use_dtu {
        for b in cfh_branches {
            if b.s0 >= 0 { ups.push(DTUpdate { kind: DT_DELETE, from: b.bb, to: b.s0 }); }
            if b.s1 >= 0 && b.s1 != b.s0 { ups.push(DTUpdate { kind: DT_DELETE, from: b.bb, to: b.s1 }); }
        }
    }
    var deletion: i32[>..<] = [];
    // convertToGuardPredicates
    var gname: u8[>..] = [];
    gname.append(prefix);
    gname.append(".guard");
    for k in outgoing.len - 1 { guards.push(create_block_after(fv, func_last_block(fv), gname)); }
    let first = guards[0];
    var preds: i32[>..<] = [];   // GuardPredicates, parallel to outgoing (the last has none)
    for k in outgoing.len { preds.push(-1); }
    if max_bools < 0 || outgoing.len <= max_bools {
        // calcPredicateUsingBooleans
        for k in outgoing.len - 1 {
            var nm: u8[>..] = [];
            nm.append("Guard.");
            nm.append(val_name(outgoing[k]));
            preds[k] = cfh_new_phi_at_end(first, T_I1, cfh_branches.len, nm);
        }
        for b in cfh_branches {
            let c = cfh_redirect_to_hub(b.bb, b.s0, b.s1, first);
            var one_done = false;
            for k in outgoing.len - 1 {
                let out = outgoing[k];
                let ph = preds[k];
                if out != b.s0 && out != b.s1 {
                    phi_add_incoming(ph, c_int(T_I1, 0), b.bb);
                } else if b.s0 < 0 || b.s1 < 0 || b.s0 == b.s1 || one_done {
                    phi_add_incoming(ph, c_int(T_I1, 1), b.bb);
                } else {
                    if out == b.s0 {
                        phi_add_incoming(ph, c, b.bb);
                    } else {
                        let inv = cfh_invert_condition(c);
                        deletion.push(c);
                        phi_add_incoming(ph, inv, b.bb);
                    }
                    one_done = true;
                }
            }
        }
    } else {
        // calcPredicateUsingInteger
        let ph = cfh_new_phi_at_end(first, T_I32, cfh_branches.len, "merged.bb.idx");
        for b in cfh_branches {
            let c = cfh_redirect_to_hub(b.bb, b.s0, b.s1, first);
            var id: i32 = -1;
            if b.s0 >= 0 && b.s1 >= 0 && b.s0 != b.s1 {
                let i0 = c_int(T_I32, cfh_index_of(outgoing, b.s0));
                let i1 = c_int(T_I32, cfh_index_of(outgoing, b.s1));
                let sel = create_inst(OP_SELECT, T_I32, [c, i0, i1]);
                inst_insert_before(sel, block_terminator(b.bb));
                set_name(sel, "target.bb.idx");
                id = sel;
            } else {
                id = c_int(T_I32, cfh_index_of(outgoing, if b.s0 >= 0 { b.s0 } else { b.s1 }));
            }
            phi_add_incoming(ph, id, b.bb);
        }
        for k in outgoing.len - 1 {
            let cmp = create_inst(OP_ICMP, T_I1, [ph, c_int(T_I32, k)]);
            insts[inst_of(cmp)].pred = 32;   // ICMP_EQ
            block_append_inst(guards[k], cmp);
            var nm: u8[>..] = [];
            nm.append(val_name(outgoing[k]));
            nm.append(".predicate");
            set_name(cmp, nm);
            preds[k] = cmp;
        }
    }
    // setupBranchForGuard
    let ng = guards.len;
    for k in ng - 1 { block_append_inst(guards[k], create_inst(OP_CONDBR, T_VOID, [preds[k], outgoing[k], guards[k + 1]])); }
    block_append_inst(guards[ng - 1], create_inst(OP_CONDBR, T_VOID, [preds[ng - 1], outgoing[ng - 1], outgoing[ng]]));
    for k in ng { cfh_reconnect_phis(outgoing[k], guards[k], first); }
    cfh_reconnect_phis(outgoing[outgoing.len - 1], guards[ng - 1], first);
    if use_dtu {
        for b in cfh_branches { ups.push(DTUpdate { kind: DT_INSERT, from: b.bb, to: first }); }
        for k in ng - 1 {
            ups.push(DTUpdate { kind: DT_INSERT, from: guards[k], to: outgoing[k] });
            ups.push(DTUpdate { kind: DT_INSERT, from: guards[k], to: guards[k + 1] });
        }
        ups.push(DTUpdate { kind: DT_INSERT, from: guards[ng - 1], to: outgoing[ng - 1] });
        ups.push(DTUpdate { kind: DT_INSERT, from: guards[ng - 1], to: outgoing[ng] });
        dtu_apply_updates(ups);
    }
    for d in deletion {
        if is_dead(d) { continue; }
        if vals[d].first_use < 0 && is_inst(d) { inst_erase_from_parent(d); }
    }
    return first, true;
}

// reconnectPhis(Out, GuardBlock, Incoming, FirstGuardBlock)
fn cfh_reconnect_phis(out: i32, gb: i32, first: i32) {
    var i = block_first(out);
    while i >= 0 && iop(i) == OP_PHI {
        let phi = i;
        let np = new_inst(OP_PHI, vals[phi].ty, cfh_branches.len);
        vals[np].nops = 0;
        inst_insert_before_head(np, block_first(first));
        var nm: u8[>..] = [];
        nm.append(val_name(phi));
        nm.append(".moved");
        set_name(np, nm);
        var all_undef = true;
        for b in cfh_branches {
            var v = c_poison(vals[phi].ty);
            if phi_block_index(phi, b.bb) >= 0 {
                v = phi_remove_incoming_block(phi, b.bb, false);
                if b.s0 >= 0 && b.s1 >= 0 && b.s0 == b.s1 && phi_block_index(phi, b.bb) >= 0 {
                    phi_remove_incoming_block(phi, b.bb, false);
                }
                if b.bb == out { v = np; }
                if !is_undef_or_poison_val(v) { all_undef = false; }
            }
            phi_add_incoming(np, v, b.bb);
        }
        var nv = np;
        if all_undef {
            inst_erase_from_parent(np);
            nv = c_poison(vals[phi].ty);
        }
        if nops(phi) == 0 {
            let nx = inst_next(phi);
            rauw(phi, nv);
            inst_erase_from_parent(phi);
            i = nx;
            continue;
        }
        phi_add_incoming(phi, nv, gb);
        i = inst_next(phi);
    }
}
// isa<UndefValue>(V): undef or poison
fn is_undef_or_poison_val(v: i32) -> bool { vals[v].kind == VK_UNDEF || vals[v].kind == VK_POISON }
