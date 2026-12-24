// SLPVectorizer: BoUpSLP entry points used by the pass driver. Ported from
// llvm/lib/Transforms/Vectorize/SLPVectorizer.cpp (the BoUpSLP constructor, getVectorElementSize,
// getMaximumVF, clearReductionData / analyzed reduction values, isAnyGathered / isGathered / isNotScheduled,
// getMainAltOpsNoStateVL, canBuildSplitNode, ::getScalarizationOverhead) and X86TTIImpl::getStoreMinimumVF /
// BasicTTIImplBase::getStoreMinimumVF.
//
// WORK IN PROGRESS: the procedures below that call slp_fail are the frontier of the port (see NOTES.md).

// TTI::VectorInstrContext
VIC_NONE :: 0; VIC_LOAD :: 1; VIC_STORE :: 2;

Slp_Extra :: struct {
    f: Value_Id;
    aar: Aa_Results;
    db: *Demanded_Bits;
    eph_values: Table(Value_Id, bool);
    instr_element_size: Table(Value_Id, u64);
    analyzed_reduction_vals: [..] string;      // DenseSet<hash_code(VL)>: the joined value ids
    non_scheduled_first: Table(Value_Id, bool);
    base_graph_size: u32 = 1;
    // buildTree state (slp_build_tree.jai, slp_sched.jai)
    block_schedules: [..] *Block_Sched;           // MapVector<BasicBlock *, BlockScheduling>
    cur_bundle_sched: *Block_Sched;
    alias_cache: Table(u64, bool);
    batch_aa: *Aa_Query;
    operands_to_tree_entry: Table(u64, Te_Id);    // (user entry, edge) -> entry
    scalars_in_split_nodes: Table(Value_Id, [..] Te_Id);
    value_to_gather_nodes: Table(Value_Id, [..] Te_Id);
    load_entries_to_vectorize: [..] u32;
    is_graph_transform_mode: bool;
    gathered_loads_first: s64 = -1;
    current_loop_nest: [..] Loop_Id;
    merged_loop_btcs: [..] Scev_Id;
    has_cast_max_min_bw: bool;
    cast_max_bw: u64;
    cast_min_bw: u64;
    extra_bitwidth_nodes: [..] Te_Id;
    known_non_vectorizable_loads: [..] string;
    has_user_ignore_list: bool;
    user_ignore_list: [] Value_Id;
    entry_to_last_instruction: Table(Te_Id, Value_Id);
    phi_cmp_te: Te_Id;                            // state of getReorderingData's PHICompare
    phi_cmp_heads: [] Value_Id;
    min_bws: Table(Te_Id, Min_Bw);
    analyzed_min_bw_vals: Table(Value_Id, bool);
    reduction_bit_width: u64;
    // cost model (slp_cost.jai, slp_tree_cost.jai)
    external_uses: [..] External_User;
    external_uses_as_original_scalar: [..] Value_Id;   // SmallPtrSet (membership)
    external_uses_with_non_users: [..] Value_Id;       // SmallPtrSet (membership)
    loop_nest_scale_cache: Table(Loop_Id, u64);
    compress_data: Table(Te_Id, Masked_Load_Compress);   // CompressEntryToData
    expand_store_ty: Table(Te_Id, Type_Id);              // TreeEntryToStridedPtrInfoMap[E].Ty of ExpandVectorize stores
    pending_expand_store_ty: Type_Id = NONE;
}
slpx: Slp_Extra;

// BoUpSLP(...)
slp_init :: (f: Value_Id, tti: *Tti, aar: Aa_Results, li: *Loop_Info, dt: *Dom_Tree, ac: *Assumption_Cache, db: *Demanded_Bits) {
    slp = .{};
    // BoUpSLP's containers live in the run's arena (ptemp.jai Arena), not in temp: an attempt that vectorizes nothing
    // releases its temp scratch (slp_attempt_release), and these outlive it. The tree containers keep their memory
    // across trees (deleteTree resets them), so the arena stays at about one tree's size.
    arena_release(*slp_arena);
    slp_arena_alloc = arena_allocator(*slp_arena);
    slp.f = f; slp.tti = tti; slp.dt = dt; slp.li = li; slp.ac = ac;
    slp.entries.allocator = slp_arena_alloc;
    slp.scalar_to_tree_entries.allocator = slp_arena_alloc;
    slp.deleted_nodes.allocator = slp_arena_alloc;
    slp.transformed_to_gather_nodes.allocator = slp_arena_alloc;
    slp.must_gather.allocator = slp_arena_alloc;
    slp.deleted_instructions.allocator = slp_arena_alloc;
    slp.analyzed_reduction_roots.allocator = slp_arena_alloc;
    slpx = .{};
    slpx.f = f; slpx.aar = aar; slpx.db = db;
    slp_pools_reset();
    slpx.eph_values.allocator = slp_arena_alloc;
    slpx.instr_element_size.allocator = slp_arena_alloc;
    slpx.analyzed_reduction_vals.allocator = slp_arena_alloc;
    slpx.non_scheduled_first.allocator = slp_arena_alloc;
    slpx.block_schedules.allocator = slp_arena_alloc; slpx.alias_cache.allocator = slp_arena_alloc;
    slpx.operands_to_tree_entry.allocator = slp_arena_alloc; slpx.scalars_in_split_nodes.allocator = slp_arena_alloc;
    slpx.value_to_gather_nodes.allocator = slp_arena_alloc; slpx.load_entries_to_vectorize.allocator = slp_arena_alloc;
    slpx.current_loop_nest.allocator = slp_arena_alloc; slpx.merged_loop_btcs.allocator = slp_arena_alloc;
    slpx.extra_bitwidth_nodes.allocator = slp_arena_alloc; slpx.known_non_vectorizable_loads.allocator = slp_arena_alloc;
    slpx.batch_aa = aa_query_new(*slpx.aar, slp_arena_alloc);
    slpx.entry_to_last_instruction.allocator = slp_arena_alloc;
    slpx.min_bws.allocator = slp_arena_alloc; slpx.analyzed_min_bw_vals.allocator = slp_arena_alloc;
    slpx.external_uses.allocator = slp_arena_alloc; slpx.external_uses_as_original_scalar.allocator = slp_arena_alloc;
    slpx.external_uses_with_non_users.allocator = slp_arena_alloc; slpx.loop_nest_scale_cache.allocator = slp_arena_alloc;
    slpx.compress_data.allocator = slp_arena_alloc; slpx.expand_store_ty.allocator = slp_arena_alloc;
    collect_ephemeral_values_fn(f, ac, *slpx.eph_values);
    slp_init_reg_sizes(slp_cl.max_reg_size_given, slp_cl.min_reg_size_given);
    slpg_init();
}

// getMaximumVF(ElemWidth, Opcode): X86 has no getMaximumVF override (0 = no limit)
slp_get_maximum_vf :: (elem_width: u64, opc: Opcode) -> u64 {
    max_vf: u64 = ifx slp_cl.max_vf_given then cast(u64) slp_cl.max_vf else 0;
    return ifx max_vf != 0 then max_vf else 0xFFFF_FFFF;
}

// clearReductionData
slp_clear_reduction_data :: () {
    table_reset(*slp.analyzed_reduction_roots);
    array_reset_keeping_memory(*slpx.analyzed_reduction_vals);
    slp_clear_analyzed_min_bw_vals();
}
slp_vl_key :: (vl: [] Value_Id) -> string {
    sb: String_Builder = ---; sb_init_fast(*sb, temp);   // (no 4 KB zero fill)
    for vl print_to_builder(*sb, "%,", it);
    return builder_to_string(*sb,, temp);
}
slp_are_analyzed_reduction_vals :: (vl: [] Value_Id) -> bool {
    k := slp_vl_key(vl);
    for slpx.analyzed_reduction_vals if it == k return true;
    return false;
}
slp_analyzed_reduction_vals :: (vl: [] Value_Id) {
    if !slp_are_analyzed_reduction_vals(vl) array_add(*slpx.analyzed_reduction_vals, copy_string(slp_vl_key(vl),, slp_arena_alloc));
}
// The arena of one SLP run (ptemp.jai Arena): state that must outlive a temp mark (see slp_init)
slp_arena: Arena;
slp_arena_alloc: Allocator;
slp_is_any_gathered :: (vals: [] Value_Id) -> bool {
    for vals if table_contains(*slp.must_gather, it) return true;
    return false;
}
slp_is_gathered :: (v: Value_Id) -> bool { return table_contains(*slp.must_gather, v); }
slp_is_not_scheduled :: (v: Value_Id) -> bool { return table_contains(*slpx.non_scheduled_first, v); }
slp_canonical_graph_size :: () -> u32 { return slpx.base_graph_size; }

// getVectorElementSize(V)
slp_get_vector_element_size :: (v_in: Value_Id) -> u64 {
    v := v_in;
    if is_inst(v) && inst_op(v) == .STORE return dl_type_size_bits(vtype(op(v, 0)));
    if is_inst(v) && inst_op(v) == .INSERTELEMENT return slp_get_vector_element_size(op(v, 1));
    found, w := table_find(*slpx.instr_element_size, v);
    if found return w;
    Item :: struct { i: Value_Id; parent: Value_Id; level: s64; }
    worklist: [..] Item; worklist.allocator = temp;
    visited: [..] Value_Id; visited.allocator = temp;   // SmallPtrSet; iteration order does not matter here
    visited_set: Table(Value_Id, bool); visited_set.allocator = temp;
    if is_inst(v) {
        array_add(*worklist, .{v, inst_block(v), 0});
        array_add(*visited, v); table_set(*visited_set, v, true);
    }
    width: u64 = 0;
    first_non_bool: Value_Id = NONE;
    i1 := type_int(1);
    while worklist.count {
        top := pop(*worklist);
        i := top.i;
        ty := vtype(i);
        if is_vector_type(ty) || type_kind(ty) == .SVECTOR continue;
        if ty != i1 && first_non_bool == NONE first_non_bool = i;
        if top.level > slp_cl.recursion_max_depth continue;
        o := inst_op(i);
        id := call_iid(i);
        compatible_intrinsic := id == IID_ABS || id == IID_FABS || id == IID_FMA || id == IID_FMULADD;
        if o == .LOAD || o == .EXTRACTELEMENT || o == .EXTRACTVALUE {
            width = max(width, dl_type_size_bits(ty));
        } else if o == .PHI || is_cast_op(o) || o == .GEP || o == .ICMP || o == .FCMP || o == .SELECT || is_binary_op(o) || o == .FNEG || compatible_intrinsic {
            for k: 0..cast(s64) nops(i) - 1 {
                j := op(i, cast(u32) k);
                if is_inst(j) && !table_contains(*visited_set, j) {
                    table_set(*visited_set, j, true); array_add(*visited, j);
                    if o == .PHI || inst_block(j) == top.parent {
                        array_add(*worklist, .{j, inst_block(j), top.level + 1});
                        continue;
                    }
                }
                if first_non_bool == NONE && vtype(j) != i1 first_non_bool = j;
            }
        } else break;
    }
    if width == 0 {
        if vtype(v) == i1 && first_non_bool != NONE v = first_non_bool;
        width = dl_type_size_bits(vtype(v));
    }
    for visited table_set(*slpx.instr_element_size, it, width);
    return width;
}

// getMainAltOpsNoStateVL(VL)
slp_main_alt_ops_no_state_vl :: (vl: [] Value_Id) -> (Value_Id, Value_Id) {
    main: Value_Id = NONE; alt: Value_Id = NONE;
    for v: vl {
        if pm_poison(v) continue;
        if !is_inst(v) return NONE, NONE;
        if main == NONE { main = v; continue; }
        if inst_op(main) == inst_op(v) { if inst_block(v) != inst_block(main) return NONE, NONE; continue; }
        if alt == NONE { alt = v; continue; }
        if inst_op(alt) == inst_op(v) { if inst_block(v) != inst_block(alt) return NONE, NONE; continue; }
        return NONE, NONE;
    }
    if alt == NONE return NONE, NONE;
    return main, alt;
}

// ::getScalarizationOverhead(TTI, ScalarTy, Ty, DemandedElts, Insert, Extract, CostKind, ForPoisonSrc, VL, VIC)
slp_get_scalarization_overhead :: (sty: Type_Id, ty: Type_Id, dem: [] bool, insert: bool, extract: bool, kind: s64,
                                   for_poison_src := true, vl: [] Value_Id = .[], vic := VIC_NONE) -> Cost {
    if type_kind(sty) == .VECTOR {
        // REVEC: insert / extract whole subvectors
        n := cast(s64) type_count(sty);
        c: Cost = COST_ZERO;
        for d, k: dem {
            if !d continue;
            if insert c = cost_add(c, slp_shuffle_cost(SK_INSERT_SUBVECTOR, ty, .[], kind, k * n, sty));
            if extract c = cost_add(c, slp_shuffle_cost(SK_EXTRACT_SUBVECTOR, ty, .[], kind, k * n, sty));
        }
        return c;
    }
    if vic != VIC_NONE && slp.tti.kind == .X86 slp_check_vic_neutral(vic);
    return tti_scalarization_overhead(slp.tti, ty, dem, insert, extract, kind, for_poison_src, vl);
}
// The VectorInstrContext hint only changes X86's cost of an extract feeding a store / insert of a load when the
// element is the scalar memory operand of a combined instruction; the jai X86 cost tables ignore it.
slp_check_vic_neutral :: (vic: s64) {}

// TTI::getStoreMinimumVF(VF, ScalarMemTy, ScalarValTy, Alignment, AddrSpace)
tti_store_minimum_vf :: (t: *Tti, vf_in: u64, mem_ty: Type_Id, val_ty: Type_Id) -> u64 {
    if t.kind != .X86 return vf_in;
    st := *t.xl;
    if st_hasF16C(st) && type_kind(mem_ty) == .HALF return 4;
    vf := vf_in;
    supported :: (st: *X86_Lowering, vf: u64, mem_ty: Type_Id, val_ty: Type_Id) -> bool {
        src_ty := type_vector(vf / 2, mem_ty, false);
        vt := x86_evt(st, src_ty);
        if evt_is_simple(vt) && (is_op_legal(st, ISD_STORE, vt.m) || xl_op_action(st, ISD_STORE, vt.m) == LA_CUSTOM) return true;   // isOperationCustom has no type check
        val_vt := x86_evt(st, type_vector(vf / 2, val_ty, false));
        legal_vt := xl_type_to_transform_to(st, vt);
        if !evt_is_simple(legal_vt) || !evt_is_simple(val_vt) return false;
        return is_type_legal_mvt(st, legal_vt.m) && xl_trunc_store_action(st, legal_vt.m, val_vt.m) == LA_LEGAL;
    }
    while vf > 2 && supported(st, vf, mem_ty, val_ty) vf /= 2;
    return vf;
}

// ---------------------------------------------------------------- the frontier (not ported yet)

slp_clear_analyzed_min_bw_vals :: () { table_reset(*slpx.analyzed_min_bw_vals); }
slp_delete_tree_later_state :: () {   // the deleteTree members of later stages
    table_reset(*slpx.entry_to_last_instruction);
    table_reset(*slpx.min_bws);
    slpx.reduction_bit_width = 0;
    array_reset_keeping_memory(*slpx.external_uses);
    array_reset_keeping_memory(*slpx.external_uses_as_original_scalar);
    array_reset_keeping_memory(*slpx.external_uses_with_non_users);
    array_reset_keeping_memory(*slpg.postponed_gathers);
    table_reset(*slpx.compress_data);
    table_reset(*slpx.expand_store_ty);
    table_reset(*slpg.last_inst_to_pos);
}


// ---------------------------------------------------------------- memory reuse across trees (performance only)
// tryToVectorizeList builds one tree per window of a seed list; on a long list (diamonds/n8000: thousands of windows
// of up to 4096 compares) the per-tree containers allocated from temp storage grew it to 2.7 GB, since temp is only
// reset between passes. LLVM reuses its containers (DenseMap::clear, SmallVector). Here deleteTree hands the
// per-value Te_Id lists back to a pool, and the stale Tree_Entry slots past slp.entries.count lend their scalars
// buffers to new entries. Everything pooled lives in temp: slp_init resets the pools for each pass run.
slp_te_list_pool: [..] [..] Te_Id;
slp_entries_high_water: s64;
slp_scratch_seen: Table(Value_Id, bool);
slp_scratch_pos: Table(Value_Id, s32);
slp_scratch_seen_busy: bool;
slp_scratch_pos_busy: bool;
slp_pools_reset :: () {
    empty: [..] [..] Te_Id; slp_te_list_pool = empty; slp_te_list_pool.allocator = slp_arena_alloc;
    slp_entries_high_water = 0;
    slp_scratch_seen = .{}; slp_scratch_seen.allocator = slp_arena_alloc; slp_scratch_seen_busy = false;
    slp_scratch_pos = .{}; slp_scratch_pos.allocator = slp_arena_alloc; slp_scratch_pos_busy = false;
}
slp_new_te_list :: () -> [..] Te_Id {
    if slp_te_list_pool.count { l := pop(*slp_te_list_pool); l.count = 0; return l; }
    l: [..] Te_Id; l.allocator = slp_arena_alloc;
    return l;
}
// only arena lists are pooled: a list that moved to temp may be released by now
slp_harvest_te_lists :: (t: *Table(Value_Id, [..] Te_Id)) {
    if t.count == 0 return;
    for t.* if it.allocated > 0 && it.allocator.proc == arena_proc array_add(*slp_te_list_pool, it);
}
