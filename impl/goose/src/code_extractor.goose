// CodeExtractor: port of llvm/lib/Transforms/Utils/CodeExtractor.cpp (CodeExtractor: the constructor,
// buildExtractionBlockSet, isBlockValidForExtraction, isEligible, findInputsOutputs, findAllocas,
// getLifetimeMarkers, isLegalToShrinkwrapLifetimeMarkers, findOrCreateBlockForHoisting, severSplitPHINodesOfEntry,
// severSplitPHINodesOfExits, splitReturnBlocks, normalizeCFGForExtraction, computeExtractedFuncRetVals,
// getSwitchType, constructFunctionDeclaration, emitFunctionBody, emitReplacerCall, insertReplacerCall,
// moveCodeToFunction, eraseLifetimeMarkersOnInputs, insertLifetimeMarkersSurroundingCall, fixupDebugInfoPostExtraction,
// extractCodeRegion;
// CodeExtractorAnalysisCache). One extractor is active at a time (the ce_* state).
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
import vt;
import local;
import simplifycfg;
import loopinfo;
import loop_utils;
import scev_expander;
import ipo_args;
import ipo_globals;
import inline_function;
import sroa;
import knownbits;
import autoupgrade;
import profdata;
import dinfo;
import ic;
import os;
import loopsimplify;
import bpi;
import bfi;
import psi;
import apint;

// ---------------------------------------------------------------------------------------------
// State of the extractor

var ce_blocks: i32[>..<];          // Blocks (a SetVector; empty when the region is not extractable)
var ce_aggregate: bool = false;    // AggregateArgs || -aggregate-extracted-args
var ce_allow_varargs: bool = false;
var ce_allow_alloca: bool = false;
var ce_suffix: u8[>..];
var ce_use_dt: bool = false;       // DT != nullptr
var ce_use_bfi: bool = false;      // BFI / BPI
var ce_use_ac: bool = false;       // AC != nullptr
var ce_alloc_block: i32 = -1;      // AllocationBlock
var ce_args_as0: bool = false;     // ArgsInZeroAddressSpace
var ce_void_single_out: bool = false;
var ce_ret_vals: i32[>..<];        // ExtractedFuncRetVals
var ce_excluded: i32[>..<];        // ExcludeArgsFromAggregate

fn ce_in(b: i32) -> bool { for x in ce_blocks { if x == b { return true; } } return false; }
fn ce_list_has(xs: const i32[:], x: i32) -> bool { for y in xs { if y == x { return true; } } return false; }

fn ce_not_ported(what: const u8[:]) { fatal(str("CodeExtractor: ", what, " is not ported yet")); }

// BasicBlock::hasAddressTaken
fn ce_has_address_taken(bb: i32) -> bool {
    var u = vals[bb].first_use;
    while u >= 0 { if vals[uses[u].user].kind == VK_BLOCKADDR { return true; } u = uses[u].next; }
    return false;
}

// isBlockValidForExtraction(BB, Result, AllowVarArgs, AllowAlloca)
fn ce_block_valid(bb: i32, allow_varargs: bool, allow_alloca: bool) -> bool {
    if ce_has_address_taken(bb) { return false; }
    // the transitive operands of the block's instructions (constants included) must not be blockaddresses
    var seen: i32[>..<] = [];
    var todo: i32[>..<] = [];
    var i = block_first(bb);
    while i >= 0 { todo.push(i); i = inst_next(i); }
    while todo.len > 0 {
        let cur = todo.pop();
        if ce_list_has(seen, cur) { continue; }
        seen.push(cur);
        if vals[cur].kind == VK_BLOCKADDR { return false; }
        if is_inst(cur) && inst_parent(cur) != bb { continue; }
        // User operands: instructions, constants (globals are Constants and Users too)
        if is_inst(cur) || is_constant(cur) {
            for k in nops(cur) {
                let o = op(cur, k);
                if o >= 0 && (is_inst(o) || is_constant(o)) { todo.push(o); }
            }
        }
    }
    i = block_first(bb);
    while i >= 0 {
        let o = iop(i);
        if o == OP_ALLOCA {
            if !allow_alloca { return false; }
        } else if o == OP_INVOKE {
            if !ce_in(invoke_unwind_dest(i)) { return false; }
        } else if o == OP_CATCHSWITCH {
            // the unwind destination and every handler must be in the region
            let has_ud = (insts[inst_of(i)].bits & 1) != 0;
            if has_ud && !ce_in(op(i, 1)) { return false; }
            for k in (if has_ud { 2 } else { 1 })..nops(i) { if !ce_in(op(i, k)) { return false; } }
        } else if o == OP_CATCHPAD || o == OP_CLEANUPPAD {
            // the whole handler: the blocks of its catchret / cleanupret users
            let ret_op = if o == OP_CATCHPAD { OP_CATCHRET } else { OP_CLEANUPRET };
            var u = vals[i].first_use;
            while u >= 0 {
                let us = uses[u].user;
                if is_inst(us) && iop(us) == ret_op && !ce_in(inst_parent(us)) { return false; }
                u = uses[u].next;
            }
        } else if o == OP_CLEANUPRET {
            if nops(i) >= 2 && op(i, 1) >= 0 && !ce_in(op(i, 1)) { return false; }
        } else if o == OP_CALL {
            if ic_call_is_musttail(i) { return false; }
            let c = cb_callee(i);
            if vals[c].kind == VK_FUNC {
                let id = func_iid(c);
                if id == IID_va_start { if !allow_varargs { return false; } }
                else if id == IID_eh_typeid_for { return false; }
            }
        }
        i = inst_next(i);
    }
    return true;
}
fn ic_call_is_musttail(c: i32) -> bool { insts[inst_of(c)].pred == 2 }

// Value::isSwiftError: a swifterror argument or alloca
fn ce_is_swift_error(v: i32) -> bool {
    if vals[v].kind == VK_ARG { return aset_has(arg_attrs(v), AK_SwiftError); }
    return is_inst_op(v, OP_ALLOCA) && (insts[inst_of(v)].bits & 2) != 0;
}

// The constructor: buildExtractionBlockSet(BBs, DT, AllowVarArgs, AllowAlloca)
fn ce_init(bbs: const i32[:], use_dt: bool, aggregate: bool, use_bfi: bool, use_ac: bool, allow_varargs: bool,
           allow_alloca: bool, alloc_block: i32, suffix: const u8[:], args_as0: bool, void_single_out: bool) {
    ce_use_dt = use_dt;
    ce_aggregate = aggregate || flag_bool("aggregate-extracted-args", false);
    ce_use_bfi = use_bfi;
    ce_use_ac = use_ac;
    ce_allow_varargs = allow_varargs;
    ce_allow_alloca = allow_alloca;
    ce_alloc_block = alloc_block;
    ce_suffix.clear();
    ce_suffix.append(suffix);
    ce_args_as0 = args_as0;
    ce_void_single_out = void_single_out;
    ce_ret_vals.clear();
    ce_excluded.clear();
    ce_blocks.clear();
    for bb in bbs {
        if use_dt && !dt_has_node(DT_DOM, bb) { continue; }
        if ce_in(bb) { fatal("internal: CodeExtractor: repeated basic blocks in extraction input"); }
        ce_blocks.push(bb);
    }
    for k in ce_blocks.len {
        let bb = ce_blocks[k];
        if !ce_block_valid(bb, allow_varargs, allow_alloca) { ce_blocks.clear(); return; }
        if k == 0 {
            let fnp = first_non_phi(bb);
            if fnp >= 0 && inst_is_eh_pad(fnp) { ce_blocks.clear(); return; }
            continue;
        }
        var bad = false;
        each_pred(bb) { p => if !ce_in(p) { bad = true; } };
        if bad { ce_blocks.clear(); return; }
    }
}

fn ce_defined_in_region(v: i32) -> bool { is_inst(v) && ce_in(inst_parent(v)) }
fn ce_defined_in_caller(v: i32) -> bool {
    if vals[v].kind == VK_ARG { return true; }
    return is_inst(v) && !ce_in(inst_parent(v));
}

// getCommonExitBlock(Blocks)
fn ce_common_exit_block() -> i32 {
    var common: i32 = -1;
    for b in ce_blocks {
        for k in block_nsucc(b) {
            let s = block_succ(b, k);
            if ce_in(s) { continue; }
            if common < 0 { common = s; continue; }
            if common != s { return -1; }
        }
    }
    return common;
}

// ---------------------------------------------------------------------------------------------
// CodeExtractorAnalysisCache(F)

var ceac_allocas: i32[>..<];
var ceac_side_effect: i32[>..<];   // SideEffectingBlocks
var ceac_bm_bb: i32[>..<];         // BaseMemAddrs: (block, base) pairs
var ceac_bm_base: i32[>..<];

fn ceac_init(fv: i32) {
    ceac_allocas.clear();
    ceac_side_effect.clear();
    ceac_bm_bb.clear();
    ceac_bm_base.clear();
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if iop(i) == OP_ALLOCA { ceac_allocas.push(i); } i = inst_next(i); }
        ceac_find_side_effect_info(bb);
        bb = block_next(bb);
    }
}

fn ceac_find_side_effect_info(bb: i32) {
    var i = block_first(bb);
    while i >= 0 {
        let o = iop(i);
        if o == OP_STORE || o == OP_LOAD {
            let addr = if o == OP_STORE { op(i, 1) } else { op(i, 0) };
            if !is_constant(addr) {
                let base = strip_inbounds_constant_offsets(addr);
                if !is_inst_op(base, OP_ALLOCA) { ceac_side_effect.push(bb); return; }
                ceac_bm_bb.push(bb);
                ceac_bm_base.push(base);
            }
        } else {
            let id = inst_iid(i);
            if id != 0 {
                if !(id == IID_lifetime_start || id == IID_lifetime_end || id == IID_pseudoprobe) { ceac_side_effect.push(bb); return; }
            } else if inst_may_have_side_effects(i) {
                ceac_side_effect.push(bb);
                return;
            }
        }
        i = inst_next(i);
    }
}

fn ceac_block_clobbers(bb: i32, addr: i32) -> bool {
    if ce_list_has(ceac_side_effect, bb) { return true; }
    for k in ceac_bm_bb.len { if ceac_bm_bb[k] == bb && ceac_bm_base[k] == addr { return true; } }
    return false;
}

// ---------------------------------------------------------------------------------------------
// Lifetime markers and allocas (findAllocas)

// isLegalToShrinkwrapLifetimeMarkers(CEAC, Addr)
fn ce_legal_to_shrinkwrap(addr: i32) -> bool {
    let ai = strip_inbounds_constant_offsets(addr);
    if !is_inst_op(ai, OP_ALLOCA) { fatal("internal: CodeExtractor: cast<AllocaInst> failed"); }
    let fv = block_func(ce_blocks[0]);
    var bb = func_first_block(fv);
    while bb >= 0 {
        if !ce_in(bb) && ceac_block_clobbers(bb, ai) { return false; }
        bb = block_next(bb);
    }
    return true;
}

// getLifetimeMarkers(CEAC, Addr, ExitBlock): (LifeStart, LifeEnd, SinkLifeStart, HoistLifeEnd); LifeStart -1 = {}
fn ce_lifetime_markers(addr: i32, exit_block: i32) -> i32, i32, bool, bool {
    var ls: i32 = -1;
    var le: i32 = -1;
    var u = vals[addr].first_use;
    while u >= 0 {
        let us = uses[u].user;
        u = uses[u].next;
        let id = inst_iid(us);
        if id == IID_lifetime_start { if ls >= 0 { return -1, -1, false, false; } ls = us; continue; }
        if id == IID_lifetime_end { if le >= 0 { return -1, -1, false, false; } le = us; continue; }
        if !ce_defined_in_region(us) { return -1, -1, false, false; }
    }
    if ls < 0 || le < 0 { return -1, -1, false, false; }
    let sink = !ce_defined_in_region(ls);
    let hoist = !ce_defined_in_region(le);
    if (sink || hoist) && !ce_legal_to_shrinkwrap(addr) { return -1, -1, false, false; }
    if hoist && exit_block < 0 { return -1, -1, false, false; }
    return ls, le, sink, hoist;
}

var ce_sink: i32[>..<];     // SinkingCands (a SetVector)
var ce_hoist: i32[>..<];    // HoistingCands

fn ce_set_insert(xs: i32[>..<]&, v: i32) { if !ce_list_has(xs, v) { xs.push(v); } }

// moveOrIgnoreLifetimeMarkers
fn ce_move_or_ignore(ls: i32, le: i32, sink: bool, hoist: bool) -> bool {
    if ls < 0 { return false; }
    if sink { ce_set_insert(ce_sink, ls); }
    if hoist { ce_set_insert(ce_hoist, le); }
    return true;
}

// findAllocas(CEAC, SinkCands, HoistCands, ExitBlock) -> ExitBlock
fn ce_find_allocas() -> i32 {
    let fv = block_func(ce_blocks[0]);
    let exit_block = ce_common_exit_block();
    for ai in ceac_allocas {
        if is_dead(ai) { continue; }
        let bb = inst_parent(ai);
        if ce_in(bb) { continue; }
        if block_func(bb) != fv { continue; }
        let ls, le, sk, hs = ce_lifetime_markers(ai, exit_block);
        if ce_move_or_ignore(ls, le, sk, hs) { ce_set_insert(ce_sink, ai); continue; }
        // lifetime markers outside the region that use an in-region bitcast of the alloca
        var lbu: i32[>..<] = [];
        var u = vals[ai].first_use;
        while u >= 0 {
            let us = uses[u].user;
            u = uses[u].next;
            if !ce_defined_in_region(us) { continue; }
            if strip_inbounds_constant_offsets(us) != ai { continue; }
            var bu = vals[us].first_use;
            while bu >= 0 {
                let ii = uses[bu].user;
                bu = uses[bu].next;
                let id = inst_iid(ii);
                if id != IID_lifetime_start && id != IID_lifetime_end { continue; }
                if ce_defined_in_region(ii) { continue; }
                lbu.push(ii);
            }
        }
        if lbu.len > 0 { ce_not_ported("lifetime markers outside the region on an in-region cast of an alloca (lt.cast)"); }
        var casts: i32[>..<] = [];
        var c_ls: i32[>..<] = [];
        var c_le: i32[>..<] = [];
        var c_sk: bool[>..<] = [];
        var c_hs: bool[>..<] = [];
        u = vals[ai].first_use;
        while u >= 0 {
            let us = uses[u].user;
            u = uses[u].next;
            if strip_inbounds_constant_offsets(us) == ai {
                let a, b, c, d = ce_lifetime_markers(us, exit_block);
                if a >= 0 { casts.push(us); c_ls.push(a); c_le.push(b); c_sk.push(c); c_hs.push(d); continue; }
            }
            if !ce_defined_in_region(us) { casts.clear(); break; }
        }
        if casts.len == 0 { continue; }
        ce_set_insert(ce_sink, ai);
        for k in casts.len {
            ce_move_or_ignore(c_ls[k], c_le[k], c_sk[k], c_hs[k]);
            if !ce_defined_in_region(casts[k]) { ce_set_insert(ce_sink, casts[k]); }
        }
    }
    return exit_block;
}

// isEligible()
fn ce_is_eligible() -> bool {
    if ce_blocks.len == 0 { return false; }
    let fv = block_func(ce_blocks[0]);
    if ce_allow_varargs && ty_fn_vararg(globs[glob_of(fv)].vty) {
        var bb = func_first_block(fv);
        while bb >= 0 {
            if !ce_in(bb) {
                var i = block_first(bb);
                while i >= 0 {
                    let id = inst_iid(i);
                    if id == IID_va_start || id == IID_va_end { return false; }
                    i = inst_next(i);
                }
            }
            bb = block_next(bb);
        }
    }
    for bb in ce_blocks {
        var i = block_first(bb);
        while i >= 0 {
            let id = inst_iid(i);
            if id == IID_stacksave {
                var u = vals[i].first_use;
                while u >= 0 { if !ce_defined_in_region(uses[u].user) { return false; } u = uses[u].next; }
            }
            if id == IID_stackrestore && !ce_defined_in_region(cb_arg(i, 0)) { return false; }
            i = inst_next(i);
        }
    }
    return true;
}

var ce_func_ret_val: i32 = -1;   // FuncRetVal

// findInputsOutputs(Inputs, Outputs, SinkCands, CollectGlobalInputs = false)
fn ce_find_inputs_outputs(inputs: i32[>..<]&, outputs: i32[>..<]&) {
    for bb in ce_blocks {
        var i = block_first(bb);
        while i >= 0 {
            for k in nops(i) {
                let v = op(i, k);
                if v >= 0 && !ce_list_has(ce_sink, v) && ce_defined_in_caller(v) { ce_set_insert(inputs, v); }
            }
            var u = vals[i].first_use;
            while u >= 0 {
                if !ce_defined_in_region(uses[u].user) { ce_set_insert(outputs, i); break; }
                u = uses[u].next;
            }
            i = inst_next(i);
        }
    }
    ce_func_ret_val = -1;
    if !ce_void_single_out && !ce_aggregate && outputs.len == 1 && ce_common_exit_block() >= 0 {
        ce_func_ret_val = outputs[0];
        outputs.clear();
    }
}

// ---------------------------------------------------------------------------------------------
// normalizeCFGForExtraction. The dominator tree is not updated here: the region's callers recompute it.

fn ce_set_remove(xs: i32[>..<]&, v: i32) {
    var k: i64 = 0;
    while k < xs.len {
        if xs[k] == v {
            var j = k;
            while j + 1 < xs.len { xs[j] = xs[j + 1]; j += 1; }
            xs.resize(xs.len - 1);
            return;
        }
        k += 1;
    }
}

// PHINode::removeIncomingValueIf: the kept entries keep their order
fn ce_phi_keep(pn: i32, keep: const bool[:]) {
    var vs: i32[>..<] = [];
    var bs: i32[>..<] = [];
    for k in nops(pn) { if keep[k] { vs.push(op(pn, k)); bs.push(phi_block(pn, k)); } }
    while nops(pn) > 0 { phi_remove_incoming(pn, nops(pn) - 1); }
    for k in vs.len { phi_add_incoming(pn, vs[k], bs[k]); }
}

fn ce_new_phi_before(t: i32, n: i64, name: const u8[:], before: i32, head: bool) -> i32 {
    let pn = new_inst(OP_PHI, t, n);
    vals[pn].nops = 0;
    if head { inst_insert_before_head(pn, before); } else { inst_insert_before(pn, before); }
    if name.len > 0 { set_name(pn, name); }
    return pn;
}

// severSplitPHINodesOfEntry(Header)
fn ce_sever_entry(header0: i32) -> i32 {
    let header = header0;
    let fv = block_func(header);
    var from_region: i64 = 0;
    var outside: i64 = 0;
    if header != func_entry(fv) {
        let pn = block_first(header);
        if pn < 0 || iop(pn) != OP_PHI { return header; }
        for k in nops(pn) { if ce_in(phi_block(pn, k)) { from_region += 1; } else { outside += 1; } }
        if outside <= 1 { return header; }
    }
    // SplitBlock(Header, Header->getFirstNonPHIIt(), DT)
    var nm: u8[>..] = [];
    nm.append(val_name(header));
    nm.append(".split");
    let nb = split_block_head(header, first_non_phi(header), nm);
    let old = header;
    ce_set_remove(ce_blocks, old);
    ce_blocks.push(nb);
    if from_region > 0 {
        let pn = block_first(old);
        for k in nops(pn) {
            let pb = phi_block(pn, k);
            if ce_in(pb) {
                let ti = block_terminator(pb);
                for j in nops(ti) { if op(ti, j) == old { set_op(ti, j, nb); } }
            }
        }
        var p = block_first(old);
        while p >= 0 && iop(p) == OP_PHI {
            let next = inst_next(p);
            var pnm: u8[>..] = [];
            pnm.append(val_name(p));
            pnm.append(".ce");
            let npn = ce_new_phi_before(vals[p].ty, 1 + from_region, pnm, block_first(nb), true);
            rauw(p, npn);
            phi_add_incoming(npn, p, old);
            var keep: bool[>..<] = [];
            for k in nops(p) {
                if ce_in(phi_block(p, k)) { phi_add_incoming(npn, op(p, k), phi_block(p, k)); keep.push(false); }
                else { keep.push(true); }
            }
            ce_phi_keep(p, keep);
            p = next;
        }
    }
    return nb;
}

// computeExtractedFuncRetVals()
fn ce_compute_ret_vals() {
    ce_ret_vals.clear();
    for b in ce_blocks {
        for k in block_nsucc(b) {
            let s = block_succ(b, k);
            if ce_in(s) { continue; }
            if !ce_list_has(ce_ret_vals, s) { ce_ret_vals.push(s); }
        }
    }
}

// severSplitPHINodesOfExits()
fn ce_sever_exits() {
    for k0 in ce_ret_vals.len {
        let exit_bb = ce_ret_vals[k0];
        var nb: i32 = -1;
        var p = block_first(exit_bb);
        while p >= 0 && iop(p) == OP_PHI {
            let next = inst_next(p);
            var inc: i64[>..<] = [];
            for k in nops(p) { if ce_in(phi_block(p, k)) { inc.push(k as i64); } }
            if inc.len <= 1 { p = next; continue; }
            if nb < 0 {
                var nm: u8[>..] = [];
                nm.append(val_name(exit_bb));
                nm.append(".split");
                nb = create_block_after(block_func(exit_bb), block_prev(exit_bb), nm);
                var preds: i32[>..<] = [];
                each_pred(exit_bb) { pb => preds.push(pb); };
                for pb in preds {
                    if ce_in(pb) {
                        let ti = block_terminator(pb);
                        for j in nops(ti) { if op(ti, j) == exit_bb { set_op(ti, j, nb); } }
                    }
                }
                block_append_inst(nb, create_inst(OP_BR, T_VOID, [exit_bb]));
                ce_blocks.push(nb);
            }
            var pnm: u8[>..] = [];
            pnm.append(val_name(p));
            pnm.append(".ce");
            let npn = ce_new_phi_before(vals[p].ty, inc.len, pnm, first_non_phi(nb), true);
            for k in inc { phi_add_incoming(npn, op(p, k), phi_block(p, k)); }
            // for (i : reverse(IncomingVals)) PN.removeIncomingValue(i, false): each swaps with the last entry
            var r = inc.len;
            while r > 0 { r -= 1; phi_remove_incoming(p, inc[r]); }
            phi_add_incoming(p, npn, nb);
            p = next;
        }
    }
}

// splitReturnBlocks()
fn ce_split_return_blocks() {
    var bs: i32[>..<] = [];
    for b in ce_blocks { bs.push(b); }
    for b in bs {
        let t = block_terminator(b);
        if iop(t) == OP_RET {
            var nm: u8[>..] = [];
            nm.append(val_name(b));
            nm.append(".ret");
            split_block(b, t, nm);
        }
    }
}

// normalizeCFGForExtraction(header) -> the new header
fn ce_normalize(header0: i32) -> i32 {
    ce_split_return_blocks();
    let header = ce_sever_entry(header0);
    ce_compute_ret_vals();
    ce_sever_exits();
    return header;
}

// getSwitchType()
fn ce_switch_type() -> i32 {
    let n = ce_ret_vals.len;
    if n <= 1 { return T_VOID; }
    if n == 2 { return T_I1; }
    return ty_int(16);
}

// ---------------------------------------------------------------------------------------------
// constructFunctionDeclaration(inputs, outputs, EntryFreq, Name, StructValues, StructTy) -> (function, StructTy)

let CE_DROP_FN_ATTRS: i64[] = [AK_AllocSize, AK_Builtin, AK_Convergent, AK_JumpTable, AK_Naked, AK_NoBuiltin,
    AK_NoMerge, AK_NoReturn, AK_NoSync, AK_ReturnsTwice, AK_Speculatable, AK_StackAlignment, AK_WillReturn,
    AK_AllocKind, AK_PresplitCoroutine, AK_Memory, AK_NoFPClass, AK_CoroDestroyOnlyWhenComplete, AK_CoroElideSafe,
    AK_NoDivergenceSource, AK_NoCreateUndefOrPoison];

var ce_struct_vals: i32[>..<];   // StructValues

fn ce_construct_declaration(inputs: const i32[:], outputs: const i32[:], name: const u8[:]) -> i32, i32 {
    let old = block_func(ce_blocks[0]);
    let m = globs[glob_of(old)].module;
    var ptys: i32[>..<] = [];
    var aptys: i32[>..<] = [];
    ce_struct_vals.clear();
    for v in inputs {
        if ce_aggregate && !ce_list_has(ce_excluded, v) { aptys.push(vals[v].ty); ce_struct_vals.push(v); }
        else { ptys.push(vals[v].ty); }
    }
    for v in outputs {
        if ce_aggregate && !ce_list_has(ce_excluded, v) { aptys.push(vals[v].ty); ce_struct_vals.push(v); }
        else { ptys.push(ty_ptr(dl_alloca_addr_space as i64)); }
    }
    var sty: i32 = -1;
    if aptys.len > 0 {
        let at = ints.len as i32;
        for t in aptys { ints.push(t); }
        sty = ty_struct_run(at, aptys.len, false);
        ptys.push(ty_ptr(if ce_args_as0 { 0 } else { dl_alloca_addr_space as i64 }));
    }
    let rt: i32 = if ce_func_ret_val >= 0 { vals[ce_func_ret_val].ty } else { ce_switch_type() };
    let vararg = ce_allow_varargs && ty_fn_vararg(globs[glob_of(old)].vty);
    let at = ints.len as i32;
    ints.push(rt);
    for t in ptys { ints.push(t); }
    let fty = ty_func_run(at, ptys.len + 1, vararg);
    let nf = ig_new_function(m, fty, LK_INTERNAL, globs[glob_of(old)].addrspace as i64);
    module_append_global(nf);
    set_name(nf, name);
    globs[glob_of(nf)].is_decl = 0;
    if globs[glob_of(old)].has_personality != 0 { if_set_personality(nf, op(old, 0)); }
    // the function attributes, minus those that do not describe the extracted part
    let fs = alist_fn(func_attrs(old));
    var keep: i32[>..<] = [];
    for k in aset_n(fs) {
        let a = aset_attr(fs, k);
        let kind = attrs[a].kind as i64;
        if kind == 0 {
            if sbytes(attrs[a].skey) == "thunk" { continue; }
        } else {
            var drop = false;
            for d in CE_DROP_FN_ATTRS { if d == kind { drop = true; } }
            if drop { continue; }
        }
        keep.push(a);
    }
    if keep.len > 0 {
        var sets: i32[>..<] = [];
        sets.push(aset_get(keep));
        sets.push(0);
        globs[glob_of(nf)].attrs = alist_get(sets);
    }
    var ai: i64 = 0;
    for v in inputs {
        if ce_list_has(ce_struct_vals, v) { continue; }
        let a = func_arg(nf, ai);
        if vals[v].name >= 0 { var nm: u8[>..] = []; nm.append(val_name(v)); set_name(a, nm); }
        if ce_is_swift_error(v) {
            let g = glob_of(nf);
            globs[g].attrs = alist_set_param(globs[g].attrs, ai, aset_put(alist_param(globs[g].attrs, ai), attr_enum(AK_SwiftError)));
        }
        ai += 1;
    }
    for v in outputs {
        if ce_list_has(ce_struct_vals, v) { continue; }
        let a = func_arg(nf, ai);
        var nm: u8[>..] = [];
        nm.append(val_name(v));
        nm.append(".out");
        set_name(a, nm);
        ai += 1;
    }
    // the entry count of the function: BFI->getProfileCountFromFreq(EntryFreq)
    if ce_use_bfi {
        let old = block_func(ce_blocks[0]);
        let ok, ec = fn_entry_count(old);
        if ok {
            let bc = ap_mul(ap_u64(ec, 128), ap_u64(ce_entry_freq, 128));
            let ef = ap_u64(bfi_freq(func_entry(old)), 128);
            let r = ap_udiv(ap_add(bc, ap_lshr(ef, 1)), ef);
            fn_set_entry_count(nf, ap_limited(r, 0xFFFFFFFFFFFFFFFF));
        }
    }
    return nf, sty;
}

// ---------------------------------------------------------------------------------------------
// moveCodeToFunction and emitFunctionBody

// Block->removeFromParent(); NewF->insert(after the block `after`, Block): the instructions' names move to the new
// function's symbol table first (reinsertValue, renamed on a clash), then the block's
fn ce_move_block(bb: i32, nf: i32, after: i32) {
    let old_st = symtab_for(bb);
    var names: i32[>..<] = [];
    var vs: i32[>..<] = [];
    var i = block_first(bb);
    while i >= 0 {
        if vals[i].name >= 0 { vs.push(i); names.push(vals[i].name); symtab_remove(old_st, i); vals[i].name = -1; }
        i = inst_next(i);
    }
    let bname = vals[bb].name;
    if bname >= 0 { symtab_remove(old_st, bb); vals[bb].name = -1; }
    func_remove_block(bb);
    // link after `after` in nf
    let b = block_of(bb);
    let g = glob_of(nf);
    block_set_parent(bb, nf);
    let nx = block_next(after);
    blocks[b].prev = after;
    blocks[b].next = nx;
    blocks[block_of(after)].next = bb;
    if nx >= 0 { blocks[block_of(nx)].prev = bb; } else { globs[g].last_block = bb; }
    for k in vs.len { var nm: u8[>..] = []; nm.append(sbytes(names[k])); set_name(vs[k], nm); }
    if bname >= 0 { var nm: u8[>..] = []; nm.append(sbytes(bname)); set_name(bb, nm); }
}

fn ce_new_block_at_end(fv: i32, name: const u8[:]) -> i32 { create_block_after(fv, globs[glob_of(fv)].last_block, name) }

// emitFunctionBody(...) -> NewValues in ce_new_values; the new function's root block
var ce_new_values: i32[>..<];

fn ce_emit_function_body(inputs: const i32[:], outputs: const i32[:], nf: i32, sty: i32, header: i32) -> i32 {
    let old = block_func(header);
    let root = ce_new_block_at_end(nf, "newFuncRoot");
    // the sunk instructions: first the non-allocas, then the allocas, each moved to the root's first insertion
    // point
    for x in ce_sink { if iop(x) != OP_ALLOCA { ce_move_inst_to_block_start(x, root); } }
    for x in ce_sink { if iop(x) == OP_ALLOCA { ce_move_inst_to_block_start(x, root); } }
    let nargs = func_nargs(nf);
    let agg_arg: i32 = if ce_struct_vals.len == 0 { -1 } else { func_arg(nf, nargs - 1) };
    var sai: i64 = 0;
    var agg_idx: i64 = 0;
    ce_new_values.clear();
    for v in inputs {
        var rv: i32 = -1;
        if ce_list_has(ce_struct_vals, v) {
            var gn: u8[>..] = [];
            gn.append("gep_");
            gn.append(val_name(v));
            let gep = create_inst(OP_GEP, T_PTR, [agg_arg, c_int(T_I32, 0), c_int(T_I32, agg_idx)]);
            insts[inst_of(gep)].ty2 = sty;
            block_append_inst(root, gep);
            set_name(gep, gn);
            let et = ty_field(sty, agg_idx);
            let ld = create_inst(OP_LOAD, et, [gep]);
            sr_set_inst_align(ld, dl_align(et, true));
            block_append_inst(root, ld);
            var ln: u8[>..] = [];
            ln.append("loadgep_");
            ln.append(val_name(v));
            set_name(ld, ln);
            if ty_kind(et) == TK_PTR {
                let al = pointer_alignment(v);
                inst_set_md(ld, MDK_ALIGN, md_get(MK_TUPLE, -1, [md_value(c_int(T_I64, al))], false));
            }
            rv = ld;
            agg_idx += 1;
        } else {
            rv = func_arg(nf, sai);
            sai += 1;
        }
        ce_new_values.push(rv);
    }
    // moveCodeToFunction: the blocks after newFuncRoot, in Blocks order
    var after = root;
    for b in ce_blocks { ce_move_block(b, nf, after); after = b; }
    for k in inputs.len {
        let v = inputs[k];
        let rv = ce_new_values[k];
        var us: i32[>..<] = [];
        var u = vals[v].first_use;
        while u >= 0 { us.push(uses[u].user); u = uses[u].next; }
        for x in us {
            if is_inst(x) && ce_in(inst_parent(x)) {
                for j in nops(x) { if op(x, j) == v { set_op(x, j, rv); } }
            }
        }
    }
    // the exit stubs
    var stub_old: i32[>..<] = [];
    var stub_new: i32[>..<] = [];
    let rt: i32 = if ce_func_ret_val >= 0 { vals[ce_func_ret_val].ty } else { ce_switch_type() };
    for k in ce_ret_vals.len {
        let ot = ce_ret_vals[k];
        var nm: u8[>..] = [];
        nm.append(val_name(ot));
        nm.append(".exitStub");
        let nt = ce_new_block_at_end(nf, nm);
        stub_old.push(ot);
        stub_new.push(nt);
        var brv: i32 = -1;
        let n = ce_ret_vals.len;
        if n == 1 { if ce_func_ret_val >= 0 { brv = ce_func_ret_val; } }
        else if n == 2 { brv = c_int(rt, if k == 0 { 1 } else { 0 }); }
        else if n > 2 { brv = c_int(rt, k as i64); }
        let r = if brv >= 0 { create_inst(OP_RET, T_VOID, [brv]) } else { create_inst(OP_RET, T_VOID, []) };
        block_append_inst(nt, r);
    }
    for b in ce_blocks {
        let t = block_terminator(b);
        for s in term_nsucc(t) {
            let tgt = term_succ(t, s);
            if ce_in(tgt) { continue; }
            var nt: i32 = -1;
            for j in stub_old.len { if stub_old[j] == tgt { nt = stub_new[j]; } }
            if nt < 0 { fatal("internal: CodeExtractor: unknown target block"); }
            term_set_succ(t, s, nt);
        }
    }
    var p = block_first(header);
    while p >= 0 && iop(p) == OP_PHI {
        for k in nops(p) { if !ce_in(phi_block(p, k)) { phi_set_block(p, k, root); } }
        p = inst_next(p);
    }
    let br = create_inst(OP_BR, T_VOID, [header]);
    block_append_inst(root, br);
    // applyFirstDebugLoc
    if dinfo_func_subprogram(old) >= 0 {
        var done = false;
        for b in ce_blocks {
            if done { break; }
            var i = block_first(b);
            while i >= 0 {
                let dl = inst_get_md(i, MDK_DBG);
                if dl >= 0 { inst_set_md(br, MDK_DBG, dl); done = true; break; }
                i = inst_next(i);
            }
        }
    }
    // the stores of the outputs
    sai = 0;
    agg_idx = 0;
    for v in inputs { if ce_list_has(ce_struct_vals, v) { agg_idx += 1; } else { sai += 1; } }
    for v in outputs {
        var ip: i32 = -1;
        var head = false;
        if is_inst(v) && iop(v) == OP_INVOKE { ip = ic::first_insertion_pt(invoke_normal_dest(v)); head = true; }
        else if is_inst(v) && iop(v) == OP_PHI { ip = ic::first_insertion_pt(inst_parent(v)); head = true; }
        else if is_inst(v) { ip = inst_next(v); }
        else { if ce_list_has(ce_struct_vals, v) { agg_idx += 1; } else { sai += 1; } continue; }
        if ce_list_has(ce_struct_vals, v) {
            var gn: u8[>..] = [];
            gn.append("gep_");
            gn.append(val_name(v));
            let gep = create_inst(OP_GEP, T_PTR, [agg_arg, c_int(T_I32, 0), c_int(T_I32, agg_idx)]);
            insts[inst_of(gep)].ty2 = sty;
            if head { inst_insert_before_head(gep, ip); } else { inst_insert_before(gep, ip); }
            set_name(gep, gn);
            let st = create_inst(OP_STORE, T_VOID, [v, gep]);
            sr_set_inst_align(st, dl_align(vals[v].ty, true));
            if head { inst_insert_before_head(st, ip); } else { inst_insert_before(st, ip); }
            agg_idx += 1;
        } else {
            let st = create_inst(OP_STORE, T_VOID, [v, func_arg(nf, sai)]);
            sr_set_inst_align(st, dl_align(vals[v].ty, true));
            if head { inst_insert_before_head(st, ip); } else { inst_insert_before(st, ip); }
            sai += 1;
        }
    }
    if ce_ret_vals.len == 0 {
        var any_ret = false;
        for b in ce_blocks { let o = iop(block_terminator(b)); if o == OP_RET || o == OP_RESUME { any_ret = true; } }
        if !any_ret { ce_add_fn_attr(nf, AK_NoReturn); }
    }
    return root;
}

// moveBefore(*Root, Root->getFirstInsertionPt())
fn ce_move_inst_to_block_start(i: i32, root: i32) {
    // the name leaves the old function's symbol table and is reinserted into the new one
    let nm0 = vals[i].name;
    if nm0 >= 0 { symtab_remove(symtab_for(i), i); vals[i].name = -1; }
    let ip = ic::first_insertion_pt(root);
    if ip >= 0 { inst_move_before_head(i, ip); }
    else { inst_remove_from_parent(i); block_append_inst(root, i); }
    if nm0 >= 0 { var nm: u8[>..] = []; nm.append(sbytes(nm0)); set_name(i, nm); }
}

// Function::addFnAttr(Kind)
fn ce_add_fn_attr(fv: i32, kind: i64) {
    let g = glob_of(fv);
    let l = globs[g].attrs;
    let s = alist_fn(l);
    if aset_has(s, kind) { return; }
    var xs: i32[>..<] = [];
    for k in aset_n(s) { xs.push(aset_attr(s, k)); }
    xs.push(attr_enum(kind));
    var sets: i32[>..<] = [];
    sets.push(aset_get(xs));
    sets.push(alist_ret(l));
    for k in func_nargs(fv) { sets.push(alist_param(l, k)); }
    globs[g].attrs = alist_get(sets);
}

// ---------------------------------------------------------------------------------------------
// emitReplacerCall / insertReplacerCall

fn ce_lifetime_call(id: i64, mem: i32) -> i32 {
    let pt: i32 = vals[mem].ty;
    let f = au_get_declaration(id, [pt]);
    let c = create_inst(OP_CALL, T_VOID, [mem, f]);
    insts[inst_of(c)].ty2 = globs[glob_of(f)].vty;
    return c;
}

// insertLifetimeMarkersSurroundingCall(M, LifetimesStart, LifetimesEnd, TheCall)
fn ce_insert_lifetime_markers(starts: const i32[:], ends: const i32[:], call: i32) {
    let term = block_terminator(inst_parent(call));
    for m in starts { inst_insert_before(ce_lifetime_call(IID_lifetime_start, m), call); }
    for m in ends { inst_insert_before(ce_lifetime_call(IID_lifetime_end, m), term); }
}

// allocateVar(InsertPoint(AllocaBlock, getFirstInsertionPt()), Ty, Name)
fn ce_allocate_var(ab: i32, t: i32, name: const u8[:]) -> i32 {
    let ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space as i64), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = t;
    insts[inst_of(ai)].as_ = dl_alloca_addr_space as i32;
    sr_set_inst_align(ai, dl_align(t, false));
    let ip = ic::first_insertion_pt(ab);
    if ip >= 0 { inst_insert_before_head(ai, ip); } else { block_append_inst(ab, ai); }
    set_name(ai, name);
    if ce_args_as0 && dl_alloca_addr_space != 0 { ce_not_ported("ArgsInZeroAddressSpace with a non-zero alloca address space"); }
    return ai;
}

var ce_reloads: i32[>..<];

fn ce_emit_replacer_call(inputs: const i32[:], outputs: const i32[:], nf: i32, sty: i32, old: i32, repl_ip: i32,
                         lifetimes_start: const i32[:]) -> i32 {
    // BasicBlock::Create(Context, "codeRepl", oldFunction, ReplIP)
    var cr: i32 = -1;
    if repl_ip >= 0 { cr = create_block_after(old, block_prev(repl_ip), "codeRepl"); }
    else { cr = ce_new_block_at_end(old, "codeRepl"); }
    if ce_use_bfi { bfi_set_freq(cr, ce_entry_freq); }
    let ab = if ce_alloc_block >= 0 { ce_alloc_block } else { func_entry(old) };
    var params: i32[>..<] = [];
    for v in inputs { if !ce_list_has(ce_struct_vals, v) { params.push(v); } }
    var reload_outs: i32[>..<] = [];
    for v in outputs {
        if ce_list_has(ce_struct_vals, v) { continue; }
        var nm: u8[>..] = [];
        nm.append(val_name(v));
        nm.append(".loc");
        let a = ce_allocate_var(ab, vals[v].ty, nm);
        params.push(a);
        reload_outs.push(a);
    }
    var sv: i32 = -1;
    if ce_struct_vals.len > 0 {
        sv = ce_allocate_var(ab, sty, "structArg");
        params.push(sv);
        var agg_idx: i64 = 0;
        for v in inputs {
            if !ce_list_has(ce_struct_vals, v) { continue; }
            var gn: u8[>..] = [];
            gn.append("gep_");
            gn.append(val_name(v));
            let gep = create_inst(OP_GEP, T_PTR, [sv, c_int(T_I32, 0), c_int(T_I32, agg_idx)]);
            insts[inst_of(gep)].ty2 = sty;
            block_append_inst(cr, gep);
            set_name(gep, gn);
            let st = create_inst(OP_STORE, T_VOID, [v, gep]);
            sr_set_inst_align(st, dl_align(vals[v].ty, true));
            block_append_inst(cr, st);
            agg_idx += 1;
        }
    }
    var opsv: i32[>..<] = [];
    for p in params { opsv.push(p); }
    opsv.push(nf);
    let fty = globs[glob_of(nf)].vty;
    let call = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(call)].ty2 = fty;
    block_append_inst(cr, call);
    if ce_ret_vals.len > 1 { set_name(call, "targetBlock"); }
    // the swifterror parameter attributes
    var pidx: i64 = 0;
    for v in inputs {
        if ce_list_has(ce_struct_vals, v) { continue; }
        if ce_is_swift_error(v) {
            let ii = inst_of(call);
            insts[ii].attrs = alist_set_param(insts[ii].attrs, pidx, aset_put(alist_param(insts[ii].attrs, pidx), attr_enum(AK_SwiftError)));
        }
        pidx += 1;
    }
    if dinfo_func_subprogram(old) >= 0 {
        let dl = inst_get_md(block_terminator(func_entry(nf)), MDK_DBG);
        if dl >= 0 { inst_set_md(call, MDK_DBG, dl); }
    }
    ce_reloads.clear();
    var agg_idx2: i64 = 0;
    for v in inputs { if ce_list_has(ce_struct_vals, v) { agg_idx2 += 1; } }
    var sidx: i64 = 0;
    for v in outputs {
        var out_p: i32 = -1;
        if ce_list_has(ce_struct_vals, v) {
            var gn: u8[>..] = [];
            gn.append("gep_reload_");
            gn.append(val_name(v));
            let gep = create_inst(OP_GEP, T_PTR, [sv, c_int(T_I32, 0), c_int(T_I32, agg_idx2)]);
            insts[inst_of(gep)].ty2 = sty;
            block_append_inst(cr, gep);
            set_name(gep, gn);
            out_p = gep;
            agg_idx2 += 1;
        } else {
            out_p = reload_outs[sidx];
            sidx += 1;
        }
        let ld = create_inst(OP_LOAD, vals[v].ty, [out_p]);
        sr_set_inst_align(ld, dl_align(vals[v].ty, true));
        block_append_inst(cr, ld);
        var ln: u8[>..] = [];
        ln.append(val_name(v));
        ln.append(".reload");
        set_name(ld, ln);
        ce_reloads.push(ld);
    }
    // the terminator of codeRepl
    let n = ce_ret_vals.len;
    let ort = ty_fn_ret(globs[glob_of(old)].vty);
    if n == 0 {
        if aset_has(alist_fn(func_attrs(nf)), AK_NoReturn) { block_append_inst(cr, create_inst(OP_UNREACHABLE, T_VOID, [])); }
        else if ort == T_VOID { block_append_inst(cr, create_inst(OP_RET, T_VOID, [])); }
        else if ort == ty_int(16) { block_append_inst(cr, create_inst(OP_RET, T_VOID, [c_int(ty_int(16), 0)])); }
        else { block_append_inst(cr, create_inst(OP_RET, T_VOID, [c_null(ort)])); }
    } else if n == 1 {
        block_append_inst(cr, create_inst(OP_BR, T_VOID, [ce_ret_vals[0]]));
    } else if n == 2 {
        block_append_inst(cr, create_inst(OP_CONDBR, T_VOID, [call, ce_ret_vals[0], ce_ret_vals[1]]));
    } else {
        let si = create_inst(OP_SWITCH, T_VOID, [call, ce_ret_vals[n - 1]]);
        block_append_inst(cr, si);
        for k in n - 1 { sw_add_case_raw(si, c_int(ty_int(16), k as i64), ce_ret_vals[k]); }
    }
    ce_insert_lifetime_markers(reload_outs, reload_outs, call);
    ce_insert_lifetime_markers(lifetimes_start, [], call);
    return call;
}

fn ce_insert_replacer_call(old: i32, header: i32, call: i32, outputs: const i32[:]) {
    let cr = inst_parent(call);
    var us: i32[>..<] = [];
    var u = vals[header].first_use;
    while u >= 0 { us.push(uses[u].user); u = uses[u].next; }
    for x in us {
        if is_inst(x) && is_terminator(x) && inst_func(x) == old && !ce_in(inst_parent(x)) {
            for j in nops(x) { if op(x, j) == header { set_op(x, j, cr); } }
        }
    }
    for exit_bb in ce_ret_vals {
        var p = block_first(exit_bb);
        while p >= 0 && iop(p) == OP_PHI {
            var got = false;
            for k in nops(p) {
                if !ce_in(phi_block(p, k)) { continue; }
                if !got { phi_set_block(p, k, cr); got = true; }
            }
            p = inst_next(p);
        }
    }
    for k in outputs.len {
        let v = outputs[k];
        let ld = ce_reloads[k];
        var xs: i32[>..<] = [];
        var u2 = vals[v].first_use;
        while u2 >= 0 { xs.push(uses[u2].user); u2 = uses[u2].next; }
        for x in xs {
            if inst_func(x) == old { for j in nops(x) { if op(x, j) == v { set_op(x, j, ld); } } }
        }
    }
    if ce_func_ret_val >= 0 {
        var xs: i32[>..<] = [];
        var u3 = vals[ce_func_ret_val].first_use;
        while u3 >= 0 { xs.push(u3); u3 = uses[u3].next; }
        for x in xs { if inst_func(uses[x].user) == old { use_set(x, call); } }
    }
}

// eraseLifetimeMarkersOnInputs(Blocks, SunkAllocas, LifetimesStart)
fn ce_erase_lifetime_markers_on_inputs(starts: i32[>..<]&) {
    for bb in ce_blocks {
        var i = block_first(bb);
        while i >= 0 {
            let next = inst_next(i);
            let id = inst_iid(i);
            if id == IID_lifetime_start || id == IID_lifetime_end {
                let mem = cb_arg(i, 0);
                if !(ce_list_has(ce_sink, mem) || ce_defined_in_region(mem)) {
                    if id == IID_lifetime_start { ce_set_insert(starts, mem); }
                    inst_erase_from_parent(i);
                }
            }
            i = next;
        }
    }
}

// ---------------------------------------------------------------------------------------------
// extractCodeRegion(CEAC, Inputs, Outputs) -> the new function, or -1

fn ce_extract_code_region(inputs: i32[>..<]&, outputs: i32[>..<]&) -> i32 {
    if !ce_is_eligible() { return -1; }
    var header = ce_blocks[0];
    let old = block_func(header);
    header = ce_normalize(header);
    // remove the assumes of the region (AC->unregisterAssumption)
    for bb in ce_blocks {
        var i = block_first(bb);
        while i >= 0 {
            let next = inst_next(i);
            if inst_iid(i) == IID_assume { inst_erase_from_parent(i); }
            i = next;
        }
    }
    ce_sink.clear();
    ce_hoist.clear();
    let common_exit = ce_find_allocas();
    ce_find_inputs_outputs(inputs, outputs);
    var lifetimes_start: i32[>..<] = [];
    ce_erase_lifetime_markers_on_inputs(lifetimes_start);
    if ce_hoist.len > 0 {
        let hb = ce_find_or_create_block_for_hoisting(common_exit);
        let ti = block_terminator(hb);
        for x in ce_hoist { inst_move_before(x, ti); }
        ce_compute_ret_vals();
    }
    // the entry frequency of the new function and the exit weights (BFI / BPI are those of the old function)
    ce_entry_freq = 0;
    ce_ew_block.clear();
    ce_ew_freq.clear();
    if ce_use_bfi {
        each_pred(header) { p =>
            if !ce_in(p) { ce_entry_freq = bf_add(ce_entry_freq, bf_mul(bfi_freq(p), bpi_edge_prob_to(p, header))); }
        };
        for succ in ce_ret_vals {
            each_pred(succ) { b =>
                if ce_in(b) {
                    var k: i64 = 0;
                    while k < ce_ew_block.len && ce_ew_block[k] != succ { k += 1; }
                    if k == ce_ew_block.len { ce_ew_block.push(succ); ce_ew_freq.push(0); }
                    ce_ew_freq[k] = bf_add(ce_ew_freq[k], bf_mul(bfi_freq(b), bpi_edge_prob_to(b, succ)));
                }
            };
        }
    }
    var repl_ip = header;
    while repl_ip >= 0 && ce_in(repl_ip) { repl_ip = block_next(repl_ip); }
    var nm: u8[>..] = [];
    nm.append(val_name(old));
    nm.push('.');
    if ce_suffix.len > 0 { nm.append(ce_suffix); }
    else if vals[header].name >= 0 { nm.append(val_name(header)); }
    else { nm.append("extracted"); }
    let nf, sty = ce_construct_declaration(inputs, outputs, nm);
    ce_emit_function_body(inputs, outputs, nf, sty, header);
    let call = ce_emit_replacer_call(inputs, outputs, nf, sty, old, repl_ip, lifetimes_start);
    ce_insert_replacer_call(old, header, call, outputs);
    if ce_use_bfi && ce_ret_vals.len > 1 { ce_new_call_terminator_weights(inst_parent(call)); }
    ce_fixup_debug_info(old, nf, call, inputs, ce_new_values);
    // the dominator trees of the old function are stale now
    dt_invalidate(old, DT_DOM);
    dt_invalidate(old, DT_POST);
    return nf;
}

var ce_entry_freq: u64 = 0;     // EntryFreq
var ce_ew_block: i32[>..<];      // ExitWeights
var ce_ew_freq: u64[>..<];

// calculateNewCallTerminatorWeights(CodeReplacer, ExitWeights, BPI)
fn ce_new_call_terminator_weights(cr: i32) {
    let ti = block_terminator(cr);
    let n = term_nsucc(ti);
    var ws: u64[>..<] = [];
    var probs: u32[>..<] = [];
    for k in n { ws.push(0); probs.push(0xFFFFFFFF); }
    ds_clear();
    for k in n {
        let s = term_succ(ti, k);
        var f: u64 = 0;
        for j in ce_ew_block.len { if ce_ew_block[j] == s { f = ce_ew_freq[j]; } }
        if f != 0 { ds_add(k as i32, f, W_EXIT); } else { probs[k] = 0; }
    }
    if ds_total == 0 { bpi_set_edge_probability(cr, probs); return; }
    ds_normalize();
    for j in ds_node.len {
        let k = ds_node[j] as i64;
        ws[k] = ds_amt[j];
        probs[k] = bp_from_ratio(ds_amt[j], ds_total);
    }
    bpi_set_edge_probability(cr, probs);
    inst_set_md(ti, MDK_PROF, pd_create(ws, false));
}

// ---------------------------------------------------------------------------------------------
// fixupDebugInfoPostExtraction, with stripDebugInfo(Function) (DebugInfo.cpp), DILocalScope::cloneScopeForSubprogram
// (DebugInfoMetadata.cpp), DebugLoc::replaceInlinedAtSubprogram (DebugLoc.cpp), updateLoopMetadataDebugLocations
// (DebugInfo.cpp), at::remapAssignID and eraseDebugIntrinsicsWithNonLocalRefs.

// stripDebugInfo(NewFunc)
fn ce_strip_debug_info(nf: i32) {
    let g = glob_of(nf);
    globs[g].nmd = att_remove_kind(globs[g].md, globs[g].nmd, 0);
    let k_heap = md_kind_id("heapallocsite");
    var from: i32[>..<] = [];
    var to: i32[>..<] = [];
    var b = globs[g].first_block;
    while b >= 0 {
        var iv = blocks[block_of(b)].first;
        while iv >= 0 {
            let ii = inst_of(iv);
            var n = att_remove_kind(insts[ii].md, insts[ii].nmd, 0);
            n = att_remove_kind(insts[ii].md, n, k_heap);
            n = att_remove_kind(insts[ii].md, n, MDK_DIASSIGNID);
            // LoopIDsMap: one rewritten loop ID per original; a loop ID reduced to nothing is removed
            var w = 0;
            for k in n {
                let at = insts[ii].md + 2 * k;
                if md_att[at] == MDK_LLVM_LOOP {
                    let lid = md_att[at + 1];
                    var nl: i32 = -2;
                    for j in from.len { if from[j] == lid { nl = to[j]; break; } }
                    if nl == -2 { nl = strip_loop_id_locs(lid); from.push(lid); to.push(nl); }
                    md_att[at + 1] = nl;
                }
                if md_att[at + 1] < 0 { continue; }
                md_att[insts[ii].md + 2 * w] = md_att[at];
                md_att[insts[ii].md + 2 * w + 1] = md_att[at + 1];
                w++;
            }
            insts[ii].nmd = w as i32;
            if ii < inst_dbg.len { while inst_dbg[ii] >= 0 { dbg_delete_record(inst_dbg[ii]); } }
            iv = insts[ii].next;
        }
        b = blocks[block_of(b)].next;
    }
}

// The function of a debug record's marker (-1: none)
fn ce_rec_func(r: i32) -> i32 {
    let o = dbgrecs[r].owner;
    if o >= 0 { return block_func(inst_parent(o)); }
    if o <= -2 { return block_func(-2 - o); }
    return -1;
}

// eraseDebugIntrinsicsWithNonLocalRefs(F)
fn ce_erase_nonlocal_records(nf: i32) {
    var rs: i32[>..<] = [];
    var bb = func_first_block(nf);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            rs.clear();
            find_dbg_users(i, rs);
            for r in rs { if ce_rec_func(r) != nf { dbg_delete_record(r); } }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
}

// The Cache of cloneScopeForSubprogram / replaceInlinedAtSubprogram (MDNode -> MDNode)
var ce_cache_from: i32[>..<];
var ce_cache_to: i32[>..<];
fn ce_cache_get(n: i32) -> i32 { for k in ce_cache_from.len { if ce_cache_from[k] == n { return ce_cache_to[k]; } } return -1; }
fn ce_cache_put(n: i32, v: i32) {
    for k in ce_cache_from.len { if ce_cache_from[k] == n { ce_cache_to[k] = v; return; } }
    ce_cache_from.push(n); ce_cache_to.push(v);
}

// A copy of DI node n (uniqued) with one field replaced
fn ce_di_with(n: i32, field: const u8[:], v: i32) -> i32 {
    let kind = di_kind(n);
    var ops: i32[>..<] = [];
    for k in mds[n].nops as i64 { ops.push(md_op(n, k)); }
    ops[di_field_index(kind, field)] = v;
    return md_get(MK_DI, kind as i32, ops, false);
}

fn ce_is_subprogram(n: i32) -> bool { n >= 0 && mds[n].kind == MK_DI && di_kind(n) == DIK_SUBPROGRAM }

// DILocalScope::cloneScopeForSubprogram(RootScope, NewSP, Ctx, Cache)
fn ce_clone_scope(root: i32, nsp: i32) -> i32 {
    var chain: i32[>..<] = [];
    var cached: i32 = -1;
    var sc = root;
    while !ce_is_subprogram(sc) {
        if sc < 0 { fatal("internal: CodeExtractor: a local scope without a subprogram"); }
        let c = ce_cache_get(sc);
        if c >= 0 { cached = c; break; }
        chain.push(sc);
        sc = di_slot(sc, "scope");
    }
    var upd = if cached >= 0 { cached } else { nsp };
    var k = chain.len - 1;
    while k >= 0 {
        // cloneAndReplaceParentScope: a uniqued copy of the lexical block
        upd = ce_di_with(chain[k], "scope", upd);
        ce_cache_put(chain[k], upd);
        k--;
    }
    return upd;
}

// DebugLoc::replaceInlinedAtSubprogram(RootLoc, NewSP, Ctx, Cache)
fn ce_replace_inlined_at_sp(dl: i32, nsp: i32) -> i32 {
    var chain: i32[>..<] = [];
    var upd: i32 = -1;
    var l = dl;
    while l >= 0 {
        let c = ce_cache_get(l);
        if c >= 0 { upd = c; break; }
        chain.push(l);
        l = dil_ia(l);
    }
    if upd < 0 {
        let lu = chain.pop();
        let ns = ce_clone_scope(dil_scope(lu), nsp);
        upd = if_dil(dil_line(lu), dil_col(lu), ns, -1, false, false);
        ce_cache_put(lu, upd);
    }
    var k = chain.len - 1;
    while k >= 0 {
        let lu = chain[k];
        upd = if_dil(dil_line(lu), dil_col(lu), dil_scope(lu), upd, false, false);
        ce_cache_put(lu, upd);
        k--;
    }
    return upd;
}

// updateLoopMetadataDebugLocationsRecursive with the updateLoopInfoLoc updater
var ce_lmu_ops: i32[>..<];
recursive fn ce_loop_md_rec(md: i32, nsp: i32) -> i32 {
    if md < 0 || mds[md].kind != MK_TUPLE || mds[md].nops < 1 { return md; }
    let o0 = md_op(md, 0);
    if o0 < 0 || mds[o0].kind != MK_STRING { return md; }
    var updated = false;
    let mark = ce_lmu_ops.len;
    ce_lmu_ops.push(o0);
    for k in 1..(mds[md].nops as i64) {
        let o = md_op(md, k);
        if o < 0 { ce_lmu_ops.push(-1); continue; }
        let r = ce_loop_md_updater(ce_loop_md_rec(o, nsp), nsp);
        if r >= 0 { ce_lmu_ops.push(r); }
        if r != o { updated = true; }
    }
    var ops: i32[>..] = [];
    for k in mark..ce_lmu_ops.len { ops.push(ce_lmu_ops[k]); }
    ce_lmu_ops.resize(mark);
    return if updated { md_get(MK_TUPLE, -1, ops, false) } else { md };
}
fn ce_loop_md_updater(md: i32, nsp: i32) -> i32 {
    if md >= 0 && mds[md].kind == MK_DI && di_kind(md) == DIK_LOCATION { return ce_replace_inlined_at_sp(md, nsp); }
    return md;
}
fn ce_update_loop_md(i: i32, nsp: i32) {
    let lid = inst_get_md(i, MDK_LLVM_LOOP);
    if lid < 0 { return; }
    var ops: i32[>..] = [];
    ops.push(-1);
    for k in 1..(mds[lid].nops as i64) {
        let o = md_op(lid, k);
        if o < 0 { ops.push(-1); continue; }
        let r = ce_loop_md_updater(ce_loop_md_rec(o, nsp), nsp);
        if r >= 0 { ops.push(r); }
    }
    let n = md_get(MK_TUPLE, -1, ops, true);
    md_ops[mds[n].ops] = n;
    inst_set_md(i, MDK_LLVM_LOOP, n);
}

// IsInvalidLocation(Location)
fn ce_invalid_location(v: i32, nf: i32) -> bool {
    if v < 0 { return true; }
    if vals[v].kind == VK_ARG { return args_parent[vals[v].sub] != nf; }
    if is_inst(v) { return block_func(inst_parent(v)) != nf; }
    if is_constant(v) { return false; }
    return true;
}

// DbgVariableRecord::replaceVariableLocationOp(OldValue, NewValue)
fn ce_replace_location_op(r: i32, old: i32, nv: i32) {
    let l = dbgrecs[r].loc;
    if l < 0 { fatal("internal: CodeExtractor: replaceVariableLocationOp on a record without a location"); }
    if mds[l].kind == MK_VALUE { dbg_set_loc(r, md_value(nv)); return; }
    if mds[l].kind != MK_DIARGLIST { fatal("internal: CodeExtractor: replaceVariableLocationOp: the value is not a location op"); }
    var ops: i32[>..<] = [];
    for k in mds[l].nops as i64 {
        let o = md_op(l, k);
        ops.push(if o >= 0 && mds[o].kind == MK_VALUE && mds[o].extra == old { md_value(nv) } else { o });
    }
    dbg_set_loc(r, md_get(MK_DIARGLIST, -1, ops, false));
}

fn ce_map_get(from: const i32[:], to: const i32[:], n: i32) -> i32 { for k in from.len { if from[k] == n { return to[k]; } } return -1; }

// fixupDebugInfoPostExtraction(OldFunc, NewFunc, TheCall, Inputs, NewValues)
fn ce_fixup_debug_info(old: i32, nf: i32, call: i32, inputs: const i32[:], new_vals: const i32[:]) {
    let osp = dinfo_func_subprogram(old);
    if osp < 0 {
        ce_strip_debug_info(nf);
        ce_erase_nonlocal_records(nf);
        return;
    }
    let unit = di_slot(osp, "unit");
    if unit < 0 { fatal("internal: CodeExtractor: missing compile unit for subprogram"); }
    ce_cache_from.clear(); ce_cache_to.clear();
    // the new subprogram (DIBuilder::createFunction: no retained nodes until finalizeSubprogram)
    let empty = md_get(MK_TUPLE, -1, [], false);
    var stops: i32[>..<] = [];
    for k in dik_count[DIK_SUBROUTINETYPE] as i64 { stops.push(-1); }
    stops[di_field_index(DIK_SUBROUTINETYPE, "types")] = empty;
    let spty = md_get(MK_DI, DIK_SUBROUTINETYPE as i32, stops, false);
    var spops: i32[>..<] = [];
    for k in dik_count[DIK_SUBPROGRAM] as i64 { spops.push(-1); }
    let nm = md_string(val_name(nf));
    spops[di_field_index(DIK_SUBPROGRAM, "name")] = nm;
    spops[di_field_index(DIK_SUBPROGRAM, "linkageName")] = nm;
    spops[di_field_index(DIK_SUBPROGRAM, "file")] = di_slot(osp, "file");
    spops[di_field_index(DIK_SUBPROGRAM, "type")] = spty;
    // SPFlagLocalToUnit | SPFlagDefinition | SPFlagOptimized
    spops[di_field_index(DIK_SUBPROGRAM, "spFlags")] = md_int(4 | 8 | 16);
    spops[di_field_index(DIK_SUBPROGRAM, "unit")] = unit;
    let nsp = md_get(MK_DI, DIK_SUBPROGRAM as i32, spops, true);
    glob_set_md(nf, MDK_DBG, nsp);
    let empty_expr = md_get(MK_DIEXPR, -1, [], false);
    let entry_term = block_terminator(func_entry(nf));
    // the debug users of the inputs
    var rs: i32[>..<] = [];
    for k in inputs.len {
        let input = inputs[k];
        let nv = new_vals[k];
        rs.clear();
        find_dbg_users(input, rs);
        for r in rs {
            if ce_rec_func(r) == nf { ce_replace_location_op(r, input, nv); continue; }
            // DIB.insertDeclare (at the end of the entry block: before its terminator) / insertDbgValueIntrinsic
            let nr = new_dbgrec(if dbgrecs[r].kind as i64 == DR_DECLARE { DR_DECLARE } else { DR_VALUE });
            dbgrecs[nr].loc = md_value(nv);
            dbgrecs[nr].dvar = dbgrecs[r].dvar;
            dbgrecs[nr].expr = empty_expr;
            dbgrecs[nr].dl = dbgrecs[r].dl;
            dbg_track_new(nr);
            inst_add_dbg(entry_term, nr);
        }
    }
    // the records of the new function: delete the ones describing old values, remap variables and labels
    var rm_from: i32[>..<] = [];   // RemappedMetadata
    var rm_to: i32[>..<] = [];
    var to_delete: i32[>..<] = [];
    var ops: i32[>..<] = [];
    var bb = func_first_block(nf);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            var r = inst_first_dbg(i);
            while r >= 0 {
                let kind = dbgrecs[r].kind as i64;
                let dl = dbgrecs[r].dl;
                if kind == DR_LABEL {
                    if dl < 0 || dil_ia(dl) < 0 {
                        let ol = dbgrecs[r].dvar;
                        var nl = ce_map_get(rm_from, rm_to, ol);
                        if nl < 0 {
                            nl = ce_di_with(ol, "scope", ce_clone_scope(di_slot(ol, "scope"), nsp));
                            rm_from.push(ol); rm_to.push(nl);
                        }
                        dbgrecs[r].dvar = nl;
                    }
                    r = dbgrecs[r].next;
                    continue;
                }
                ops.clear();
                dbg_location_ops(r, ops);
                var bad = false;
                for v in ops { if ce_invalid_location(v, nf) { bad = true; break; } }
                if !bad && kind == DR_ASSIGN {
                    let a = dbgrecs[r].addr;
                    let av: i32 = if a >= 0 && mds[a].kind == MK_VALUE { mds[a].extra } else { -1 };
                    if ce_invalid_location(av, nf) { bad = true; }
                }
                if bad { to_delete.push(r); r = dbgrecs[r].next; continue; }
                if dl < 0 || dil_ia(dl) < 0 {
                    let ov = dbgrecs[r].dvar;
                    var nvar = ce_map_get(rm_from, rm_to, ov);
                    if nvar < 0 {
                        // DIBuilder::createAutoVariable(NewScope, Name, File, Line, Type, false, FlagZero, AlignInBits)
                        let kv = DIK_LOCALVARIABLE;
                        var vops: i32[>..<] = [];
                        for k in dik_count[kv] as i64 { vops.push(-1); }
                        vops[di_field_index(kv, "scope")] = ce_clone_scope(di_slot(ov, "scope"), nsp);
                        for f in ["name", "file", "line", "type", "align"] { vops[di_field_index(kv, f)] = di_slot(ov, f); }
                        nvar = md_get(MK_DI, kv as i32, vops, false);
                        rm_from.push(ov); rm_to.push(nvar);
                    }
                    dbgrecs[r].dvar = nvar;
                }
                r = dbgrecs[r].next;
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    for r in to_delete { dbg_delete_record(r); }
    // DIB.finalizeSubprogram(NewSP): createAutoVariable made SubprogramTrackedNodes[NewSP] (empty: AlwaysPreserve is
    // false), and then the retained nodes become !{}
    var made_var = false;
    for k in rm_from.len { if di_kind(rm_from[k]) == DIK_LOCALVARIABLE { made_var = true; } }
    if made_var {
        md_ops[mds[nsp].ops + di_field_index(DIK_SUBPROGRAM, "retainedNodes")] = empty;
    }
    // the line locations, loop metadata and assignment IDs of the new function
    var aid_from: i32[>..<] = [];
    var aid_to: i32[>..<] = [];
    bb = func_first_block(nf);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let dl = inst_get_md(i, MDK_DBG);
            if dl >= 0 { inst_set_md(i, MDK_DBG, ce_replace_inlined_at_sp(dl, nsp)); }
            var r = inst_first_dbg(i);
            while r >= 0 {
                if dbgrecs[r].dl >= 0 { dbgrecs[r].dl = ce_replace_inlined_at_sp(dbgrecs[r].dl, nsp); }
                r = dbgrecs[r].next;
            }
            ce_update_loop_md(i, nsp);
            // at::remapAssignID
            r = inst_first_dbg(i);
            while r >= 0 {
                if dbgrecs[r].kind as i64 == DR_ASSIGN {
                    let o = dbgrecs[r].aid;
                    var n = ce_map_get(aid_from, aid_to, o);
                    if n < 0 { n = md_get(MK_DI, DIK_ASSIGNID as i32, [], true); aid_from.push(o); aid_to.push(n); }
                    dbgrecs[r].aid = n;
                }
                r = dbgrecs[r].next;
            }
            let id = inst_get_md(i, MDK_DIASSIGNID);
            if id >= 0 {
                var n = ce_map_get(aid_from, aid_to, id);
                if n < 0 { n = md_get(MK_DI, DIK_ASSIGNID as i32, [], true); aid_from.push(id); aid_to.push(n); }
                inst_set_md(i, MDK_DIASSIGNID, n);
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    if inst_get_md(call, MDK_DBG) < 0 { inst_set_md(call, MDK_DBG, if_dil(0, 0, osp, -1, false, false)); }
    ce_erase_nonlocal_records(nf);
}

// findOrCreateBlockForHoisting(CommonExitBlock)
fn ce_find_or_create_block_for_hoisting(ceb: i32) -> i32 {
    var single: i32 = -1;
    var many = false;
    each_pred(ceb) { p =>
        if !many && ce_in(p) {
            if single < 0 { single = p; } else if single != p { single = -1; many = true; }
        }
    };
    if single >= 0 { return single; }
    // split the common exit (getFirstNonPHIIt: with the head bit); its outside predecessors go to the new block, and
    // the old exit block joins the region
    let neb = split_block_head(ceb, first_non_phi(ceb), "");
    var preds: i32[>..<] = [];
    each_pred(ceb) { p => preds.push(p); };
    for p in preds {
        if ce_in(p) { continue; }
        let t = block_terminator(p);
        for k in nops(t) { if op(t, k) == ceb { set_op(t, k, neb); } }
    }
    ce_blocks.push(ceb);
    return ceb;
}

// ---------------------------------------------------------------------------------------------
// LoopExtractor: port of llvm/lib/Transforms/IPO/LoopExtractor.cpp (LoopExtractorPass::run, runOnModule,
// runOnFunction, extractLoops, extractLoop). The LoopInfo snapshot of a function is kept while its loops are
// extracted (LLVM erases each extracted loop from it; the remaining siblings are unaffected).

var lx_num_loops: i64 = 0;

fn lx_extract_loop(l: i32) -> bool {
    let fv = block_func(loop_header(l));
    dt_get(fv, DT_DOM);
    ceac_init(fv);
    var bbs: i32[>..<] = [];
    for k in loop_nblocks(l) { bbs.push(loop_block(l, k)); }
    ce_init(bbs, true, false, false, true, false, false, -1, "", false, true);
    if !ce_is_eligible() { return false; }
    var ins: i32[>..<] = [];
    var outs: i32[>..<] = [];
    let nf = ce_extract_code_region(ins, outs);
    if nf < 0 { fatal("internal: CodeExtractor didn't extract an eligible loop"); }
    lx_num_loops -= 1;
    return true;
}

fn lx_extract_loops(ls: const i32[:]) -> bool {
    var changed = false;
    for l in ls {
        if !loop_is_simplify_form(l) { continue; }
        if lx_extract_loop(l) { changed = true; }
        if lx_num_loops == 0 { break; }
    }
    return changed;
}

fn lx_run_on_function(fv: i32) -> bool {
    if func_has_fn_attr(fv, AK_OptimizeNone) { return false; }
    if func_is_decl(fv) { return false; }
    li_get(fv);
    let nt = li_ntop(fv);
    if nt == 0 { return false; }
    dt_get(fv, DT_DOM);
    var changed = false;
    if nt > 1 {
        var ls: i32[>..<] = [];
        for k in nt { ls.push(li_top(fv, k)); }
        changed = lx_extract_loops(ls);
        li_invalidate(fv);
        return changed;
    }
    let tll = li_top(fv, 0);
    if loop_is_simplify_form(tll) {
        var should = false;
        let et = block_terminator(func_entry(fv));
        if iop(et) == OP_BR && term_succ(et, 0) != loop_header(tll) {
            should = true;
        } else {
            var ex: i32[>..<] = [];
            loop_exit_blocks(tll, ex);
            for b in ex { if iop(block_terminator(b)) != OP_RET { should = true; break; } }
        }
        if should {
            let r = lx_extract_loop(tll);
            li_invalidate(fv);
            return r;
        }
    }
    var subs: i32[>..<] = [];
    for k in loop_nsubs(tll) { subs.push(loop_sub(tll, k)); }
    changed = lx_extract_loops(subs);
    li_invalidate(fv);
    return changed;
}

// LoopExtractorPass::run(M) (arg: NumLoops, 0 = unlimited)
fn loop_extractor_run(m: i32, num_loops: i64) -> u32 {
    lx_num_loops = if num_loops == 0 { 0xFFFFFFFF } else { num_loops };
    if modules[m].first_func < 0 { return PA_ALL; }
    // the last function before the pass (the extracted ones come after it)
    let last = modules[m].last_func;
    var changed = false;
    var f = modules[m].first_func;
    loop {
        if lx_run_on_function(f) { changed = true; }
        if lx_num_loops == 0 { break; }
        if f == last { break; }
        f = globs[glob_of(f)].next;
    }
    return if changed { PA_NONE } else { PA_ALL };
}

// ---------------------------------------------------------------------------------------------
// BlockExtractor: port of llvm/lib/Transforms/IPO/BlockExtractor.cpp (BlockExtractorPass::run, loadFile,
// splitLandingPadPreds, runOnModule). The pass has no group of blocks of its own in opt: they come from
// -extract-blocks-file.

// splitLandingPadPreds(F)
fn bx_split_landing_pad_preds(fv: i32) {
    var bb = func_first_block(fv);
    while bb >= 0 {
        let ii = block_terminator(bb);
        if ii >= 0 && iop(ii) == OP_INVOKE {
            let lpad = invoke_unwind_dest(ii);
            var split = false;
            each_pred(lpad) { p =>
                let fnp = first_non_phi(p);
                if fnp >= 0 && iop(fnp) == OP_LANDINGPAD && p != bb { split = true; }
            };
            if split { split_landing_pad_predecessors(lpad, [bb], ".1", ".2", false, false, false); }
        }
        bb = block_next(bb);
    }
}

fn block_extractor_run(m: i32) -> u32 {
    var changed = false;
    var fns: i32[>..<] = [];
    var f = modules[m].first_func;
    while f >= 0 {
        if !func_is_decl(f) { bx_split_landing_pad_preds(f); }
        fns.push(f);
        f = globs[glob_of(f)].next;
    }
    // loadFile: lines "funcname bb1[;bb2..]"
    var groups: i32[>..<] = [];       // the blocks of every group, -1 after each group
    if flag_given("extract-blocks-file") && flag_str("extract-blocks-file").len > 0 {
        var text: u8[>..] = [];
        if !read_file(flag_str("extract-blocks-file"), text) { fatal("BlockExtractor couldn't load the file."); }
        var fnames: i32[>..<] = [];   // interned
        var bnames: i32[>..<] = [];   // the block names of each line, ';'-separated (interned)
        each_split(text, '\n') {
            var words: i32[>..<] = [];
            each_split(it, ' ') { if it.len > 0 { words.push(intern(it)); } };
            if words.len > 0 {
                if words.len != 2 { fatal("Invalid line format, expecting lines like: 'funcname bb1[;bb2..]'"); }
                var any = false;
                each_split(sbytes(words[1]), ';') { if it.len > 0 { any = true; } };
                if !any { fatal("Missing bbs name"); }
                fnames.push(words[0]);
                bnames.push(words[1]);
            }
        };
        for k in fnames.len {
            let fv = symtab_lookup(modules[m].symtab, fnames[k]);
            if fv < 0 || vals[fv].kind != VK_FUNC { fatal("Invalid function name specified in the input file"); }
            each_split(sbytes(bnames[k]), ';') {
                if it.len > 0 {
                    var found: i32 = -1;
                    var b = func_first_block(fv);
                    while b >= 0 { if vals[b].name >= 0 && val_name(b) == it { found = b; break; } b = block_next(b); }
                    if found < 0 { fatal("Invalid block name specified in the input file"); }
                    groups.push(found);
                }
            };
            groups.push(-1);
        }
    }
    // extract each group
    var bbs: i32[>..<] = [];
    var vec: i32[>..<] = [];
    for x in groups {
        if x >= 0 { bbs.push(x); continue; }
        vec.clear();
        for b in bbs {
            vec.push(b);
            let t = block_terminator(b);
            if iop(t) == OP_INVOKE { vec.push(invoke_unwind_dest(t)); }
            changed = true;
        }
        let fv = block_func(bbs[0]);
        ceac_init(fv);
        ce_init(vec, false, false, false, false, false, false, -1, "", false, true);
        var ins: i32[>..<] = [];
        var outs: i32[>..<] = [];
        ce_extract_code_region(ins, outs);
        bbs.clear();
    }
    if flag_bool("extract-blocks-erase-funcs", false) {
        for fv in fns { ig_delete_body(fv); }
        var g = modules[m].first_func;
        while g >= 0 { ig_set_linkage(g, LK_EXTERNAL); g = globs[glob_of(g)].next; }
        changed = true;
    }
    return if changed { PA_NONE } else { PA_ALL };
}
