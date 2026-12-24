// SelectionDAGLegalize: make every operation legal for the target (after the types are legal).
// Ports (a subset of) llvm/lib/CodeGen/SelectionDAG/LegalizeDAG.cpp: LegalizeDAG, LegalizeOp (the action
// selection switch, shift-amount operands, Legal / Custom / Expand / Promote dispatch), LegalizeLoadOps /
// LegalizeStoreOps (byte-sized promotion of i1 extending loads / truncating stores) and ExpandNode (the cases below).
// Custom lowering goes to xl_lower_operation (X86TargetLowering::LowerOperation, xl_lower_ops.jai).
//
// Driver: like LLVM, repeat "visit every node in topological order" until nothing changes; a node is legalized
// once (LegalizedNodes), replacements are RAUW'd and dead nodes removed at the end.

Xl_Dag_Legalizer :: struct {
    dag: *Sel_Dag;
    st: *X86_Lowering;
    changed: bool;
    // SelectionDAG::LegalizeOp(N, UpdatedNodes) (the combiner after LegalizeDAG): the replacement nodes, and whether
    // N itself was replaced (ReplacedNode erases it from LegalizedNodes)
    updated: *[..] u32;
    replaced: [..] u32;
}

// SelectionDAGLegalize::ReplaceNode (value-wise)
xl_ld_replace :: (lz: *Xl_Dag_Legalizer, from: SDValue, to: SDValue) {
    if from.node == to.node && from.res == to.res return;
    sd_replace_all_uses_with(lz.dag, from, to);
    lz.changed = true;
    if lz.updated {
        if !array_find(lz.updated.*, to.node) array_add(lz.updated, to.node);
        if !array_find(lz.updated.*, from.node) array_add(lz.updated, from.node);
        array_add(*lz.replaced, from.node);
    }
}

// SelectionDAG::LegalizeOp(N, UpdatedNodes): legalize one node (the DAGCombiner after LegalizeDAG re-legalizes every
// node it pulls off the worklist). Returns false when N was replaced.
xl_legalize_node :: (dag: *Sel_Dag, st: *X86_Lowering, n: u32, updated: *[..] u32) -> bool {
    lz: Xl_Dag_Legalizer;
    lz.dag = dag; lz.st = st; lz.updated = updated;
    lz.replaced.allocator = temp;
    xl_legalize_op(*lz, n);
    return !array_find(lz.replaced, n) && dag.n_opc[n] != ISD.DELETED_NODE;
}

// SelectionDAG::Legalize: assign the topological order once, then sweep AllNodes backwards (users before their
// operands), legalizing every node not legalized yet and deleting dead nodes on the way; nodes created during a
// sweep are appended to AllNodes and picked up by the next sweep. (Until 2026-12-16 the walk restarted, with a new
// topological order, after every change: quadratic in the block size.)
xl_legalize_dag :: (dag: *Sel_Dag, st: *X86_Lowering) {
    lz: Xl_Dag_Legalizer;
    lz.dag = dag; lz.st = st;
    sd_assign_topological_order(dag);
    done: [..] bool; done.allocator = temp;   // LegalizedNodes, by node row
    is_dead :: (dag: *Sel_Dag, n: u32) -> bool #expand { return sd_use_empty(dag, n) && n != dag.root.node; }
    while true {
        any := false;
        n := dag.last;
        while n != SD_NULL_NODE {
            if is_dead(dag, n) {
                prev := dag.n_prev[n];
                sd_delete_node(dag, n);
                n = prev;
                continue;
            }
            if n >= done.count {
                old := done.count;
                array_resize(*done, max(cast(s64) n + 1, dag.n_opc.count), initialize = false);
                memset(done.data + old, 0, done.count - old);
            }
            if !done[n] {
                done[n] = true;
                any = true;
                xl_legalize_op(*lz, n);
                if dag.n_opc[n] == ISD.DELETED_NODE { n = dag.last; continue; }   // (position lost: sweep again)
                if is_dead(dag, n) {
                    prev := dag.n_prev[n];
                    sd_delete_node(dag, n);
                    n = prev;
                    continue;
                }
            }
            n = dag.n_prev[n];
        }
        if !any break;
    }
    sd_remove_dead_nodes(dag);
}

xl_legalize_op :: (lz: *Xl_Dag_Legalizer, n: u32) {
    dag := lz.dag;
    st := lz.st;
    opc := sd_opc(dag, n);
    if sd_is_machine_opcode(opc) return;
    if opc == ISD.TargetConstant || opc == ISD.Register return;
    action := LA_LEGAL;
    simple := true;
    vt0 := sd_node_vt(dag, n, 0);
    if opc == {
        case ISD.POISON;
            xl_ld_replace(lz, .{n, 0}, sd_get_undef(dag, vt0));
            return;
        case ISD.INTRINSIC_W_CHAIN; #through;
        case ISD.INTRINSIC_WO_CHAIN; #through;
        case ISD.INTRINSIC_VOID; #through;
        case ISD.STACKSAVE;
            action = xl_operation_action(st, opc, .Other);
        case ISD.LROUND; #through;
        case ISD.LLROUND; #through;
        case ISD.LRINT; #through;
        case ISD.LLRINT; #through;
        case ISD.SINT_TO_FP; #through;
        case ISD.UINT_TO_FP; #through;
        case ISD.FP_TO_FP16; #through;
        case ISD.EXTRACT_VECTOR_ELT;
            action = xl_operation_action(st, opc, sd_vt(dag, sd_op(dag, n, 0)));
        case ISD.CTTZ_ELTS; #through; case ISD.CTTZ_ELTS_ZERO_POISON; #through;
        case ISD.VECREDUCE_SMAX; #through; case ISD.VECREDUCE_SMIN; #through;
        case ISD.VECREDUCE_UMAX; #through; case ISD.VECREDUCE_UMIN; #through;
        case ISD.VECREDUCE_ADD; #through; case ISD.VECREDUCE_MUL; #through;
        case ISD.VECREDUCE_AND; #through; case ISD.VECREDUCE_OR; #through; case ISD.VECREDUCE_XOR;
            action = xl_operation_action(st, opc, sd_vt(dag, sd_op(dag, n, 0)));
        case ISD.ATOMIC_STORE;
            action = xl_operation_action(st, opc, sd_vt(dag, sd_op(dag, n, 1)));
        case ISD.SIGN_EXTEND_INREG;
            action = xl_operation_action(st, opc, cast(MVT) dag.n_aux[sd_op(dag, n, 1).node]);
        case ISD.SELECT_CC; #through;
        case ISD.SETCC; #through;
        case ISD.BR_CC;
            cc_op: u32 = ifx opc == ISD.SELECT_CC then cast(u32) 4 else ifx opc == ISD.SETCC then cast(u32) 2 else 1;
            cmp_op: u32 = ifx opc == ISD.BR_CC then cast(u32) 2 else 0;
            op_vt := sd_vt(dag, sd_op(dag, n, cmp_op));
            cc := sd_cond_code(dag, sd_op(dag, n, cc_op));
            action = xl_cond_code_action(st, cc, op_vt);
            if action == LA_LEGAL {
                if opc == ISD.SELECT_CC action = xl_operation_action(st, opc, vt0);
                else action = xl_operation_action(st, opc, op_vt);
            }
        case ISD.LOAD; #through;
        case ISD.STORE; #through;
        case ISD.CALLSEQ_START; #through;
        case ISD.CALLSEQ_END;
            simple = false;
        case ISD.MERGE_VALUES; #through;
        case ISD.EXTRACT_ELEMENT;
            action = xl_operation_action(st, opc, vt0);
            if action == LA_LEGAL action = LA_EXPAND;
        case ISD.FRAMEADDR; #through;
        case ISD.RETURNADDR;
            action = xl_operation_action(st, opc, vt0);
            if action == LA_LEGAL action = LA_CUSTOM;
        case ISD.READ_REGISTER; #through;
        case ISD.WRITE_REGISTER;
            action = LA_LEGAL;
        case;
            if opc >= ISD.BUILTIN_OP_END action = LA_LEGAL;   // getCustomOperationAction
            else action = xl_operation_action(st, opc, vt0);
    }

    if simple {
        if opc == ISD.SHL || opc == ISD.SRL || opc == ISD.SRA || opc == ISD.ROTL || opc == ISD.ROTR {
            // getShiftAmountOperand: the amount in the target's shift amount type (i8)
            a := sd_op(dag, n, 0); b := sd_op(dag, n, 1);
            if !mvt_is_vector(sd_vt(dag, b)) && sd_vt(dag, b) != xl_shift_amount_ty(sd_vt(dag, a)) {
                sao := sd_get_zext_or_trunc(dag, b, xl_shift_amount_ty(sd_vt(dag, a)));
                nn := sd_update_node_operands(dag, n, .[a, sao]);
                if nn != n { xl_ld_replace(lz, .{n, 0}, .{nn, 0}); return; }
                lz.changed = true;
            }
        }
        if opc == ISD.FSHL || opc == ISD.FSHR {
            // the funnel shift amount (operand 2) in the shift amount type too
            a := sd_op(dag, n, 0); b := sd_op(dag, n, 1); c := sd_op(dag, n, 2);
            if !mvt_is_vector(sd_vt(dag, c)) && sd_vt(dag, c) != xl_shift_amount_ty(sd_vt(dag, a)) {
                sao := sd_get_zext_or_trunc(dag, c, xl_shift_amount_ty(sd_vt(dag, a)));
                nn := sd_update_node_operands(dag, n, .[a, b, sao]);
                if nn != n { xl_ld_replace(lz, .{n, 0}, .{nn, 0}); return; }
                lz.changed = true;
            }
        }
        if action == {
            case LA_LEGAL; return;
            case LA_CUSTOM;
                res := xl_lower_operation(dag, st, .{n, 0});
                if !sd_is_null(res) {
                    if res.node == n && res.res == 0 return;
                    nv := sd_nvals(dag, n);
                    if nv == 1 xl_ld_replace(lz, .{n, 0}, res);
                    else for i: 0..cast(s64) nv - 1 xl_ld_replace(lz, .{n, cast(u32) i}, .{res.node, cast(u32) i});
                    lz.changed = true;
                    return;
                }
                #through;
            case LA_EXPAND;
                if xl_expand_node(lz, n) return;
                #through;
            case LA_LIBCALL;
                lc := xl_convert_fp_node_to_libcall(dag, st, n);   // ConvertNodeToLibcall (FP subset, xl_lower_fp.jai)
                if !sd_is_null(lc) {
                    nv := sd_nvals(dag, n);
                    if nv == 1 xl_ld_replace(lz, .{n, 0}, lc);
                    else for k: 0..cast(s64) nv - 1 xl_ld_replace(lz, .{n, cast(u32) k}, .{lc.node, cast(u32) k});
                    return;
                }
                xl_fatal(tprint("unsupported: libcall for % (%)", isd_node_name(opc), mvt_name(vt0)));
            case LA_PROMOTE;
                // PromoteNode: preserve fast math flags (SelectionDAG::FlagInserter)
                saved_inserter_flags := dag.inserter_flags;
                dag.inserter_flags = dag.n_flags[n] & SDF_FAST_MATH;
                defer dag.inserter_flags = saved_inserter_flags;
                if opc == ISD.SINT_TO_FP || opc == ISD.UINT_TO_FP || opc == ISD.FP_TO_SINT || opc == ISD.FP_TO_UINT {
                    xl_ld_replace(lz, .{n, 0}, xl_promote_fp_int_conversion(dag, st, n));
                    return;
                }
                pr := xl_promote_node_bits(dag, st, n);   // xl_lower_bits.jai
                if !sd_is_null(pr) { xl_ld_replace(lz, .{n, 0}, pr); return; }
                pf := xl_promote_fp_node(dag, st, n);   // PromoteNode, FP cases (xl_lower_fp.jai)
                if !sd_is_null(pf) { xl_ld_replace(lz, .{n, 0}, pf); return; }
                xl_fatal(tprint("unsupported: promoting % (%)", isd_node_name(opc), mvt_name(vt0)));
        }
        return;
    }
    if opc == {
        case ISD.CALLSEQ_START; #through;
        case ISD.CALLSEQ_END; return;
        case ISD.LOAD; xl_legalize_load_ops(lz, n);
        case ISD.STORE; xl_legalize_store_ops(lz, n);
    }
}

xl_is_pow2 :: (x: u32) -> bool { return x != 0 && (x & (x - 1)) == 0; }
xl_pow2_floor :: (x: u32) -> u32 { r: u32 = 1; while r * 2 <= x r *= 2; return r; }

// SelectionDAGLegalize::LegalizeLoadOps (unindexed loads)
xl_legalize_load_ops :: (lz: *Xl_Dag_Legalizer, n: u32) {
    dag := lz.dag; st := lz.st;
    ext := sd_load_ext_type(dag, n);
    vt := sd_node_vt(dag, n, 0);
    chain := sd_op(dag, n, 0); ptr := sd_op(dag, n, 1);
    if ext == ISD.NON_EXTLOAD {
        a := xl_operation_action(st, ISD.LOAD, vt);
        if a == LA_LEGAL return;
        if a == LA_CUSTOM {
            res := xl_lower_operation(dag, st, .{n, 0});
            if !sd_is_null(res) && res.node != n { xl_ld_replace(lz, .{n, 0}, res); xl_ld_replace(lz, .{n, 1}, .{res.node, 1}); }
            return;
        }
        xl_fatal(tprint("unsupported: load of % needs action %", mvt_name(vt), a));
    }
    src_vt := dag.n_mem_vt[n];
    src_width := mvt_size_in_bits(src_vt);
    if src_width != mvt_store_size(src_vt) * 8 && xl_load_ext_action_mvt(st, ext, vt, src_vt) == LA_PROMOTE {
        // Promote to a byte-sized load: zextload/sextload of i8, then assert the narrow type
        nvt := evt_get_integer_vt(mvt_store_size(src_vt) * 8);
        new_ext := ifx ext == ISD.SEXTLOAD then cast(u32) ISD.SEXTLOAD else cast(u32) ISD.ZEXTLOAD;
        ld := sd_get_ext_load(dag, new_ext, vt, chain, ptr, nvt, dag.n_mmo[n]);
        res := ld;
        if ext == ISD.SEXTLOAD res = sd_get_node(dag, ISD.SIGN_EXTEND_INREG, vt, ld, sd_get_value_type(dag, src_vt));
        else if ext == ISD.ZEXTLOAD || ext == ISD.NON_EXTLOAD res = xl_get_zero_extend_in_reg(dag, ld, src_vt);
        xl_ld_replace(lz, .{n, 0}, res);
        xl_ld_replace(lz, .{n, 1}, .{ld.node, 1});
        return;
    }
    if !xl_is_pow2(src_width) {
        // If not loading a power-of-2 number of bits, expand as two loads (little endian):
        // EXTLOAD:i24 -> ZEXTLOAD:i16 | (shl EXTLOAD@+2:i8, 16)
        round_width := xl_pow2_floor(src_width);
        extra_width := src_width - round_width;
        round_vt := evt_get_integer_vt(round_width);
        extra_vt := evt_get_integer_vt(extra_width);
        m := dag.mmos[dag.n_mmo[n]];
        mlo := m; mlo.size = round_width / 8;
        lo := sd_get_ext_load(dag, ISD.ZEXTLOAD, vt, chain, ptr, round_vt, sd_new_mmo(dag, mlo));
        inc := round_width / 8;
        ptr_hi := sd_get_node(dag, ISD.ADD, sd_vt(dag, ptr), ptr, sd_get_constant(dag, inc, sd_vt(dag, ptr)));
        mhi := m; mhi.size = extra_width / 8; mhi.offset += inc;
        hi := sd_get_ext_load(dag, ext, vt, chain, ptr_hi, extra_vt, sd_new_mmo(dag, mhi));
        ch := sd_get_token_factor(dag, .[SDValue.{lo.node, 1}, SDValue.{hi.node, 1}]);
        hi = sd_get_node(dag, ISD.SHL, vt, hi, sd_get_constant(dag, round_width, xl_shift_amount_ty(vt)));
        res := sd_get_node(dag, ISD.OR, vt, lo, hi);
        xl_ld_replace(lz, .{n, 0}, res);
        xl_ld_replace(lz, .{n, 1}, ch);
        return;
    }
    a := xl_load_ext_action_mvt(st, ext, vt, src_vt);
    if a == LA_LEGAL return;
    if a == LA_EXPAND && ext == ISD.EXTLOAD && mvt_is_integer(vt) {
        // an any-extending integer load that isn't legal: zextload if that is legal (x86 has no EXTLOAD i1)
        if xl_load_ext_action_mvt(st, ISD.ZEXTLOAD, vt, src_vt) == LA_LEGAL {
            ld := sd_get_ext_load(dag, ISD.ZEXTLOAD, vt, chain, ptr, src_vt, dag.n_mmo[n]);
            xl_ld_replace(lz, .{n, 0}, ld); xl_ld_replace(lz, .{n, 1}, .{ld.node, 1});
            return;
        }
    }
    if a == LA_EXPAND && (ext == ISD.EXTLOAD || ext == ISD.ZEXTLOAD || ext == ISD.SEXTLOAD) && xl_is_type_legal(st, src_vt) {
        // load the memory type, then extend (TLI.isLoadExtLegal(...) failed)
        ld := sd_get_load(dag, src_vt, chain, ptr, dag.n_mmo[n]);
        eopc: u32 = ifx ext == ISD.SEXTLOAD then cast(u32) ISD.SIGN_EXTEND else ifx ext == ISD.ZEXTLOAD then cast(u32) ISD.ZERO_EXTEND else cast(u32) ISD.ANY_EXTEND;
        if mvt_is_floating_point(vt) eopc = ISD.FP_EXTEND;
        res := sd_get_node(dag, eopc, vt, ld);
        xl_ld_replace(lz, .{n, 0}, res); xl_ld_replace(lz, .{n, 1}, .{ld.node, 1});
        return;
    }
    xl_fatal(tprint("unsupported: extending load % from % (action %)", mvt_name(vt), mvt_name(src_vt), a));
}

// SelectionDAGLegalize::LegalizeStoreOps (unindexed stores)
xl_legalize_store_ops :: (lz: *Xl_Dag_Legalizer, n: u32) {
    dag := lz.dag; st := lz.st;
    chain := sd_op(dag, n, 0); val := sd_op(dag, n, 1); ptr := sd_op(dag, n, 2);
    vt := sd_vt(dag, val);
    if !sd_is_trunc_store(dag, n) {
        opt := xl_optimize_float_store(dag, st, n);
        if !sd_is_null(opt) { xl_ld_replace(lz, .{n, 0}, opt); return; }
        a := xl_operation_action(st, ISD.STORE, vt);
        if a == LA_LEGAL return;
        if a == LA_CUSTOM {
            res := xl_lower_operation(dag, st, .{n, 0});
            if !sd_is_null(res) && res.node != n xl_ld_replace(lz, .{n, 0}, res);
            return;
        }
        xl_fatal(tprint("unsupported: store of % needs action %", mvt_name(vt), a));
    }
    st_vt := dag.n_mem_vt[n];
    st_width := mvt_size_in_bits(st_vt);
    if st_width != mvt_store_size(st_vt) * 8 {
        // Promote to a byte-sized store with upper bits zero
        nvt := evt_get_integer_vt(mvt_store_size(st_vt) * 8);
        v := xl_get_zero_extend_in_reg(dag, val, st_vt);
        s := sd_get_trunc_store(dag, chain, v, ptr, nvt, dag.n_mmo[n]);
        xl_ld_replace(lz, .{n, 0}, s);
        return;
    }
    if !xl_is_pow2(st_width) {
        // If not storing a power-of-2 number of bits, expand as two stores (little endian):
        // TRUNCSTORE:i24 X -> TRUNCSTORE:i16 X, TRUNCSTORE@+2:i8 (srl X, 16)
        round_width := xl_pow2_floor(st_width);
        extra_width := st_width - round_width;
        m := dag.mmos[dag.n_mmo[n]];
        mlo := m; mlo.size = round_width / 8;
        lo := sd_get_trunc_store(dag, chain, val, ptr, evt_get_integer_vt(round_width), sd_new_mmo(dag, mlo));
        inc := round_width / 8;
        ptr_hi := sd_get_node(dag, ISD.ADD, sd_vt(dag, ptr), ptr, sd_get_constant(dag, inc, sd_vt(dag, ptr)));
        hv := sd_get_node(dag, ISD.SRL, vt, val, sd_get_constant(dag, round_width, xl_shift_amount_ty(vt)));
        mhi := m; mhi.size = extra_width / 8; mhi.offset += inc;
        hi := sd_get_trunc_store(dag, chain, hv, ptr_hi, evt_get_integer_vt(extra_width), sd_new_mmo(dag, mhi));
        xl_ld_replace(lz, .{n, 0}, sd_get_token_factor(dag, .[lo, hi]));
        return;
    }
    a := xl_trunc_store_action_mvt(st, vt, st_vt);
    if a == LA_LEGAL return;
    if a == LA_EXPAND && xl_is_type_legal(st, st_vt) {
        v := sd_get_node(dag, ifx mvt_is_floating_point(vt) then cast(u32) ISD.FP_ROUND else cast(u32) ISD.TRUNCATE, st_vt, val);
        if mvt_is_floating_point(vt) xl_fatal("unsupported: truncating FP store");
        s := sd_get_store(dag, chain, v, ptr, dag.n_mmo[n]);
        xl_ld_replace(lz, .{n, 0}, s);
        return;
    }
    xl_fatal(tprint("unsupported: truncating store % to % (action %)", mvt_name(vt), mvt_name(st_vt), a));
}

// SelectionDAGLegalize::ExpandNode (subset). Returns false when it has no expansion (-> libcall).
xl_expand_node :: (lz: *Xl_Dag_Legalizer, n: u32) -> bool {
    dag := lz.dag; st := lz.st;
    opc := sd_opc(dag, n);
    vt := sd_node_vt(dag, n, 0);
    res: SDValue;
    if mvt_is_vector(vt) {
        // the vector expansions (VectorLegalizer::Expand / ExpandNode's vector cases, xl_vector.jai)
        res = xl_expand_vector_node(dag, st, n);
        if !sd_is_null(res) { xl_ld_replace(lz, .{n, 0}, res); return true; }
    }
    if opc == {
        case ISD.SDIV; #through;
        case ISD.UDIV; #through;
        case ISD.SREM; #through;
        case ISD.UREM;
            is_div := opc == ISD.SDIV || opc == ISD.UDIV;
            is_signed := opc == ISD.SDIV || opc == ISD.SREM;
            divrem: u32 = ifx is_signed then cast(u32) ISD.SDIVREM else cast(u32) ISD.UDIVREM;
            if !xl_is_operation_legal_or_custom(st, divrem, vt) {
                if is_div return false;
                // X % Y -> X - X/Y*Y
                div_opc: u32 = ifx is_signed then cast(u32) ISD.SDIV else cast(u32) ISD.UDIV;
                if !xl_is_operation_legal_or_custom(st, div_opc, vt) return false;
                a := sd_op(dag, n, 0); b := sd_op(dag, n, 1);
                d := sd_get_node(dag, div_opc, vt, a, b);
                res = sd_get_node(dag, ISD.SUB, vt, a, sd_get_node(dag, ISD.MUL, vt, d, b));
            } else {
                vts := sd_get_vt_list(dag, vt, vt);
                dr := sd_get_node_vts(dag, divrem, vts, .[sd_op(dag, n, 0), sd_op(dag, n, 1)]);
                res = SDValue.{dr.node, ifx is_div then cast(u32) 0 else 1};
            }
        case ISD.SIGN_EXTEND_INREG;
            // shl + sra
            ext_vt := cast(MVT) dag.n_aux[sd_op(dag, n, 1).node];
            bits := mvt_size_in_bits(vt) - mvt_size_in_bits(ext_vt);
            amt := sd_get_constant(dag, bits, ifx mvt_is_vector(vt) then vt else xl_shift_amount_ty(vt));
            if mvt_is_vector(vt) bits = mvt_size_in_bits(mvt_vector_element_type(vt)) - mvt_size_in_bits(mvt_vector_element_type(ext_vt));
            if mvt_is_vector(vt) amt = sd_get_constant(dag, bits, vt);
            res = sd_get_node(dag, ISD.SRA, vt, sd_get_node(dag, ISD.SHL, vt, sd_op(dag, n, 0), amt), amt);
        case ISD.BR_CC;
            // brcond(setcc)
            setcc_vt := xl_setcc_result_type(st, sd_vt(dag, sd_op(dag, n, 2)));
            c := sd_get_node(dag, ISD.SETCC, setcc_vt, sd_op(dag, n, 2), sd_op(dag, n, 3), sd_op(dag, n, 1));
            res = sd_get_node(dag, ISD.BRCOND, .Other, sd_op(dag, n, 0), c, sd_op(dag, n, 4));
        case ISD.SELECT_CC;
            setcc_vt := xl_setcc_result_type(st, sd_vt(dag, sd_op(dag, n, 0)));
            c := sd_get_node(dag, ISD.SETCC, setcc_vt, sd_op(dag, n, 0), sd_op(dag, n, 1), sd_op(dag, n, 4));
            res = sd_get_node(dag, ISD.SELECT, vt, c, sd_op(dag, n, 2), sd_op(dag, n, 3));
        case ISD.MULHU; #through;
        case ISD.MULHS;
            // the high result of [SU]MUL_LOHI
            lohi_opc: u32 = ifx opc == ISD.MULHU then cast(u32) ISD.UMUL_LOHI else ISD.SMUL_LOHI;
            if !xl_is_operation_legal_or_custom(st, lohi_opc, vt) return false;
            lohi := sd_get_node_vts(dag, lohi_opc, sd_get_vt_list(dag, vt, vt), .[sd_op(dag, n, 0), sd_op(dag, n, 1)]);
            res = .{lohi.node, 1};
        case ISD.BR_JT;
            // load the (EK_BlockAddress, 8-byte) entry at Table + Index * 8, then BRIND
            // (expandIndirectJTBranch: no CodeView JUMP_TABLE_DEBUG_INFO on ELF, no cf-protection NT_BRIND)
            if module_flag("cf-protection-branch") != NONE xl_fatal("unsupported: jump tables with cf-protection-branch (NT_BRIND)");
            chain := sd_op(dag, n, 0); table := sd_op(dag, n, 1); index := sd_op(dag, n, 2);
            pty := xl_ptr_vt(dag);
            entry_size: u64 = 8;
            ivt := sd_vt(dag, index);
            index = sd_get_node(dag, ISD.SHL, ivt, index, sd_get_constant(dag, 3, ivt));
            addr := sd_get_node(dag, ISD.ADD, pty, table, index);   // getMemBasePlusOffset
            ld := sd_get_ext_load(dag, ISD.SEXTLOAD, pty, chain, addr, .i64, sd_mmo_unknown(dag, .i64));   // (MachinePointerInfo::getJumpTable)
            res = sd_get_node(dag, ISD.BRIND, .Other, SDValue.{ld.node, 1}, ld);
        case ISD.MERGE_VALUES;
            for i: 0..cast(s64) sd_nvals(dag, n) - 1 xl_ld_replace(lz, .{n, cast(u32) i}, sd_op(dag, n, cast(u32) i));
            return true;
        case ISD.UINT_TO_FP;
            res = xl_expand_legal_uint_to_fp(dag, st, n);
        case ISD.SETCC;
            res = xl_expand_setcc(dag, st, n);
        case ISD.FCOPYSIGN;
            res = xl_expand_fcopysign(dag, st, n);
        case ISD.FMINNUM; #through;
        case ISD.FMAXNUM;
            res = xl_combine_fminnum_fmaxnum(dag, st, n);   // X86 combine; else the libcall
            if sd_is_null(res) return false;
        case ISD.ConstantFP;
            // If this is a legal constant, turn it into a TargetConstantFP node (isel does that).
            if xl_is_fp_imm_legal(sd_const_fp_value(dag, n), vt) return true;
            res = xl_expand_constant_fp(dag, st, n);
        case ISD.UNDEF;
            // ExpandNode: an illegal UNDEF (f80 on x87) becomes zero
            if mvt_is_integer(vt) res = sd_get_constant(dag, 0, vt);
            else if mvt_is_floating_point(vt) && !mvt_is_vector(vt) res = sd_get_constant_fp(dag, const_null_value(xl_type_for_mvt(vt)), vt);
            else return false;
        case ISD.VAEND;
            res = sd_op(dag, n, 0);   // nothing to do on x86-64
        case;
            res = xl_expand_vector_node(dag, st, n);   // the vector cases (xl_vector.jai)
            if sd_is_null(res) return xl_expand_node_mem(lz, n);   // xl_lower_mem.jai
    }
    xl_ld_replace(lz, .{n, 0}, res);
    return true;
}
