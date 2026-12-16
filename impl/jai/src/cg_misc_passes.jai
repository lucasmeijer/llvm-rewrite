// Small codegen IR passes of llc's pipeline (codegen_pipeline.jai), and the guards of passes that are not ported:
// those detect exactly the IR the LLVM pass would change and fail loudly there (the pass is a no-op elsewhere).
//
//   UnreachableBlockElim        llvm/lib/CodeGen/UnreachableBlockElim.cpp (EliminateUnreachableBlocks,
//                               llvm/lib/Transforms/Utils/BasicBlockUtils.cpp)
//   ObjCARCContract (guard)     llvm/lib/Transforms/ObjCARC/ObjCARCContract.cpp: a no-op unless ModuleHasARC
//   IndirectBrExpand (guard)    llvm/lib/CodeGen/IndirectBrExpandPass.cpp: only with retpoline features
//   ReplaceWithVeclib           pass_replace_with_veclib.jai
//
// GCLowering / ShadowStackGCLowering, InlineAsmPrepare, SafeStack, StackProtector, DwarfEHPrepare, X86LowerAMXType
// and X86LowerAMXIntrinsics are full ports (registry_small_passes.jai, pass_safe_stack.jai, pass_stack_protector.jai,
// pass_dwarf_eh_prepare.jai, pass_x86_lower_amx_type.jai, pass_x86_lower_amx_intrinsics.jai).

// ---------------------------------------------------------------- UnreachableBlockElim

// EliminateUnreachableBlocks(F) (no DTU, KeepOneInputPHIs = false)
unreachable_block_elim_run :: (f: Value_Id) -> Preserved {
    reachable: Table(Value_Id, bool); reachable.allocator = temp;
    stack: [..] Value_Id; stack.allocator = temp;
    entry := fn_entry(f);
    table_set(*reachable, entry, true);
    array_add(*stack, entry);
    while stack.count {
        b := pop(*stack);
        t := block_terminator(b);
        if t == NONE continue;
        n := num_successors(t);
        for k: 0..cast(s64) n - 1 {
            s := get_successor(t, cast(u32) k);
            if !table_contains(*reachable, s) { table_set(*reachable, s, true); array_add(*stack, s); }
        }
    }
    dead: [..] Value_Id; dead.allocator = temp;
    for b: fn_blocks(f) if !table_contains(*reachable, b) array_add(*dead, b);
    if dead.count == 0 return PRESERVE_ALL;
    delete_dead_blocks(dead, null, false);
    // the legacy pass preserves the DominatorTree (stale but unchanged on the reachable part)
    pa: Preserved;
    preserve(*pa, .DOMTREE);
    return pa;
}

// ---------------------------------------------------------------- guards

cg_module_has_function :: (name: string) -> bool {
    return module_get_function(name) != NONE;   // (the symbol table: a scan of every function per function was quadratic)
}

// ObjCARCContract::run: `if (!ModuleHasARC(M)) return false`
objc_arc_contract_check :: (f: Value_Id) -> Preserved {
    names :: string.["llvm.objc.retain", "llvm.objc.release", "llvm.objc.autorelease",
        "llvm.objc.retainAutoreleasedReturnValue", "llvm.objc.retainBlock", "llvm.objc.autoreleaseReturnValue",
        "llvm.objc.autoreleasePoolPush", "llvm.objc.loadWeakRetained", "llvm.objc.loadWeak", "llvm.objc.destroyWeak",
        "llvm.objc.initWeak", "llvm.objc.copyWeak", "llvm.objc.retainedObject", "llvm.objc.unretainedObject",
        "llvm.objc.unretainedPointer", "llvm.objc.clang.arc.noop.use", "llvm.objc.clang.arc.use"];
    for names if cg_module_has_function(it) fatal("objc-arc-contract: modules using ObjC ARC intrinsics (%) are not supported yet", it);
    return PRESERVE_ALL;
}


// IndirectBrExpandPass: pass_indirectbr_expand.jai

// ReplaceWithVeclib: pass_replace_with_veclib.jai
