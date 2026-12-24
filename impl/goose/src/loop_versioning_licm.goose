// LoopVersioningLICM: port of llvm/lib/Transforms/Scalar/LoopVersioningLICM.cpp (legalLoopStructure,
// legalLoopMemoryAccesses, instructionSafeForVersioning, legalLoopInstructions, isLoopAlreadyVisited,
// isLegalForVersioning, run, LoopVersioningLICMPass::run). The optimization remarks are not emitted (nothing prints
// them without -pass-remarks).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import pm;
import flags;
import domtree;
import loopinfo;
import loopsimplify;
import loop_md;
import analyses;
import aa;
import ast;
import memloc;
import loads;
import laa;
import loop_versioning;
import scev;
import scev_create;
import scev_eval;
import scev_btc;
import simplifycfg;

var lvl_ls_counter: i64 = 0;
var lvl_inv_counter: i64 = 0;
var lvl_read_only: bool = true;

// legalLoopStructure()
fn lvl_legal_loop_structure(l: i32) -> bool {
    if !loop_is_simplify_form(l) { return false; }
    if loop_nsubs(l) != 0 { return false; }
    if loop_num_back_edges(l) != 1 { return false; }
    let ex = loop_exiting_block(l);
    if ex < 0 { return false; }
    if ex != loop_latch(l) { return false; }
    if loop_is_annotated_parallel(l) { return false; }
    if loop_depth(l) > flag_int("licm-versioning-max-depth-threshold", 2) { return false; }
    let btc = sc_get_backedge_taken_count(l, BTC_EXACT);
    if sc_is_cnc(btc) { return false; }
    return true;
}

// legalLoopMemoryAccesses()
fn lvl_legal_loop_memory_accesses(l: i32) -> bool {
    let q = aq_push(CA_SIMPLE);
    ast_reset(q);
    for k in loop_nblocks(l) {
        let bb = loop_block(l, k);
        if li_loop_for(bb) != l { continue; }
        var i = block_first(bb);
        while i >= 0 { ast_add_inst(i); i = inst_next(i); }
    }
    var has_may_alias = false;
    var type_safety = false;
    var has_mod = false;
    var r = true;
    for s in ast_nsets() {
        let si = s as i32;
        if !ast_set_live(si) || ast_is_forwarding(si) { continue; }
        if ast_is_must_alias(si) { r = false; break; }
        let some = ast_ml(si, 0).ptr;
        var tc = true;
        has_may_alias = has_may_alias || !ast_is_must_alias(si);
        has_mod = has_mod || ast_is_mod(si);
        for j in ast_nml(si) { tc = tc && vals[some].ty == vals[ast_ml(si, j).ptr].ty; }
        type_safety = type_safety || tc;
    }
    aq_pop(q);
    if !r { return false; }
    if !type_safety { return false; }
    if !has_mod { return false; }
    if !has_may_alias { return false; }
    return true;
}

// instructionSafeForVersioning(I)
fn lvl_instruction_safe(i: i32, l: i32) -> bool {
    if is_callbase(i) {
        if cb_is_convergent(i) || cb_cannot_duplicate(i) { return false; }
        let q = aq_push(CA_SIMPLE);
        let me = aa_call_me(i, q);
        aq_pop(q);
        if !me_none(me) { return false; }
    }
    if inst_may_throw(i) { return false; }
    if inst_may_read_memory(i) {
        if iop(i) != OP_LOAD || !ld_is_simple(i) { return false; }
        lvl_ls_counter++;
        if sc_is_loop_invariant(sc_get_scev(op(i, 0)), l) { lvl_inv_counter++; }
    } else if inst_may_write_memory(i) {
        if iop(i) != OP_STORE || !ld_is_simple(i) { return false; }
        lvl_ls_counter++;
        let p = op(i, 1);
        var found = false;
        for pi in rpc_ptrs { if pi.ptr == p { found = true; } }
        if !found { return false; }
        if sc_is_loop_invariant(sc_get_scev(p), l) { lvl_inv_counter++; }
        lvl_read_only = false;
    }
    return true;
}

// legalLoopInstructions()
fn lvl_legal_loop_instructions(l: i32) -> bool {
    lvl_ls_counter = 0;
    lvl_inv_counter = 0;
    lvl_read_only = true;
    lai_compute(l, true);
    if rpc_checks.len == 0 { return false; }
    for k in loop_nblocks(l) {
        var i = block_first(loop_block(l, k));
        while i >= 0 {
            if !lvl_instruction_safe(i, l) { return false; }
            i = inst_next(i);
        }
    }
    if rpc_checks.len > flag_int("runtime-memory-check-threshold", 8) { return false; }
    if lvl_inv_counter == 0 { return false; }
    if lvl_read_only { return false; }
    // InvariantCounter * 100 < InvariantThreshold * LoadAndStoreCounter (a float compare)
    let thr = lvl_invariant_threshold();
    if ((lvl_inv_counter * 100) as f32) < thr * (lvl_ls_counter as f32) { return false; }
    return true;
}

// cl::opt<float> licm-versioning-invariant-threshold (default 25)
fn lvl_invariant_threshold() -> f32 {
    if !flag_given("licm-versioning-invariant-threshold") { return 25.0; }
    let s = flag_str("licm-versioning-invariant-threshold");
    let v, ok = parse_int(s);
    if !ok { fatal("LoopVersioningLICM: a non-integer -licm-versioning-invariant-threshold is not supported"); }
    return v as f32;
}

// isLegalForVersioning()
fn lvl_is_legal_for_versioning(l: i32) -> bool {
    if lmd_find(l, "llvm.loop.licm_versioning.disable") >= 0 { return false; }
    if !lvl_legal_loop_structure(l) { return false; }
    if !lvl_legal_loop_instructions(l) { return false; }
    if !lvl_legal_loop_memory_accesses(l) { return false; }
    return true;
}

// LoopVersioningLICMPass::run(L, AM, LAR, U)
fn loop_versioning_licm_run(l: i32, use_mssa: bool) -> u32 {
    let fv = block_func(loop_header(l));
    aa_begin_lv(fv);
    // hasLICMVersioningTransformation(CurLoop) & TM_Disable
    if lmd_bool(l, "llvm.loop.licm_versioning.disable") { return PA_ALL; }
    var changed = false;
    if lvl_is_legal_for_versioning(l) {
        lver_init(l, rpc_checks);
        var defs: i32[>..<] = [];
        lver_defs_used_outside(l, defs);
        lver_version_loop(defs);
        add_string_metadata_to_loop(lver_nl, "llvm.loop.licm_versioning.disable", 0);
        add_string_metadata_to_loop(lver_l, "llvm.loop.licm_versioning.disable", 0);
        add_string_metadata_to_loop(lver_l, "llvm.mem.parallel_loop_access", 0);
        lver_annotate_loop_with_noalias();
        changed = true;
    }
    pse_reset();
    if !changed { return PA_ALL; }
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS) | ((1 as u32) << A_SCEV);
}
