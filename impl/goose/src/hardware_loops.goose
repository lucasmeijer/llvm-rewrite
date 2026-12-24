// HardwareLoops: port of llvm/lib/CodeGen/HardwareLoops.cpp (HardwareLoopsPass::run, HardwareLoopsImpl::run,
// TryConvertLoop (both), HardwareLoop::Create, CanGenerateTest, InitLoopCount, InsertIterationSetup, InsertLoopDec,
// InsertLoopRegDec, InsertPHICounter, UpdateBranch), with HardwareLoopInfo::canAnalyze / isHardwareLoopCandidate
// (llvm/lib/Analysis/TargetTransformInfo.cpp) and parseHardwareLoopOptions (llvm/lib/Passes/PassBuilder.cpp).
// The new pass manager reads only the pass parameters (the -force-hardware-loops... cl::opts are the legacy
// pass's). X86's isHardwareLoopProfitable is the default `false`. Remarks are not emitted.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import pm;
import implied;
import domtree;
import loopinfo;
import loopsimplify;
import loop_utils;
import analyses;
import scev;
import scev_create;
import scev_eval;
import scev_pred;
import scev_btc;
import scev_expander;
import sroa;
import indvars;
import cfgutil;
import gen_iids;
import gen_attrs;
import inline_function;
import local;
import salvage;

// HardwareLoopOptions (bit 0 Force, 1 ForcePhi, 2 ForceNested, 3 ForceGuard; decrement / bitwidth -1 = unset)
var hwl_force: bool = false;
var hwl_force_phi: bool = false;
var hwl_force_nested: bool = false;
var hwl_force_guard: bool = false;
var hwl_decrement: i64 = -1;
var hwl_bitwidth: i64 = -1;
var hwl_made_change: bool = false;

// HardwareLoopInfo
var hwi_l: i32 = -1;
var hwi_exit_block: i32 = -1;
var hwi_exit_branch: i32 = -1;
var hwi_exit_count: i32 = -1;
var hwi_count_type: i32 = -1;
var hwi_loop_decrement: i32 = -1;

// HardwareLoop
var hw_use_loop_guard: bool = false;
var hw_begin_bb: i32 = -1;

fn hwl_perr(p: const u8[:], hw: bool) {
    // the two error texts of parseHardwareLoopOptions
    if hw { write_stderr(str("opt: invalid HardwareLoopPass parameter '", p, "'\n")); }
    else { write_stderr(str("opt: invalid HardwarePass parameter '", p, "'\n")); }
    exit(1);
}

// parseHardwareLoopOptions(Params): packed into the pass arg; decrement / bitwidth go to hwl_params_*
var hwl_param_dec: i64[>..<];
var hwl_param_bw: i64[>..<];
fn hwl_parse_options(ps0: const u8[:]) -> i32 {
    var ps = ps0;
    var bits: i32 = 0;
    var dec: i64 = -1;
    var bw: i64 = -1;
    while ps.len > 0 {
        var j: i64 = 0;
        while j < ps.len && ps[j] != ';' { j++; }
        let pn = ps[..j];
        ps = if j < ps.len { ps[j + 1..] } else { ps[ps.len..] };
        if starts_with(pn, "hardware-loop-decrement=") {
            let v, ok = parse_int(pn[24..]);
            if !ok || v < -2147483648 || v > 2147483647 { hwl_perr(pn[24..], true); }
            dec = v & 0xFFFFFFFF;
            continue;
        }
        if starts_with(pn, "hardware-loop-counter-bitwidth=") {
            let v, ok = parse_int(pn[31..]);
            if !ok || v < -2147483648 || v > 2147483647 { hwl_perr(pn[31..], true); }
            bw = v & 0xFFFFFFFF;
            continue;
        }
        if pn == "force-hardware-loops" { bits |= 1; }
        else if pn == "force-hardware-loop-phi" { bits |= 2; }
        else if pn == "force-nested-hardware-loop" { bits |= 4; }
        else if pn == "force-hardware-loop-guard" { bits |= 8; }
        else { hwl_perr(pn, false); }
    }
    hwl_param_dec.push(dec);
    hwl_param_bw.push(bw);
    return bits | (((hwl_param_dec.len - 1) as i32) << 4);
}

// HardwareLoopInfo::canAnalyze(LI)
fn hwi_can_analyze(l: i32) -> bool {
    var rpo: i32[>..<] = [];
    lu_loop_rpo(l, rpo);
    return !lu_contains_irreducible(rpo);
}

// HardwareLoopInfo::isHardwareLoopCandidate(SE, LI, DT, ForceNestedLoop, ForceHardwareLoopPHI)
fn hwi_is_candidate(force_nested: bool, force_phi: bool) -> bool {
    let l = hwi_l;
    var exs: i32[>..<] = [];
    loop_exiting_blocks(l, exs);
    for bb in exs {
        if !loop_is_latch_of(l, bb) {
            if force_phi { continue; }
        }
        let ec = sc_get_exit_count(l, bb, BTC_EXACT, false);
        if sc_is_cnc(ec) { continue; }
        if sc_is_const(ec) {
            if cint_is_zero(sc_value(ec)) { continue; }
        } else if !sc_is_loop_invariant(ec, l) { continue; }
        if sc_type_bits(sc_ty(ec)) > ty_bits(hwi_count_type) { continue; }
        if li_loop_for(bb) != l && !force_nested { continue; }
        var not_always = false;
        each_pred(loop_header(l)) { p =>
            if !not_always && loop_contains(l, p) && !dt_dominates_block(DT_DOM, bb, p) { not_always = true; }
        };
        if not_always { continue; }
        let ti = block_terminator(bb);
        if ti < 0 { continue; }
        if iop(ti) != OP_CONDBR { continue; }
        hwi_exit_branch = ti;
        hwi_exit_block = bb;
        hwi_exit_count = ec;
        break;
    }
    return hwi_exit_block >= 0;
}

// Loop::isLoopLatch(BB): BB is in the loop and branches to the header
fn loop_is_latch_of(l: i32, bb: i32) -> bool {
    if !loop_contains(l, bb) { return false; }
    let h = loop_header(l);
    for k in block_nsucc(bb) { if block_succ(bb, k) == h { return true; } }
    return false;
}

fn hw_strictfp_call(c: i32) {
    if func_has_fn_attr(block_func(inst_parent(c)), AK_StrictFP) { cb_add_fn_attr_enum(c, AK_StrictFP); }
}

// CanGenerateTest(L, Count)
fn hw_can_generate_test(l: i32, count: i32) -> bool {
    let ph = loop_preheader(l);
    let pred = single_pred(ph);
    if pred < 0 { return false; }
    let bi = block_terminator(pred);
    if iop(bi) != OP_CONDBR { return false; }
    let ic = op(bi, 0);
    if !is_inst(ic) || iop(ic) != OP_ICMP { return false; }
    let p = insts[inst_of(ic)].pred as i64;
    if p != P_EQ && p != P_NE { return false; }
    fn is_compare_zero(ic: i32, count: i32, k: i64) -> bool {
        if count < 0 { return false; }
        let c = op(ic, k);
        if vals[c].kind == VK_CINT { return cint_is_zero(c) && op(ic, k ^ 1) == count; }
        return false;
    }
    let bz = if is_inst(count) && iop(count) == OP_ZEXT { op(count, 0) } else { -1 };
    if !is_compare_zero(ic, count, 0) && !is_compare_zero(ic, count, 1) && !is_compare_zero(ic, bz, 0) && !is_compare_zero(ic, bz, 1) { return false; }
    let si: i64 = if p == P_NE { 0 } else { 1 };
    if term_succ(bi, si) != ph { return false; }
    return true;
}

// InitLoopCount(): -1 = nullptr
fn hw_init_loop_count() -> i32 {
    let l = hwi_l;
    sx_begin("loopcnt", true);
    var ec = hwi_exit_count;
    if ty_kind(sc_ty(ec)) != TK_PTR && sc_ty(ec) != hwi_count_type { ec = sc_get_zero_extend(ec, hwi_count_type, 0); }
    ec = sc_add(ec, sc_get_one(hwi_count_type));
    hwi_exit_count = ec;
    if sc_is_loop_entry_guarded_by_cond(l, P_NE, ec, sc_get_zero(sc_ty(ec))) {
        if hwl_force_guard { hw_use_loop_guard = true; }
    } else {
        hw_use_loop_guard = false;
    }
    var bb = loop_preheader(l);
    if hw_use_loop_guard && single_pred(bb) >= 0 && iop(block_terminator(bb)) == OP_BR {
        let pr = single_pred(bb);
        if !sx_is_safe_to_expand_at(ec, block_terminator(pr)) { hw_use_loop_guard = false; } else { bb = pr; }
    }
    if !sx_is_safe_to_expand_at(ec, block_terminator(bb)) { sx_end(); return -1; }
    let count = sx_expand_code_for_at(ec, hwi_count_type, block_terminator(bb));
    sx_end();
    hw_use_loop_guard = hw_use_loop_guard && hw_can_generate_test(l, count);
    hw_begin_bb = if hw_use_loop_guard { bb } else { loop_preheader(l) };
    return count;
}

// InsertIterationSetup(LoopCountInit)
fn hw_insert_iteration_setup(init: i32) -> i32 {
    let l = hwi_l;
    irb_set_before(block_terminator(hw_begin_bb));
    irb_set_prefix("");
    let ty = vals[init].ty;
    let use_phi = hwl_force_phi;
    let id = if hw_use_loop_guard { if use_phi { IID_test_start_loop_iterations } else { IID_test_set_loop_iterations } }
             else { if use_phi { IID_start_loop_iterations } else { IID_set_loop_iterations } };
    var setup = irb_intrinsic_call(id, [ty as i32], [init], []);
    hw_strictfp_call(setup);
    if hw_use_loop_guard {
        let sc = if use_phi { irb_extractvalue(setup, [1], "") } else { setup };
        let g = block_terminator(hw_begin_bb);
        set_op(g, 0, sc);
        if term_succ(g, 0) != loop_preheader(l) { cu_swap_successors(g); }
    }
    if use_phi && hw_use_loop_guard { setup = irb_extractvalue(setup, [0], ""); }
    return if !use_phi { init } else { setup };
}

// RecursivelyDeleteTriviallyDeadInstructions(V) (no TLI); ScalarEvolution's value handles drop deleted values
fn hw_delete_dead(v: i32) {
    if v < 0 || !is_inst(v) || is_dead(v) || !is_instruction_trivially_dead(v) { return; }
    var wl: i32[>..<] = [];
    wl.push(v);
    while wl.len > 0 {
        let i = wl.pop();
        if is_dead(i) { continue; }
        salvage_debug_info(i);
        for k in nops(i) {
            let ov = op(i, k);
            set_op(i, k, -1);
            if ov < 0 || !has_use_list(ov) || vals[ov].first_use >= 0 { continue; }
            if is_inst(ov) && is_instruction_trivially_dead(ov) { wl.push(ov); }
        }
        sc_erase_value_from_map(i);
        inst_erase_from_parent(i);
    }
}

fn hw_swap_if_exit_first(bi: i32) { if !loop_contains(hwi_l, term_succ(bi, 0)) { cu_swap_successors(bi); } }

// InsertLoopDec()
fn hw_insert_loop_dec() {
    let bi = hwi_exit_branch;
    irb_set_before(bi);
    irb_set_prefix("");
    let nc = irb_intrinsic_call(IID_loop_decrement, [vals[hwi_loop_decrement].ty as i32], [hwi_loop_decrement], []);
    hw_strictfp_call(nc);
    let oc = op(bi, 0);
    set_op(bi, 0, nc);
    hw_swap_if_exit_first(bi);
    hw_delete_dead(oc);
}

// InsertLoopRegDec(EltsRem)
fn hw_insert_loop_reg_dec(rem: i32) -> i32 {
    irb_set_before(hwi_exit_branch);
    irb_set_prefix("");
    let c = irb_intrinsic_call(IID_loop_decrement_reg, [vals[rem].ty as i32], [rem, hwi_loop_decrement], []);
    hw_strictfp_call(c);
    return c;
}

// InsertPHICounter(NumElts, EltsRem)
fn hw_insert_phi_counter(n: i32, rem: i32) -> i32 {
    let l = hwi_l;
    let h = loop_header(l);
    let latch = inst_parent(hwi_exit_branch);
    let fnp = first_non_phi(h);
    irb_set_at(h, fnp, false);
    irb_set_prefix("");
    let p = irb_phi(vals[n].ty, 2, "");
    phi_add_incoming(p, n, loop_preheader(l));
    phi_add_incoming(p, rem, latch);
    return p;
}

// UpdateBranch(EltsRem)
fn hw_update_branch(rem: i32) {
    let bi = hwi_exit_branch;
    irb_set_before(bi);
    irb_set_prefix("");
    let c = create_inst(OP_ICMP, cmp_result_ty(vals[rem].ty), [rem, c_int(vals[rem].ty, 0)]);
    insts[inst_of(c)].pred = P_NE as u8;
    irb_insert(c, "", true);
    let oc = op(bi, 0);
    set_op(bi, 0, c);
    hw_swap_if_exit_first(bi);
    hw_delete_dead(oc);
}

// HardwareLoop::Create()
fn hw_create() {
    hw_use_loop_guard = false;   // Info.PerformEntryTest
    hw_begin_bb = -1;
    let init = hw_init_loop_count();
    if init < 0 { return; }
    let setup = hw_insert_iteration_setup(init);
    if hwl_force_phi {
        let dec = hw_insert_loop_reg_dec(init);
        let rem = hw_insert_phi_counter(setup, dec);
        set_op(dec, 0, rem);
        hw_update_branch(dec);
    } else {
        hw_insert_loop_dec();
    }
    for k in loop_nblocks(hwi_l) { ivs_delete_dead_phis(loop_block(hwi_l, k)); }
}

// TryConvertLoop(HWLoopInfo)
fn hw_try_convert_info() -> bool {
    let l = hwi_l;
    if !hwi_is_candidate(hwl_force_nested, hwl_force_phi) { return false; }
    var ph = loop_preheader(l);
    if ph < 0 { ph = insert_preheader_for_loop(l, true); }
    if ph < 0 { return false; }
    hw_create();
    return true;
}

// TryConvertLoop(L, Ctx)
recursive fn hw_try_convert_loop(l: i32) -> bool {
    var any = false;
    // (converting a subloop never changes the subloop list)
    for k in loop_nsubs(l) { if hw_try_convert_loop(loop_sub(l, k)) { any = true; } }
    if any { return true; }
    hwi_l = l;
    hwi_exit_block = -1;
    hwi_exit_branch = -1;
    hwi_exit_count = -1;
    hwi_count_type = T_I32;
    hwi_loop_decrement = c_int(T_I32, 1);
    if !hwi_can_analyze(l) { return false; }
    // !Opts.Force && !TTI.isHardwareLoopProfitable(...): X86 never finds it profitable
    if !hwl_force { return false; }
    if hwl_bitwidth >= 0 {
        if hwl_bitwidth < 1 || hwl_bitwidth > 8388608 { fatal("HardwareLoops: an invalid hardware-loop-counter-bitwidth is not supported"); }
        hwi_count_type = ty_int(hwl_bitwidth);
    }
    if hwl_decrement >= 0 { hwi_loop_decrement = c_int(hwi_count_type, hwl_decrement); }
    if hw_try_convert_info() { hwl_made_change = true; }
    return hwl_made_change && !hwl_force_nested;
}

// HardwareLoopsPass::run(F, AM)
fn hardware_loops_run(fv: i32, arg: i32) -> u32 {
    li_get(fv);
    dt_get(fv, DT_DOM);
    scev_get(fv);
    hwl_force = (arg & 1) != 0;
    hwl_force_phi = (arg & 2) != 0;
    hwl_force_nested = (arg & 4) != 0;
    hwl_force_guard = (arg & 8) != 0;
    let pi = (arg >> 4) as i64;
    hwl_decrement = hwl_param_dec[pi];
    hwl_bitwidth = hwl_param_bw[pi];
    hwl_made_change = false;
    var tops: i32[>..<] = [];
    for k in li_ntop(fv) { tops.push(li_top(fv, k)); }
    for l in tops { hw_try_convert_loop(l); }
    if !hwl_made_change { return PA_ALL; }
    // LoopAnalysis, ScalarEvolutionAnalysis, DominatorTreeAnalysis, BranchProbabilityAnalysis
    return ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV) | ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_BPI);
}
