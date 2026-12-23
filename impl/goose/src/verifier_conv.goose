// The IR Verifier: convergence control tokens. Port of GenericConvergenceVerifier<SSAContext>
// (llvm/include/llvm/IR/GenericConvergenceVerifierImpl.h, llvm/lib/IR/ConvergenceVerifier.cpp): visit(BB),
// visit(I) during the instruction walk, verify(DT) after the function when it saw convergence tokens.
// The CycleInfo is computed fresh (and dropped again), like the verifier's local CycleInfo.
import std;
import ir;
import irutil;
import calls;
import gen_attrs;
import gen_iids;
import domtree;
import cycleinfo;
import misc_util;
import verifier;
import verifier_calls;

let VCONV_NONE: i64 = 0;
let VCONV_ENTRY: i64 = 1;
let VCONV_ANCHOR: i64 = 2;
let VCONV_LOOP: i64 = 3;
let VCK_NONE: i64 = 0;
let VCK_CONTROLLED: i64 = 1;
let VCK_UNCONTROLLED: i64 = 2;

var vcv_seen_first: bool = false;
var vcv_kind: i64 = 0;
// Tokens: user instruction -> defining instruction
var vcv_tok_user: i32[>..];
var vcv_tok_def: i32[>..];

fn vf_conv_reset_fn() { vcv_seen_first = false; vcv_kind = VCK_NONE; vcv_tok_user.clear(); vcv_tok_def.clear(); }
fn vf_conv_visit_block() { vcv_seen_first = false; }
fn vf_conv_saw_tokens() -> bool { vcv_kind == VCK_CONTROLLED }

fn vcv_is_call(v: i32) -> bool { v >= 0 && vals[v].kind == VK_INST && is_call_base_op(iop(v)) }
fn vcv_conv_op(v: i32) -> i64 {
    if !vcv_is_call(v) { return VCONV_NONE; }
    let id = vf_call_iid(v);
    if id == IID_experimental_convergence_anchor { return VCONV_ANCHOR; }
    if id == IID_experimental_convergence_entry { return VCONV_ENTRY; }
    if id == IID_experimental_convergence_loop { return VCONV_LOOP; }
    return VCONV_NONE;
}
// CallBase::isConvergent
fn vcv_is_convergent(v: i32) -> bool { vcv_is_call(v) && vf_fn_has_attr(v, AK_Convergent) }
// reportFailure: the message (Verifier::CheckFailed), then each printed value on its own line
fn vcv_fail(msg: const u8[:]) { vf_fail(msg); }

// findAndCheckConvergenceTokenUsed: the defining instruction or -1; *failed set when a check failed
fn vcv_find_token(iv: i32) -> i32, bool {
    if !vcv_is_call(iv) { return -1, false; }
    var count = 0;
    var bk: i64 = -1;
    for k in cb_nbundles(iv) { if sbytes(cb_bundle_tag(iv, k)) == "convergencectrl" { count++; if bk < 0 { bk = k; } } }
    if count > 1 { vcv_fail("The 'convergencectrl' bundle can occur at most once on a call"); vf_wv(iv); return -1, true; }
    if count == 0 { return -1, false; }
    let b = cb_bundle_begin(iv, bk);
    let n = cb_bundle_count(iv, bk);
    if !(n == 1 && ty_kind(vals[op(iv, b)].ty) == TK_TOKEN) { vcv_fail("The 'convergencectrl' bundle requires exactly one token use."); vf_wv(iv); return -1, true; }
    let tok = op(iv, b);
    let def = if vals[tok].kind == VK_INST { tok } else { -1 };
    if !(def >= 0 && vcv_conv_op(def) != VCONV_NONE) {
        vcv_fail("Convergence control tokens can only be produced by calls to the convergence control intrinsics.");
        vf_wv(tok); vf_wv(iv);
        return -1, true;
    }
    vcv_tok_user.push(iv); vcv_tok_def.push(def);
    return def, false;
}

// GenericConvergenceVerifier::visit(const Instruction &)
fn vf_conv_visit(iv: i32) {
    let cop = vcv_conv_op(iv);
    let def, failed = vcv_find_token(iv);
    let _ = failed;
    if cop == VCONV_ENTRY {
        let f = inst_func(iv);
        if !aset_has(alist_fn(globs[glob_of(f)].attrs), AK_Convergent) { vcv_fail("Entry intrinsic can occur only in a convergent function."); vf_wv(iv); return; }
        if inst_parent(iv) != func_entry(f) { vcv_fail("Entry intrinsic can occur only in the entry block."); vf_wv(iv); return; }
        if vcv_seen_first { vcv_fail("Entry intrinsic cannot be preceded by a convergent operation in the same basic block."); vf_wv(iv); return; }
    }
    if cop == VCONV_ENTRY || cop == VCONV_ANCHOR {
        if def >= 0 { vcv_fail("Entry or anchor intrinsic cannot have a convergencectrl token operand."); vf_wv(iv); return; }
    } else if cop == VCONV_LOOP {
        if def < 0 { vcv_fail("Loop intrinsic must have a convergencectrl token operand."); vf_wv(iv); return; }
        if vcv_seen_first { vcv_fail("Loop intrinsic cannot be preceded by a convergent operation in the same basic block."); vf_wv(iv); return; }
    }
    if vcv_is_convergent(iv) { vcv_seen_first = true; }
    if def >= 0 || cop != VCONV_NONE {
        if vcv_kind == VCK_UNCONTROLLED { vcv_fail("Cannot mix controlled and uncontrolled convergence in the same function."); vf_wv(iv); return; }
        vcv_kind = VCK_CONTROLLED;
    } else if vcv_is_convergent(iv) {
        if vcv_kind == VCK_CONTROLLED { vcv_fail("Cannot mix controlled and uncontrolled convergence in the same function."); vf_wv(iv); return; }
        vcv_kind = VCK_UNCONTROLLED;
    }
}

fn vcv_contains(xs: const i32[:], v: i32) -> bool { for x in xs { if x == v { return true; } } return false; }
fn vcv_token_of(iv: i32) -> i32 {
    for u, i in vcv_tok_user { if u == iv { return vcv_tok_def[i]; } }
    return -1;
}

// CI.print(Cycle): depth=N: entries(...) blocks
fn vcv_print_cycle(c: i32, fv: i32) {
    errs("depth=");
    errs_int(cycles[c].depth as i64);
    errs(": entries(");
    for e in cycles[c].entries.n {
        if e > 0 { errs(" "); }
        errs_block_label(crun_get(cycles[c].entries, e), fv);
    }
    errs(")");
    for j in cycles[c].blocks.n {
        let b = crun_get(cycles[c].blocks, j);
        if cycle_is_entry(c, b) { continue; }
        errs(" ");
        errs_block_label(b, fv);
    }
    errs("\n");
}

// cycle hearts: cycle -> user
var vcv_heart_cyc: i32[>..];
var vcv_heart_user: i32[>..];

// checkToken; returns false when a check failed (the lambda returns, verify goes on)
fn vcv_check_token(fv: i32, tok: i32, user: i32, live: i32[>..<]&) {
    if !dt_dominates_block(DT_DOM, inst_parent(tok), inst_parent(user)) {
        vcv_fail("Convergence control token must dominate all its uses."); vf_wv(tok); vf_wv(user); return;
    }
    var found = false;
    for x in live { if x == tok { found = true; } }
    if !found { vcv_fail("Convergence region is not well-nested."); vf_wv(tok); vf_wv(user); return; }
    while live[live.len - 1] != tok { live.resize(live.len - 1); }
    let bb = inst_parent(user);
    var c = ci_cycle_for(bb);
    if c < 0 { return; }
    let defbb = inst_parent(tok);
    if defbb == bb || cycle_contains(c, defbb) { return; }
    if vcv_conv_op(user) != VCONV_LOOP {
        vcv_fail("Convergence token used by an instruction other than llvm.experimental.convergence.loop in a cycle that does not contain the token's definition.");
        vf_wv(user); vcv_print_cycle(c, fv);
        return;
    }
    loop {
        let p = cycles[c].parent;
        if p < 0 || cycle_contains(p, defbb) { break; }
        c = p;
    }
    if !(cycle_is_reducible(c) && bb == cycle_header(c)) {
        vcv_fail("Cycle heart must dominate all blocks in the cycle.");
        vf_wv(user); vf_wv(bb); vcv_print_cycle(c, fv);
        return;
    }
    for x, i in vcv_heart_cyc {
        if x == c {
            vcv_fail("Two static convergence token uses in a cycle that does not contain either token's definition.");
            vf_wv(user); vf_wv(vcv_heart_user[i]); vcv_print_cycle(c, fv);
            return;
        }
    }
    vcv_heart_cyc.push(c); vcv_heart_user.push(user);
}

// verify(DT)
fn vf_conv_verify(fv: i32) {
    vcv_heart_cyc.clear(); vcv_heart_user.clear();
    ci_grow();
    ci_compute(fv);
    // LiveTokenMap: block -> token list (pool runs)
    var lt_block: i32[>..<] = [];
    var lt_list_at: i64[>..<] = [];
    var lt_list_n: i64[>..<] = [];
    var lt_pool: i32[>..<] = [];
    var rpo: i32[>..<] = [];
    mu_rpo(fv, rpo);
    var live: i32[>..<] = [];
    for bb in rpo {
        live.clear();
        for x, i in lt_block {
            if x == bb {
                for j in lt_list_n[i] { live.push(lt_pool[lt_list_at[i] + j]); }
                lt_block[i] = -1;
            }
        }
        var iv = block_first(bb);
        while iv >= 0 {
            let tok = vcv_token_of(iv);
            if tok >= 0 { vcv_check_token(fv, tok, iv, live); }
            if vcv_conv_op(iv) != VCONV_NONE { live.push(iv); }
            iv = inst_next(iv);
        }
        let t = block_terminator(bb);
        if t < 0 { continue; }
        for k in term_nsucc(t) {
            let succ = term_succ(t, k);
            var idx: i64 = -1;
            for x, i in lt_block { if x == succ { idx = i as i64; } }
            // try_emplace: an entry that was moved out of the map (lt_block = -1) counts as erased
            if idx < 0 {
                lt_block.push(succ);
                lt_list_at.push(lt_pool.len);
                var n: i64 = 0;
                for tk in live {
                    if !dt_dominates_block(DT_DOM, inst_parent(tk), succ) { break; }
                    lt_pool.push(tk);
                    n++;
                }
                lt_list_n.push(n);
            } else {
                // the intersection with the live tokens: llvm::partition = std::partition (libstdc++'s
                // bidirectional version: swaps from both ends, not stable), then erase the tail
                let at = lt_list_at[idx];
                var first: i64 = 0;
                var last: i64 = lt_list_n[idx];
                loop {
                    var done = false;
                    loop {
                        if first == last { done = true; break; }
                        if vcv_contains(live, lt_pool[at + first]) { first++; } else { break; }
                    }
                    if done { break; }
                    last--;
                    loop {
                        if first == last { done = true; break; }
                        if !vcv_contains(live, lt_pool[at + last]) { last--; } else { break; }
                    }
                    if done { break; }
                    let tmp = lt_pool[at + first];
                    lt_pool[at + first] = lt_pool[at + last];
                    lt_pool[at + last] = tmp;
                    first++;
                }
                lt_list_n[idx] = first;
            }
        }
    }
    ci_invalidate(fv);
}
