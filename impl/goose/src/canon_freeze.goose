// CanonicalizeFreezeInLoops (canon-freeze): moves freezes of induction variables to the preheader.
// Port of llvm/lib/Transforms/Utils/CanonicalizeFreezeInLoops.cpp (LLVM 23.1.5). The legacy pass runs in llc's
// loop pass manager in front of IVUsers and LSR (cg_pipeline.goose, lsr_impl.goose).
import std;
import ir;
import irutil;
import instinfo;
import poison;
import loopinfo;
import domtree;
import scev;
import scev_create;
import scev_update;
import scev_expander;
import indvars;

struct CFInfo { fi: i32, phi: i32, step: i32, sidx: i64 }

// canHandleInst
fn cf_can_handle_inst(i: i32) -> bool { let o = iop(i); o == OP_ADD || o == OP_SUB || o == OP_MUL }

// InsertFreezeAndForgetFromSCEV(U): U is operand k of user
fn cf_insert_freeze_and_forget(l: i32, user: i32, k: i64) {
    let ph = loop_preheader(l);
    let v = op(user, k);
    if is_guaranteed_not_to_be_undef_or_poison(v, user, 0) { return; }
    let fr = create_inst(OP_FREEZE, vals[v].ty, [v]);
    inst_insert_before(fr, block_terminator(ph));
    var nm: u8[>..] = [];
    nm.append(val_name(v));
    nm.append(".frozen");
    set_name(fr, nm);
    set_op(user, k, fr);
    sc_forget_value(user);
}

// CanonicalizeFreezeInLoopsImpl::run
fn canon_freeze_run(l: i32) -> bool {
    if !loop_is_simplify_form(l) { return false; }
    var cands: CFInfo[>..<] = [];   // SmallSetVector keyed by the freeze
    var p = block_first(loop_header(l));
    while p >= 0 && iop(p) == OP_PHI {
        let phi = p;
        p = inst_next(p);
        let ok, step = ivs_check_is_ind_phi(phi, l);
        if !ok { continue; }
        if step < 0 || !cf_can_handle_inst(step) { continue; }
        let sidx: i64 = if op(step, 0) == phi { 1 } else { 0 };
        let sv = op(step, sidx);
        if is_inst(sv) && loop_contains(l, inst_parent(sv)) { continue; }
        for w in 2 {
            let src = if w == 0 { phi } else { step };
            var u = vals[src].first_use;
            while u >= 0 {
                let us = uses[u].user;
                if iop(us) == OP_FREEZE {
                    var dup = false;
                    for c in cands { if c.fi == us { dup = true; break; } }
                    if !dup { cands.push(CFInfo { fi: us, phi: phi, step: step, sidx: sidx }); }
                }
                u = uses[u].next;
            }
        }
    }
    if cands.len == 0 { return false; }
    var done: i32[>..<] = [];
    for c in cands {
        if position(done, c.phi) >= 0 { continue; }
        done.push(c.phi);
        let st = c.step;
        if !is_guaranteed_not_to_be_undef_or_poison(st, st, 0) {
            drop_poison_generating_flags(st);
            sc_forget_value(st);
        }
        cf_insert_freeze_and_forget(l, st, c.sidx);
        // getOperandNumForIncomingValue(getIncomingValue(0) == StepI)
        let idx: i64 = if phi_value(c.phi, 0) == st { 1 } else { 0 };
        cf_insert_freeze_and_forget(l, c.phi, idx);
    }
    for c in cands {
        sc_forget_value(c.fi);
        rauw(c.fi, op(c.fi, 0));
        inst_erase_from_parent(c.fi);
    }
    return true;
}
