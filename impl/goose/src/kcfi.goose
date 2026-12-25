// kcfi: port of llvm/lib/Transforms/Instrumentation/KCFI.cpp (KCFIPass::run): calls with a "kcfi" operand bundle lose
// it; an indirect one gets a check of the 32-bit type hash in front of the callee and a llvm.debugtrap when it
// differs (SplitBlockAndInsertIfThen with createUnlikelyBranchWeights).
// Not ported (fail loudly): ARM / Thumb triples (the LSB clearing of the callee).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_iids;
import sroa;
import simplifycfg;
import ic_calls;
import ic_builder;
import cfi;
import autoupgrade;

// CallBase::isIndirectCall
fn kcfi_is_indirect(c: i32) -> bool {
    let v = cb_callee(c);
    if is_constant(v) { return false; }
    return vals[v].kind != VK_INLINEASM;
}
fn kcfi_bundle(c: i32) -> i64 {
    for k in cb_nbundles(c) { if sbytes(cb_bundle_tag(c, k)) == "kcfi" { return k; } }
    return -1;
}

// CallBase::removeOperandBundle(CB, ID): CallInst::Create(CI, Bundles) (an unattached, unnamed copy)
fn kcfi_remove_bundle(ci: i32, idx: i64) -> i32 {
    let na = cb_nargs(ci);
    var opsv: i32[>..<] = [];
    for k in na { opsv.push(cb_arg(ci, k)); }
    var pairs: i32[>..<] = [];
    for k in cb_nbundles(ci) {
        if k == idx { continue; }
        let b = cb_bundle_begin(ci, k);
        let n = cb_bundle_count(ci, k);
        for j in n { opsv.push(op(ci, b + j)); }
        pairs.push(cb_bundle_tag(ci, k));
        pairs.push(n as i32);
    }
    opsv.push(cb_callee(ci));
    let nc = create_inst(OP_CALL, vals[ci].ty, opsv);
    let ni = inst_of(nc);
    let oi = inst_of(ci);
    insts[ni].ty2 = insts[oi].ty2;
    insts[ni].pred = insts[oi].pred;
    insts[ni].cc = insts[oi].cc;
    insts[ni].fmf = insts[oi].fmf;
    insts[ni].flags = insts[oi].flags;
    insts[ni].attrs = insts[oi].attrs;
    cb_set_bundles(nc, na, pairs, 0);
    return nc;
}

// KCFIPass::run(F, AM)
fn kcfi_run(fv: i32) -> u32 {
    let m = globs[glob_of(fv)].module;
    if !lto_module_flag_present(m, "kcfi") { return PA_ALL; }
    var calls: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if iop(i) == OP_CALL && kcfi_bundle(i) >= 0 { calls.push(i); } i = inst_next(i); }
        bb = block_next(bb);
    }
    if calls.len == 0 { return PA_ALL; }
    if aset_find_str(alist_fn(func_attrs(fv)), "patchable-function-prefix") >= 0 {
        write_stderr("error: -fpatchable-function-entry=N,M, where M>0 is not compatible with -fsanitize=kcfi on this target\n");
        exit(1);
    }
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    if starts_with(t, "arm") || starts_with(t, "thumb") { fatal("kcfi: ARM / Thumb targets are not ported yet"); }
    let weights = md_get(MK_TUPLE, -1, [md_string("branch_weights"), md_value(c_int(T_I32, 1)), md_value(c_int(T_I32, 1048575))], false);
    for ci in calls {
        let b = kcfi_bundle(ci);
        let bop = op(ci, cb_bundle_begin(ci, b));
        let hash = cint_lo(bop) & 0xFFFFFFFF;
        // CallBase::removeOperandBundle(CI, OB_kcfi, CI): the new call goes right before CI
        let nc = kcfi_remove_bundle(ci, b);
        inst_insert_before(nc, ci);
        // (CallInst::Create names it while CI still has the name: it is uniquified)
        if vals[ci].name >= 0 { var nm: u8[>..] = []; nm.append(val_name(ci)); set_name(nc, nm); }
        ic::inst_copy_metadata(nc, ci);
        rauw(ci, nc);
        inst_erase_from_parent(ci);
        if !kcfi_is_indirect(nc) { continue; }
        // IRBuilder<> Builder(Call)
        irb_set_before(nc);
        let saved_prefixed = irb_prefixed;
        irb_prefixed = false;
        let fptr = cb_callee(nc);
        let idx: i32[1] = [c_int(T_I32, -1)];
        let hp = irb_gep(T_I32, fptr, idx[..], GEP_INBOUNDS | GEP_NUSW, "", false);
        let ld = irb_load(T_I32, hp, 4, false, "", false);
        let cmp = create_inst(OP_ICMP, T_I1, [ld, c_int(T_I32, hash as! i64)]);
        insts[inst_of(cmp)].pred = 33;   // ICMP_NE
        irb_insert(cmp, "", false);
        let then_term = split_block_and_insert_if_then(cmp, nc, false, weights);
        // Builder.SetInsertPoint(ThenTerm); CreateIntrinsic(debugtrap)
        irb_set_before(then_term);
        let none: i32[0] = [];
        irb_intrinsic_call(IID_debugtrap as i64, none[..], none[..], none[..]);
        irb_prefixed = saved_prefixed;
    }
    return PA_NONE;
}
