// DAGCombiner and the legalization sequence of SelectionDAGISel::CodeGenAndEmitDAG.
// Ported from llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (Run, getNextWorklistEntry, AddToWorklist,
// recursivelyDeleteUnusedNodes, combine, and the visit* folds listed below) and TargetLowering::SimplifySetCC
// (TargetLowering.cpp; the constant-RHS canonicalizations).
//
// llc -O0 runs the combiner too (OptLevel None only disables a few folds), so these folds shape the -O0 MIR.
// Only a subset of the folds is ported; each ported fold is a faithful copy of LLVM's (same conditions, same
// order inside its visit procedure). A missing fold costs code quality and MIR identity, never correctness.
// Folds ported:
//   visitXOR:   undef operands, fold !(setcc x, y, cc) -> setcc x, y, !cc
//   visitMUL:   undef, x*0, x*1, x*-1 -> 0-x, x*(1<<c) -> x<<c, x*-(1<<c) -> -(x<<c)
//   visitSETCC: xl_simplify_setcc.jai (TargetLowering::SimplifySetCC for scalars)
//   combine():  the commuted-CSE check for commutative binary nodes
// Not run after LegalizeDAG (LLVM re-legalizes the nodes it combines there; we stop combining instead).
// The target combines are in xl_combine_x86.jai, the PromoteIntBinOp family in xl_promote_ops.jai.
//
// Data layout: the worklist and the per-node worklist index (CombinerWorklistIndex: -1 not queued, -2 combined)
// are arrays indexed by node row (rows are never reused). Vector folds belong in a separate file that adds cases
// to xl_combine_visit.

// llc -O2: the combine after LegalizeDAG runs (with every node re-legalized as in LLVM); false restores the old
// behaviour (no combine there)
xl_combine_after_legalize_dag := true;

// CombineLevel
Xl_Combine_Level :: enum u8 { BeforeLegalizeTypes; AfterLegalizeTypes; AfterLegalizeVectorOps; AfterLegalizeDAG; }

Xl_Combiner :: struct {
    dag: *Sel_Dag;
    st: *X86_Lowering;
    level: Xl_Combine_Level;
    legal_operations: bool;
    legal_types: bool;
    worklist: [..] u32;        // SD_NULL_NODE = removed entry
    wl_index: [..] s32;        // CombinerWorklistIndex per node row
    pruning: [..] u32;         // PruningList (insertion order, unique)
    in_pruning: [..] bool;     // per node row: in pruning (the SetVector's set; same size as wl_index)
    sm: Xl_Store_Merge_State;  // store merging state (xl_combine_store.jai)
}

xl_cmb_index :: inline (c: *Xl_Combiner, n: u32) -> *s32 {
    if c.wl_index.count <= cast(s64) n xl_cmb_grow_index(c, n);
    return *c.wl_index[n];
}
xl_cmb_grow_index :: (c: *Xl_Combiner, n: u32) {
    old := c.wl_index.count;
    array_resize(*c.wl_index, max(cast(s64) n + 1, c.dag.n_opc.count, old * 2), initialize = false);
    for i: old..c.wl_index.count - 1 c.wl_index[i] = -1;
    array_resize(*c.in_pruning, c.wl_index.count, initialize = false);
    memset(c.in_pruning.data + old, 0, c.in_pruning.count - old);
}

// AddToWorklist
xl_cmb_add :: (c: *Xl_Combiner, n: u32, candidate_for_pruning := true, skip_if_combined_before := false) {
    if c.dag.n_opc[n] == ISD.DELETED_NODE return;
    idx := xl_cmb_index(c, n);
    if skip_if_combined_before && idx.* == -2 return;
    if candidate_for_pruning && !c.in_pruning[n] { array_add(*c.pruning, n); c.in_pruning[n] = true; }
    if idx.* < 0 {
        idx.* = cast(s32) c.worklist.count;
        array_add(*c.worklist, n);
    }
}

// removeFromWorklist
xl_cmb_remove :: (c: *Xl_Combiner, n: u32) {
    idx := xl_cmb_index(c, n);
    if c.in_pruning[n] {
        c.in_pruning[n] = false;
        for c.pruning if it == n { array_ordered_remove_by_index(*c.pruning, it_index); break; }
    }
    if idx.* >= 0 c.worklist[idx.*] = SD_NULL_NODE;
    idx.* = -2;   // (LLVM sets -1 after erasing; a deleted node is never re-added)
}

// AddToWorklistWithUsers
xl_cmb_add_with_users :: (c: *Xl_Combiner, n: u32) {
    xl_cmb_add(c, n);
    for sd_users(c.dag, n) if it != SD_NULL_NODE xl_cmb_add(c, it);
}

// recursivelyDeleteUnusedNodes
xl_cmb_delete_unused :: (c: *Xl_Combiner, n_in: u32) -> bool {
    dag := c.dag;
    if !sd_use_empty(dag, n_in) || n_in == dag.root.node return false;
    nodes: [..] u32; nodes.allocator = temp;   // SmallSetVector
    array_add(*nodes, n_in);
    while nodes.count {
        n := pop(*nodes);
        if dag.n_opc[n] == ISD.DELETED_NODE continue;
        if sd_use_empty(dag, n) && n != dag.root.node {
            for i: 0..cast(s64) sd_nops(dag, n) - 1 {
                o := sd_op(dag, n, cast(u32) i).node;
                if !array_find(nodes, o) array_add(*nodes, o);
            }
            xl_cmb_remove(c, n);
            sd_delete_node(dag, n);
        } else {
            xl_cmb_add(c, n);
        }
    }
    return true;
}

// getNextWorklistEntry (with clearAddedDanglingWorklistEntries)
xl_cmb_next :: (c: *Xl_Combiner) -> u32 {
    while c.pruning.count {
        n := pop(*c.pruning);
        c.in_pruning[n] = false;
        if c.dag.n_opc[n] != ISD.DELETED_NODE && sd_use_empty(c.dag, n) xl_cmb_delete_unused(c, n);
    }
    n: u32 = SD_NULL_NODE;
    while n == SD_NULL_NODE && c.worklist.count n = pop(*c.worklist);
    if n != SD_NULL_NODE xl_cmb_index(c, n).* = -2;
    return n;
}

// SelectionDAG::Combine -> DAGCombiner::Run
xl_dag_combine :: (dag: *Sel_Dag, st: *X86_Lowering, level: Xl_Combine_Level) {
    // -jai-no-legal-dag-combine: the old behaviour (no combine after LegalizeDAG)
    if level >= .AfterLegalizeDAG && !xl_combine_after_legalize_dag { sd_remove_dead_nodes(dag); return; }
    c: Xl_Combiner;
    c.dag = dag; c.st = st; c.level = level;
    c.legal_operations = level >= .AfterLegalizeVectorOps;
    c.legal_types = level >= .AfterLegalizeTypes;
    c.worklist.allocator = temp; c.wl_index.allocator = temp; c.pruning.allocator = temp; c.in_pruning.allocator = temp;
    c.sm.chains_without_mergeable.allocator = temp; c.sm.root_count.allocator = temp;
    // TLI.useTopologicalSorting() is TargetLowering's default (false) for X86 in LLVM 23.1.5 (and
    // -combiner-topological-sorting is off): add all the DAG nodes in AllNodes order, so the worklist pops the last one
    // first. (llc -combiner-topological-sorting=true reproduces the old operands-first order.)
    all := sd_all_nodes(dag);
    // (sized once for the whole DAG: every node goes on the worklist, the unused ones on the pruning list)
    array_reserve(*c.worklist, all.count + 16);
    array_reserve(*c.pruning, all.count + 16);
    for all xl_cmb_add(*c, it, sd_use_empty(dag, it));
    h := sd_handle_begin(dag, dag.root);   // the Dummy HandleSDNode keeping the root alive
    while true {
        n := xl_cmb_next(*c);
        if n == SD_NULL_NODE break;
        if dag.n_opc[n] == ISD.DELETED_NODE continue;
        dag.root = sd_handle_value(dag, h);
        if xl_cmb_delete_unused(*c, n) continue;
        // If this combine is running after legalizing the DAG, re-legalize any nodes pulled off the worklist.
        if level == .AfterLegalizeDAG {
            updated: [..] u32; updated.allocator = temp;
            valid := xl_legalize_node(dag, st, n, *updated);
            for updated if dag.n_opc[it] != ISD.DELETED_NODE xl_cmb_add_with_users(*c, it);
            if !valid continue;
        }
        // Add any operands of the new node which have not yet been combined to the worklist as well.
        for i: 0..cast(s64) sd_nops(dag, n) - 1 xl_cmb_add(*c, sd_op(dag, n, cast(u32) i).node, true, true);
        mark := dag.deleted_log.count;
        rv := xl_combine_node(*c, n);
        if sd_is_null(rv) continue;
        if rv.node == n continue;
        if dag.n_opc[n] == ISD.DELETED_NODE continue;
        saved := dag.cur_order;
        if sd_nvals(dag, n) == sd_nvals(dag, rv.node) sd_rauw_node(dag, n, rv.node);
        else sd_replace_all_uses_with(dag, .{n, 0}, rv);
        dag.cur_order = saved;
        // nodes merged away by the RAUW's re-CSE are gone
        for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(*c, dag.deleted_log[k].n);
        if sd_opc(dag, rv.node) != ISD.EntryToken && dag.n_opc[rv.node] != ISD.DELETED_NODE xl_cmb_add_with_users(*c, rv.node);
        if dag.n_opc[n] != ISD.DELETED_NODE xl_cmb_delete_unused(*c, n);
    }
    dag.root = sd_handle_end(dag, h);
    sd_remove_dead_nodes(dag);
}

// DAGCombiner::combine
xl_combine_node :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    saved := dag.cur_order;
    dag.cur_order = dag.n_order[n];   // SDLoc(N)
    defer dag.cur_order = saved;
    rv := xl_combine_visit(c, n);
    // If nothing happened, try a target-specific DAG combine (xl_combine_x86.jai).
    if sd_is_null(rv) && dag.n_opc[n] != ISD.DELETED_NODE rv = xl_x86_perform_dag_combine(c, n);
    // If nothing happened still, try promoting the operation (xl_promote_ops.jai).
    if sd_is_null(rv) && dag.n_opc[n] != ISD.DELETED_NODE rv = xl_promote_op(c, n);
    // If N is a commutative binary node, try to eliminate it if the commuted version is already present.
    opc := sd_opc(dag, n);
    if sd_is_null(rv) && sd_is_commutative_binop(opc) && sd_nops(dag, n) == 2 {
        n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
        if n0 != n1 && (xl_is_constant_node(dag, n0) || !xl_is_constant_node(dag, n1)) {
            e := sd_get_node_if_exists(dag, opc, dag.n_vts[n], .[n1, n0], dag.n_flags[n]);
            if e != SD_NULL_NODE return .{e, 0};
        }
    }
    return rv;
}

xl_is_constant_node :: (dag: *Sel_Dag, v: SDValue) -> bool { o := sd_vopc(dag, v); return o == ISD.Constant || o == ISD.TargetConstant; }
xl_is_undef :: (dag: *Sel_Dag, v: SDValue) -> bool { o := sd_vopc(dag, v); return o == ISD.UNDEF || o == ISD.POISON; }

// DAGCombiner::visit (the ported cases)
xl_combine_visit :: (c: *Xl_Combiner, n: u32) -> SDValue {
    opc := sd_opc(c.dag, n);
    if opc == {
        case ISD.XOR;   return xl_visit_xor(c, n);
        case ISD.ADD;   return xl_visit_add(c, n);
        case ISD.SUB;   return xl_visit_sub(c, n);
        case ISD.SELECT; return xl_visit_select(c, n);   // (xl_visit_select.jai)
        case ISD.VSELECT; return xl_combine_select_to_pseudo_min_max(c, n);
        case ISD.FADD;  return xl_visit_fadd(c, n);
        case ISD.FSUB;  return xl_visit_fsub(c, n);
        case ISD.FMUL;  return xl_visit_fmul(c, n);
        case ISD.FNEG;  return xl_visit_fneg(c, n);
        case ISD.BUILD_VECTOR; return xl_visit_build_vector(c, n);
        case ISD.SIGN_EXTEND_INREG; return xl_visit_sign_extend_inreg(c, n);
        case ISD.MUL;   return xl_visit_mul(c, n);
        case ISD.SETCC; return xl_visit_setcc(c, n);
        case ISD.BRCOND; return xl_visit_brcond(c, n);   // (xl_simplify_setcc.jai)
        case ISD.SMIN; #through; case ISD.SMAX; #through; case ISD.UMIN; #through;
        case ISD.UMAX;  return xl_visit_iminmax(c, n);    // (xl_visit_misc.jai)
        case ISD.ABS;   return xl_visit_abs(c, n);        // (xl_visit_misc.jai)
        case ISD.SADDO; #through; case ISD.UADDO; return xl_visit_addo(c, n);   // (xl_visit_misc.jai)
        case ISD.SSUBO; #through; case ISD.USUBO; return xl_visit_subo(c, n);   // (xl_visit_misc.jai)
        case ISD.FP_ROUND;  return xl_visit_fp_round(c, n);    // (xl_visit_misc.jai)
        case ISD.FP_EXTEND; return xl_visit_fp_extend(c, n);   // (xl_visit_misc.jai)
        case ISD.FABS;      return xl_visit_fabs(c, n);        // (xl_visit_misc.jai)
        case ISD.FCOPYSIGN; return xl_visit_fcopysign(c, n);   // (xl_visit_misc.jai)
        case ISD.FDIV;      return xl_visit_fdiv(c, n);        // (xl_visit_misc.jai)
        case ISD.ANY_EXTEND_VECTOR_INREG; #through; case ISD.SIGN_EXTEND_VECTOR_INREG; #through;
        case ISD.ZERO_EXTEND_VECTOR_INREG; return xl_visit_extend_vector_inreg(c, n);   // (xl_visit_ext.jai)
        case ISD.TokenFactor; return xl_visit_token_factor(c, n);   // (xl_visit_token_factor.jai)
        case ISD.LIFETIME_END; return xl_visit_lifetime_end(c, n);   // (xl_visit_lifetime.jai)
        case ISD.UADDO_CARRY; return xl_visit_uaddo_carry(c, n);   // (xl_visit_carry.jai)
        case ISD.SADDO_CARRY; return xl_visit_saddo_carry(c, n);   // (xl_visit_carry.jai)
        case ISD.USUBO_CARRY; #through; case ISD.SSUBO_CARRY; return xl_visit_subo_carry(c, n);   // (xl_visit_carry.jai)
        case ISD.SETCCCARRY; return xl_visit_setcccarry(c, n);     // (xl_visit_carry.jai)
        case ISD.FCEIL; #through; case ISD.FTRUNC; #through;
        case ISD.FFLOOR;    return xl_visit_fp_to_integral(c, n);   // (xl_visit_fp_integral.jai)
        case ISD.FMINNUM; #through; case ISD.FMAXNUM; #through; case ISD.FMINIMUM; #through; case ISD.FMAXIMUM; #through;
        case ISD.FMINIMUMNUM; #through; case ISD.FMAXIMUMNUM; return xl_visit_fmin_max(c, n);   // (xl_visit_fp_integral.jai)
        case ISD.SDIV;  return xl_visit_sdiv(c, n);
        case ISD.UDIV;  return xl_visit_udiv(c, n);
        case ISD.SREM; #through;
        case ISD.UREM;  return xl_visit_rem(c, n);
        case ISD.MULHS; #through;
        case ISD.MULHU; return xl_visit_mulh(c, n);
        case ISD.SMUL_LOHI; #through;
        case ISD.UMUL_LOHI; return xl_visit_mul_lohi(c, n);
        case ISD.SIGN_EXTEND; return xl_visit_sign_extend(c, n);   // (xl_visit_ext.jai)
        case ISD.ZERO_EXTEND; return xl_visit_zero_extend(c, n);   // (xl_visit_ext.jai)
        case ISD.ANY_EXTEND;  return xl_visit_any_extend(c, n);    // (xl_visit_ext.jai)
        case ISD.AND;   return xl_visit_and(c, n);
        case ISD.TRUNCATE; return xl_visit_truncate(c, n);
        case ISD.INSERT_VECTOR_ELT; return xl_visit_insert_vector_elt(c, n);
        case ISD.EXTRACT_VECTOR_ELT; return xl_visit_extract_vector_elt(c, n);   // (xl_demanded_elts.jai)
        case ISD.OR;    return xl_visit_or(c, n);      // (xl_visit_logic.jai)
        case ISD.SRA;   return xl_visit_sra(c, n);     // (xl_visit_shifts.jai)
        case ISD.SHL;   return xl_visit_shl(c, n);     // (xl_visit_shifts.jai)
        case ISD.STORE; return xl_visit_store(c, n);   // (xl_combine_store.jai)
        case ISD.LOAD;  return xl_visit_load(c, n);    // (xl_combine_store.jai)
        case ISD.SRL;   return xl_visit_srl(c, n);     // (xl_visit_shifts.jai)
        case ISD.BITCAST; return xl_visit_bitcast(c, n);   // (xl_visit_bitcast.jai)
        case ISD.SINT_TO_FP; #through;
        case ISD.UINT_TO_FP; return xl_visit_int_to_fp(c, n);   // (xl_visit_int_fp.jai)
        case ISD.FP_TO_SINT; #through;
        case ISD.FP_TO_UINT; return xl_visit_fp_to_int(c, n);
        case ISD.SCALAR_TO_VECTOR; return xl_visit_scalar_to_vector(c, n);
        case ISD.CONCAT_VECTORS; return xl_visit_concat_vectors(c, n);   // (xl_visit_concat_vectors.jai)
        case ISD.FREEZE; return xl_visit_freeze(c, n);   // (xl_visit_freeze.jai)
        case ISD.BSWAP; return xl_visit_bswap(c, n);   // (xl_visit_bits.jai)
        case ISD.BITREVERSE; return xl_visit_bitreverse(c, n);
        case ISD.CTLZ; #through; case ISD.CTLZ_ZERO_POISON; #through;
        case ISD.CTTZ; #through; case ISD.CTTZ_ZERO_POISON; return xl_visit_count_zeros(c, n);
        case ISD.CTPOP; return xl_visit_ctpop(c, n);
        case ISD.SADDSAT; #through; case ISD.UADDSAT; #through;
        case ISD.SSUBSAT; #through; case ISD.USUBSAT; return xl_visit_add_sub_sat(c, n);   // (xl_visit_sat.jai)
        case ISD.SMULO; #through; case ISD.UMULO; return xl_visit_mulo(c, n);
        case ISD.ABS_MIN_POISON; return xl_visit_abs_min_poison(c, n);
        case ISD.MERGE_VALUES; return xl_visit_merge_values(c, n);
        case ISD.ROTL; #through; case ISD.ROTR; return xl_visit_rotate(c, n);   // (xl_visit_rotate.jai)
        case ISD.FSHL; #through; case ISD.FSHR; return xl_visit_funnel_shift(c, n);   // (xl_visit_funnel.jai)
        case ISD.EXTRACT_SUBVECTOR; return xl_visit_extract_subvector(c, n);   // (xl_visit_subvector.jai)
        case ISD.INSERT_SUBVECTOR; return xl_visit_insert_subvector(c, n);
        case ISD.VECTOR_SHUFFLE; return xl_visit_vector_shuffle(c, n);   // (xl_visit_vector_shuffle.jai)
    }
    return SD_NULL;
}

// ISD::getSetCCInverse
xl_setcc_inverse :: (cc: u32, op_vt: MVT) -> u32 {
    op := cc;
    if mvt_is_integer(op_vt) op ^= 7;   // Flip L, G, E bits, but not U.
    else op ^= 15;                      // Flip all of the condition bits.
    if op > ISD.SETTRUE2 op &= ~cast(u32) 8;   // Don't let N and U bits get set.
    return op;
}

// visitXOR (scalars: the folds listed in order; foldBinOpIntoSelect, the min-signed visitADDLike call, the
// SELECT_CC/STRICT setcc equivalents, unfoldMaskedMerge, combineCarryDiamond and the min/max fold are not ported)
xl_visit_xor :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    if mvt_is_vector(vt) return SD_NULL;
    // fold (xor undef, undef) -> 0. This is a common idiom (misuse).
    if xl_is_undef(dag, n0) && xl_is_undef(dag, n1) return sd_get_constant(dag, 0, vt);
    // fold (xor x, undef) -> undef
    if xl_is_undef(dag, n0) return n0;
    if xl_is_undef(dag, n1) return n1;
    // (constant folding, constant to the RHS and xor x, 0 happen in getNode)
    bits := mvt_size_in_bits(vt);
    if bits > 64 return SD_NULL;
    // reassociate xor
    rx := xl_reassociate_ops(c, ISD.XOR, n0, n1, dag.n_flags[n]);
    if !sd_is_null(rx) return rx;
    // fold (a^b) -> (a|b) iff a and b share no bits.
    if (!c.legal_operations || xl_is_operation_legal(st, ISD.OR, vt)) && sd_have_no_common_bits_set(dag, n0, n1)
        return sd_get_node_flags(dag, ISD.OR, vt, .[n0, n1], SDF_DISJOINT);
    n0_opc := sd_vopc(dag, n0);
    // fold not (setcc x, y, cc) -> setcc x y !cc
    if xl_is_const_true_val(dag, n1) && n0_opc == ISD.SETCC {
        lhs := sd_op(dag, n0.node, 0); rhs := sd_op(dag, n0.node, 1);
        cc := sd_cond_code(dag, sd_op(dag, n0.node, 2));
        not_cc := xl_setcc_inverse(cc, sd_vt(dag, lhs));
        if !c.legal_operations || xl_is_cond_code_legal(c.st, not_cc, sd_vt(dag, lhs)) {
            saved := dag.cur_order;
            dag.cur_order = dag.n_order[n0.node];   // SDLoc(N0)
            r := sd_get_setcc(dag, vt, lhs, rhs, not_cc, dag.n_flags[n0.node]);
            dag.cur_order = saved;
            return r;
        }
    }
    one_use_setcc :: (dag: *Sel_Dag, v: SDValue) -> bool { return sd_vopc(dag, v) == ISD.SETCC && sd_value_has_one_use(dag, v); }
    // fold (not (zext (setcc x, y))) -> (zext (not (setcc x, y)))
    if xl_is_one_constant(dag, n1) && n0_opc == ISD.ZERO_EXTEND && sd_value_has_one_use(dag, n0) && sd_vopc(dag, sd_op(dag, n0.node, 0)) == ISD.SETCC {
        v := sd_op(dag, n0.node, 0);
        saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node];
        v = sd_get_node(dag, ISD.XOR, sd_vt(dag, v), v, sd_get_constant(dag, 1, sd_vt(dag, v)));
        dag.cur_order = saved;
        xl_cmb_add(c, v.node);
        return sd_get_node(dag, ISD.ZERO_EXTEND, vt, v);
    }
    // fold (not (or x, y)) -> (and (not x), (not y)) iff x or y are setcc
    // fold (not (and x, y)) -> (or (not x), (not y)) iff x or y are setcc
    if xl_is_one_constant(dag, n1) && vt == .i1 && sd_value_has_one_use(dag, n0) && (n0_opc == ISD.OR || n0_opc == ISD.AND) {
        n00 := sd_op(dag, n0.node, 0); n01 := sd_op(dag, n0.node, 1);
        if one_use_setcc(dag, n01) || one_use_setcc(dag, n00) {
            nop: u32 = ifx n0_opc == ISD.AND then cast(u32) ISD.OR else ISD.AND;
            a := sd_get_node(dag, ISD.XOR, vt, n00, n1);
            b := sd_get_node(dag, ISD.XOR, vt, n01, n1);
            xl_cmb_add(c, a.node); xl_cmb_add(c, b.node);
            return sd_get_node(dag, nop, vt, a, b);
        }
    }
    // fold (not (or x, y)) -> (and (not x), (not y)) iff x or y are constants
    // fold (not (and x, y)) -> (or (not x), (not y)) iff x or y are constants
    if xl_is_all_ones_constant(dag, n1) && sd_value_has_one_use(dag, n0) && (n0_opc == ISD.OR || n0_opc == ISD.AND) {
        n00 := sd_op(dag, n0.node, 0); n01 := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, n01) == ISD.Constant || sd_vopc(dag, n00) == ISD.Constant {
            nop: u32 = ifx n0_opc == ISD.AND then cast(u32) ISD.OR else ISD.AND;
            a := sd_get_node(dag, ISD.XOR, vt, n00, n1);
            b := sd_get_node(dag, ISD.XOR, vt, n01, n1);
            xl_cmb_add(c, a.node); xl_cmb_add(c, b.node);
            return sd_get_node(dag, nop, vt, a, b);
        }
    }
    // fold (not (sub Y, X)) -> (add X, ~Y) if Y is a constant
    if n0_opc == ISD.SUB && xl_is_all_ones_constant(dag, n1) {
        y := sd_op(dag, n0.node, 0); x := sd_op(dag, n0.node, 1);
        if sd_vopc(dag, y) == ISD.Constant
            return sd_get_node_flags(dag, ISD.ADD, vt, .[x, sd_get_constant(dag, ~dag.n_aux[y.node] & kb_mask(cast(u32) bits), vt)], dag.n_flags[n]);
    }
    // fold (not (add X, -1)) -> (neg X)
    if n0_opc == ISD.ADD && sd_value_has_one_use(dag, n0) && xl_is_all_ones_constant(dag, n1) && xl_is_all_ones_constant(dag, sd_op(dag, n0.node, 1))
        return sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), sd_op(dag, n0.node, 0));
    // fold (xor (and x, y), y) -> (and (not x), y)
    if n0_opc == ISD.AND && sd_value_has_one_use(dag, n0) && sd_op(dag, n0.node, 1) == n1 {
        x := sd_op(dag, n0.node, 0);
        saved := dag.cur_order; dag.cur_order = dag.n_order[x.node];
        not_x := sd_get_not(dag, x, vt);
        dag.cur_order = saved;
        xl_cmb_add(c, not_x.node);
        return sd_get_node(dag, ISD.AND, vt, not_x, n1);
    }
    // fold Y = sra (X, size(X)-1); xor (add (X, Y), Y) -> (abs X)
    if !c.legal_operations || xl_is_operation_legal_or_custom(st, ISD.ABS, vt) {
        a := ifx n0_opc == ISD.ADD then n0 else n1;
        s := ifx n0_opc == ISD.SRA then n0 else n1;
        if sd_vopc(dag, a) == ISD.ADD && sd_vopc(dag, s) == ISD.SRA {
            a0 := sd_op(dag, a.node, 0); a1 := sd_op(dag, a.node, 1); s0 := sd_op(dag, s.node, 0);
            if (a0 == s && a1 == s0) || (a1 == s && a0 == s0) {
                sc := sd_op(dag, s.node, 1);
                if sd_vopc(dag, sc) == ISD.Constant && dag.n_aux[sc.node] == cast(u64) (bits - 1)
                    return sd_get_node(dag, ISD.ABS, vt, s0);
            }
        }
    }
    // fold (xor x, x) -> 0
    if n0 == n1 return sd_get_constant(dag, 0, vt);
    // fold (xor (shl 1, x), -1) -> (rotl ~1, x)
    if xl_is_operation_legal_or_custom(st, ISD.ROTL, vt) && n0_opc == ISD.SHL && xl_is_all_ones_constant(dag, n1) && xl_is_one_constant(dag, sd_op(dag, n0.node, 0))
        return sd_get_node(dag, ISD.ROTL, vt, sd_get_constant(dag, ~cast(u64) 1 & kb_mask(cast(u32) bits), vt), sd_op(dag, n0.node, 1));
    // Simplify: xor (op x...), (op y...)  -> (op (xor x, y))  (xl_visit_logic.jai)
    if n0_opc == sd_vopc(dag, n1) {
        r := xl_hoist_logic_op_with_same_opcode_hands(c, n);
        if !sd_is_null(r) return r;
    }
    // (xl_visit_and.jai)
    rs := xl_fold_logic_of_shifts(dag, n, n0, n1);
    if !sd_is_null(rs) return rs;
    rs = xl_fold_logic_of_shifts(dag, n, n1, n0);
    if !sd_is_null(rs) return rs;
    rs = xl_fold_logic_tree_of_shifts(dag, n, n0, n1);
    if !sd_is_null(rs) return rs;
    // (unfoldMaskedMerge: not ported)
    // Simplify the expression using non-local knowledge. (xl_demanded_bits.jai)
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    rs = xl_combine_carry_diamond(c, n0, n1, n);   // (xl_visit_carry.jai)
    if !sd_is_null(rs) return rs;
    return SD_NULL;
}

// TargetLowering::isConstTrueVal (scalar; X86 booleans are ZeroOrOneBooleanContent)
xl_is_const_true_val :: (dag: *Sel_Dag, v: SDValue) -> bool {
    if sd_vopc(dag, v) != ISD.Constant return false;
    bits := mvt_size_in_bits(sd_vt(dag, v));
    if bits > 64 return dag.n_aux[v.node] == 1 && dag.n_aux2[v.node] == 0;
    return sd_trunc_to_bits(dag.n_aux[v.node], cast(u32) bits) == 1;
}

// visitMUL (scalar)
xl_visit_mul :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    n0 := sd_op(dag, n, 0); n1 := sd_op(dag, n, 1);
    vt := sd_vt(dag, n0);
    if mvt_is_vector(vt) return SD_NULL;
    bits := mvt_size_in_bits(vt);
    // fold (mul x, undef) -> 0
    if xl_is_undef(dag, n0) || xl_is_undef(dag, n1) return sd_get_constant(dag, 0, vt);
    // (constant folding and the canonicalization happen in getNode)
    if sd_vopc(dag, n1) != ISD.Constant || bits > 64 {
        // (reassociateOps for MUL: not ported) Simplify the operands using demanded-bits information.
        if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
        return SD_NULL;
    }
    k := sd_trunc_to_bits(dag.n_aux[n1.node], cast(u32) bits);
    opaque := sd_is_opaque(dag, n1.node);
    all_ones := sd_trunc_to_bits(0xFFFF_FFFF_FFFF_FFFF, cast(u32) bits);
    // fold (mul x, 0) -> 0
    if k == 0 return n1;
    // fold (mul x, 1) -> x
    if k == 1 return n0;
    // (foldBinOpIntoSelect: not ported)
    // fold (mul x, -1) -> 0-x
    if k == all_ones return sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), n0);
    is_pow2 :: (x: u64) -> bool { return x != 0 && (x & (x - 1)) == 0; }
    log2 :: (x: u64) -> u64 { r: u64 = 0; y := x; while y > 1 { y >>= 1; r += 1; } return r; }
    // fold (mul x, (1 << c)) -> x << c  (BuildLogBase2: a power-of-2 non-opaque constant)
    if !opaque && is_pow2(k) {
        lg := log2(k);
        flags: u32 = 0;
        if dag.n_flags[n] & SDF_NUW flags |= SDF_NUW;
        // Preserve nsw when the shift amount is strictly less than BitWidth - 1.
        if (dag.n_flags[n] & SDF_NSW) && lg < cast(u64) bits - 1 flags |= SDF_NSW;
        amt := sd_get_constant(dag, lg, xl_shift_amount_ty(vt));
        return sd_get_node_flags(dag, ISD.SHL, vt, .[n0, amt], flags);
    }
    // fold (mul x, -(1 << c)) -> -(x << c)
    neg := sd_trunc_to_bits(0 - k, cast(u32) bits);
    if !opaque && is_pow2(neg) {
        lg := log2(neg);
        shl := sd_get_node(dag, ISD.SHL, vt, n0, sd_get_constant(dag, lg, xl_shift_amount_ty(vt)));
        return sd_get_node(dag, ISD.SUB, vt, sd_get_constant(dag, 0, vt), shl);
    }
    // (fold (mul (shl X, c1), c2), (mul (shl X, Y), Z), (mul (add (shl X, c1), C)), the mul-by-neg folds: not ported)
    // fold (mul (add x, c1), c2) -> (add (mul x, c2), c1*c2)
    if sd_vopc(dag, n0) == ISD.ADD && sd_vopc(dag, sd_op(dag, n0.node, 1)) == ISD.Constant && xl_is_mul_add_with_const_profitable(dag, n, n0, n1) {
        return sd_get_node(dag, ISD.ADD, vt, sd_get_node(dag, ISD.MUL, vt, sd_op(dag, n0.node, 0), n1),
                           sd_get_node(dag, ISD.MUL, vt, sd_op(dag, n0.node, 1), n1));
    }
    // (reassociateOps for MUL: not ported) Simplify the operands using demanded-bits information.
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    return SD_NULL;
}

// TargetLowering::optimizeSetCCByHoistingAndByConstFromLogicalShift with X86's
// shouldProduceAndByConstByHoistingConstFromShiftsLHSOfAnd (scalars: hasBitTest, then always beneficial)
xl_optimize_setcc_by_hoisting_and_by_const_from_logical_shift :: (c: *Xl_Combiner, scc_vt: MVT, n0: SDValue, n1c: SDValue, cond: u32) -> SDValue {
    dag := c.dag;
    // LHS of comparison should be an one-use 'and'.
    if sd_vopc(dag, n0) != ISD.AND || !sd_has_one_use(dag, n0.node) return SD_NULL;
    x := sd_op(dag, n0.node, 0);
    mask := sd_op(dag, n0.node, 1);
    match :: (dag: *Sel_Dag, v: SDValue, x: SDValue) -> (ok: bool, new_opc: u32, cv: SDValue, y: SDValue) {
        if !sd_value_has_one_use(dag, v) return false, 0, SD_NULL, SD_NULL;
        old := sd_vopc(dag, v);
        new_opc: u32;
        if old == ISD.SHL new_opc = ISD.SRL;
        else if old == ISD.SRL new_opc = ISD.SHL;
        else return false, 0, SD_NULL, SD_NULL;
        cv := sd_op(dag, v.node, 0);
        if sd_vopc(dag, cv) != ISD.Constant return false, 0, SD_NULL, SD_NULL;
        y := sd_op(dag, v.node, 1);
        xc := sd_vopc(dag, x) == ISD.Constant;
        if mvt_is_scalar_integer(sd_vt(dag, x)) {
            // hasBitTest: keep / form the 'bit test' pattern ((1 << Y) & C)
            if old == ISD.SHL && xl_is_one_constant(dag, cv) return false, 0, SD_NULL, SD_NULL;
            if xc && new_opc == ISD.SHL && xl_is_one_constant(dag, x) return true, new_opc, cv, y;
        }
        if xc return false, 0, SD_NULL, SD_NULL;
        // (X86: always beneficial for scalars; the vector forms are not reached: scalars only here)
        return true, new_opc, cv, y;
    }
    ok, nopc, cv, y := match(dag, mask, x);
    if !ok {
        t := x; x = mask; mask = t;
        ok, nopc, cv, y = match(dag, mask, x);
        if !ok return SD_NULL;
    }
    vt := sd_vt(dag, x);
    // ((X 'OppositeShiftOpcode' Y) & C) Cond 0
    t0 := sd_get_node(dag, nopc, vt, x, y);
    t1 := sd_get_node(dag, ISD.AND, vt, t0, cv);
    return sd_get_setcc(dag, scc_vt, t1, n1c, cond);
}

// The legalization part of SelectionDAGISel::CodeGenAndEmitDAG (no LegalizeVectorOps yet: vectors fail loudly in
// the type legalizer).
xl_legalize_and_combine :: (dag: *Sel_Dag, st: *X86_Lowering) {
    // (-time-passes: LLVM's "Instruction Selection and Scheduling" timer group names)
    if time_passes tp_begin("isel: DAG Combining 1");
    xl_dag_combine(dag, st, .BeforeLegalizeTypes);
    if time_passes { tp_end(); tp_begin("isel: Type Legalization"); }
    changed := xl_legalize_types(dag, st);
    dag.new_nodes_must_have_legal_types = true;
    if time_passes { tp_end(); tp_begin("isel: DAG Combining after legalize types"); }
    if changed xl_dag_combine(dag, st, .AfterLegalizeTypes);
    if time_passes { tp_end(); tp_begin("isel: DAG Legalization"); }
    xl_legalize_dag(dag, st);
    if time_passes { tp_end(); tp_begin("isel: DAG Combining 2"); }
    xl_dag_combine(dag, st, .AfterLegalizeDAG);
    if time_passes tp_end();
}

// DAGCombiner::isMulAddWithConstProfitable (X86 keeps TargetLowering's default isMulAddWithConstProfitable: true)
xl_is_mul_add_with_const_profitable :: (dag: *Sel_Dag, mul_node: u32, add_node: SDValue, const_node: SDValue) -> bool {
    // If the add only has one use, and the target thinks the folding is profitable, this would be OK to do.
    if sd_has_one_use(dag, add_node.node) return true;
    // Walk all the users of the constant with which we're multiplying.
    for user: sd_users(dag, const_node.node) {
        if user == mul_node continue;
        if sd_opc(dag, user) != ISD.MUL continue;
        other := ifx sd_op(dag, user, 0) == const_node then sd_op(dag, user, 1) else sd_op(dag, user, 0);
        mul_var := sd_op(dag, add_node.node, 0);
        // a common multiply (ConstNode * A) that we can save
        if other.node == mul_var.node return true;
        // a future expansion will give us a common multiply
        if sd_vopc(dag, other) == ISD.ADD && sd_vopc(dag, sd_op(dag, other.node, 1)) == ISD.Constant && sd_op(dag, other.node, 0).node == mul_var.node
            return true;
    }
    return false;
}

// visitTRUNCATE (in LLVM's order; not ported: foldToSaturated, foldSubToUSubSat, foldABSToABD, the BUILD_VECTOR /
// SPLAT_VECTOR / CONCAT_VECTORS / buildvector-bitcast folds, and everything
// after the narrowing of a binop with a constant)
xl_visit_truncate :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    n0 := sd_op(dag, n, 0);
    vt := sd_node_vt(dag, n, 0);
    src_vt := sd_vt(dag, n0);
    // trunc(undef) = undef
    if sd_is_undef(dag, n0) return sd_get_undef(dag, vt);
    if mvt_is_extended(vt) || mvt_is_extended(src_vt) return SD_NULL;
    o0 := sd_vopc(dag, n0);
    // fold (truncate (truncate x)) -> (truncate x)
    if o0 == ISD.TRUNCATE return sd_get_node(dag, ISD.TRUNCATE, vt, sd_op(dag, n0.node, 0));
    // (fold (truncate c1) -> c1 happens in getNode)
    // fold (truncate (ext x)) -> (ext x) or (truncate x) or x
    if o0 == ISD.ZERO_EXTEND || o0 == ISD.SIGN_EXTEND || o0 == ISD.ANY_EXTEND {
        x := sd_op(dag, n0.node, 0);
        xb := mvt_size_in_bits(mvt_scalar_type(sd_vt(dag, x)));
        vb := mvt_size_in_bits(mvt_scalar_type(vt));
        // if the source is smaller than the dest, we still need an extend.
        if xb < vb {
            flags: u32 = 0;
            if o0 == ISD.ZERO_EXTEND flags = dag.n_flags[n0.node] & SDF_NONNEG;
            return sd_get_node_flags(dag, o0, vt, .[x], flags);
        }
        // if the source is larger than the dest, than we just need the truncate.
        if xb > vb return sd_get_node(dag, ISD.TRUNCATE, vt, x);
        // if the source and dest are the same type, we can drop both the extend and the truncate.
        return x;
    }
    // Try to narrow a truncate-of-sext_in_reg to the destination type (X86 preferSextInRegOfTruncate: scalars).
    if !c.legal_types && o0 == ISD.SIGN_EXTEND_INREG && sd_value_has_one_use(dag, n0) && !mvt_is_vector(src_vt) {
        x := sd_op(dag, n0.node, 0); ext_val := sd_op(dag, n0.node, 1);
        ext_vt := cast(MVT) dag.n_aux[ext_val.node];
        if mvt_size_in_bits(ext_vt) < mvt_size_in_bits(vt) {
            trx := sd_get_node(dag, ISD.TRUNCATE, vt, x);
            return sd_get_node(dag, ISD.SIGN_EXTEND_INREG, vt, trx, ext_val);
        }
    }
    // If this is anyext(trunc), don't fold it, allow ourselves to be folded.
    if sd_has_one_use(dag, n) {
        for u: sd_users(dag, n) if u != SD_NULL_NODE && sd_opc(dag, u) == ISD.ANY_EXTEND return SD_NULL;
    }
    // Fold extract-and-trunc into a narrow extract.
    if c.legal_types && !c.legal_operations && mvt_is_scalar_integer(vt) && vt != .i1 && sd_has_one_use(dag, n0.node) {
        src := n0;
        elt_offset: s64 = 0;
        tr_bits := cast(s64) mvt_size_in_bits(vt);
        if sd_vopc(dag, src) == ISD.SRL && sd_has_one_use(dag, sd_op(dag, src.node, 0).node) {
            ok, sh := xl_db_valid_shift_amount(dag, src, 0);
            if ok && sh % tr_bits == 0 { src = sd_op(dag, src.node, 0); elt_offset = sh / tr_bits; }
        }
        if sd_vopc(dag, src) == ISD.EXTRACT_VECTOR_ELT {
            vec_ty := sd_vt(dag, sd_op(dag, src.node, 0));
            ex_bits := cast(s64) mvt_size_in_bits(sd_vt(dag, src));
            ratio := ex_bits / tr_bits;
            nvt := mvt_get_vector_vt(vt, cast(u32) (cast(s64) mvt_vector_num_elements(vec_ty) * ratio));
            elt_no := sd_op(dag, src.node, 1);
            if sd_vopc(dag, elt_no) == ISD.Constant && nvt != .INVALID_SIMPLE_VALUE_TYPE && xl_is_type_legal(st, nvt) {
                index := cast(s64) dag.n_aux[elt_no.node] * ratio + elt_offset;
                return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, xl_bitcast(dag, nvt, sd_op(dag, src.node, 0)), sd_get_vector_idx_constant(dag, cast(u64) index));
            }
        }
    }
    // trunc (select c, a, b) -> select c, (trunc a), (trunc b)
    if o0 == ISD.SELECT && sd_has_one_use(dag, n0.node) && xl_is_truncate_free_vt(src_vt, vt) {
        if !c.legal_operations || (xl_is_operation_legal(st, ISD.SELECT, src_vt) && xl_is_narrowing_profitable(src_vt, vt)) {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n0.node];
            t0 := sd_get_node(dag, ISD.TRUNCATE, vt, sd_op(dag, n0.node, 1));
            t1 := sd_get_node(dag, ISD.TRUNCATE, vt, sd_op(dag, n0.node, 2));
            dag.cur_order = saved;
            return sd_get_node(dag, ISD.SELECT, vt, sd_op(dag, n0.node, 0), t0, t1);
        }
    }
    // trunc (shl x, K) -> shl (trunc x), K => K < VT.getScalarSizeInBits()
    if o0 == ISD.SHL && sd_has_one_use(dag, n0.node) && (!c.legal_operations || xl_is_operation_legal(st, ISD.SHL, vt)) && xl_is_type_desirable_for_op(st, ISD.SHL, vt) {
        amt := sd_op(dag, n0.node, 1);
        k := sd_compute_known_bits(dag, amt);
        size := mvt_size_in_bits(mvt_scalar_type(vt));
        lg: u32 = 0; while (cast(u64) 1 << (lg + 1)) <= cast(u64) size lg += 1;
        if k.bits != 0 && kb_clz(k.one | (~k.zero & kb_mask(k.bits)), k.bits) >= k.bits - lg && !mvt_is_vector(vt) {
            amt_vt := xl_shift_amount_ty(vt);
            tr := sd_get_node(dag, ISD.TRUNCATE, vt, sd_op(dag, n0.node, 0));
            if amt_vt != sd_vt(dag, amt) { amt = sd_get_zext_or_trunc(dag, amt, amt_vt); xl_cmb_add(c, amt.node); }
            return sd_get_node(dag, ISD.SHL, vt, tr, amt);
        }
    }
    // fold (truncate (load x)) -> (smaller load x); fold (truncate (srl (load x), c)) -> (smaller load (x+c/evtbits))
    // (xl_visit_and.jai)
    if !c.legal_types || xl_is_type_desirable_for_op(st, o0, vt) {
        reduced := xl_reduce_load_width(c, n);
        if !sd_is_null(reduced) return reduced;
        // Handle the case where the truncated result is at least as wide as the loaded type.
        if sd_value_has_one_use(dag, n0) && o0 == ISD.LOAD && n0.res == 0 && sd_indexed_mode(dag, n0.node) == ISD.UNINDEXED {
            ln0 := n0.node;
            if xl_mmo_is_simple(dag, ln0) && mvt_size_in_bits(dag.n_mem_vt[ln0]) <= mvt_size_in_bits(vt) {
                saved := dag.cur_order; dag.cur_order = dag.n_order[ln0];
                new_load := sd_get_ext_load(dag, sd_load_ext_type(dag, ln0), vt, sd_op(dag, ln0, 0), sd_op(dag, ln0, 1), dag.n_mem_vt[ln0], dag.n_mmo[ln0]);
                dag.cur_order = saved;
                mark := dag.deleted_log.count;
                sd_replace_all_uses_with(dag, .{ln0, 1}, .{new_load.node, 1});
                for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
                return new_load;
            }
        }
    }
    // (the CONCAT_VECTORS fold: not ported)
    // Fold truncate of a bitcast of a vector to an extract of the low vector element.
    if o0 == ISD.BITCAST && !mvt_is_vector(vt) {
        vec_src := sd_op(dag, n0.node, 0);
        vsvt := sd_vt(dag, vec_src);
        if mvt_is_vector(vsvt) && mvt_vector_element_type(vsvt) == vt && (!c.legal_operations || xl_is_operation_legal(st, ISD.EXTRACT_VECTOR_ELT, vsvt))
            return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, vec_src, sd_get_vector_idx_constant(dag, 0));
    }
    // Simplify the operands using demanded-bits information. (xl_demanded_bits.jai)
    if xl_cmb_simplify_demanded_bits(c, .{n, 0}) return .{n, 0};
    // Narrow a suitable binary operation with a non-opaque constant operand by moving it ahead of the truncate.
    // This is limited to pre-legalization because targets may prefer a wider type during later combines and
    // invert this transform.
    if o0 == ISD.ADD || o0 == ISD.SUB || o0 == ISD.MUL || o0 == ISD.AND || o0 == ISD.OR || o0 == ISD.XOR {
        a := sd_op(dag, n0.node, 0); b := sd_op(dag, n0.node, 1);
        if !c.legal_operations && sd_has_one_use(dag, n0.node) &&
           (a == b || xl_is_constant_or_constant_vector(dag, a) || xl_is_constant_or_constant_vector(dag, b)) {
            if (!mvt_is_vector(vt) && mvt_is_integer(vt)) || xl_is_operation_legal(c.st, o0, vt) {
                nl := sd_get_node(dag, ISD.TRUNCATE, vt, a);
                nr := sd_get_node(dag, ISD.TRUNCATE, vt, b);
                flags: u32 = 0;
                // Propagate nuw for sub.
                if o0 == ISD.SUB && (dag.n_flags[n0.node] & SDF_NUW) && mvt_size_in_bits(src_vt) <= 64 &&
                   sd_masked_value_is_zero(dag, a, kb_mask(cast(u32) mvt_size_in_bits(src_vt)) & ~kb_mask(cast(u32) mvt_size_in_bits(vt)))
                    flags = SDF_NUW;
                return sd_get_node_flags(dag, o0, vt, .[nl, nr], flags);
            }
        }
    }
    return SD_NULL;
}

// isConstantOrConstantVector (NoOpaques = true)
xl_is_constant_or_constant_vector :: (dag: *Sel_Dag, v: SDValue) -> bool {
    if sd_vopc(dag, v) == ISD.Constant return !sd_is_opaque(dag, v.node);
    if sd_vopc(dag, v) != ISD.BUILD_VECTOR return false;
    for i: 0..cast(s64) sd_nops(dag, v.node) - 1 {
        e := sd_op(dag, v.node, cast(u32) i);
        o := sd_vopc(dag, e);
        if o == ISD.UNDEF continue;
        if o != ISD.Constant || sd_is_opaque(dag, e.node) return false;
    }
    return true;
}

// DAGCombiner::visitINSERT_VECTOR_ELT, the constant-index folds: out-of-bounds -> poison, redundant re-insertion,
// poison/undef elements, the index-order canonicalization of insert chains and the conversion of an insert chain
// into a BUILD_VECTOR. Not ported (the node is left alone when they could apply: inserted extracts, loads and
// bitcasts, shuffle or load sources): the variable-index cases, mergeInsertEltWithShuffle,
// combineInsertEltToShuffle, combineInsertEltToLoad, the VECTOR_SHUFFLE step of the chain walk and the AND/OR
// mask form for 0/-1 insertions.
xl_visit_insert_vector_elt :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    in_vec := sd_op(dag, n, 0); in_val := sd_op(dag, n, 1); elt_no := sd_op(dag, n, 2);
    vt := sd_node_vt(dag, n, 0);
    if mvt_is_extended(vt) || sd_vopc(dag, elt_no) != ISD.Constant return SD_NULL;
    num_elts := cast(u64) mvt_vector_num_elements(vt);
    elt := dag.n_aux[elt_no.node];
    // Insert into out-of-bounds element is poison.
    if elt >= num_elts return sd_get_poison(dag, vt);
    // Remove redundant insertions: (insert_vector_elt x (extract_vector_elt x idx) idx) -> x
    if sd_vopc(dag, in_val) == ISD.EXTRACT_VECTOR_ELT && sd_op(dag, in_val.node, 0) == in_vec && sd_op(dag, in_val.node, 1) == elt_no
        return in_vec;
    // Remove insert of UNDEF/POISON elements.
    vo := sd_vopc(dag, in_val);
    if vo == ISD.UNDEF || vo == ISD.POISON {
        if vo == ISD.POISON || sd_vopc(dag, in_vec) == ISD.UNDEF return in_vec;
        return sd_get_node(dag, ISD.FREEZE, vt, in_vec);
    }
    if num_elts == 1 return SD_NULL;   // (the <1 x T> special case is not ported)
    // (not ported, see above)
    if vo == ISD.EXTRACT_VECTOR_ELT || vo == ISD.LOAD || vo == ISD.BITCAST return SD_NULL;
    iv := sd_vopc(dag, in_vec);
    if iv == ISD.LOAD || iv == ISD.VECTOR_SHUFFLE return SD_NULL;
    // Canonicalize insert_vector_elt dag nodes:
    // (insert_vector_elt (insert_vector_elt A, Idx0), Idx1) -> (insert_vector_elt (insert_vector_elt A, Idx1), Idx0)
    // when the child has one use and Idx1 < Idx0.
    if iv == ISD.INSERT_VECTOR_ELT && sd_has_one_use(dag, in_vec.node) && sd_vopc(dag, sd_op(dag, in_vec.node, 2)) == ISD.Constant {
        other := dag.n_aux[sd_op(dag, in_vec.node, 2).node];
        if elt < other {
            new_op := sd_get_node(dag, ISD.INSERT_VECTOR_ELT, vt, sd_op(dag, in_vec.node, 0), in_val, elt_no);
            xl_cmb_add(c, new_op.node);
            return sd_get_node(dag, ISD.INSERT_VECTOR_ELT, vt, new_op, sd_op(dag, in_vec.node, 1), sd_op(dag, in_vec.node, 2));
        }
    }
    // Attempt to convert an insert_vector_elt chain into a legal build_vector (X86: BUILD_VECTOR is never Legal for
    // these types, so only before LegalOperations).
    if c.legal_operations return SD_NULL;
    ops := NewArray(cast(s64) num_elts, SDValue,, allocator = temp);
    have := NewArray(cast(s64) num_elts, bool,, allocator = temp);
    max_elt_vt := sd_vt(dag, in_val);
    is_int := mvt_is_integer(vt);
    add_op :: (ops: [] SDValue, have: [] bool, max_vt: *MVT, is_int: bool, dag: *Sel_Dag, e: SDValue, idx: s64) {
        if have[idx] return;
        ops[idx] = e; have[idx] = true;
        if is_int { evt := sd_vt(dag, e); if mvt_size_in_bits(evt) > mvt_size_in_bits(max_vt.*) max_vt.* = evt; }
    }
    canonicalize :: (dag: *Sel_Dag, vt: MVT, ops: [] SDValue, have: [] bool, max_vt: MVT, is_int: bool) -> SDValue {
        for i: 0..ops.count - 1 {
            if have[i] { if is_int ops[i] = sd_get_any_ext_or_trunc(dag, ops[i], max_vt); }
            else ops[i] = sd_get_undef(dag, max_vt);
        }
        return sd_get_build_vector(dag, vt, ops);
    }
    ops[elt] = in_val; have[elt] = true;
    cur := in_vec;
    while true {
        co := sd_vopc(dag, cur);
        // UNDEF - build new BUILD_VECTOR from already inserted operands.
        if co == ISD.UNDEF || co == ISD.POISON return canonicalize(dag, vt, ops, have, max_elt_vt, is_int);
        // BUILD_VECTOR - insert unused operands and build new BUILD_VECTOR.
        if co == ISD.BUILD_VECTOR && sd_has_one_use(dag, cur.node) {
            for i: 0..cast(s64) num_elts - 1 add_op(ops, have, *max_elt_vt, is_int, dag, sd_op(dag, cur.node, cast(u32) i), i);
            return canonicalize(dag, vt, ops, have, max_elt_vt, is_int);
        }
        // SCALAR_TO_VECTOR - insert unused scalar and build new BUILD_VECTOR.
        if co == ISD.SCALAR_TO_VECTOR && sd_has_one_use(dag, cur.node) {
            add_op(ops, have, *max_elt_vt, is_int, dag, sd_op(dag, cur.node, 0), 0);
            return canonicalize(dag, vt, ops, have, max_elt_vt, is_int);
        }
        // INSERT_VECTOR_ELT - insert operand and continue up the chain.
        if co == ISD.INSERT_VECTOR_ELT && sd_has_one_use(dag, cur.node) {
            ci := sd_op(dag, cur.node, 2);
            if sd_vopc(dag, ci) == ISD.Constant && dag.n_aux[ci.node] < num_elts {
                add_op(ops, have, *max_elt_vt, is_int, dag, sd_op(dag, cur.node, 1), cast(s64) dag.n_aux[ci.node]);
                all := true; for have if !it all = false;
                // Found entire BUILD_VECTOR.
                if all return canonicalize(dag, vt, ops, have, max_elt_vt, is_int);
                cur = sd_op(dag, cur.node, 0);
                continue;
            }
        }
        break;
    }
    return SD_NULL;
}
