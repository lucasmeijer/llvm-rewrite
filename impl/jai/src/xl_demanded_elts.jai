// SimplifyDemandedVectorElts and the combines that call it.
// Ported from llvm/lib/CodeGen/SelectionDAG/TargetLowering.cpp (SimplifyDemandedVectorElts, getKnownUndefForVectorBinop,
// buildLegalVectorShuffle), llvm/lib/Target/X86/X86ISelLowering.cpp (SimplifyDemandedVectorEltsForTargetNode: the
// opcodes listed at xl_x86_sdve_for_target_node and the target shuffle part; getPreferredShrunkVectorSizeInBits is 0
// for 128-bit vectors, so TryShrinkBinOp never fires) and llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp
// (SimplifyDemandedVectorElts, CommitTargetLoweringOpt, visitEXTRACT_VECTOR_ELT up to its demanded-elements step,
// scalarizeExtractedBinOp).
//
// Not ported yet (each returns "no change", so the result is only less simplified than LLVM's):
// - SimplifyDemandedBits of vector values (xl_demanded_bits.jai handles scalars), SimplifyMultipleUseDemandedBits and
//   SimplifyMultipleUseDemandedVectorElts: those calls stay in place as xl_sdb_stub / xl_smudve_stub. Without them the
//   BITCAST case also cannot learn known-zero sub-elements.
// - the ZERO_EXTEND_VECTOR_INREG (and x, c) mask fold (needs vector FoldConstantArithmetic).
// - X86: VPMADDWD/VPMADDUBSW, PCLMULQDQ, PSADBW, KSHIFTL/R, VPSHA/VSHLV..., PACKSS/PACKUS, HADD/HSUB, VTRUNC*,
//   BLENDI/BLENDV, VZEXT_LOAD, VBROADCAST, the variable-mask shuffles and the 256/512-bit narrowing (none is created
//   on SSE2/SSE3 except PACK*/HADD, which simply aren't simplified).
// - visitEXTRACT_VECTOR_ELT after the demanded-elements step (refineExtractVectorEltIntoMultipleNarrowExtractVectorElts
//   and the extract-of-load scalarization).
// Element masks are u64 bit masks: vectors of more than 64 elements are not simplified.

// TargetLoweringOpt: the one replacement a simplification found
Xl_Tlo :: struct {
    legal_types: bool;
    legal_ops: bool;
    old: SDValue;
    new: SDValue;
}
xl_tlo_combine_to :: (tlo: *Xl_Tlo, old: SDValue, new: SDValue) -> bool { tlo.old = old; tlo.new = new; return true; }

// (TargetLowering::SimplifyDemandedBits: not ported yet)
xl_sdb_stub :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, demanded_bits_all: bool, demanded_elts: u64, depth: s64) -> bool { return false; }
// (SimplifyMultipleUseDemandedVectorElts / SimplifyMultipleUseDemandedBits: not ported yet)
xl_smudve_stub :: (c: *Xl_Combiner, op: SDValue, demanded_elts: u64, depth: s64) -> SDValue { return xl_smudve(c, op, demanded_elts, depth); }   // (xl_demanded_multi.jai)

xl_is_null_fp_constant :: (dag: *Sel_Dag, v: SDValue) -> bool {
    if sd_vopc(dag, v) != ISD.ConstantFP return false;
    return xl_cfp_bits_zero(sd_const_fp_value(dag, v.node));
}

// TargetLowering::isBinOp
xl_is_bin_op :: (opc: u32) -> bool {
    if sd_is_commutative_binop(opc) return true;
    if opc == {
      case ISD.SUB; #through; case ISD.SHL; #through; case ISD.SRL; #through; case ISD.SRA; #through;
      case ISD.ROTL; #through; case ISD.ROTR; #through; case ISD.SDIV; #through; case ISD.UDIV; #through;
      case ISD.SREM; #through; case ISD.UREM; #through; case ISD.SSUBSAT; #through; case ISD.USUBSAT; #through;
      case ISD.FSUB; #through; case ISD.FDIV; #through; case ISD.FREM; #through;
      case ISD.PSEUDO_FMIN; #through; case ISD.PSEUDO_FMAX;
        return true;
    }
    return false;
}

// getKnownUndefForVectorBinop
xl_known_undef_for_vector_binop :: (dag: *Sel_Dag, bo: SDValue, undef0: u64, undef1: u64) -> u64 {
    vt := sd_vt(dag, bo);
    evt := mvt_vector_element_type(vt);
    ne := cast(s64) mvt_vector_num_elements(vt);
    elt :: (dag: *Sel_Dag, v: SDValue, i: s64, undefs: u64, evt: MVT) -> SDValue {
        if undefs & xl_bit(i) return sd_get_undef(dag, evt);
        if sd_vopc(dag, v) == ISD.BUILD_VECTOR {
            e := sd_op(dag, v.node, cast(u32) i);
            o := sd_vopc(dag, e);
            if o == ISD.ConstantFP || sd_is_undef(dag, e) || (o == ISD.Constant && !sd_is_opaque(dag, e.node)) return e;
        }
        return SD_NULL;
    }
    known: u64 = 0;
    for i: 0..ne - 1 {
        c0 := elt(dag, sd_op(dag, bo.node, 0), i, undef0, evt);
        c1 := elt(dag, sd_op(dag, bo.node, 1), i, undef1, evt);
        if !sd_is_null(c0) && !sd_is_null(c1) && sd_vt(dag, c0) == evt && sd_vt(dag, c1) == evt
            if sd_is_undef(dag, sd_get_node(dag, sd_vopc(dag, bo), evt, c0, c1)) known |= xl_bit(i);
    }
    return known;
}

// TargetLowering::buildLegalVectorShuffle (X86 isShuffleMaskLegal: every mask of a legal 128-bit type)
xl_build_legal_vector_shuffle :: (c: *Xl_Combiner, vt: MVT, n0: SDValue, n1: SDValue, mask: [] s32) -> SDValue {
    legal :: (c: *Xl_Combiner, vt: MVT) -> bool {
        return mvt_size_in_bits(vt) != 64 && mvt_vector_element_type(vt) != .i1 && xl_is_type_legal(c.st, vt);
    }
    if legal(c, vt) return sd_get_vector_shuffle(c.dag, vt, n0, n1, mask);
    // (the commuted mask is legal exactly when the mask is)
    return SD_NULL;
}

// TargetLowering::SimplifyDemandedVectorElts
xl_sdve :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, orig_demanded: u64, known_undef: *u64, known_zero: *u64, depth: s64, assume_single_use := false) -> bool {
    dag := c.dag;
    vt := sd_vt(dag, op);
    opc := sd_vopc(dag, op);
    assert(mvt_is_vector(vt), "Expected vector op");
    ne := cast(s64) mvt_vector_num_elements(vt);
    known_undef.* = 0; known_zero.* = 0;
    if ne > 64 return false;
    all := xl_low_bits(ne);
    demanded := orig_demanded;
    // Undef operand.
    if sd_is_undef(dag, op) { known_undef.* = all; return false; }
    // If Op has other users, assume that all elements are needed.
    if !assume_single_use && !sd_has_one_use(dag, op.node) demanded = all;
    // Not demanding any elements from Op.
    if demanded == 0 { known_undef.* = all; return xl_tlo_combine_to(tlo, op, sd_get_undef(dag, vt)); }
    // Limit search depth.
    if depth >= XL_SD_MAX_RECURSION_DEPTH return false;
    elt_bits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
    n := op.node;
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(Op)

    // SimplifyDemandedVectorEltsBinOp (SimplifyMultipleUseDemandedVectorElts and TryShrinkBinOp do nothing here)
    binop_multi_use :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, op0: SDValue, op1: SDValue, demanded: u64, depth: s64) -> bool {
        new0 := xl_smudve_stub(c, op0, demanded, depth + 1);
        new1 := xl_smudve_stub(c, op1, demanded, depth + 1);
        if !sd_is_null(new0) || !sd_is_null(new1) {
            dag := c.dag;
            r := sd_get_node_flags(dag, sd_vopc(dag, op), sd_vt(dag, op), .[ifx sd_is_null(new0) then op0 else new0, ifx sd_is_null(new1) then op1 else new1], dag.n_flags[op.node]);
            return xl_tlo_combine_to(tlo, op, r);
        }
        return false;
    }

    u1: u64; z1: u64; u2: u64; z2: u64;
    if opc == {
      case ISD.SCALAR_TO_VECTOR;
        if !(demanded & 1) { known_undef.* = all; return xl_tlo_combine_to(tlo, op, sd_get_undef(dag, vt)); }
        known_undef.* = all & ~cast(u64) 1;

      case ISD.BITCAST;
        src := sd_op(dag, n, 0);
        svt := sd_vt(dag, src);
        nse := ifx mvt_is_vector(svt) then cast(s64) mvt_vector_num_elements(svt) else 0;
        if !mvt_is_vector(svt) {
            // (little endian) the demanded bits of the scalar source
            sbits := xl_value_bits(dag, src);
            if sbits <= 64 {
                dsb: u64 = 0;
                for i: 0..ne - 1 if demanded & xl_bit(i) dsb |= xl_db_mask(elt_bits) << cast(u64) (i * elt_bits);
                ks: Sd_Known;
                if xl_sdb(c, tlo, src, dsb, *ks, depth + 1) return true;
            }
        } else if nse == ne {
            // Fast handling of 'identity' bitcasts.
            return xl_sdve(c, tlo, src, demanded, known_undef, known_zero, depth + 1);
        } else if nse <= 64 {
        // Bitcast from 'large element' src vector to 'small element' vector.
        if ne % nse == 0 {
            scale := ne / nse;
            src_dem := xl_scale_bit_mask(demanded, ne, nse);
            su: u64; sz: u64;
            if xl_sdve(c, tlo, src, src_dem, *su, *sz, depth + 1) return true;
            // (SimplifyDemandedBits of the wide elements and the known-zero sub-elements it computes: not ported)
            if xl_sdb_stub(c, tlo, src, false, src_dem, depth + 1) return true;
            for i: 0..nse - 1 {
                if src_dem & xl_bit(i) {
                    if sz & xl_bit(i) known_zero.* |= xl_low_bits(scale) << cast(u64) (i * scale);
                    if su & xl_bit(i) known_undef.* |= xl_low_bits(scale) << cast(u64) (i * scale);
                }
            }
        }
        // Bitcast from 'small element' src vector to 'large element' vector.
        if nse % ne == 0 {
            scale := nse / ne;
            src_dem := xl_scale_bit_mask(demanded, ne, nse);
            su: u64; sz: u64;
            if xl_sdve(c, tlo, src, src_dem, *su, *sz, depth + 1) return true;
            for i: 0..ne - 1 {
                if demanded & xl_bit(i) {
                    if ((sz >> cast(u64) (i * scale)) & xl_low_bits(scale)) == xl_low_bits(scale) known_zero.* |= xl_bit(i);
                    if ((su >> cast(u64) (i * scale)) & xl_low_bits(scale)) == xl_low_bits(scale) known_undef.* |= xl_bit(i);
                }
            }
        }
        }

      case ISD.FREEZE;
        n0 := sd_op(dag, n, 0);
        if xl_not_undef_or_poison(dag, n0, demanded) return xl_tlo_combine_to(tlo, op, n0);
        if sd_vopc(dag, n0) == ISD.SCALAR_TO_VECTOR && demanded == 1
            return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, sd_get_node(dag, ISD.FREEZE, sd_vt(dag, sd_op(dag, n0.node, 0)), sd_op(dag, n0.node, 0))));

      case ISD.BUILD_VECTOR;
        // Check all elements and simplify any unused elements with UNDEF.
        if demanded != all {
            // Don't simplify BROADCASTS.
            any_diff := false;
            for i: 0..ne - 1 if !(sd_op(dag, n, cast(u32) i) == sd_op(dag, n, 0)) { any_diff = true; break; }
            if any_diff {
                ops := NewArray(ne, SDValue,, allocator = temp);
                updated := false;
                for i: 0..ne - 1 {
                    ops[i] = sd_op(dag, n, cast(u32) i);
                    if !(demanded & xl_bit(i)) && !sd_is_undef(dag, ops[i]) {
                        ops[i] = sd_get_undef(dag, sd_vt(dag, sd_op(dag, n, 0)));
                        known_undef.* |= xl_bit(i);
                        updated = true;
                    }
                }
                if updated return xl_tlo_combine_to(tlo, op, sd_get_build_vector(dag, vt, ops));
            }
        }
        for i: 0..ne - 1 {
            s := sd_op(dag, n, cast(u32) i);
            if sd_is_undef(dag, s) known_undef.* |= xl_bit(i);
            else if elt_bits == xl_scalar_value_bits(dag, s) && (xl_is_null_constant(dag, s) || xl_is_null_fp_constant(dag, s)) known_zero.* |= xl_bit(i);
        }

      case ISD.CONCAT_VECTORS;
        nsub := xl_num_elts(dag, sd_op(dag, n, 0));
        for i: 0..cast(s64) sd_nops(dag, n) - 1 {
            sub_elts := (demanded >> cast(u64) (i * nsub)) & xl_low_bits(nsub);
            su: u64; sz: u64;
            if xl_sdve(c, tlo, sd_op(dag, n, cast(u32) i), sub_elts, *su, *sz, depth + 1) return true;
            known_undef.* |= su << cast(u64) (i * nsub);
            known_zero.* |= sz << cast(u64) (i * nsub);
        }
        // (the multi-use rebuild: SimplifyMultipleUseDemandedVectorElts not ported)

      case ISD.INSERT_SUBVECTOR;
        src := sd_op(dag, n, 0); sub := sd_op(dag, n, 1);
        idx := cast(s64) xl_imm_operand(dag, n, 2);
        nsub := xl_num_elts(dag, sub);
        dem_sub := (demanded >> cast(u64) idx) & xl_low_bits(nsub);
        dem_src := demanded & ~(xl_low_bits(nsub) << cast(u64) idx);
        // If none of the sub operand elements are demanded, bypass the insert.
        if dem_sub == 0 return xl_tlo_combine_to(tlo, op, src);
        su: u64; sz: u64;
        if xl_sdve(c, tlo, sub, dem_sub, *su, *sz, depth + 1) return true;
        // If none of the src operand elements are demanded, replace it with undef.
        if dem_src == 0 && !sd_is_undef(dag, src)
            return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.INSERT_SUBVECTOR, vt, sd_get_undef(dag, vt), sub, sd_op(dag, n, 2)));
        if xl_sdve(c, tlo, src, dem_src, known_undef, known_zero, depth + 1) return true;
        known_undef.* = (known_undef.* & ~(xl_low_bits(nsub) << cast(u64) idx)) | (su << cast(u64) idx);
        known_zero.* = (known_zero.* & ~(xl_low_bits(nsub) << cast(u64) idx)) | (sz << cast(u64) idx);

      case ISD.EXTRACT_SUBVECTOR;
        src := sd_op(dag, n, 0);
        idx := cast(s64) xl_imm_operand(dag, n, 1);
        nse := xl_num_elts(dag, src);
        if nse <= 64 {
            dem_src := (demanded << cast(u64) idx) & xl_low_bits(nse);
            su: u64; sz: u64;
            if xl_sdve(c, tlo, src, dem_src, *su, *sz, depth + 1) return true;
            known_undef.* = (su >> cast(u64) idx) & all;
            known_zero.* = (sz >> cast(u64) idx) & all;
        }

      case ISD.INSERT_VECTOR_ELT;
        vec := sd_op(dag, n, 0); scl := sd_op(dag, n, 1);
        cidx := sd_op(dag, n, 2);
        // For a legal, constant insertion index, if we don't need this insertion then strip it, else remove it from
        // the demanded elts.
        if sd_vopc(dag, cidx) == ISD.Constant && dag.n_aux[cidx.node] < cast(u64) ne && dag.n_aux2[cidx.node] == 0 {
            idx := cast(s64) dag.n_aux[cidx.node];
            if !(demanded & xl_bit(idx)) return xl_tlo_combine_to(tlo, op, vec);
            if xl_sdve(c, tlo, vec, demanded & ~xl_bit(idx), known_undef, known_zero, depth + 1) return true;
            known_undef.* &= ~xl_bit(idx); if sd_is_undef(dag, scl) known_undef.* |= xl_bit(idx);
            known_zero.* &= ~xl_bit(idx); if xl_is_null_constant(dag, scl) || xl_is_null_fp_constant(dag, scl) known_zero.* |= xl_bit(idx);
        } else {
            if xl_sdve(c, tlo, vec, demanded, *u1, *z1, depth + 1) return true;
            // Without knowing the insertion index we can't set KnownUndef/KnownZero.
        }

      case ISD.VSELECT;
        sel := sd_op(dag, n, 0); lhs := sd_op(dag, n, 1); rhs := sd_op(dag, n, 2);
        us: u64; zs: u64;
        if xl_sdve(c, tlo, sel, demanded, *us, *zs, depth + 1) return true;
        if xl_sdve(c, tlo, lhs, demanded, *u1, *z1, depth + 1) return true;
        if xl_sdve(c, tlo, rhs, demanded, *u2, *z2, depth + 1) return true;
        known_undef.* = u1 & u2;
        known_zero.* = z1 & z2;
        // If we know that the selected element is always zero, we don't need the select value element.
        dem_sel := demanded & ~known_zero.*;
        if dem_sel != demanded
            if xl_sdve(c, tlo, sel, dem_sel, *us, *zs, depth + 1) return true;

      case ISD.VECTOR_SHUFFLE;
        lhs := sd_op(dag, n, 0); rhs := sd_op(dag, n, 1);
        mask := sd_shuffle_mask(dag, n);
        dl: u64 = 0; dr: u64 = 0;
        for i: 0..ne - 1 {
            m := mask[i];
            if m < 0 || !(demanded & xl_bit(i)) continue;
            if m < ne dl |= xl_bit(m); else dr |= xl_bit(m - ne);
        }
        // If either side isn't demanded, replace it by UNDEF.
        fold_l := dl == 0 && !sd_is_undef(dag, lhs);
        fold_r := dr == 0 && !sd_is_undef(dag, rhs);
        if fold_l || fold_r {
            l := ifx fold_l then sd_get_undef(dag, sd_vt(dag, lhs)) else lhs;
            r := ifx fold_r then sd_get_undef(dag, sd_vt(dag, rhs)) else rhs;
            return xl_tlo_combine_to(tlo, op, sd_get_vector_shuffle(dag, vt, l, r, mask));
        }
        if xl_sdve(c, tlo, lhs, dl, *u1, *z1, depth + 1) return true;
        if xl_sdve(c, tlo, rhs, dr, *u2, *z2, depth + 1) return true;
        // Simplify mask using undef elements from LHS/RHS.
        updated := false; id_l := true; id_r := true;
        new_mask := xl_sm_copy(mask);
        for i: 0..ne - 1 {
            m := new_mask[i];
            if m < 0 continue;
            if !(demanded & xl_bit(i)) || (m < ne && (u1 & xl_bit(m))) || (m >= ne && (u2 & xl_bit(m - ne))) {
                updated = true;
                new_mask[i] = -1; m = -1;
            }
            id_l &= m < 0 || m == i;
            id_r &= m < 0 || m - ne == i;
        }
        // Update legal shuffle masks based on demanded elements if it won't reduce to Identity.
        if updated && !id_l && !id_r && !tlo.legal_ops {
            ls := xl_build_legal_vector_shuffle(c, vt, lhs, rhs, new_mask);
            if !sd_is_null(ls) return xl_tlo_combine_to(tlo, op, ls);
        }
        // Propagate undef/zero elements from LHS/RHS.
        for i: 0..ne - 1 {
            m := mask[i];
            if m < 0 known_undef.* |= xl_bit(i);
            else if m < ne { if u1 & xl_bit(m) known_undef.* |= xl_bit(i); if z1 & xl_bit(m) known_zero.* |= xl_bit(i); }
            else { if u2 & xl_bit(m - ne) known_undef.* |= xl_bit(i); if z2 & xl_bit(m - ne) known_zero.* |= xl_bit(i); }
        }

      case ISD.ANY_EXTEND_VECTOR_INREG; #through; case ISD.SIGN_EXTEND_VECTOR_INREG; #through; case ISD.ZERO_EXTEND_VECTOR_INREG;
        src := sd_op(dag, n, 0);
        nse := xl_num_elts(dag, src);
        if nse <= 64 {
            dem_src := demanded & xl_low_bits(nse);
            su: u64; sz: u64;
            if xl_sdve(c, tlo, src, dem_src, *su, *sz, depth + 1) return true;
            known_zero.* = sz & all;
            known_undef.* = su & all;
            // aext - if we just need the bottom element then we can bitcast.
            if opc == ISD.ANY_EXTEND_VECTOR_INREG && xl_value_bits(dag, op) == xl_value_bits(dag, src) && dem_src == 1
                return xl_tlo_combine_to(tlo, op, xl_bitcast(dag, vt, src));
            if opc == ISD.ZERO_EXTEND_VECTOR_INREG {
                // zext(undef) upper bits are guaranteed to be zero.
                if (demanded & ~known_undef.*) == 0 return xl_tlo_combine_to(tlo, op, sd_get_constant(dag, 0, vt));
                known_undef.* = 0;
                // (zext(and(x,c)) -> and(x,c'): not ported)
            }
        }

      case ISD.ADD;
        op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
        if op0 == op1 && xl_is_only_user_of(dag, n, op0.node) {
            if xl_sdve(c, tlo, op0, demanded, *u1, *z1, depth + 1, true) return true;
        }
        if xl_sdve_binop(c, tlo, op, demanded, known_undef, known_zero, depth) return true;
      case ISD.AVGCEILS; #through; case ISD.AVGCEILU; #through; case ISD.AVGFLOORS; #through; case ISD.AVGFLOORU; #through;
      case ISD.OR; #through; case ISD.XOR; #through; case ISD.SUB; #through; case ISD.FADD; #through; case ISD.FSUB; #through;
      case ISD.FMUL; #through; case ISD.FDIV; #through; case ISD.FREM; #through; case ISD.PSEUDO_FMIN; #through; case ISD.PSEUDO_FMAX;
        if xl_sdve_binop(c, tlo, op, demanded, known_undef, known_zero, depth) return true;

      case ISD.SHL; #through; case ISD.SRL; #through; case ISD.SRA; #through; case ISD.ROTL; #through; case ISD.ROTR;
        op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
        if xl_sdve(c, tlo, op1, demanded, *u2, *z2, depth + 1) return true;
        if xl_sdve(c, tlo, op0, demanded, *u1, *z1, depth + 1) return true;
        known_zero.* = z1;
        known_undef.* = u1 & u2;
        if demanded != all if binop_multi_use(c, tlo, op, op0, op1, demanded, depth) return true;

      case ISD.MUL; #through; case ISD.MULHU; #through; case ISD.MULHS; #through; case ISD.AND;
        op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
        su: u64; sz: u64;
        if xl_sdve(c, tlo, op1, demanded, *su, *sz, depth + 1) return true;
        if xl_sdve(c, tlo, op0, demanded, known_undef, known_zero, depth + 1) return true;
        known_undef.* &= demanded;
        known_zero.* &= demanded;
        // If every element pair has a zero/undef/poison then just fold to zero.
        if (demanded & ~(sz | known_zero.* | su | known_undef.*)) == 0 return xl_tlo_combine_to(tlo, op, sd_get_constant(dag, 0, vt));
        // If either side has a zero element, then the result element is zero, even if the other is an UNDEF.
        known_zero.* |= sz;
        known_undef.* &= su;
        known_undef.* &= ~known_zero.*;
        if demanded != all if binop_multi_use(c, tlo, op, op0, op1, demanded, depth) return true;

      case ISD.TRUNCATE; #through; case ISD.SIGN_EXTEND; #through; case ISD.ZERO_EXTEND;
        src := sd_op(dag, n, 0);
        if xl_sdve(c, tlo, src, demanded, known_undef, known_zero, depth + 1) return true;
        if demanded != all {
            nop := xl_smudve_stub(c, src, demanded, depth + 1);
            if !sd_is_null(nop) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, opc, vt, nop));
        }
        if opc == ISD.ZERO_EXTEND {
            // zext(undef) upper bits are guaranteed to be zero.
            if (demanded & ~known_undef.*) == 0 return xl_tlo_combine_to(tlo, op, sd_get_constant(dag, 0, vt));
            known_undef.* = 0;
        }

      case ISD.SINT_TO_FP; #through; case ISD.UINT_TO_FP; #through; case ISD.FP_TO_SINT; #through; case ISD.FP_TO_UINT;
        if xl_sdve(c, tlo, sd_op(dag, n, 0), demanded, known_undef, known_zero, depth + 1) return true;
        // Don't fall through to generic undef -> undef handling.
        return false;

      case;
        if opc >= ISD.BUILTIN_OP_END {
            if xl_x86_sdve_for_target_node(c, tlo, op, demanded, known_undef, known_zero, depth) return true;
        } else {
            if xl_sdb_stub(c, tlo, op, true, orig_demanded, depth) return true;
        }
    }
    assert((known_undef.* & known_zero.*) == 0, "Elements flagged as undef AND zero");
    // Constant fold all undef cases.
    if (demanded & ~known_undef.*) == 0 return xl_tlo_combine_to(tlo, op, sd_get_undef(dag, vt));
    return false;
}

// the shared binop case (ADD falls into it)
xl_sdve_binop :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, demanded: u64, known_undef: *u64, known_zero: *u64, depth: s64) -> bool {
    dag := c.dag;
    n := op.node;
    op0 := sd_op(dag, n, 0); op1 := sd_op(dag, n, 1);
    u1: u64; z1: u64; u2: u64; z2: u64;
    if xl_sdve(c, tlo, op1, demanded, *u2, *z2, depth + 1) return true;
    if xl_sdve(c, tlo, op0, demanded, *u1, *z1, depth + 1) return true;
    known_zero.* = z1 & z2;
    known_undef.* = xl_known_undef_for_vector_binop(dag, op, u1, u2);
    ne := xl_num_elts(dag, op);
    if demanded != xl_low_bits(ne) {
        new0 := xl_smudve_stub(c, op0, demanded, depth + 1);
        new1 := xl_smudve_stub(c, op1, demanded, depth + 1);
        if !sd_is_null(new0) || !sd_is_null(new1) {
            r := sd_get_node_flags(dag, sd_vopc(dag, op), sd_vt(dag, op), .[ifx sd_is_null(new0) then op0 else new0, ifx sd_is_null(new1) then op1 else new1], dag.n_flags[n]);
            return xl_tlo_combine_to(tlo, op, r);
        }
    }
    return false;
}

// SDNode::isOnlyUserOf(N): N (an operand node) is used only by `user`
xl_is_only_user_of :: (dag: *Sel_Dag, user: u32, n: u32) -> bool {
    seen := false;
    for u: sd_users(dag, n) {
        if u == SD_NULL_NODE continue;
        if u != user return false;
        seen = true;
    }
    return seen;
}

// X86TargetLowering::SimplifyDemandedVectorEltsForTargetNode (PMULDQ/PMULUDQ, VSHL/VSRL/VSRA, VSHLI/VSRLI/VSRAI,
// CMPP, PCMPEQ/PCMPGT, ANDNP, CVTSI2P/CVTUI2P, VZEXT_MOVL, then the target shuffle part)
xl_x86_sdve_for_target_node :: (c: *Xl_Combiner, tlo: *Xl_Tlo, op: SDValue, demanded: u64, known_undef: *u64, known_zero: *u64, depth: s64) -> bool {
    dag := c.dag; st := c.st;
    n := op.node;
    opc := sd_opc(dag, n);
    vt := sd_vt(dag, op);
    ne := cast(s64) mvt_vector_num_elements(vt);
    all := xl_low_bits(ne);
    u1: u64; z1: u64; u2: u64; z2: u64;
    if opc == {
      case X86ISD.PMULDQ; #through; case X86ISD.PMULUDQ;
        if xl_sdve(c, tlo, sd_op(dag, n, 0), demanded, *u1, *z1, depth + 1) return true;
        if xl_sdve(c, tlo, sd_op(dag, n, 1), demanded, *u2, *z2, depth + 1) return true;
        // Multiply by zero.
        known_zero.* = z1 | z2;
      case X86ISD.VSHL; #through; case X86ISD.VSRL; #through; case X86ISD.VSRA; #through;
      case X86ISD.VSHLI; #through; case X86ISD.VSRLI; #through; case X86ISD.VSRAI;
        if opc == X86ISD.VSHL || opc == X86ISD.VSRL || opc == X86ISD.VSRA {
            // We only need the bottom 64-bits of the (128-bit) shift amount.
            amt := sd_op(dag, n, 1);
            assume_single := true;
            for u: sd_users(dag, amt.node) {
                if u == SD_NULL_NODE continue;
                uo := sd_opc(dag, u);
                if !((uo == X86ISD.VSHL || uo == X86ISD.VSRL || uo == X86ISD.VSRA) && !(sd_op(dag, u, 0) == amt)) { assume_single = false; break; }
            }
            nae := xl_num_elts(dag, amt);
            ua: u64; za: u64;
            if xl_sdve(c, tlo, amt, xl_low_bits(nae / 2), *ua, *za, depth + 1, assume_single) return true;
        }
        src := sd_op(dag, n, 0);
        su: u64;
        if xl_sdve(c, tlo, src, demanded, *su, known_zero, depth + 1) return true;
        // Fold shift(0,x) -> 0
        if (demanded & ~known_zero.*) == 0 return xl_tlo_combine_to(tlo, op, xl_get_zero_vector(dag, vt));
        if demanded != all {
            ns := xl_smudve_stub(c, src, demanded, depth + 1);
            if !sd_is_null(ns) return xl_tlo_combine_to(tlo, op, sd_get_node(dag, opc, vt, ns, sd_op(dag, n, 1)));
        }
      case X86ISD.CMPP;
        // Scalarize packed fp comparison if we only require element 0.
        if demanded == 1 {
            saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;
            osvt := mvt_scalar_type(sd_vt(dag, sd_op(dag, n, 0)));
            lhs := sd_get_extract_vector_elt(dag, osvt, sd_op(dag, n, 0), 0);
            rhs := sd_get_extract_vector_elt(dag, osvt, sd_op(dag, n, 1), 0);
            cmp := sd_get_node(dag, X86ISD.FSETCC, osvt, lhs, rhs, sd_op(dag, n, 2));
            return xl_tlo_combine_to(tlo, op, sd_get_node(dag, ISD.SCALAR_TO_VECTOR, vt, cmp));
        }
      case X86ISD.PCMPEQ; #through; case X86ISD.PCMPGT;
        if xl_sdve(c, tlo, sd_op(dag, n, 0), demanded, *u1, *z1, depth + 1) return true;
        if xl_sdve(c, tlo, sd_op(dag, n, 1), demanded, *u2, *z2, depth + 1) return true;
      case X86ISD.ANDNP;
        // ANDNP = (~LHS & RHS);
        lhs := sd_op(dag, n, 0); rhs := sd_op(dag, n, 1);
        elt_bits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vt));
        demanded_elts_of :: (dag: *Sel_Dag, v: SDValue, demanded: u64, ne: s64, elt_bits: s64, invert: bool) -> u64 {
            ok, undefs, elts := xl_get_target_constant_bits(dag, v, elt_bits, true, false);
            if !ok return demanded;
            r: u64 = 0;
            for i: 0..ne - 1 {
                if !(demanded & xl_bit(i)) continue;
                if undefs & xl_bit(i) { r |= xl_bit(i); continue; }
                if (invert && elts[i] != xl_low_bits(elt_bits)) || (!invert && elts[i] != 0) r |= xl_bit(i);
            }
            return r;
        }
        elts_lhs := demanded_elts_of(dag, rhs, demanded, ne, elt_bits, false);
        elts_rhs := demanded_elts_of(dag, lhs, demanded, ne, elt_bits, true);
        if xl_sdve(c, tlo, lhs, elts_lhs, *u1, *z1, depth + 1) return true;
        if xl_sdve(c, tlo, rhs, elts_rhs, *u2, *z2, depth + 1) return true;
        // (the SimplifyMultipleUseDemandedBits rebuild: not ported)
      case X86ISD.CVTSI2P; #through; case X86ISD.CVTUI2P; #through; case X86ISD.CVTPH2PS; #through; case X86ISD.CVTPS2PH;
        src := sd_op(dag, n, 0);
        nse := xl_num_elts(dag, src);
        su: u64; sz: u64;
        if xl_sdve(c, tlo, src, demanded & xl_low_bits(nse), *su, *sz, depth + 1) return true;
      case X86ISD.VZEXT_MOVL;
        // If upper demanded elements are already zero then we have nothing to do.
        src := sd_op(dag, n, 0);
        if xl_masked_vector_is_zero(dag, src, demanded & ~cast(u64) 1) return xl_tlo_combine_to(tlo, op, src);
    }

    // (the 256/512-bit narrowing: 128-bit vectors only here)

    // For splats, unless we *only* demand the 0'th element, stop attempts at simplification here.
    if demanded != 1 && xl_is_splat_value(dag, op, false) return false;

    // (the target shuffle part runs on SSE2/SSE3 only, like xl_shuffle_combine.jai)
    if st_hasSSSE3(st) || st_hasAVX(st) || mvt_size_in_bits(vt) != 128 return false;

    // Get target/faux shuffle mask.
    ok, op_mask, op_inputs, op_undef, op_zero := xl_get_target_shuffle_inputs_z(c, op, demanded, depth, false);
    if !ok return false;
    // Shuffle inputs must be the same size as the result.
    if op_mask.count != ne return false;
    for op_inputs if xl_value_bits(dag, it) != cast(s64) mvt_size_in_bits(vt) || !mvt_is_vector(sd_vt(dag, it)) return false;
    known_zero.* = op_zero;
    known_undef.* = op_undef;
    // Check if shuffle mask can be simplified to undef/zero/identity.
    num_srcs := op_inputs.count;
    for i: 0..ne - 1 if !(demanded & xl_bit(i)) op_mask[i] = XL_SM_UNDEF;
    if xl_sm_undef_in_range(op_mask, 0, ne) { known_undef.* = all; return xl_tlo_combine_to(tlo, op, sd_get_undef(dag, vt)); }
    if xl_sm_undef_or_zero_in_range(op_mask, 0, ne) {
        known_zero.* = all;
        saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;
        return xl_tlo_combine_to(tlo, op, xl_get_zero_vector(dag, vt));
    }
    for s: 0..num_srcs - 1
        if xl_sm_sequential_or_undef(op_mask, 0, ne, cast(s32) (s * ne)) return xl_tlo_combine_to(tlo, op, xl_bitcast(dag, vt, op_inputs[s]));
    // Attempt to simplify inputs.
    for s: 0..num_srcs - 1 {
        if sd_vt(dag, op_inputs[s]) != vt continue;
        lo := s * ne;
        src_elts: u64 = 0;
        for i: 0..ne - 1 if demanded & xl_bit(i) {
            m := cast(s64) op_mask[i] - lo;
            if 0 <= m && m < ne src_elts |= xl_bit(m);
        }
        su: u64; sz: u64;
        if xl_sdve(c, tlo, op_inputs[s], src_elts, *su, *sz, depth + 1) return true;
    }
    // If we don't demand all elements, then attempt to combine to a simpler shuffle.
    if demanded != all {
        dmask := xl_sm_new(ne, XL_SM_UNDEF);
        for i: 0..ne - 1 if demanded & xl_bit(i) dmask[i] = cast(s32) i;
        ops: [1] SDValue = .[op];
        saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;
        ns := xl_combine_x86_shuffles_recursively(c, ops, 0, opc, vt, dmask, .[], 0, XL_MAX_SHUFFLE_COMBINE_DEPTH - depth, true, true);
        if !sd_is_null(ns) return xl_tlo_combine_to(tlo, op, ns);
    }
    return false;
}

// DAGCombiner::CommitTargetLoweringOpt
xl_commit_tlo :: (c: *Xl_Combiner, tlo: *Xl_Tlo) {
    dag := c.dag;
    mark := dag.deleted_log.count;
    sd_replace_all_uses_with(dag, tlo.old, tlo.new);
    for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    // Push the new node and any (possibly new) users onto the worklist.
    if dag.n_opc[tlo.new.node] != ISD.DELETED_NODE xl_cmb_add_with_users(c, tlo.new.node);
    // Finally, if the node is now dead, remove it from the graph.
    if dag.n_opc[tlo.old.node] != ISD.DELETED_NODE xl_cmb_delete_unused(c, tlo.old.node);
}

// DAGCombiner::SimplifyDemandedVectorElts (and TargetLowering's DCI form, which does the same)
xl_cmb_simplify_demanded_vector_elts :: (c: *Xl_Combiner, op: SDValue, demanded: u64, assume_single_use := false) -> bool {
    tlo: Xl_Tlo;
    tlo.legal_types = c.legal_types; tlo.legal_ops = c.legal_operations;
    ku: u64; kz: u64;
    if !xl_sdve(c, *tlo, op, demanded, *ku, *kz, 0, assume_single_use) return false;
    // Revisit the node.
    xl_cmb_add(c, op.node);
    xl_commit_tlo(c, *tlo);
    return true;
}

// ---------------------------------------------------------------- visitEXTRACT_VECTOR_ELT

// isAnyConstantBuildVector(V, NoOpaques = true)
xl_is_any_constant_build_vector :: (dag: *Sel_Dag, v: SDValue) -> bool {
    if sd_vopc(dag, v) != ISD.BUILD_VECTOR return false;
    all_int := true; all_fp := true;
    for i: 0..cast(s64) sd_nops(dag, v.node) - 1 {
        e := sd_op(dag, v.node, cast(u32) i);
        if sd_is_undef(dag, e) continue;
        o := sd_vopc(dag, e);
        if o != ISD.Constant || sd_is_opaque(dag, e.node) all_int = false;
        if o != ISD.ConstantFP all_fp = false;
    }
    return all_int || all_fp;
}
// ISD::isConstantSplatVector (BUILD_VECTOR form: one non-undef constant integer repeated)
xl_is_constant_splat_vector :: (dag: *Sel_Dag, v: SDValue) -> bool {
    if sd_vopc(dag, v) != ISD.BUILD_VECTOR return false;
    first := SD_NULL;
    for i: 0..cast(s64) sd_nops(dag, v.node) - 1 {
        e := sd_op(dag, v.node, cast(u32) i);
        if sd_is_undef(dag, e) continue;
        if sd_vopc(dag, e) != ISD.Constant return false;
        if sd_is_null(first) first = e;
        else if !(first == e) return false;
    }
    return !sd_is_null(first);
}

// scalarizeExtractedBinOp
xl_scalarize_extracted_binop :: (c: *Xl_Combiner, ext: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vec := sd_op(dag, ext, 0); index := sd_op(dag, ext, 1);
    opc := sd_vopc(dag, vec);
    if sd_vopc(dag, index) != ISD.Constant || !sd_value_has_one_use(dag, vec) || (!xl_is_bin_op(opc) && opc != ISD.SETCC) || sd_nvals(dag, vec.node) != 1 return SD_NULL;
    // X86TargetLowering::shouldScalarizeBinop
    {
        if opc >= ISD.BUILTIN_OP_END || !xl_is_bin_op(opc) return SD_NULL;
        vvt := sd_vt(dag, vec);
        if xl_is_operation_legal_or_custom_or_promote(st, opc, vvt)
            if !xl_is_operation_legal_or_custom_or_promote(st, opc, mvt_scalar_type(vvt)) return SD_NULL;
    }
    res_vt := sd_node_vt(dag, ext, 0);
    // (SETCC never gets here: shouldScalarizeBinop rejects non-binops)
    free :: (dag: *Sel_Dag, v: SDValue) -> bool {
        return xl_is_any_constant_build_vector(dag, v) || xl_is_constant_splat_vector(dag, v) || (sd_vopc(dag, v) == ISD.BUILD_VECTOR && sd_value_has_one_use(dag, v));
    }
    op0 := sd_op(dag, vec.node, 0); op1 := sd_op(dag, vec.node, 1);
    if !free(dag, op0) && !free(dag, op1) return SD_NULL;
    // extractelt (op X, C), IndexC --> op (extractelt X, IndexC), C'
    e0 := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, res_vt, op0, index);
    e1 := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, res_vt, op1, index);
    return sd_get_node(dag, opc, res_vt, e0, e1);
}

// visitEXTRACT_VECTOR_ELT (up to the demanded-elements step; see the file header)
xl_visit_extract_vector_elt :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    vec := sd_op(dag, n, 0); index := sd_op(dag, n, 1);
    scalar_vt := sd_node_vt(dag, n, 0);
    vec_vt := sd_vt(dag, vec);
    if sd_is_undef(dag, vec) return sd_get_undef(dag, scalar_vt);
    vopc := sd_vopc(dag, vec);
    // extract_vector_elt (insert_vector_elt vec, val, idx), idx) -> val
    if vopc == ISD.INSERT_VECTOR_ELT && index == sd_op(dag, vec.node, 2) {
        elt := sd_op(dag, vec.node, 1);
        for sd_users(dag, vec.node) if it != SD_NULL_NODE xl_cmb_add(c, it);   // AddUsersToWorklist
        return ifx mvt_is_integer(vec_vt) then sd_get_any_ext_or_trunc(dag, elt, scalar_vt) else elt;
    }
    // (vextract (scalar_to_vector val, 0) -> val
    if vopc == ISD.SCALAR_TO_VECTOR {
        // Only 0'th element of SCALAR_TO_VECTOR is defined (isKnownNeverZero: constant indices only).
        if sd_vopc(dag, index) == ISD.Constant && !sd_const_is_zero(dag, index.node) return sd_get_poison(dag, scalar_vt);
        in_op := sd_op(dag, vec.node, 0);
        ivt := sd_vt(dag, in_op);
        if ivt != scalar_vt {
            if mvt_size_in_bits(ivt) > mvt_size_in_bits(scalar_vt) return sd_get_node(dag, ISD.TRUNCATE, scalar_vt, in_op);
            return sd_get_node(dag, ISD.ANY_EXTEND, scalar_vt, in_op);
        }
        return in_op;
    }
    // extract_vector_elt of out-of-bounds element -> POISON
    index_c := sd_vopc(dag, index) == ISD.Constant;
    if !mvt_is_vector(vec_vt) return SD_NULL;
    ne := cast(s64) mvt_vector_num_elements(vec_vt);
    if index_c && (dag.n_aux[index.node] >= cast(u64) ne || dag.n_aux2[index.node] != 0) return sd_get_poison(dag, scalar_vt);
    // extract_vector_elt (build_vector x, y), 1 -> y
    if index_c && vopc == ISD.BUILD_VECTOR && xl_is_type_legal(st, vec_vt) {
        elt := sd_op(dag, vec.node, cast(u32) dag.n_aux[index.node]);
        // (aggressivelyPreferBuildVectorSources is false for X86)
        if sd_value_has_one_use(dag, vec) || xl_is_null_constant(dag, elt)
            if scalar_vt == sd_vt(dag, elt) return elt;
    }
    bo := xl_scalarize_extracted_binop(c, n);
    if !sd_is_null(bo) return bo;
    vec_elt_bits := cast(s64) mvt_size_in_bits(mvt_vector_element_type(vec_vt));
    // See if the extracted element is constant, in which case fold it if its a legal fp immediate (+0.0 on SSE;
    // computeKnownBits of the element: constant elements only).
    if index_c && mvt_is_floating_point(scalar_vt) && vec_elt_bits <= 64 {
        idx := cast(s64) dag.n_aux[index.node];
        ok, undefs, elts := xl_get_target_constant_bits(dag, vec, vec_elt_bits, true, false);
        if ok && !(undefs & xl_bit(idx)) && elts[idx] == 0 && cast(s64) mvt_size_in_bits(scalar_vt) == vec_elt_bits && (scalar_vt == .f32 || scalar_vt == .f64)
            return sd_get_constant_fp(dag, const_null_value(xl_type_for_mvt(scalar_vt)), scalar_vt);
    }
    if index_c && vopc == ISD.BITCAST && mvt_is_integer(vec_vt) && sd_value_has_one_use(dag, vec) {
        extract_index := dag.n_aux[index.node];
        bc_src := sd_op(dag, vec.node, 0);
        bvt := sd_vt(dag, bc_src);
        // extract_elt (v2i32 (bitcast i64:x)), BCTruncElt -> i32 (trunc i64:x)
        if extract_index == 0 && mvt_is_scalar_integer(bvt) return sd_get_any_ext_or_trunc(dag, bc_src, scalar_vt);
        if c.legal_types && mvt_is_integer(bvt) && sd_vopc(dag, bc_src) == ISD.SCALAR_TO_VECTOR &&
           xl_scalar_value_bits(dag, bc_src) == xl_scalar_value_bits(dag, sd_op(dag, bc_src.node, 0)) {
            x := sd_op(dag, bc_src.node, 0);
            xvt := sd_vt(dag, x);
            xbits := xl_value_bits(dag, x);
            scale := cast(u64) (xbits / vec_elt_bits);
            if extract_index < scale && xbits > vec_elt_bits {
                if extract_index != 0
                    x = sd_get_node(dag, ISD.SRL, xvt, x, sd_get_constant(dag, extract_index * cast(u64) vec_elt_bits, xl_shift_amount_ty(xvt)));
                return sd_get_any_ext_or_trunc(dag, x, scalar_vt);
            }
        }
    }
    // Transform: (EXTRACT_VECTOR_ELT( VECTOR_SHUFFLE )) -> EXTRACT_VECTOR_ELT.
    if index_c && vopc == ISD.VECTOR_SHUFFLE {
        mask := sd_shuffle_mask(dag, vec.node);
        orig := cast(s64) mask[dag.n_aux[index.node]];
        if orig == -1 return sd_get_undef(dag, scalar_vt);
        sv_in := sd_op(dag, vec.node, 0);
        if orig >= ne { sv_in = sd_op(dag, vec.node, 1); orig -= ne; }
        if sd_vopc(dag, sv_in) == ISD.BUILD_VECTOR {
            if !(c.legal_operations && xl_is_operation_legal(st, ISD.VECTOR_SHUFFLE, vec_vt) && !sd_value_has_one_use(dag, vec)) {
                in_op := sd_op(dag, sv_in.node, cast(u32) orig);
                if sd_vt(dag, in_op) != scalar_vt in_op = sd_get_sext_or_trunc(dag, in_op, scalar_vt);
                return in_op;
            }
        } else if !c.legal_operations || xl_is_operation_legal(st, ISD.EXTRACT_VECTOR_ELT, vec_vt) || xl_is_operation_expand(st, ISD.VECTOR_SHUFFLE, vec_vt) {
            return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, scalar_vt, sv_in, sd_get_vector_idx_constant(dag, cast(u64) orig));
        }
    }
    // If only EXTRACT_VECTOR_ELT nodes use the source vector we can simplify it based on the (valid) extraction
    // indices.
    if ne <= 64 {
        all_extracts := true;
        any := false;
        for u: sd_users(dag, vec.node) {
            if u == SD_NULL_NODE continue;
            any = true;
            if !(sd_opc(dag, u) == ISD.EXTRACT_VECTOR_ELT && sd_op(dag, u, 0) == vec && sd_vopc(dag, sd_op(dag, u, 1)) == ISD.Constant) { all_extracts = false; break; }
        }
        if any && all_extracts {
            dem: u64 = 0;
            for u: sd_users(dag, vec.node) {
                if u == SD_NULL_NODE continue;
                ci := sd_op(dag, u, 1);
                if dag.n_aux[ci.node] < cast(u64) ne && dag.n_aux2[ci.node] == 0 dem |= xl_bit(cast(s64) dag.n_aux[ci.node]);
            }
            if xl_cmb_simplify_demanded_vector_elts(c, vec, dem, true) {
                // We simplified the vector operand of this extract element. If this extract is not dead, visit it
                // again so it is folded properly.
                if dag.n_opc[n] != ISD.DELETED_NODE xl_cmb_add(c, n);
                return .{n, 0};
            }
            // (SimplifyDemandedBits(VecOp, AllOnes, DemandedElts): not ported)
        }
    }
    // (refineExtractVectorEltIntoMultipleNarrowExtractVectorElts and the extract-of-load folds: not ported)
    return SD_NULL;
}

// ---------------------------------------------------------------- X86 combineExtractVectorElt

// combineExtractVectorElt (X86ISelLowering.cpp) for EXTRACT_VECTOR_ELT: the out-of-range and integer constant
// folds, the multi-use logic-op simplification, scalarizeExtEltFP and combineExtractFromVectorLoad, after
// combineExtractWithShuffle (xl_combine_x86_extract.jai). Not ported: the i1-mask bitcast, MMX, SAD/VPDPBUSD,
// combinePredicateReduction, combineArithReduction, the funnel-shift scalarization and the MOVMSK i1 extraction.
xl_x86_combine_extract_vector_elt :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    {
        r := xl_x86_combine_extract_with_shuffle(c, n);   // (xl_combine_x86_extract.jai)
        if !sd_is_null(r) return r;
    }
    vec := sd_op(dag, n, 0); idx := sd_op(dag, n, 1);
    src_vt := sd_vt(dag, vec);
    vt := sd_node_vt(dag, n, 0);
    if !mvt_is_vector(src_vt) return SD_NULL;
    ne := cast(s64) mvt_vector_num_elements(src_vt);
    cidx := sd_vopc(dag, idx) == ISD.Constant;
    saved := dag.cur_order; dag.cur_order = dag.n_order[vec.node]; defer dag.cur_order = saved;   // SDLoc(InputVector)
    if cidx && (dag.n_aux[idx.node] >= cast(u64) ne || dag.n_aux2[idx.node] != 0) return sd_get_undef(dag, vt);
    // Integer Constant Folding.
    if cidx && mvt_is_integer(vt) {
        ebits := xl_scalar_value_bits(dag, vec);
        if ebits <= 64 && mvt_size_in_bits(vt) <= 64 {
            ok, undefs, elts := xl_get_target_constant_bits(dag, vec, ebits, true, false);
            if ok {
                i := cast(s64) dag.n_aux[idx.node];
                if undefs & xl_bit(i) return sd_get_undef(dag, vt);
                return sd_get_constant(dag, elts[i], vt);   // (zext of the element to the result width)
            }
        }
        // (extract_element(bitcast(<X x i1>)): no vXi1 types here)
    }
    // Attempt to avoid multi-use src if we don't need anything from it.
    vo := sd_vopc(dag, vec);
    if cidx && (vo == ISD.AND || vo == ISD.OR || vo == ISD.XOR) && ne <= 64 {
        nv := xl_smudve(c, vec, xl_bit(cast(s64) dag.n_aux[idx.node]), 0);
        if !sd_is_null(nv) && sd_vopc(dag, nv) == ISD.BUILD_VECTOR return sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, nv, idx);
    }
    r := xl_scalarize_ext_elt_fp(c, n);
    if !sd_is_null(r) return r;
    if cidx {
        r = xl_x86_combine_extract_from_vector_load(c, n, src_vt, vec, dag.n_aux[idx.node]);
        if !sd_is_null(r) return r;
    }
    return SD_NULL;
}

// combineExtractFromVectorLoad: an integer extract from a (possibly multi-use) simple vector load becomes a scalar
// load of the element, after DAG legalization, unless the extract is likely used as a vector again
xl_x86_combine_extract_from_vector_load :: (c: *Xl_Combiner, n: u32, vec_vt: MVT, src_vec: SDValue, idx: u64) -> SDValue {
    dag := c.dag;
    vt := sd_node_vt(dag, n, 0);
    for u: sd_users(dag, n) {
        if u == SD_NULL_NODE continue;
        o := sd_opc(dag, u);
        if o == ISD.STORE || o == ISD.INSERT_VECTOR_ELT || o == ISD.SCALAR_TO_VECTOR return SD_NULL;   // LikelyUsedAsVector
    }
    if sd_vopc(dag, src_vec) != ISD.LOAD || sd_load_ext_type(dag, src_vec.node) != ISD.NON_EXTLOAD ||
       sd_indexed_mode(dag, src_vec.node) != ISD.UNINDEXED return SD_NULL;   // isNormalLoad
    if !mvt_is_integer(vt) || mvt_vector_element_type(vec_vt) != vt || mvt_size_in_bits(vec_vt) != xl_value_bits(dag, src_vec) return SD_NULL;
    if c.level != .AfterLegalizeDAG || !xl_mmo_is_simple(dag, src_vec.node) return SD_NULL;
    ld := src_vec.node;
    // TLI.getVectorElementPointer with a constant index: base + Idx * element size
    ptr_off := cast(s64) (cast(u64) mvt_size_in_bits(vt) * idx / 8);
    base := sd_op(dag, ld, 1);
    pvt := sd_vt(dag, base);
    new_ptr := base;
    if ptr_off != 0 new_ptr = sd_get_node(dag, ISD.ADD, pvt, base, sd_get_constant(dag, cast(u64) ptr_off, pvt));
    m := sd_mmo(dag, ld).*;
    align := xl_mmo_align(*m);
    if ptr_off != 0 { low := cast(u64) (ptr_off & -ptr_off); if low < align align = low; }   // commonAlignment
    m.offset += ptr_off;
    m.size = mvt_store_size(vt);
    m.align = align;
    m.ranges = NONE;
    load := sd_get_load(dag, vt, sd_op(dag, ld, 0), new_ptr, sd_new_mmo(dag, m));
    xl_make_equivalent_memory_ordering(c, .{ld, 1}, .{load.node, 1});   // (xl_visit_funnel.jai)
    return load;
}

// scalarizeExtEltFP
xl_scalarize_ext_elt_fp :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    vec := sd_op(dag, n, 0); index := sd_op(dag, n, 1);
    vt := sd_node_vt(dag, n, 0);
    vec_vt := sd_vt(dag, vec);
    if !sd_value_has_one_use(dag, vec) || !xl_is_null_constant(dag, index) || mvt_scalar_type(vec_vt) != vt return SD_NULL;
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(ExtElt)
    vo := sd_vopc(dag, vec);
    // extract (setcc X, Y, CC), 0 --> setcc (extract X, 0), (extract Y, 0), CC
    if vo == ISD.SETCC && vt == .i1 {
        op_vt := mvt_scalar_type(sd_vt(dag, sd_op(dag, vec.node, 0)));
        if op_vt != .f32 && op_vt != .f64 return SD_NULL;
        e0 := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, op_vt, sd_op(dag, vec.node, 0), index);
        e1 := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, op_vt, sd_op(dag, vec.node, 1), index);
        return sd_get_node(dag, ISD.SETCC, vt, e0, e1, sd_op(dag, vec.node, 2));
    }
    if vt != .f32 && vt != .f64 return SD_NULL;
    // ext (sel Cond, X, Y), 0 --> sel (ext Cond, 0), (ext X, 0), (ext Y, 0) (before type legalization)
    if xl_cmb_is_before_legalize(c) && vo == ISD.VSELECT && sd_vopc(dag, sd_op(dag, vec.node, 0)) == ISD.SETCC {
        cond := sd_op(dag, vec.node, 0);
        if sd_vt(dag, sd_op(dag, cond.node, 0)) == vec_vt && mvt_scalar_type(sd_vt(dag, cond)) == .i1 {
            e0 := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, mvt_scalar_type(sd_vt(dag, cond)), cond, index);
            e1 := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, sd_op(dag, vec.node, 1), index);
            e2 := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, sd_op(dag, vec.node, 2), index);
            return sd_get_node(dag, ISD.SELECT, vt, e0, e1, e2);
        }
    }
    if vo == {
      case ISD.FMA; #through; case ISD.FMAD; #through; case ISD.FADD; #through; case ISD.FSUB; #through;
      case ISD.FMUL; #through; case ISD.FDIV; #through; case ISD.FREM; #through; case ISD.FCOPYSIGN; #through;
      case ISD.FMINNUM; #through; case ISD.FMAXNUM; #through; case ISD.FMINNUM_IEEE; #through; case ISD.FMAXNUM_IEEE; #through;
      case ISD.FMAXIMUM; #through; case ISD.FMINIMUM; #through; case ISD.FMAXIMUMNUM; #through; case ISD.FMINIMUMNUM; #through;
      case ISD.PSEUDO_FMAX; #through; case ISD.PSEUDO_FMIN; #through;
      case ISD.FABS; #through; case ISD.FSQRT; #through; case ISD.FRINT; #through; case ISD.FCEIL; #through;
      case ISD.FTRUNC; #through; case ISD.FNEARBYINT; #through; case ISD.FROUNDEVEN; #through; case ISD.FROUND; #through;
      case ISD.FFLOOR; #through; case X86ISD.FRCP; #through; case X86ISD.FRSQRT;
        // extract (fp X, Y, ...), 0 --> fp (extract X, 0), (extract Y, 0), ...
        nops := cast(s64) sd_nops(dag, vec.node);
        ops := NewArray(nops, SDValue,, allocator = temp);
        for i: 0..nops - 1 ops[i] = sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, vt, sd_op(dag, vec.node, cast(u32) i), index);
        return sd_get_node_flags(dag, vo, vt, ops, 0);
    }
    return SD_NULL;
}
