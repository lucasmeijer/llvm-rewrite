// MachineCycleInfo: the cycle forest of the machine function (also irreducible cycles), for MachineSink.
// Port of llvm/include/llvm/ADT/GenericCycleImpl.h (GenericCycleInfoCompute::run / dfs,
// moveTopLevelCycleToNewParent) over MachineBasicBlocks; the IR version is cycle_info.jai. Recomputed from scratch
// (no incremental splitCriticalEdge update: the result is the same).

Mcyc_Row :: struct {
    parent: u32 = NONE;
    top: u32 = NONE;
    depth: u32;
    entries: [..] Mbb;   // [0] = header
    blocks: [..] Mbb;
    children: [..] u32;
}

mcyc: struct {
    cycles: [..] Mcyc_Row;
    top_level: [..] u32;
    block_map: [..] u32;   // innermost cycle of a block (NONE = none)
};

mcyc_for :: inline (b: Mbb) -> u32 { return ifx b < mcyc.block_map.count then mcyc.block_map[b] else NONE; }
mcyc_header :: inline (c: u32) -> Mbb { return mcyc.cycles[c].entries[0]; }
mcyc_is_reducible :: inline (c: u32) -> bool { return mcyc.cycles[c].entries.count == 1; }
mcyc_depth :: (b: Mbb) -> u32 { c := mcyc_for(b); return ifx c == NONE then 0 else mcyc.cycles[c].depth; }
mcyc_contains :: (c: u32, b: Mbb) -> bool {
    inner := mcyc_for(b);
    while inner != NONE { if inner == c return true; inner = mcyc.cycles[inner].parent; }
    return false;
}

// GenericCycleInfoCompute::run (all arrays in temp)
mcyc_compute :: () {
    mcyc = .{};
    mcyc.cycles.allocator = temp; mcyc.top_level.allocator = temp; mcyc.block_map.allocator = temp;
    n := mfn.blocks.count;
    array_resize(*mcyc.block_map, n, initialize = false);
    for * mcyc.block_map it.* = NONE;
    Dfs_Info :: struct { start: u32; end: u32; }
    dfs: [..] Dfs_Info; dfs.allocator = temp;
    array_resize(*dfs, n);
    preorder: [..] Mbb; preorder.allocator = temp;
    if mfn.first_block == MI_NONE return;
    {
        tree_stack: [..] s64; tree_stack.allocator = temp;
        trav: [..] Mbb; trav.allocator = temp;
        counter: u32 = 0;
        array_add(*trav, mfn.first_block);
        while trav.count {
            b := trav[trav.count - 1];
            info := *dfs[b];
            if info.start == 0 {
                counter += 1;
                info.start = counter;
                array_add(*tree_stack, trav.count);
                for mfn.blocks[b].succs array_add(*trav, it);
                array_add(*preorder, b);
            } else {
                if tree_stack[tree_stack.count - 1] == trav.count {
                    info.end = counter;
                    tree_stack.count -= 1;
                }
                trav.count -= 1;
            }
        }
    }
    is_ancestor :: (a: Dfs_Info, o: Dfs_Info) -> bool { return a.start <= o.start && o.end <= a.end; }

    work: [..] Mbb; work.allocator = temp;
    for < header: preorder {
        cand := dfs[header];
        for mfn.blocks[header].preds if is_ancestor(cand, dfs[it]) array_add(*work, it);
        if work.count == 0 continue;

        nc := cast(u32) mcyc.cycles.count;
        row: Mcyc_Row;
        row.entries.allocator = temp; row.blocks.allocator = temp; row.children.allocator = temp;
        array_add(*mcyc.cycles, row);
        mcyc.cycles[nc].top = nc;
        array_add(*mcyc.cycles[nc].entries, header);
        array_add(*mcyc.cycles[nc].blocks, header);
        mcyc.block_map[header] = nc;

        process_preds :: (nc: u32, b: Mbb, cand: Dfs_Info, dfs: [] Dfs_Info, work: *[..] Mbb) {
            is_entry := false;
            for mfn.blocks[b].preds {
                pd := dfs[it];
                if is_ancestor(cand, pd) array_add(work, it);
                else if pd.start == 0 {}
                else is_entry = true;
            }
            if is_entry array_add(*mcyc.cycles[nc].entries, b);
        }

        while work.count {
            b := pop(*work);
            if b == header continue;
            bc := mcyc.block_map[b];
            if bc != NONE {
                bp := mcyc.cycles[bc].top;
                if bp != nc {
                    // moveTopLevelCycleToNewParent(NewCycle, BlockParent)
                    for mcyc.top_level if it == bp {
                        mcyc.top_level[it_index] = mcyc.top_level[mcyc.top_level.count - 1];
                        mcyc.top_level.count -= 1;
                        break;
                    }
                    array_add(*mcyc.cycles[nc].children, bp);
                    mcyc.cycles[bp].parent = nc;
                    st: [..] u32; st.allocator = temp;
                    array_add(*st, bp);
                    while st.count {
                        x := pop(*st);
                        mcyc.cycles[x].top = nc;
                        for mcyc.cycles[x].children array_add(*st, it);
                    }
                    for mcyc.cycles[bp].blocks array_add(*mcyc.cycles[nc].blocks, it);
                    for e: mcyc.cycles[bp].entries process_preds(nc, e, cand, dfs, *work);
                }
            } else {
                mcyc.block_map[b] = nc;
                array_add(*mcyc.cycles[nc].blocks, b);
                process_preds(nc, b, cand, dfs, *work);
            }
        }
        array_add(*mcyc.top_level, nc);
    }
    update_depth :: (c: u32) {
        p := mcyc.cycles[c].parent;
        mcyc.cycles[c].depth = ifx p != NONE then mcyc.cycles[p].depth + 1 else 1;
        for mcyc.cycles[c].children update_depth(it);
    }
    for t: mcyc.top_level {
        mcyc.cycles[t].parent = NONE;
        update_depth(t);
    }
}
