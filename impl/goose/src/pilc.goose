// PartiallyInlineLibCalls: port of llvm/lib/Transforms/Scalar/PartiallyInlineLibCalls.cpp (optimizeSQRT,
// runPartiallyInlineLibCalls; the legacy pass llc runs and PartiallyInlineLibCallsPass::run), with
// X86TTIImpl::isFCmpOrdCheaperThanFCmpZero (false) and BasicTTIImpl::haveFastSqrt.
// The DominatorTree is updated (lazily, through the DomTreeUpdater) only when it is available, as in LLVM.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import domtree;
import dtu;
import cfgutil;
import tli;
import gen_tli;
import tti;
import tti_x86;
import gen_attrs;
import gen_iids;
import ipoutil;
import bfi;
import constfold;
import apfloat;
import loopsimplify;
import simplifycfg;
import aggressive_instcombine;
import simplify_libcalls_str;
import sroa;
import ic_fp_addsub;

// TTI.haveFastSqrt(Ty)
fn pilc_have_fast_sqrt(ty: i32) -> bool {
    if tti_kind != TTI_X86 { return false; }
    if !tti_is_type_legal(ty) { return false; }
    let k = types[ty_scalar(ty)].kind as i64;
    if k == TK_FLOAT || k == TK_DOUBLE || k == TK_X86_FP80 { return true; }
    if k == TK_FP128 { return false; }
    fatal("partially-inline-libcalls: haveFastSqrt of a half / bfloat type is not ported yet");
    return false;
}

// optimizeSQRT: returns the block the outer loop continues with (JoinBB), or -1 if nothing changed
fn pilc_optimize_sqrt(call: i32, cur: i32) -> i32 {
    if call_only_reads_memory(call) { return -1; }
    let ty = vals[call].ty;
    let nx = inst_next(call);
    // IRBuilder<> Builder(Call->getNextNode())
    irb_set_prefix("");
    irb_set_before(nx);
    let lib_term = split_block_and_insert_if_then(c_int(T_I1, 1), nx, false, -1);
    let cur_term = block_terminator(cur);
    // swapSuccessors (no branch weights yet)
    let s0 = term_succ(cur_term, 0);
    let s1 = term_succ(cur_term, 1);
    term_set_succ(cur_term, 0, s1);
    term_set_succ(cur_term, 1, s0);
    let join = term_succ(lib_term, 0);
    set_name(join, block_name_plus(cur, ".split"));
    irb_set_at(join, block_first(join), true);
    let phi = irb_phi(ty, 2, "");
    rauw(call, phi);
    let lib_bb = inst_parent(lib_term);
    set_name(lib_bb, "call.sqrt");
    irb_set_before(lib_term);
    let lib_call = irb_insert(inst_clone(call), "", false);
    // setDoesNotAccessMemory
    ic::call_add_fn_attr(call, attr_int(AK_Memory, 0));
    // CreateFCmpOGE(Call->getOperand(0), ConstantFP::get(Ty, 0.0)) (X86: isFCmpOrdCheaperThanFCmpZero is false)
    irb_set_before(cur_term);
    let fc = create_inst(OP_FCMP, T_I1, [op(call, 0), ic::c_fp_zero_ty(ty, false)]);
    insts[inst_of(fc)].pred = 3;   // FCMP_OGE
    irb_insert(fc, "", false);
    br_set_cond(cur_term, fc);
    let has_ec, ec = bf_entry_count(block_func(cur));
    if !flag_bool("profcheck-disable-metadata-fixes", false) && has_ec {
        // MDBuilder::createLikelyBranchWeights(): (1 << 20) - 1, 1
        let i1 = c_int(T_I32, 1048575);
        let i2 = c_int(T_I32, 1);
        let ops: i32[3] = [md_string("branch_weights"), md_value(i1), md_value(i2)];
        inst_set_md(cur_term, MDK_PROF, md_get(MK_TUPLE, -1, ops[..], false));
    }
    phi_add_incoming(phi, call, cur);
    phi_add_incoming(phi, lib_call, lib_bb);
    return join;
}

fn pilc_run(fv: i32) -> u32 {
    tli_cur_fn = fv;
    let have_dt = dt_valid(fv, DT_DOM);
    dtu_begin(fv, true, false, true);
    cu_dtu = have_dt;
    var changed = false;
    var bb = func_first_block(fv);
    while bb >= 0 {
        let cur = bb;
        bb = block_next(bb);
        var i = block_first(cur);
        while i >= 0 {
            let c = i;
            i = inst_next(i);
            if iop(c) != OP_CALL { continue; }
            let cf = called_function(c);
            if cf < 0 { continue; }
            if call_is_nobuiltin(c) || call_is_strictfp(c) { continue; }
            if is_musttail(c) { continue; }
            if gv_has_local_linkage(cf) { continue; }
            let lf = tli_lib_func_available(cf);
            if lf < 0 { continue; }
            if lf == LF_sqrtf || lf == LF_sqrt {
                if pilc_have_fast_sqrt(vals[c].ty) {
                    let j = pilc_optimize_sqrt(c, cur);
                    if j >= 0 { bb = j; changed = true; break; }
                }
            }
        }
    }
    cu_dtu = false;
    dtu_end();
    if !changed { return PA_ALL; }
    return (1 as u32) << A_DOMTREE;
}
