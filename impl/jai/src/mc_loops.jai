// Machine CFG analyses: MachineDominatorTree, MachinePostDominatorTree, MachineLoopInfo.
// Ported from llvm/include/llvm/Support/GenericDomTreeConstruction.h (SemiNCAInfo: runDFS, runSemiNCA, FindRoots,
// RemoveRedundantRoots, CalculateFromScratch — full recalculation only, no incremental updates),
// llvm/include/llvm/Support/GenericDomTree.h (dominates, findNearestCommonDominator, updateDFSNumbers),
// llvm/include/llvm/Support/GenericLoopInfoImpl.h (analyze; the queries) and llvm/lib/CodeGen/MachineLoopInfo.cpp
// (findLoopPreheader, getTopBlock/getBottomBlock, isLegalToHoistInto).
//
// One machine function at a time, like `mfn`: the trees are the globals `mdt` / `mpdt`, MachineLoopInfo is the
// global `mloops` (a Loop_Info of loop_info.jai whose "blocks" are Mbb ids, so li_header / li_parent /
// li_loop_for / li_contains / li_depth / li_blocks / li_subloops work unchanged; the IR-only queries of loop_info.jai
// — preheader, latch, exiting blocks — have mloop_* versions here). All three are recomputed explicitly
// (mdt_compute / mpdt_compute / mloop_compute) after a CFG change; nothing updates them incrementally.

Mdt_Node :: struct {
    block: Mbb = MI_NONE;       // MI_NONE = the post-dominator tree's virtual root
    idom: s32 = -1;
    level: u32;
    first_child: s32 = -1;
    last_child: s32 = -1;
    sibling: s32 = -1;
    dfs_in, dfs_out: u32;
}

Mdom_Tree :: struct {
    post: bool;
    nodes: [..] Mdt_Node;
    node_of: [..] s32;          // by Mbb id (+1 for the post tree's virtual root at 0), -1 = not in the tree
    roots: [..] Mbb;
    root_node: s32 = -1;
}

mdt: Mdom_Tree;
mpdt: Mdom_Tree;

// ---------------------------------------------------------------- node API

mdt_node :: inline (dt: *Mdom_Tree, b: Mbb) -> s32 {
    k := ifx b == MI_NONE then cast(s64) 0 else cast(s64) b + 1;
    if k >= dt.node_of.count return -1;
    return dt.node_of[k];
}
mdt_idom_block :: (dt: *Mdom_Tree, b: Mbb) -> Mbb {
    n := mdt_node(dt, b);
    if n < 0 || dt.nodes[n].idom < 0 return MI_NONE;
    return dt.nodes[dt.nodes[n].idom].block;
}
// children of b's node in LLVM's order (DomTreeNodeBase::children)
mdt_children :: (dt: *Mdom_Tree, b: Mbb) -> [..] Mbb {
    r: [..] Mbb; r.allocator = temp;
    n := mdt_node(dt, b);
    if n < 0 return r;
    c := dt.nodes[n].first_child;
    while c >= 0 { array_add(*r, dt.nodes[c].block); c = dt.nodes[c].sibling; }
    return r;
}
mdt_level :: (dt: *Mdom_Tree, b: Mbb) -> u32 { n := mdt_node(dt, b); return ifx n >= 0 then dt.nodes[n].level else 0; }
mdt_is_reachable :: (dt: *Mdom_Tree, b: Mbb) -> bool { return mdt_node(dt, b) >= 0; }

mdt_create_node :: (dt: *Mdom_Tree, b: Mbb, idom: s32) -> s32 {
    nd: Mdt_Node;
    nd.block = b;
    nd.idom = idom;
    nd.level = ifx idom >= 0 then dt.nodes[idom].level + 1 else 0;
    id := cast(s32) dt.nodes.count;
    array_add(*dt.nodes, nd);
    k := ifx b == MI_NONE then cast(s64) 0 else cast(s64) b + 1;
    dt.node_of[k] = id;
    if idom >= 0 {
        if dt.nodes[idom].last_child < 0 dt.nodes[idom].first_child = id;
        else dt.nodes[dt.nodes[idom].last_child].sibling = id;
        dt.nodes[idom].last_child = id;
    }
    return id;
}

// dominates(A, B) on blocks (unreachable B: true, as LLVM's "B unreachable" answer; unreachable A: false)
mdt_dominates_nodes :: (dt: *Mdom_Tree, a: s32, b: s32) -> bool {
    if b == a return true;
    if b < 0 return true;
    if a < 0 return false;
    return dt.nodes[b].dfs_in >= dt.nodes[a].dfs_in && dt.nodes[b].dfs_out <= dt.nodes[a].dfs_out;
}
mdt_dominates :: (a: Mbb, b: Mbb) -> bool { if a == b return true; return mdt_dominates_nodes(*mdt, mdt_node(*mdt, a), mdt_node(*mdt, b)); }
mdt_properly_dominates :: (a: Mbb, b: Mbb) -> bool { if a == b return false; return mdt_dominates(a, b); }
mpdt_dominates :: (a: Mbb, b: Mbb) -> bool { if a == b return true; return mdt_dominates_nodes(*mpdt, mdt_node(*mpdt, a), mdt_node(*mpdt, b)); }
mpdt_properly_dominates :: (a: Mbb, b: Mbb) -> bool { if a == b return false; return mpdt_dominates(a, b); }

// MachineDominatorTree::dominates(const MachineInstr *A, const MachineInstr *B): same block -> instruction order
mdt_dominates_instr :: (a: Mi, b: Mi) -> bool {
    ba := mfn.instrs[a].parent; bb := mfn.instrs[b].parent;
    if ba != bb return mdt_dominates(ba, bb);
    // Loop through the basic block until we find A or B.
    i := mbb(ba).first;
    while i != MI_NONE && i != a && i != b i = mfn.instrs[i].next;
    return i == a;
}

// findNearestCommonDominator(A, B)
mdt_find_nca_tree :: (dt: *Mdom_Tree, a: Mbb, b: Mbb) -> Mbb {
    if !dt.post {
        e := mfn.first_block;
        if a == e || b == e return e;
    }
    na := mdt_node(dt, a); nb := mdt_node(dt, b);
    if na < 0 || nb < 0 return MI_NONE;
    while na != nb {
        if dt.nodes[na].level < dt.nodes[nb].level { t := na; na = nb; nb = t; }
        na = dt.nodes[na].idom;
    }
    return dt.nodes[na].block;
}
mdt_find_nca :: (a: Mbb, b: Mbb) -> Mbb { return mdt_find_nca_tree(*mdt, a, b); }
mpdt_find_nca :: (a: Mbb, b: Mbb) -> Mbb { return mdt_find_nca_tree(*mpdt, a, b); }

// updateDFSNumbers
mdt_update_dfs_numbers :: (dt: *Mdom_Tree) {
    root := dt.root_node;
    if root < 0 return;
    Frame :: struct { n: s32; child: s32; }
    stack: [..] Frame; stack.allocator = temp;
    array_add(*stack, .{root, dt.nodes[root].first_child});
    num: u32 = 0;
    dt.nodes[root].dfs_in = num; num += 1;
    while stack.count {
        top := *stack[stack.count - 1];
        if top.child < 0 {
            dt.nodes[top.n].dfs_out = num; num += 1;
            stack.count -= 1;
        } else {
            c := top.child;
            top.child = dt.nodes[c].sibling;
            array_add(*stack, .{c, dt.nodes[c].first_child});
            dt.nodes[c].dfs_in = num; num += 1;
        }
    }
}

// ---------------------------------------------------------------- SemiNCA

Mdt_Info :: struct {
    dfs_num_plus1: u32;
    parent: u32;
    semi: u32;
    label: u32;
    idom: Mbb = MI_NONE;
    rev_children_start: u32;
}
Mdt_Snca :: struct {
    dt: *Mdom_Tree;
    num_to_node: [..] Mbb;
    infos: [..] Mdt_Info;      // by Mbb id + 1 (0 = virtual root)
    reverse_children: [..] struct { parent: u32; next: u32; };
}
mdt_snca_make :: (dt: *Mdom_Tree) -> Mdt_Snca {
    s: Mdt_Snca; s.dt = dt;
    s.num_to_node.allocator = temp; s.infos.allocator = temp; s.reverse_children.allocator = temp;
    array_resize(*s.infos, mfn.blocks.count + 1);
    return s;
}
mdt_snca_clear :: (s: *Mdt_Snca) {
    s.num_to_node.count = 0;
    for * s.infos it.* = .{};
    s.reverse_children.count = 0;
}
mdt_info :: inline (s: *Mdt_Snca, b: Mbb) -> *Mdt_Info { return *s.infos[ifx b == MI_NONE then cast(s64) 0 else cast(s64) b + 1]; }

// getChildren<Direction>: forward = successors in reverse (so the LIFO worklist visits them in order),
// inverse = predecessors in order
mdt_graph_children :: (b: Mbb, inverse: bool, out: *[..] Mbb) {
    out.count = 0;
    if !inverse { s := mbb(b).succs; k := s.count; while k > 0 { k -= 1; array_add(out, s[k]); } }
    else for mbb(b).preds array_add(out, it);
}

// runDFS<IsReverse>(V, LastNum, AlwaysDescend, AttachToNum, SuccOrder)
mdt_snca_run_dfs :: (s: *Mdt_Snca, v: Mbb, last_num_in: u32, attach_to: u32, reverse := false, succ_order: [] u32 = .[]) -> u32 {
    last_num := last_num_in;
    Item :: struct { b: Mbb; parent: u32; }
    wl: [..] Item; wl.allocator = temp;
    array_add(*wl, .{v, attach_to});
    mdt_info(s, v).parent = attach_to;
    children: [..] Mbb; children.allocator = temp;
    while wl.count {
        top := pop(*wl);
        bi := mdt_info(s, top.b);
        array_add(*s.reverse_children, .{top.parent, bi.rev_children_start});
        bi.rev_children_start = cast(u32) s.reverse_children.count;
        if bi.dfs_num_plus1 != 0 continue;
        bi.parent = top.parent;
        num := last_num; last_num += 1;
        bi.semi = num; bi.label = num;
        bi.dfs_num_plus1 = num + 1;
        array_add(*s.num_to_node, top.b);
        direction := reverse != s.dt.post;
        mdt_graph_children(top.b, direction, *children);
        if succ_order.count && children.count > 1 {
            for i: 1..children.count-1 {
                x := children[i];
                kx := succ_order[x];
                j := i - 1;
                while j >= 0 {
                    if succ_order[children[j]] <= kx break;
                    children[j + 1] = children[j]; j -= 1;
                }
                children[j + 1] = x;
            }
        }
        for c: children array_add(*wl, .{c, num});
    }
    return last_num;
}

mdt_snca_eval :: (s: *Mdt_Snca, v: u32, last_linked: u32, stack: *[..] *Mdt_Info) -> u32 {
    vi := mdt_info(s, s.num_to_node[v]);
    if vi.parent < last_linked return vi.label;
    stack.count = 0;
    while true {
        array_add(stack, vi);
        vi = mdt_info(s, s.num_to_node[vi.parent]);
        if vi.parent < last_linked break;
    }
    pi := vi;
    plabel := pi.label;
    while true {
        vi = pop(stack);
        vi.parent = pi.parent;
        vlabel := vi.label;
        if plabel < vlabel vi.label = plabel;
        else plabel = vlabel;
        pi = vi;
        if stack.count == 0 break;
    }
    return vi.label;
}

mdt_snca_run :: (s: *Mdt_Snca) {
    n := cast(u32) s.num_to_node.count;
    idoms := NewArray(n, u32,, allocator = temp);
    for i: 0..cast(s64)n-1 idoms[i] = mdt_info(s, s.num_to_node[i]).parent;
    stack: [..] *Mdt_Info; stack.allocator = temp;
    i := n;
    while i > 1 {
        i -= 1;
        wi := mdt_info(s, s.num_to_node[i]);
        wi.semi = wi.parent;
        rc := wi.rev_children_start;
        while rc != 0 {
            e := s.reverse_children[rc - 1];
            rc = e.next;
            semi_u := mdt_snca_eval(s, e.parent, i + 1, *stack);
            if semi_u < wi.semi wi.semi = semi_u;
        }
        wi.label = wi.semi;
    }
    for k: 1..cast(s64)n-1 {
        wi := mdt_info(s, s.num_to_node[k]);
        widom := idoms[k];
        while widom > wi.semi widom = idoms[widom];
        idoms[k] = widom;
        wi.idom = s.num_to_node[widom];
    }
}

mdt_snca_add_virtual_root :: (s: *Mdt_Snca) {
    bi := mdt_info(s, MI_NONE);
    bi.semi = 0; bi.label = 0; bi.dfs_num_plus1 = 1;
    array_add(*s.num_to_node, MI_NONE);
}

// FindRoots
mdt_find_roots :: (dt: *Mdom_Tree, roots: *[..] Mbb) {
    roots.count = 0;
    if !dt.post { array_add(roots, mfn.first_block); return; }
    s := mdt_snca_make(dt);
    mdt_snca_add_virtual_root(*s);
    num: u32 = 1;
    total: u32 = 0;
    layout := mf_blocks();
    for layout {
        total += 1;
        if mbb(it).succs.count == 0 {
            array_add(roots, it);
            num = mdt_snca_run_dfs(*s, it, num, 0);
        }
    }
    has_non_trivial := false;
    if total + 1 != num {
        has_non_trivial = true;
        succ_order: [] u32;
        have_order := false;
        for i: layout {
            if mdt_info(*s, i).dfs_num_plus1 != 0 continue;
            if !have_order {
                have_order = true;
                succ_order = NewArray(mfn.blocks.count, u32,, allocator = temp);
                in_order := NewArray(mfn.blocks.count, bool,, allocator = temp);
                for node: layout {
                    if mdt_info(*s, node).dfs_num_plus1 != 0 continue;
                    for mbb(node).succs in_order[it] = true;
                }
                node_num: u32 = 0;
                for node: layout { node_num += 1; if in_order[node] succ_order[node] = node_num; }
            }
            new_num := mdt_snca_run_dfs(*s, i, num, num, true, succ_order);
            furthest := s.num_to_node[new_num - 1];
            array_add(roots, furthest);
            k := new_num;
            while k > num {
                k -= 1;
                mdt_info(*s, s.num_to_node[k]).* = .{};
                s.num_to_node.count -= 1;
            }
            num = mdt_snca_run_dfs(*s, furthest, num, 0);
        }
    }
    assert(total + 1 == num, "Everything should have been visited");
    if !has_non_trivial return;
    // RemoveRedundantRoots
    i := 0;
    while i < roots.count {
        root := roots.*[i];
        if mbb(root).succs.count == 0 { i += 1; continue; }
        mdt_snca_clear(*s);
        n := mdt_snca_run_dfs(*s, root, 0, 0, true);
        removed := false;
        for x: 1..cast(s64)n-1 {
            nd := s.num_to_node[x];
            contained := false;
            for roots.* if it == nd { contained = true; break; }
            if contained {
                roots.*[i] = roots.*[roots.count - 1];
                roots.count -= 1;
                removed = true;
                break;
            }
        }
        if !removed i += 1;
    }
}

// CalculateFromScratch
mdt_calculate :: (dt: *Mdom_Tree, post: bool) {
    dt.post = post;
    dt.nodes.count = 0;
    dt.roots.count = 0;
    dt.root_node = -1;
    array_resize(*dt.node_of, mfn.blocks.count + 1, initialize = false);
    for * dt.node_of it.* = -1;
    if mfn.first_block == MI_NONE return;
    mdt_find_roots(dt, *dt.roots);
    s := mdt_snca_make(dt);
    // doFullDFSWalk
    if !post mdt_snca_run_dfs(*s, dt.roots[0], 0, 0);
    else {
        mdt_snca_add_virtual_root(*s);
        num: u32 = 1;
        for dt.roots num = mdt_snca_run_dfs(*s, it, num, 0);
    }
    mdt_snca_run(*s);
    if dt.roots.count == 0 return;
    root := ifx post then MI_NONE else dt.roots[0];
    dt.root_node = mdt_create_node(dt, root, -1);
    // attachNewSubtree (getNodeForBlock creates missing idoms first)
    mdt_info(*s, s.num_to_node[0]).idom = root;
    for w: s.num_to_node {
        if mdt_node(dt, w) >= 0 continue;
        chain: [..] Mbb; chain.allocator = temp;
        imm := mdt_info(*s, w).idom;
        cur := imm;
        while mdt_node(dt, cur) < 0 { array_add(*chain, cur); cur = mdt_info(*s, cur).idom; }
        parent := mdt_node(dt, cur);
        k := chain.count;
        while k > 0 { k -= 1; parent = mdt_create_node(dt, chain[k], parent); }
        mdt_create_node(dt, w, parent);
    }
    mdt_update_dfs_numbers(dt);
}

mdt_compute :: () {
    if mca_is_current(.MDT) return;
    mdt_calculate(*mdt, false);
    mca_mark_computed(.MDT);
}
mpdt_compute :: () {
    if mca_is_current(.MPDT) return;
    mdt_calculate(*mpdt, true);
    mca_mark_computed(.MPDT);
}

// ---------------------------------------------------------------- reusing the machine CFG analyses
//
// The legacy pass manager keeps MachineDominatorTree, MachinePostDominatorTree, MachineLoopInfo and
// MachineBlockFrequencyInfo from one pass to the next until a pass doesn't preserve them; the next pass that asks
// gets a fresh computation. mdt_compute / mpdt_compute / mloop_compute / mbfi_compute ask for the analysis: they
// compute it unless the result is still the one LLVM would hand out, i.e. it was computed after LLVM's last fresh
// computation point (mca_before_pass: the "-debug-pass=Structure" listing of llc -O2 says where the pipeline
// computes them anew) and the CFG it was computed from is unchanged. The CFG check makes this exact whatever the
// passes do in between: the analyses are functions of the snapshot below (blocks in layout order with their
// successors, probabilities, predecessors and IR blocks), so a recomputation would give the same result. A pass
// that changed the CFG gets a recomputation (as before; LLVM updates them incrementally there), and
// mbfi_set_block_freq (MBFIWrapper's setBlockFreq) drops the MBFI.
Mca_Kind :: enum u8 { MDT; MPDT; MLOOPS; MBFI; }
mca_valid: [4] bool;
mca_snap: [4] [..] u32;
mca_scratch: [..] u32;

mca_cfg_snapshot :: (out: *[..] u32) {
    if !out.allocator.proc out.allocator = context.default_allocator;
    out.count = 0;
    n := 3;
    b := mfn.first_block;
    while b != MI_NONE { bb := *mfn.blocks[b]; n += 6 + bb.succs.count + max(bb.succs.count, bb.succ_probs.count) + bb.preds.count; b = bb.next; }
    array_reserve(out, n);
    out.count = n;
    d := out.data;
    k := 0;
    d[k] = cast(u32) mfn.ir_func; d[k + 1] = cast(u32) mfn.blocks.count; d[k + 2] = cast(u32) mfn.first_block; k += 3;
    b = mfn.first_block;
    while b != MI_NONE {
        bb := *mfn.blocks[b];
        d[k] = b; d[k + 1] = cast(u32) bb.ir_block;
        d[k + 2] = cast(u32) bb.succs.count; d[k + 3] = cast(u32) bb.succ_probs.count; d[k + 4] = cast(u32) bb.preds.count;
        d[k + 5] = 0xFFFF_FFFF;
        k += 6;
        for bb.succs { d[k] = it; k += 1; }
        for bb.succ_probs { d[k] = it; k += 1; }
        for bb.preds { d[k] = it; k += 1; }
        // succ_probs is empty or one per successor; pad so the layout is fixed by the counts above
        for bb.succ_probs.count + 1..bb.succs.count { d[k] = 0; k += 1; }
        b = bb.next;
    }
    out.count = k;
}
// Inside mca_scope_begin / mca_scope_end (several analyses asked for in a row, nothing changes the CFG in
// between) one snapshot of the current CFG serves every check.
mca_scope_depth: s32;
mca_scope_begin :: () {
    if mca_scope_depth == 0 mca_cfg_snapshot(*mca_scratch);
    mca_scope_depth += 1;
}
mca_scope_end :: () { mca_scope_depth -= 1; }
// mca_cfg_snapshot(x) == snap, without writing x: stops at the first difference
mca_cfg_matches :: (snap: [] u32) -> bool {
    if snap.count < 3 return false;
    d := snap.data;
    n := snap.count;
    if d[0] != cast(u32) mfn.ir_func || d[1] != cast(u32) mfn.blocks.count || d[2] != cast(u32) mfn.first_block return false;
    k := 3;
    b := mfn.first_block;
    while b != MI_NONE {
        bb := *mfn.blocks[b];
        ns := bb.succs.count; np := bb.succ_probs.count; npr := bb.preds.count;
        if k + 6 > n return false;
        if d[k] != b || d[k + 1] != cast(u32) bb.ir_block || d[k + 2] != cast(u32) ns || d[k + 3] != cast(u32) np ||
           d[k + 4] != cast(u32) npr return false;
        k += 6;
        if k + ns + max(ns, np) + npr > n return false;
        for bb.succs { if d[k] != it return false; k += 1; }
        for bb.succ_probs { if d[k] != it return false; k += 1; }
        for bb.preds { if d[k] != it return false; k += 1; }
        for np + 1..ns { if d[k] != 0 return false; k += 1; }
        b = bb.next;
    }
    return k == n;
}
mca_is_current :: (kind: Mca_Kind) -> bool {
    if !mca_valid[kind] return false;
    if mca_scope_depth == 0 return mca_cfg_matches(mca_snap[kind]);
    snap := *mca_snap[kind];
    if snap.count != mca_scratch.count return false;
    return memcmp(snap.data, mca_scratch.data, snap.count * size_of(u32)) == 0;
}
mca_mark_computed :: (kind: Mca_Kind) {
    snap := *mca_snap[kind];
    if mca_scope_depth > 0 {
        if !snap.allocator.proc snap.allocator = context.default_allocator;
        array_reserve(snap, mca_scratch.count);
        snap.count = mca_scratch.count;
        memcpy(snap.data, mca_scratch.data, mca_scratch.count * size_of(u32));
    } else mca_cfg_snapshot(snap);
    mca_valid[kind] = true;
}
mca_invalidate :: (kind: Mca_Kind) { mca_valid[kind] = false; }
mca_invalidate_all :: () { for * mca_valid it.* = false; }

// Where llc -O2's legacy pipeline computes the analyses anew (they were not preserved by some pass before), as
// listed by -debug-pass=Structure for X86 (LLVM 23.1.5): called by mi_run_machine_pass before every pass.
mca_before_pass :: (p: Mi_Pass) {
    if p == {
        case .X86_ISEL; mca_invalidate_all();   // a new function
        case .FINALIZE_ISEL; mca_invalidate_all();
        case .MACHINE_COMBINER;      mca_invalidate(.MDT); mca_invalidate(.MLOOPS);   // (for Early If-Conversion)
        case .EARLY_MACHINE_LICM;    mca_invalidate(.MDT); mca_invalidate(.MLOOPS); mca_invalidate(.MBFI);
        case .MACHINE_CSE;           mca_invalidate(.MDT); mca_invalidate(.MBFI);
        case .MACHINE_SINK;          mca_invalidate(.MPDT);
        case .PROCESS_IMP_DEFS;      mca_invalidate(.MDT); mca_invalidate(.MLOOPS);   // (after the DynAlloca expander)
        case .MACHINE_SCHEDULER;     mca_invalidate(.MBFI);
        case .REG_ALLOC_FAST;        mca_invalidate_all();
        case .X86_FP_STACKIFIER;     mca_invalidate(.MDT);   // (Machine Dominance Frontier Construction)
        case .PR_SHRINK_WRAP;        mca_invalidate(.MBFI); mca_invalidate(.MPDT);
        case .PR_POST_RA_SCHED;      mca_invalidate(.MDT); mca_invalidate(.MLOOPS);
        case .PR_BLOCK_PLACEMENT;    mca_invalidate(.MBFI); mca_invalidate(.MPDT);
    }
}

// ---------------------------------------------------------------- MachineLoopInfo

mloops: *Loop_Info;

// LoopInfoBase::analyze over the machine CFG (needs mdt)
mloop_compute :: () {
    if mca_is_current(.MLOOPS) return;
    mloop_compute_fresh();
    mca_mark_computed(.MLOOPS);
}
mloop_compute_fresh :: () {
    if mloops li_free(mloops);
    mloops = li_new(mfn.ir_func);
    li := mloops;
    array_resize(*li.loop_of_dense, mfn.blocks.count, initialize = false);
    for * li.loop_of_dense it.* = NONE;
    dt := *mdt;
    if dt.root_node < 0 return;
    // dominator tree post-order: reverse of the DFSNumIn preorder is not post-order; walk it explicitly
    post: [..] s32; post.allocator = temp;
    Frame :: struct { n: s32; child: s32; }
    stack: [..] Frame; stack.allocator = temp;
    array_add(*stack, .{dt.root_node, dt.nodes[dt.root_node].first_child});
    while stack.count {
        top := *stack[stack.count - 1];
        if top.child < 0 { array_add(*post, top.n); stack.count -= 1; continue; }
        c := top.child;
        top.child = dt.nodes[c].sibling;
        array_add(*stack, .{c, dt.nodes[c].first_child});
    }
    backedges: [..] Mbb; backedges.allocator = temp;
    for node: post {
        header := dt.nodes[node].block;
        backedges.count = 0;
        for mbb(header).preds {
            bn := mdt_node(dt, it);
            if bn >= 0 && mdt_dominates_nodes(dt, node, bn) array_add(*backedges, it);
        }
        if backedges.count {
            l := li_alloc_loop(li, header);
            // discoverAndMapSubloop
            work: [..] Mbb; work.allocator = temp;
            for backedges array_add(*work, it);
            while work.count {
                pred_bb := pop(*work);
                sub := li_loop_for(li, pred_bb);
                if sub == NONE {
                    if mdt_node(dt, pred_bb) < 0 continue;
                    li_change_loop_for(li, pred_bb, l);
                    if pred_bb == header continue;
                    for mbb(pred_bb).preds array_add(*work, it);
                } else {
                    sub = li_outermost(li, sub);
                    if sub == l continue;
                    li.loops[sub].parent = l;
                    pred_bb = li_header(li, sub);
                    for mbb(pred_bb).preds if li_loop_for(li, it) != sub array_add(*work, it);
                }
            }
        }
    }
    // PopulateLoopsDFS: post_order(entry) over successors
    po: [..] Mbb; po.allocator = temp;
    mcfg_post_order(mfn.first_block, *po);
    for po li_insert_into_loop(li, it);
}

// post_order(Entry) over successors, as po_iterator visits them
mcfg_post_order :: (entry: Mbb, out: *[..] Mbb) {
    if entry == MI_NONE return;
    Frame :: struct { b: Mbb; next: u32; }
    visited := NewArray(mfn.blocks.count, bool,, allocator = temp);
    stack: [..] Frame; stack.allocator = temp;
    visited[entry] = true;
    array_add(*stack, .{entry, 0});
    while stack.count {
        top := *stack[stack.count - 1];
        succs := mbb(top.b).succs;
        if top.next < succs.count {
            s := succs[top.next];
            top.next += 1;
            if !visited[s] { visited[s] = true; array_add(*stack, .{s, 0}); }
            continue;
        }
        array_add(out, top.b);
        stack.count -= 1;
    }
}

mloop_for :: inline (b: Mbb) -> Loop_Id { return li_loop_for(mloops, b); }
mloop_depth :: inline (b: Mbb) -> u32 { return li_block_depth(mloops, b); }
mloop_header :: inline (l: Loop_Id) -> Mbb { return li_header(mloops, l); }
mloop_parent :: inline (l: Loop_Id) -> Loop_Id { return li_parent(mloops, l); }
mloop_contains :: inline (l: Loop_Id, b: Mbb) -> bool { return li_contains(mloops, l, b); }
mloop_blocks :: inline (l: Loop_Id) -> [] Mbb { return li_blocks(mloops, l); }
mloop_is_header :: inline (b: Mbb) -> bool { return li_is_loop_header(mloops, b); }

mloop_exiting_blocks :: (l: Loop_Id, out: *[..] Mbb) {
    for b: li_blocks(mloops, l) for s: mbb(b).succs if !mloop_contains(l, s) { array_add(out, b); break; }
}
mloop_is_exiting :: (l: Loop_Id, b: Mbb) -> bool {
    for s: mbb(b).succs if !mloop_contains(l, s) return true;
    return false;
}
// getExitBlocks (with duplicates)
mloop_exit_blocks :: (l: Loop_Id, out: *[..] Mbb) {
    for b: li_blocks(mloops, l) for s: mbb(b).succs if !mloop_contains(l, s) array_add(out, s);
}
// getUniqueExitBlocks
mloop_unique_exit_blocks :: (l: Loop_Id, out: *[..] Mbb) {
    for b: li_blocks(mloops, l) for s: mbb(b).succs if !mloop_contains(l, s) {
        dup := false;
        for out.* if it == s { dup = true; break; }
        if !dup array_add(out, s);
    }
}
mloop_exit_block :: (l: Loop_Id) -> Mbb {
    r: Mbb = MI_NONE;
    for b: li_blocks(mloops, l) for s: mbb(b).succs if !mloop_contains(l, s) {
        if r != MI_NONE && r != s return MI_NONE;   // getExitBlock: one exit block, possibly via several edges
        r = s;
    }
    return r;
}
// getLoopLatch
mloop_latch :: (l: Loop_Id) -> Mbb {
    latch: Mbb = MI_NONE;
    for p: mbb(mloop_header(l)).preds if mloop_contains(l, p) {
        if latch != MI_NONE return MI_NONE;
        latch = p;
    }
    return latch;
}
mloop_latches :: (l: Loop_Id, out: *[..] Mbb) {
    for p: mbb(mloop_header(l)).preds if mloop_contains(l, p) array_add(out, p);
}
// getLoopPredecessor
mloop_predecessor :: (l: Loop_Id) -> Mbb {
    out: Mbb = MI_NONE;
    for p: mbb(mloop_header(l)).preds if !mloop_contains(l, p) {
        if out != MI_NONE && out != p return MI_NONE;
        out = p;
    }
    return out;
}

// MachineBasicBlock::isLegalToHoistInto
mbb_is_legal_to_hoist_into :: (b: Mbb) -> bool {
    if mbb_is_return_block(b) return false;
    for mbb(b).succs if mbb(it).is_eh_pad return false;    // hasEHPadSuccessor
    // mayHaveInlineAsmBr: INLINEASM_BR is not produced by our isel
    return true;
}

// getLoopPreheader
mloop_preheader :: (l: Loop_Id) -> Mbb {
    out := mloop_predecessor(l);
    if out == MI_NONE return MI_NONE;
    if !mbb_is_legal_to_hoist_into(out) return MI_NONE;
    if mbb(out).succs.count != 1 return MI_NONE;
    return out;
}

// MachineLoopInfo::findLoopPreheader(L, SpeculativePreheader, FindMultiLoopPreheader)
mloop_find_preheader :: (l: Loop_Id, speculative_preheader := false, find_multi_loop_preheader := false) -> Mbb {
    pre := mloop_preheader(l);
    if pre != MI_NONE return pre;
    if !speculative_preheader return MI_NONE;
    hb := mloop_header(l); lb := mloop_latch(l);
    if mbb(hb).preds.count != 2 || mbb_has_address_taken(hb) return MI_NONE;
    preheader: Mbb = MI_NONE;
    for p: mbb(hb).preds {
        if p == lb continue;
        if preheader != MI_NONE return MI_NONE;
        preheader = p;
    }
    if !find_multi_loop_preheader {
        for s: mbb(preheader).succs {
            if s == hb continue;
            t := mloop_for(s);
            if t != NONE && mloop_header(t) == s return MI_NONE;
        }
    }
    return preheader;
}

mbb_has_address_taken :: (b: Mbb) -> bool {
    bb := mbb(b);
    return bb.machine_block_address_taken || bb.address_taken_ir_block != NONE || bb.is_inline_asm_br_indirect_target;
}

// MachineLoop::getTopBlock: walk layout predecessors while they are in the loop
mloop_top_block :: (l: Loop_Id) -> Mbb {
    top := mloop_header(l);
    if top != mfn.first_block {
        p := mbb(top).prev;
        while p != MI_NONE && mloop_contains(l, p) {
            top = p;
            if top == mfn.first_block break;
            p = mbb(top).prev;
        }
    }
    return top;
}
// MachineLoop::getBottomBlock
mloop_bottom_block :: (l: Loop_Id) -> Mbb {
    bot := mloop_header(l);
    if bot != mfn.last_block {
        n := mbb(bot).next;
        while n != MI_NONE && mloop_contains(l, n) {
            bot = n;
            if bot == mfn.last_block break;
            n = mbb(bot).next;
        }
    }
    return bot;
}

// ---------------------------------------------------------------- printers (-jai-run-pass=print-mdt|print-mpdt|print-mloops)

mdt_print :: (sb: *String_Builder, dt: *Mdom_Tree) {
    if dt.post print_to_builder(sb, "MachinePostDominatorTree for machine function: %\n", mfn.name);
    else print_to_builder(sb, "MachineDominatorTree for machine function: %\n", mfn.name);
    append(sb, "=============================--------------------------------\n");
    append(sb, "Inorder ");
    if dt.post append(sb, "PostDominator Tree: ");
    else append(sb, "Dominator Tree: ");
    append(sb, "DFSNumbers invalid: 0 slow queries.\n");
    rec :: (sb: *String_Builder, dt: *Mdom_Tree, n: s32, lev: u32) {
        for 1..2*lev append(sb, " ");
        print_to_builder(sb, "[%] ", lev);
        b := dt.nodes[n].block;
        if b == MI_NONE append(sb, " <<exit node>>"); else { append(sb, "%"); print_to_builder(sb, "bb.%", mbb(b).number); }
        print_to_builder(sb, " {4294967295,4294967295} [%]\n", dt.nodes[n].level);
        c := dt.nodes[n].first_child;
        while c >= 0 { rec(sb, dt, c, lev + 1); c = dt.nodes[c].sibling; }
    }
    if dt.root_node >= 0 rec(sb, dt, dt.root_node, 1);
    append(sb, "Roots: ");
    for dt.roots { append(sb, "%"); print_to_builder(sb, "bb.% ", mbb(it).number); }
    append(sb, "\n");
}

mloop_print :: (sb: *String_Builder) {
    print_to_builder(sb, "Machine loop info for machine function '%':\n", mfn.name);
    rec :: (sb: *String_Builder, l: Loop_Id, depth: u32) {
        for 1..depth*2 append(sb, " ");
        print_to_builder(sb, "Loop at depth % containing: ", li_depth(mloops, l));
        h := mloop_header(l);
        for b, i: mloop_blocks(l) {
            if i append(sb, ",");
            { append(sb, "%"); print_to_builder(sb, "bb.%", mbb(b).number); }
            if b == h append(sb, "<header>");
            if mbb_is_successor(b, h) append(sb, "<latch>");
            if mloop_is_exiting(l, b) append(sb, "<exiting>");
        }
        append(sb, "\n");
        for mloops.loops[l].subloops rec(sb, it, depth + 2);
    }
    for mloops.top_level rec(sb, it, 0);
}
