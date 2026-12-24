// LoopStrengthReduce, part 6: rewriting and the pass. Port of llvm/lib/Transforms/Scalar/LoopStrengthReduce.cpp
// (LSRInstance::GenerateIVChain, HoistInsertPosition, AdjustInsertPositionForExpand, Expand, RewriteForPHI,
// Rewrite, getFixupInsertPos, ImplementSolution, the LSRInstance constructor, ReduceLoopStrength and
// LoopStrengthReduce::runOnLoop) and of llvm/lib/Analysis/LoopPass.cpp (LPPassManager's loop queue: the legacy
// loop pass manager llc runs canon-freeze, iv-users and loop-reduce in).
// X86: no indexed loads/stores (getFixupInsertPos always answers IVIncInsertPos), no hardware loops, AMK_None.
// Debug value salvaging is lsr_dvi.goose.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import apint;
import pm;
import analyses;
import domtree;
import loopinfo;
import loopsimplify;
import breakcrit;
import lcssa;
import vt;
import wvh;
import dinfo;
import scev;
import scev_create;
import scev_eval;
import scev_update;
import scev_expander;
import ivusers;
import simplify_indvar;
import indvars;
import tti;
import sroa;
import canon_freeze;
import lsr;
import lsr_collect;
import lsr_chain;
import lsr_gen;
import lsr_solve;
import lsr_debug;
import lsr_dvi;

var lsr_preserve_lcssa: bool = false;   // ReduceLoopStrength's PreserveLCSSA: false in llc, true in the new PM
var lsr_dead: i32[>..<];           // DeadInsts (WeakTrackingVH handles)
var lsr_nonlcssa: i32[>..<];       // InsertedNonLCSSAInsts (a SetVector)
fn lsr_dead_push(v: i32) { lsr_dead.push(wvh_new(v, WVH_WEAK_TRACKING)); }

// CastInst::getCastOpcode(V, false, DestTy, false)
fn lsr_cast_opcode(v: i32, dt: i32) -> i64 {
    let st = vals[v].ty as i32;
    if st == dt { return OP_BITCAST; }
    let sp = ty_kind(st) == TK_PTR;
    let dp = ty_kind(dt) == TK_PTR;
    if ty_is_int(st) && ty_is_int(dt) {
        if ty_bits(dt) < ty_bits(st) { return OP_TRUNC; }
        if ty_bits(dt) > ty_bits(st) { return OP_ZEXT; }
        return OP_BITCAST;
    }
    if ty_is_int(st) && dp { return OP_INTTOPTR; }
    if sp && ty_is_int(dt) { return OP_PTRTOINT; }
    if sp && dp { return OP_ADDRSPACECAST; }
    lsr_np("a cast between these types (CastInst::getCastOpcode)");
    return OP_BITCAST;
}
// CastInst::Create(getCastOpcode(V, false, Ty, false), V, Ty, "tmp", Before)
fn lsr_cast_before(v: i32, t: i32, before: i32) -> i32 {
    let c = create_inst(lsr_cast_opcode(v, t), t, [v]);
    inst_insert_before(c, before);
    set_name(c, "tmp");
    return c;
}
// Instruction::replaceUsesOfWith(From, To)
fn lsr_replace_uses_of_with(i: i32, from: i32, to: i32) {
    // "if (From == To) return": setting an operand to the value it has would move the use to the head of the use
    // list (Use::set), which later passes see (CGP's optimizeExtUses walks a value's uses in that order)
    if from == to { return; }
    for k in nops(i) { if op(i, k) == from { set_op(i, k, to); } }
}
// DominatorTree::dominates(Def, const Use &U)
fn lsr_dom_use(def: i32, u: i32) -> bool {
    if !is_inst(def) { return true; }
    let user = uses[u].user;
    var ubb = inst_parent(user);
    if iop(user) == OP_PHI { ubb = use_aux[u]; }
    if !dt_has_node(DT_DOM, ubb) { return true; }
    let dbb = inst_parent(def);
    if !dt_has_node(DT_DOM, dbb) { return false; }
    if iop(def) == OP_INVOKE || iop(def) == OP_CALLBR { lsr_np("an invoke result as the IV increment position"); }
    if dbb != ubb { return dt_dominates_block(DT_DOM, dbb, ubb); }
    if iop(user) == OP_PHI { return true; }
    return comes_before_lsr(def, user);
}
// denormalizeForPostIncUse(S, LF.PostIncLoops, SE)
fn lsr_denorm(s: i32, fx: LFX) -> i32 {
    sc_norm_loops.clear();
    for q in fx.npil { sc_norm_loops.push(lsr_pil[fx.pil + q]); }
    let r = sc_denormalize_for_post_inc_use(s);
    sc_norm_loops.clear();
    return r;
}
fn lsr_pil_has(fx: LFX, l: i32) -> bool {
    for q in fx.npil { if lsr_pil[fx.pil + q] == l { return true; } }
    return false;
}
// SE.getAddExpr(Ops)
fn lsr_add_list(xs: const i32[:]) -> i32 {
    let b = ss.len;
    for x in xs { ss.push(x); }
    return sc_add_n(b, SF_ANY, 0);
}

// ---------------------------------------------------------------------------------------------
// GenerateIVChain

fn lsr_generate_iv_chain(c: i64) {
    let head = lsr_chain_inc(c, 0);
    let hu = head.user;
    let ope = nops(hu);
    var k = lsr_find_iv_operand(hu, 0);
    var ivsrc: i32 = -1;
    while k != ope {
        ivsrc = lsr_wide_operand(op(hu, k));
        if sc_get_scev(op(hu, k)) == head.inc || sc_get_scev(ivsrc) == head.inc { break; }
        k = lsr_find_iv_operand(hu, k + 1);
    }
    if k == ope { return; }
    let ivty = vals[ivsrc].ty as i32;
    let intty = sc_effective_ty(ivty);
    var leftover: i32 = -1;
    var accum = sc_get_zero(intty);
    var bases_s: i32[>..<] = [];
    var bases_v: i32[>..<] = [];
    bases_s.push(accum);
    bases_v.push(ivsrc);
    let latch = loop_latch(lsr_l);
    // `for (const IVInc &Inc : Chain)`: IVChain's iterators skip the head
    for j in 1..lsr_chains[c].n as i64 {
        let inc = lsr_chain_inc(c, j);
        var ip = inc.user;
        if iop(ip) == OP_PHI { ip = block_terminator(latch); }
        var ivoper = ivsrc;
        if !sc_is_zero(inc.inc) {
            let ie = sc_get_noop_or_sign_extend(inc.inc, intty);
            accum = sc_add(accum, ie);
            leftover = if leftover >= 0 { sc_add(leftover, ie) } else { ie };
        }
        var found = false;
        var b = bases_s.len - 1;
        while b >= 0 {
            let rem = sc_minus(accum, bases_s[b]);
            if lsr_can_fold_iv_inc_expr(rem, inc.user, inc.oper) {
                if !sc_is_zero(rem) {
                    sx_clear_post_inc();
                    let incv = sx_expand_code_for_at(rem, intty, ip);
                    let e = sc_add(sc_get_unknown(bases_v[b]), sc_get_unknown(incv));
                    ivoper = sx_expand_code_for_at(e, ivty, ip);
                } else {
                    ivoper = bases_v[b];
                }
                found = true;
                break;
            }
            b--;
        }
        if !found && leftover >= 0 && !sc_is_zero(leftover) {
            sx_clear_post_inc();
            let incv = sx_expand_code_for_at(leftover, intty, ip);
            let e = sc_add(sc_get_unknown(ivsrc), sc_get_unknown(incv));
            ivoper = sx_expand_code_for_at(e, ivty, ip);
            if !lsr_can_fold_iv_inc_expr(leftover, inc.user, inc.oper) {
                bases_s.push(accum);
                bases_v.push(ivoper);
                ivsrc = ivoper;
                leftover = -1;
            }
        }
        let operty = vals[inc.oper].ty as i32;
        if ivty != operty {
            if sc_type_bits(ivty) < sc_type_bits(operty) { fatal("loop-reduce: cannot extend a chained IV"); }
            // IRBuilder<> Builder(InsertPt); Builder.CreateTruncOrBitCast(IVOper, OperTy, "lsr.chain")
            irb_set_before(ip);
            irb_set_prefix("");
            let o = if ty_bits(ty_scalar(vals[ivoper].ty as i32)) == ty_bits(ty_scalar(operty)) { OP_BITCAST } else { OP_TRUNC };
            ivoper = irb_cast(o, ivoper, operty, "lsr.chain", true);
        }
        lsr_replace_uses_of_with(inc.user, inc.oper, ivoper);
        if is_inst(inc.oper) { lsr_dead_push(inc.oper); }
    }
    if iop(lsr_chain_tail_user(c)) == OP_PHI {
        var p = block_first(loop_header(lsr_l));
        while p >= 0 && iop(p) == OP_PHI {
            let phi = p;
            p = inst_next(p);
            if vals[phi].ty != vals[ivsrc].ty { continue; }
            let post = phi_value_for_block_lsr(phi, latch);
            if post < 0 || !is_inst(post) || sc_get_scev(post) != sc_get_scev(ivsrc) { continue; }
            if ivty != vals[post].ty as i32 { lsr_np("a pointer-typed chained IV phi (CreatePointerCast)"); }
            lsr_replace_uses_of_with(phi, post, ivsrc);
            lsr_dead_push(post);
        }
    }
}

// ---------------------------------------------------------------------------------------------
// Expansion

// HoistInsertPosition(IP, Inputs)
fn lsr_hoist_insert_position(ip0: i32, inputs: const i32[:]) -> i32 {
    var ip = ip0;
    var tentative = ip0;
    loop {
        var all_dom = true;
        var better: i32 = -1;
        if iop(tentative) == OP_CATCHSWITCH { return ip; }
        for inst in inputs {
            if inst == tentative || !dt_value_dominates_inst(inst, tentative) { all_dom = false; break; }
            if inst_parent(tentative) == inst_parent(inst) && (better < 0 || !dt_value_dominates_inst(inst, better)) {
                better = inst_next(inst);
            }
        }
        if !all_dom { break; }
        ip = if better >= 0 { better } else { tentative };
        let iploop = li_loop_for(inst_parent(ip));
        let ipd = if iploop >= 0 { loop_depth(iploop) } else { 0 };
        var rung = inst_parent(ip);
        if !dt_has_node(DT_DOM, rung) { return ip; }
        var idom: i32 = -1;
        loop {
            rung = dt_idom(DT_DOM, rung);
            if rung < 0 { return ip; }
            idom = rung;
            let idl = li_loop_for(idom);
            let idd = if idl >= 0 { loop_depth(idl) } else { 0 };
            if idd <= ipd && (idd != ipd || idl == iploop) { break; }
        }
        tentative = block_terminator(idom);
    }
    return ip;
}

// AdjustInsertPositionForExpand(LowestIP, LF, LU)
fn lsr_adjust_insert_position_for_expand(lowest: i32, fxid: i32, u: i64) -> i32 {
    let fx = lsr_fx[fxid];
    var inputs: i32[>..<] = [];
    if is_inst(fx.oper) { inputs.push(fx.oper); }
    if lsr_uses[u].kind == LU_ICMPZERO {
        let o1 = op(fx.user, 1);
        if is_inst(o1) { inputs.push(o1); }
    }
    if lsr_pil_has(fx, lsr_l) {
        if lfx_is_use_fully_outside_loop(fx, lsr_l) { inputs.push(block_terminator(loop_latch(lsr_l))); }
        else { inputs.push(lsr_iv_inc_pos); }
    }
    for q in fx.npil {
        let pil = lsr_pil[fx.pil + q];
        if pil == lsr_l { continue; }
        var exiting: i32[>..<] = [];
        loop_exiting_blocks(pil, exiting);
        if exiting.len > 0 {
            var bb = exiting[0];
            for e in 1..exiting.len { bb = dt_find_ncd(DT_DOM, bb, exiting[e]); }
            inputs.push(block_terminator(bb));
        }
    }
    if iop(lowest) == OP_PHI || inst_is_eh_pad(lowest) { fatal("loop-reduce: Insertion point must be a normal instruction"); }
    var ip = lsr_hoist_insert_position(lowest, inputs);
    while iop(ip) == OP_PHI { ip = inst_next(ip); }
    while inst_is_eh_pad(ip) { ip = inst_next(ip); }
    while sx_is_inserted(ip) && ip != lowest { ip = inst_next(ip); }
    return ip;
}

// Expand(LU, LF, F, IP, DeadInsts)
var lsr_xpil: i32[>..<];
fn lsr_expand(u: i64, fxid: i32, f: LF, ip0: i32) -> i32 {
    let fx = lsr_fx[fxid];
    if lsr_uses[u].rigid { return fx.oper; }
    let ip = lsr_adjust_insert_position_for_expand(ip0, fxid, u);
    sx_set_insert_point(ip);
    lsr_xpil.clear();
    for q in fx.npil { lsr_xpil.push(lsr_pil[fx.pil + q]); }
    sx_set_post_inc(lsr_xpil);
    var opty = vals[fx.oper].ty as i32;
    var ty = lf_type(f);
    if ty < 0 { ty = opty; } else if sc_effective_ty(ty) == sc_effective_ty(opty) { ty = opty; }
    let intty = sc_effective_ty(ty);
    let kind = lsr_uses[u].kind;
    if kind == LU_ICMPZERO && ty_kind(opty) == TK_PTR {
        opty = intty;
        ty = intty;
    }
    var xops: i32[>..<] = [];
    for k in f.n {
        let r = lsr_denorm(lf_reg(f, k), fx);
        xops.push(sc_get_unknown(sx_expand_code_for(r, -1)));
    }
    var icmp_scaled: i32 = -1;
    if f.scale != 0 {
        var sc_s = lsr_denorm(f.sreg, fx);
        if kind == LU_ICMPZERO {
            if f.scale == 1 {
                xops.push(sc_get_unknown(sx_expand_code_for(sc_s, -1)));
            } else {
                if f.scale != -1 { fatal("loop-reduce: The only scale supported by ICmpZero uses is -1!"); }
                icmp_scaled = sx_expand_code_for(sc_s, -1);
            }
        } else {
            if xops.len > 0 && kind == LU_ADDRESS && lsr_am_folded_lu(u, f) {
                let full = sx_expand_code_for(lsr_add_list(xops), -1);
                xops.clear();
                xops.push(sc_get_unknown(full));
            }
            sc_s = sc_get_unknown(sx_expand_code_for(sc_s, -1));
            if f.scale != 1 { sc_s = sc_mul(sc_s, lsr_cst(sc_ty(sc_s), f.scale, false)); }
            xops.push(sc_s);
        }
    }
    if f.gv >= 0 {
        if xops.len > 0 {
            let full = sx_expand_code_for(lsr_add_list(xops), intty);
            xops.clear();
            xops.push(sc_get_unknown(full));
        }
        xops.push(sc_get_unknown(f.gv));
    }
    if xops.len > 0 {
        let full = sx_expand_code_for(lsr_add_list(xops), ty);
        xops.clear();
        xops.push(sc_get_unknown(full));
    }
    // Immediate::addUnsigned
    let off = ((f.boff as! u64) + (fx.off as! u64)) as! i64;
    if off != 0 {
        if kind == LU_ICMPZERO {
            if icmp_scaled < 0 {
                icmp_scaled = c_int(intty, ((0 as u64) - (off as! u64)) as! i64);
            } else {
                xops.push(sc_get_unknown(icmp_scaled));
                icmp_scaled = c_int(intty, off);
            }
        } else {
            // Immediate::getUnknownSCEV: a SCEVUnknown of the ConstantInt, not a SCEVConstant
            xops.push(sc_get_unknown(c_int(intty, off)));
        }
    }
    if f.unf != 0 { xops.push(sc_get_unknown(c_int(intty, f.unf))); }
    let fulls = if xops.len == 0 { lsr_cst(intty, 0, false) } else { lsr_add_list(xops) };
    let fullv = sx_expand_code_for(fulls, ty);
    sx_clear_post_inc();
    if kind == LU_ICMPZERO {
        let ci = lsr_fx[fxid].user;
        let o1 = op(ci, 1);
        if is_inst(o1) { lsr_dead_push(o1); }
        if f.gv >= 0 { fatal("loop-reduce: ICmp does not support folding a global value and a scale at the same time!"); }
        if f.scale == -1 {
            if vals[icmp_scaled].ty as i32 != opty { icmp_scaled = lsr_cast_before(icmp_scaled, opty, ci); }
            set_op(ci, 1, icmp_scaled);
        } else {
            let c = c_int(sc_effective_ty(opty), ((0 as u64) - (off as! u64)) as! i64);
            if vals[c].ty as i32 != opty { lsr_np("an ICmpZero constant of a different type than the operand"); }
            set_op(ci, 1, c);
        }
    }
    return fullv;
}

// RewriteForPHI(PN, LU, LF, F, DeadInsts)
fn lsr_rewrite_for_phi(pn: i32, u: i64, fxid: i32, f: LF) {
    let oper = lsr_fx[fxid].oper;
    var ins_bb: i32[>..<] = [];
    var ins_v: i32[>..<] = [];
    var e = nops(pn);
    var i: i64 = 0;
    while i != e {
        if phi_value(pn, i) == oper {
            var need_update = false;
            var bb = phi_block(pn, i);
            let t = block_terminator(bb);
            if e != 1 && term_nsucc(t) > 1 && iop(t) != OP_INDIRECTBR && iop(t) != OP_CATCHSWITCH {
                let parent = inst_parent(pn);
                let pnl = li_loop_for(parent);
                if pnl < 0 || parent != loop_header(pnl) {
                    var nbb: i32 = -1;
                    let fnp = first_non_phi(parent);
                    if !(fnp >= 0 && iop(fnp) == OP_LANDINGPAD) {
                        var o = ces_opts(true, true, false);
                        o.merge_identical = true;
                        o.keep_one_input_phis = true;
                        if lsr_preserve_lcssa { o.preserve_lcssa = true; }
                        var k: i64 = 0;
                        while term_succ(t, k) != parent { k++; }
                        nbb = split_critical_edge(t, k, o, "");
                    } else {
                        // SplitLandingPadPredecessors(Parent, BB, "", "", NewBBs, &DTU (eager), &LI)
                        nbb = split_landing_pad_predecessors(parent, [bb], "", "", true, true, false);
                    }
                    if nbb >= 0 {
                        if loop_contains(lsr_l, bb) && !loop_contains(lsr_l, parent) { block_move_before(nbb, parent); }
                        e = nops(pn);
                        bb = nbb;
                        i = phi_block_index(pn, bb);
                        need_update = true;
                    }
                }
            }
            let pos = position(ins_bb, bb);
            if pos >= 0 {
                set_op(pn, i, ins_v[pos]);
            } else {
                ins_bb.push(bb);
                ins_v.push(-1);
                let slot = ins_v.len - 1;
                var fullv = lsr_expand(u, fxid, f, block_terminator(bb));
                let opty = vals[oper].ty as i32;
                if vals[fullv].ty as i32 != opty { fullv = lsr_cast_before(fullv, opty, block_terminator(bb)); }
                if is_inst(fullv) && loop_contains(lsr_l, inst_parent(fullv)) && !loop_contains(lsr_l, bb) {
                    if position(lsr_nonlcssa, fullv) < 0 { lsr_nonlcssa.push(fullv); }
                }
                set_op(pn, i, fullv);
                ins_v[slot] = fullv;
            }
            if need_update {
                for lu in lsr_uses.len {
                    for q in lu_nfx(lu) {
                        let fi = lu_fxi(lu, q);
                        if lsr_fx[fi].user != pn { continue; }
                        let fo = lsr_fx[fi].oper;
                        var found = false;
                        for z in nops(pn) { if phi_value(pn, z) == fo { found = true; break; } }
                        if found { continue; }
                        for z in nops(pn) {
                            var np = block_first(phi_block(pn, z));
                            while np >= 0 && iop(np) == OP_PHI {
                                for y in nops(np) { if phi_value(np, y) == fo { lsr_fx[fi].user = np; } }
                                np = inst_next(np);
                            }
                        }
                    }
                }
            }
        }
        i++;
    }
}

// Rewrite(LU, LF, F, DeadInsts)
fn lsr_rewrite(u: i64, fxid: i32, f: LF) {
    let fx = lsr_fx[fxid];
    if iop(fx.user) == OP_PHI {
        lsr_rewrite_for_phi(fx.user, u, fxid, f);
    } else {
        var fullv = lsr_expand(u, fxid, f, fx.user);
        let opty = vals[fx.oper].ty as i32;
        let user = lsr_fx[fxid].user;
        if vals[fullv].ty as i32 != opty && !(lsr_uses[u].kind == LU_ICMPZERO && ty_kind(opty) == TK_PTR) {
            fullv = lsr_cast_before(fullv, opty, user);
        }
        if lsr_uses[u].kind == LU_ICMPZERO { set_op(user, 0, fullv); }
        else { lsr_replace_uses_of_with(user, fx.oper, fullv); }
    }
    if is_inst(fx.oper) { lsr_dead_push(fx.oper); }
}

// RecursivelyDeleteTriviallyDeadInstructionsPermissive(DeadInsts, TLI, MSSAU)
fn lsr_rdtdi_permissive(hs: i32[>..<]&) -> bool {
    var wl: i32[>..<] = [];
    for h in hs {
        let v = wvh_get(h);
        if v < 0 || !is_inst(v) || !is_instruction_trivially_dead(v) { continue; }
        wl.push(v);
    }
    hs.clear();
    if wl.len == 0 { return false; }
    ivs_mssau = false;
    ivs_delete_dead_worklist(wl);
    return true;
}

// ImplementSolution(Solution)
var lsr_scev_ivs: i32[>..<];   // ScalarEvolutionIVs (values; only DVI salvaging reads them)
fn lsr_implement_solution() {
    for c in lsr_chains.len {
        let t = lsr_chain_tail_user(c);
        if iop(t) == OP_PHI { sx_set_chained_phi(t); }
    }
    for u in lsr_uses.len {
        for k in lu_nfx(u) {
            let fxid = lu_fxi(u, k);
            // getFixupInsertPos: X86 has no post-indexed loads or stores
            sx_set_iv_inc_insert_pos(lsr_l, lsr_iv_inc_pos);
            lsr_rewrite(u, fxid, lsr_sol[u]);
            lsr_changed = true;
        }
    }
    if lsr_nonlcssa.len > 0 {
        var wl: i32[>..<] = [];
        for x in lsr_nonlcssa { wl.push(x); }
        lsr_nonlcssa.clear();
        let save = lcssa_se;
        lcssa_se = true;
        form_lcssa_for_instructions(wl);
        lcssa_se = save;
    }
    for c in lsr_chains.len {
        lsr_generate_iv_chain(c);
        lsr_changed = true;
    }
    var ivs: i32[>..<] = [];
    sx_inserted_ivs_get(ivs);
    lsr_scev_ivs.clear();
    for v in ivs { if v >= 0 && !is_dead(v) { lsr_scev_ivs.push(v); } }
    sx_clear();
    if lsr_rdtdi_permissive(lsr_dead) { lsr_changed = true; }
    // move simple IV increments in front of IVIncInsertPos
    var p = block_first(loop_header(lsr_l));
    while p >= 0 && iop(p) == OP_PHI {
        let pn = p;
        p = inst_next(p);
        if !match_simple_recurrence(pn) { continue; }
        let bo = rec_bo;
        let step = rec_step;
        let o = iop(bo);
        if o == OP_SUB { if op(bo, 0) != pn { continue; } }
        else if o != OP_ADD { continue; }
        if !is_constant(step) { continue; }
        if inst_parent(bo) == inst_parent(lsr_iv_inc_pos) { continue; }
        var all = true;
        var u = vals[bo].first_use;
        while u >= 0 { if !lsr_dom_use(lsr_iv_inc_pos, u) { all = false; break; } u = uses[u].next; }
        if !all { continue; }
        inst_move_before(bo, lsr_iv_inc_pos);
        lsr_changed = true;
    }
}

// ---------------------------------------------------------------------------------------------
// LSRInstance and ReduceLoopStrength

fn lsr_reset(l: i32) {
    lsr_l = l;
    lsr_changed = false;
    lsr_hwloop = false;   // X86: isHardwareLoopProfitable is false
    lsr_iv_inc_pos = -1;
    lsr_uses.clear();
    lsr_next_uid = 0;
    lsr_fx.clear();
    lsr_fxi.clear();
    lsr_fp.clear();
    lsr_ur.clear();
    hm_clear(lsr_ureg);
    hm_clear(lsr_uniq);
    lsr_uq.clear();
    lsr_uqr.clear();
    lsr_rp.clear();
    lsr_pil.clear();
    ru_clear();
    lsr_factors.clear();
    lsr_types.clear();
    hm_clear(lsr_usemap);
    lsr_ivinc.clear();
    lsr_chains.clear();
    hm_clear(lsr_far);
    hm_clear(lsr_near);
    lsr_near_list.clear();
    lsr_far_list.clear();
    hm_clear(lsr_ivinc_set);
    lsr_ws.clear();
    lsr_sol.clear();
    lsr_sv.clear();
    lsr_dead.clear();
    lsr_nonlcssa.clear();
    lsr_scev_ivs.clear();
}

fn lsr_iu_count() -> i64 { var n: i64 = 0; for k in iu_uses.len { if lsr_iu_live(k) { n++; } } return n; }

// the LSRInstance constructor
fn lsr_instance_body(l: i32) {
    if !loop_is_simplify_form(l) { return; }
    if lsr_iu_count() == 0 { return; }
    if lsr_dbg_on { errs("\nLSR on loop "); errs_operand(loop_header(l), sc_fv, false); errs(":\n"); lsr_dbg_flush(); }
    var nusers: i64 = 0;
    for k in iu_uses.len {
        if !lsr_iu_live(k) { continue; }
        nusers++;
        if nusers > 200 { return; }   // MaxIVUsers
        let user = iu_uses[k].user;
        if iop(user) == OP_PHI {
            let fnp = first_non_phi(inst_parent(user));
            if fnp >= 0 && (iop(fnp) == OP_CATCHPAD || iop(fnp) == OP_CLEANUPPAD || iop(fnp) == OP_CATCHSWITCH) {
                lsr_np("IV users in funclet blocks");
            }
        }
    }
    sx_disable_canonical_mode();
    sx_enable_lsr_mode();
    lsr_optimize_shadow_iv();
    lsr_optimize_loop_term_cond();
    if lsr_iu_count() == 0 { return; }
    if !loop_is_innermost(l) { return; }
    // TTI.isNumRegsMajorCostOfLSR() (true on X86)
    lsr_collect_chains();
    lsr_collect_interesting_types_and_factors();
    lsr_collect_fixups_and_initial_formulae();
    lsr_collect_loop_invariant_fixups_and_formulae();
    lsr_dbg_uses("LSR is examining the following uses:");
    if lsr_uses.len == 0 { return; }
    lsr_generate_all_reuse_formulae();
    lsr_dbg_uses("\nAfter generating reuse formulae:");
    lsr_filter_out_undesirable_dedicated_registers();
    lsr_dbg_uses("\nAfter filtering out undesirable candidates:");
    lsr_narrow_search_space_using_heuristics();
    lsr_solve();
    lsr_dbg_solution();
    lsr_factors.clear();
    lsr_types.clear();
    ru_clear();
    if lsr_sol.len == 0 { return; }
    lsr_implement_solution();
}

// Loop::isRecursivelyLCSSAForm(DT, LI)
fn lsr_is_recursively_lcssa(l: i32) -> bool {
    for k in loop_nblocks(l) {
        let bb = loop_block(l, k);
        let bl = li_loop_for(bb);
        var i = block_first(bb);
        while i >= 0 {
            var u = vals[i].first_use;
            while u >= 0 {
                let us = uses[u].user;
                var ubb = inst_parent(us);
                if iop(us) == OP_PHI { ubb = use_aux[u]; }
                if ubb != bb && !loop_contains(bl, ubb) && dt_has_node(DT_DOM, ubb) { return false; }
                u = uses[u].next;
            }
            i = inst_next(i);
        }
    }
    return true;
}


// ReduceLoopStrength(L, IU, SE, DT, LI, TTI, AC, TLI, MSSA, PreserveLCSSA = false)
fn lsr_reduce_loop_strength(l: i32) -> bool {
    let hmark = wvh_mark();
    lsr_reset(l);
    // DbgGatherSalvagableDVI (its getSCEV calls come first, as in LLVM)
    dvi_gather(l);
    sx_begin("lsr", lsr_preserve_lcssa);
    lsr_instance_body(l);
    var changed = lsr_changed;
    sx_end();
    if ivs_delete_dead_phis(loop_header(l)) { changed = true; }
    // EnablePhiElim (-enable-lsr-phielim, default true)
    if flag_bool("enable-lsr-phielim", true) && loop_is_simplify_form(l) {
        sx_begin("lsr", false);
        lsr_dead.clear();
        let nfolded = sx_replace_congruent_ivs(l, lsr_dead, true);
        sx_clear();
        if nfolded > 0 {
            changed = true;
            lsr_rdtdi_permissive(lsr_dead);
            ivs_delete_dead_phis(loop_header(l));
        }
        lsr_dead.clear();
        sx_end();
    }
    if lsr_is_recursively_lcssa(l) && loop_exit_block(l) >= 0 {
        sx_begin("lsr", true);
        iv_dead.clear();
        let n = rewrite_loop_exit_values(l, REPL_UNUSED_IV);
        sx_clear();
        if n > 0 {
            changed = true;
            lsr_dead.clear();
            for h in iv_dead { lsr_dead.push(h); }
            lsr_rdtdi_permissive(lsr_dead);
            ivs_delete_dead_phis(loop_header(l));
        }
        iv_dead.clear();
        lsr_dead.clear();
        sx_end();
    }
    if lsr_dvis.len > 0 {
        let fv = block_func(loop_header(l));
        for k in li_ntop(fv) {
            let iv = dvi_get_induction_variable(li_top(fv, k), lsr_scev_ivs);
            if iv >= 0 { dvi_rewrite_salvageable(iv); }
        }
        lsr_dvis.clear();
    }
    wvh_release(hmark);
    return changed;
}

// LPPassManager::runOnFunction for { canon-freeze, iv-users, loop-reduce }: the loop queue is filled with
// reverse(top-level loops), each followed by reverse(its subloops) recursively, and popped from the back.
fn lsr_add_loop_into_queue(l: i32, q: i32[>..<]&) {
    q.push(l);
    lsr_add_subloops(l, q);
}
recursive fn lsr_add_subloops(l: i32, q: i32[>..<]&) {
    var k = loop_nsubs(l) - 1;
    while k >= 0 {
        let s = loop_sub(l, k);
        q.push(s);
        lsr_add_subloops(s, q);
        k--;
    }
}
// mode: 0 = canon-freeze, iv-users and loop-reduce per loop; 1 = canon-freeze only; 2 = without canon-freeze
fn lsr_run(fv: i32, mode: i64) -> u32 {
    lsr_dbg_init();
    li_get(fv);
    if li_ntop(fv) == 0 { return PA_ALL; }
    scev_get(fv);
    var q: i32[>..<] = [];
    var k = li_ntop(fv) - 1;
    while k >= 0 { lsr_add_loop_into_queue(li_top(fv, k), q); k--; }
    var changed = false;
    while q.len > 0 {
        let l = q[q.len - 1];
        // CanonicalizeFreezeInLoops
        if mode != 2 && canon_freeze_run(l) { changed = true; }
        if mode != 1 {
            // IVUsersWrapperPass
            iu_build(l);
            // LoopStrengthReduce
            if lsr_reduce_loop_strength(l) { changed = true; }
        }
        q.pop();
    }
    iu_uses.clear();
    if !changed { return PA_ALL; }
    return PA_NONE;
}

// LoopStrengthReducePass::run(L, AM, AR, U) (opt -passes=loop-reduce): PreserveLCSSA = true; the preserved set is
// getLoopPassPreservedAnalyses()
fn lsr_loop_pass_run(l: i32) -> u32 {
    let fv = block_func(loop_header(l));
    lsr_dbg_init();
    scev_get(fv);
    iu_build(l);
    lsr_preserve_lcssa = true;
    let changed = lsr_reduce_loop_strength(l);
    lsr_preserve_lcssa = false;
    iu_uses.clear();
    if !changed { return PA_ALL; }
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV);
}
// CanonicalizeFreezeInLoopsPass::run
fn canon_freeze_loop_pass_run(l: i32) -> u32 {
    scev_get(block_func(loop_header(l)));
    if !canon_freeze_run(l) { return PA_ALL; }
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV);
}
