// Small codegen IR passes of llc's pipeline, and the checks that make the passes not ported yet fail loudly.
// UnreachableBlockElim: port of llvm/lib/CodeGen/UnreachableBlockElim.cpp (UnreachableBlockElimLegacyPass ->
// llvm::EliminateUnreachableBlocks, llvm/lib/Transforms/Utils/BasicBlockUtils.cpp).
// GCLowering: port of llvm/lib/CodeGen/GCRootLowering.cpp (LowerIntrinsics::runOnFunction, DoLowering,
// InsertRootInitializers, CouldBecomeSafePoint).
// The cg_check_* functions encode when these passes change IR (and fail loudly then):
//   ExpandIRInsts (llvm/lib/CodeGen/ExpandIRInsts.cpp runImpl's ShouldHandleInst, with X86's
//     MaxDivRemBitWidthSupported = MaxLargeFPConvertBitWidthSupported = 128 and FREM a LibCall or Promote),
//   AtomicExpand (llvm/lib/CodeGen/AtomicExpandPass.cpp), X86LowerAMXIntrinsics / X86LowerAMXType,
//   PostInlineEntryExitInstrumenter (llvm/lib/Transforms/Utils/EntryExitInstrumenter.cpp),
//   ScalarizeMaskedMemIntrin (llvm/lib/Transforms/Scalar/ScalarizeMaskedMemIntrin.cpp),
//   ExpandReductions (llvm/lib/CodeGen/ExpandReductions.cpp with X86TTIImpl::shouldExpandReduction),
//   DwarfEHPrepare (llvm/lib/CodeGen/DwarfEHPrepare.cpp), InlineAsmPrepare (llvm/lib/CodeGen/InlineAsmPrepare.cpp).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import cfgutil;
import gen_iids;
import gen_attrs;

fn cgs_np(what: const u8[:]) {
    fatal(str("llc: ", what, " is not implemented yet in the Goose llc"));
}

// llvm::EliminateUnreachableBlocks(F): depth-first marking from the entry, then DeleteDeadBlocks of the rest in
// function order.
fn unreachable_block_elim_run(fv: i32) -> u32 {
    var seen: bool[>..<] = [];
    for k in 0..func_max_block_number(fv) { seen.push(false); }
    var stack: i32[>..<] = [];
    let e = func_entry(fv);
    seen[block_number(e)] = true;
    stack.push(e);
    while stack.len > 0 {
        let b = stack.pop();
        let n = block_nsucc(b);
        for k in 0..n {
            let s = block_succ(b, k);
            if !seen[block_number(s)] { seen[block_number(s)] = true; stack.push(s); }
        }
    }
    var dead: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 {
        if !seen[block_number(b)] { dead.push(b); }
        b = block_next(b);
    }
    if dead.len == 0 { return PA_ALL; }
    cu_delete_dead_blocks(dead, false);
    // UnreachableBlockElimPass::run: preserves the DominatorTree
    return (1 as u32) << A_DOMTREE;
}

fn cgs_int_bits(t: i32) -> i64 {
    let s = ty_scalar(t);
    if ty_is_int(s) { return ty_bits(s); }
    return 0;
}

fn cg_check_expand_ir_insts(fv: i32) {
    each_inst(fv) { i =>
        let t = vals[i].ty;
        if types[t].kind != TK_SVEC {
            let o = iop(i);
            if (o == OP_UDIV || o == OP_SDIV || o == OP_UREM || o == OP_SREM) && cgs_int_bits(t) > 128 { cgs_np("expand-ir-insts (div/rem wider than 128 bits)"); }
            if (o == OP_FPTOUI || o == OP_FPTOSI) && cgs_int_bits(t) > 128 { cgs_np("expand-ir-insts (fp-to-int wider than 128 bits)"); }
            if (o == OP_UITOFP || o == OP_SITOFP) && cgs_int_bits(vals[op(i, 0)].ty) > 128 { cgs_np("expand-ir-insts (int-to-fp wider than 128 bits)"); }
            let id = inst_iid(i);
            if (id == IID_fptoui_sat || id == IID_fptosi_sat) && cgs_int_bits(t) > 128 { cgs_np("expand-ir-insts (saturating fp-to-int wider than 128 bits)"); }
        }
    };
}

fn cg_check_atomic_expand(fv: i32) {
    each_inst(fv) { i =>
        let o = iop(i);
        if o == OP_ATOMICRMW || o == OP_CMPXCHG { cgs_np("atomic-expand (atomicrmw / cmpxchg)"); }
        if (o == OP_LOAD || o == OP_STORE) && insts[inst_of(i)].ord != 0 { cgs_np("atomic-expand (atomic load / store)"); }
    };
}

fn cg_check_amx(fv: i32) {
    each_inst(fv) { i =>
        if types[vals[i].ty].kind == TK_X86_AMX { cgs_np("x86-lower-amx-type (x86_amx values)"); }
        for k in nops(i) {
            let v = op(i, k);
            if v >= 0 && types[vals[v].ty].kind == TK_X86_AMX { cgs_np("x86-lower-amx-type (x86_amx values)"); }
        }
    };
}

fn cg_check_post_inline_ee(fv: i32) {
    if func_has_fn_attr(fv, AK_Naked) { return; }
    let s = alist_fn(func_attrs(fv));
    for key in ["instrument-function-entry-inlined", "instrument-function-exit-inlined"] {
        let a = aset_find_str(s, key);
        if a >= 0 && attrs[a].sval >= 0 && sbytes(attrs[a].sval).len > 0 { cgs_np("post-inline-ee-instrument"); }
    }
}

fn cg_check_scalarize_masked(fv: i32) {
    each_inst(fv) { i =>
        let id = inst_iid(i);
        if id == IID_masked_load || id == IID_masked_store || id == IID_masked_gather || id == IID_masked_scatter ||
           id == IID_masked_expandload || id == IID_masked_compressstore ||
           id == IID_experimental_vector_histogram_add || id == IID_experimental_vector_histogram_uadd_sat ||
           id == IID_experimental_vector_histogram_umin || id == IID_experimental_vector_histogram_umax {
            cgs_np("scalarize-masked-mem-intrin (masked memory intrinsics)");
        }
    };
}

fn cg_check_expand_reductions(fv: i32) {
    each_inst(fv) { i =>
        let id = inst_iid(i);
        if id == IID_vector_reduce_fadd || id == IID_vector_reduce_fmul || id == IID_vector_reduce_add ||
           id == IID_vector_reduce_and || id == IID_vector_reduce_or || id == IID_vector_reduce_xor ||
           id == IID_vector_reduce_fmax || id == IID_vector_reduce_fmin || id == IID_vector_reduce_fmaximum ||
           id == IID_vector_reduce_fminimum {
            cgs_np("expand-reductions");
        }
    };
}

fn cg_check_dwarf_eh_prepare(fv: i32) {
    each_inst(fv) { i => if iop(i) == OP_RESUME { cgs_np("dwarf-eh-prepare (resume)"); } };
}

fn cg_check_inline_asm_prepare(fv: i32) {
    var b = func_first_block(fv);
    while b >= 0 {
        let t = block_terminator(b);
        if t >= 0 && iop(t) == OP_CALLBR && types[vals[t].ty].kind != TK_VOID && vals[t].first_use >= 0 { cgs_np("inline-asm-prepare (callbr with a result)"); }
        b = block_next(b);
    }
}

// CouldBecomeSafePoint(I)
fn gcl_could_become_safe_point(i: i32) -> bool {
    let o = iop(i);
    if o == OP_ALLOCA || o == OP_GEP || o == OP_STORE || o == OP_LOAD { return false; }
    if o == OP_CALL && inst_iid(i) == IID_gcroot { return false; }
    return true;
}
// LowerIntrinsics::runOnFunction: DoLowering(F, Strategy) for a function with a GC
fn gc_lowering_run(fv: i32) -> bool {
    if globs[glob_of(fv)].gc < 0 { return false; }
    var roots: i32[>..<] = [];
    var changed = false;
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            let nx = inst_next(i);
            let id = inst_iid(i);
            if id == IID_gcwrite {
                // a simple store of the value through the slot
                let st = create_inst(OP_STORE, T_VOID, [cb_arg(i, 0), cb_arg(i, 2)]);
                insts[inst_of(st)].align = (log2_exact(dl_align(vals[cb_arg(i, 0)].ty as i32, true)) + 1) as u8;
                inst_insert_before(st, i);
                rauw(i, st);
                inst_erase_from_parent(i);
                changed = true;
            } else if id == IID_gcread {
                let ld = create_inst(OP_LOAD, vals[i].ty as i32, [cb_arg(i, 1)]);
                insts[inst_of(ld)].align = (log2_exact(dl_align(vals[i].ty as i32, true)) + 1) as u8;
                inst_insert_before(ld, i);
                cu_take_name(ld, i);
                rauw(i, ld);
                inst_erase_from_parent(i);
                changed = true;
            } else if id == IID_gcroot {
                let a = strip_ptr_casts(cb_arg(i, 0));
                if !(is_inst(a) && iop(a) == OP_ALLOCA) { fatal("gc-lowering: llvm.gcroot of a non-alloca"); }
                roots.push(a);
            }
            i = nx;
        }
        b = block_next(b);
    }
    if roots.len == 0 { return changed; }
    // InsertRootInitializers: stores in the entry block before the first possible safe point count as initializers
    var ip = block_first(func_entry(fv));
    while ip >= 0 && iop(ip) == OP_ALLOCA { ip = inst_next(ip); }
    var inited: i32[>..<] = [];
    while ip >= 0 && !gcl_could_become_safe_point(ip) {
        if iop(ip) == OP_STORE {
            let a = strip_ptr_casts(op(ip, 1));
            if is_inst(a) && iop(a) == OP_ALLOCA && position(inited, a) < 0 { inited.push(a); }
        }
        ip = inst_next(ip);
    }
    for r in roots {
        if position(inited, r) >= 0 { continue; }
        // new StoreInst(null of the allocated pointer type, Root, std::next(Root))
        let at = insts[inst_of(r)].ty2;
        let st = create_inst(OP_STORE, T_VOID, [c_null(at), r]);
        insts[inst_of(st)].align = (log2_exact(dl_align(at, true)) + 1) as u8;
        inst_insert_before(st, inst_next(r));
        changed = true;
    }
    return changed;
}
