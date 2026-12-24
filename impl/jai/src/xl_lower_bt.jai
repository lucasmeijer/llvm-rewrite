// X86 BT formation: LowerAndToBT and getBT, used by emitFlagsForSetcc (equality compares of an AND with 0) and
// LowerSELECT (xl_lower_ops.jai, with jai_isel's OK).
// Ported from llvm/lib/Target/X86/X86ISelLowering.cpp (LowerAndToBT, getBT).

// getBT: X86ISD::BT of Src and BitNo (i8/i16 sources widened to i32, i64 narrowed to i32 when bit 5 of BitNo is known 0)
xl_get_bt :: (dag: *Sel_Dag, st: *X86_Lowering, src_in: SDValue, bit_no_in: SDValue) -> SDValue {
    src := src_in; bit_no := bit_no_in;
    // If Src is i8, promote it to i32 with any_extend. There is no i8 BT instruction. Also promote i16 to i32 for
    // performance / code size reason.
    if mvt_size_in_bits(sd_vt(dag, src)) < 32 src = sd_get_node(dag, ISD.ANY_EXTEND, .i32, src);
    // No legal type found, give up.
    if !xl_is_type_legal(st, sd_vt(dag, src)) return SD_NULL;
    // See if we can use the 32-bit instruction instead of the 64-bit one for a shorter encoding (valid when the 5th bit
    // of BitNo is known to be zero).
    if sd_vt(dag, src) == .i64 && sd_masked_value_is_zero(dag, bit_no, 32) src = sd_get_node(dag, ISD.TRUNCATE, .i32, src);
    // If the operand types disagree, extend the shift amount to match. Since BT ignores high bits (like shifts) we can
    // use anyextend.
    svt := sd_vt(dag, src);
    if svt != sd_vt(dag, bit_no) {
        // Peek through a mask/modulo operation.
        if sd_vopc(dag, bit_no) == ISD.AND && sd_has_one_use(dag, bit_no.node)
            bit_no = sd_get_node(dag, ISD.AND, svt, sd_get_node(dag, ISD.ANY_EXTEND, svt, sd_op(dag, bit_no.node, 0)),
                                 sd_get_node(dag, ISD.ANY_EXTEND, svt, sd_op(dag, bit_no.node, 1)));
        else bit_no = sd_get_node(dag, ISD.ANY_EXTEND, svt, bit_no);
    }
    return sd_get_node(dag, X86ISD.BT, .i32, src, bit_no);
}

// LowerAndToBT: (X & (1 << N)) ==/!= 0, ((X >>u N) & 1) ==/!= 0 and (X & ConstPow2) ==/!= 0 (immediate too wide for
// TEST) -> BT; returns the flags and the X86 condition code (COND_AE for ==, COND_B for !=)
xl_lower_and_to_bt :: (dag: *Sel_Dag, st: *X86_Lowering, and: SDValue, cc_in: u32) -> SDValue, s64 {
    cc := cc_in;
    trunc_or_self :: (dag: *Sel_Dag, v: SDValue) -> SDValue { if sd_vopc(dag, v) == ISD.TRUNCATE return sd_op(dag, v.node, 0); return v; }
    is_shl_one :: (dag: *Sel_Dag, v: SDValue) -> bool { return sd_vopc(dag, v) == ISD.SHL && xl_is_one_constant(dag, sd_op(dag, v.node, 0)); }
    src, mask, bit_no: SDValue;
    matched := false;
    a0 := sd_op(dag, and.node, 0); a1 := sd_op(dag, and.node, 1);
    // m_And(m_TruncOrSelf(m_Value(Src)), m_TruncOrSelf(m_AllOf(m_Value(Shl), m_Shl(m_One(), m_Value(BitNo)))))
    for k: 0..1 {
        x := ifx k == 0 then a0 else a1; y := ifx k == 0 then a1 else a0;
        shl := SD_NULL;
        if sd_vopc(dag, y) == ISD.TRUNCATE && is_shl_one(dag, sd_op(dag, y.node, 0)) shl = sd_op(dag, y.node, 0);
        else if is_shl_one(dag, y) shl = y;
        if sd_is_null(shl) continue;
        // If we looked past a truncate, check that it's only truncating away known zeros.
        bw := cast(u32) xl_value_bits(dag, shl);
        and_bw := cast(u32) xl_value_bits(dag, and);
        if bw > and_bw {
            kn := sd_compute_known_bits(dag, shl);
            if kb_count_min_leading_zeros(kn) < bw - and_bw return SD_NULL, 0;
        }
        src = trunc_or_self(dag, x); bit_no = sd_op(dag, shl.node, 1);
        matched = true;
        break;
    }
    if !matched {
        // m_ReassociatableAnd(m_Value(Src), m_Value(Mask), m_Shl(m_One(), m_Value(BitNo))): (Src & Mask & (1 << BitNo))
        leaves: [3] SDValue; nl := 0;
        collect :: (dag: *Sel_Dag, v: SDValue, leaves: *[3] SDValue, nl: *s64) -> bool {
            if sd_vopc(dag, v) == ISD.AND {
                for i: 0..1 { if nl.* == 3 || !collect(dag, sd_op(dag, v.node, cast(u32) i), leaves, nl) return false; }
            } else { leaves.*[nl.*] = v; nl.* += 1; }
            return true;
        }
        if collect(dag, and, *leaves, *nl) && nl == 3 {
            for i: 0..2 {
                for j: 0..2 {
                    if j == i continue;
                    kk := 3 - i - j;
                    if is_shl_one(dag, leaves[kk]) && !matched { src = leaves[i]; mask = leaves[j]; bit_no = sd_op(dag, leaves[kk].node, 1); matched = true; }
                }
            }
        }
    }
    if !matched {
        // m_And(m_TruncOrSelf(m_Srl(m_Value(Src), m_Value(BitNo))), m_One()): ((Src >> BitNo) & 1) ==/!= 0
        for k: 0..1 {
            x := ifx k == 0 then a0 else a1; y := ifx k == 0 then a1 else a0;
            if !xl_is_one_constant(dag, y) continue;
            s := SD_NULL;
            if sd_vopc(dag, x) == ISD.TRUNCATE && sd_vopc(dag, sd_op(dag, x.node, 0)) == ISD.SRL s = sd_op(dag, x.node, 0);
            else if sd_vopc(dag, x) == ISD.SRL s = x;
            if sd_is_null(s) continue;
            src = sd_op(dag, s.node, 0); bit_no = sd_op(dag, s.node, 1);
            matched = true;
            break;
        }
    }
    if !matched {
        // m_And(m_TruncOrSelf(m_Value(Src)), m_ConstInt(AndRHSVal)): Use BT if the immediate can't be encoded in a TEST
        // instruction or we are optimizing for size and the immediate won't fit in a byte.
        for k: 0..1 {
            x := ifx k == 0 then a0 else a1; y := ifx k == 0 then a1 else a0;
            ok, v := xl_sh_const(dag, y);
            if !ok continue;
            src = trunc_or_self(dag, x);
            ab := cast(u32) xl_value_bits(dag, y);
            v &= kb_mask(ab);
            opt_for_size := false;
            #if SD_USE_MIR { f := mfn.ir_func; opt_for_size = f != NONE && (fn_has_fn_attr(f, .OptimizeForSize) || fn_has_fn_attr(f, .MinSize)); }
            fits := ifx opt_for_size then v < 0x80 else v < 0x8000_0000;   // APInt::isIntN(8 or 32) (unsigned)
            if v == 0 || (v & (v - 1)) != 0 || fits return SD_NULL, 0;
            // (Src & ConstPow2) ==/!= 0
            bit_no = sd_get_constant(dag, cast(u64) xl_db_ctz(v, 64), sd_vt(dag, src));
            matched = true;
            break;
        }
    }
    if !matched return SD_NULL, 0;   // No patterns found, give up.
    if !sd_is_null(mask) src = sd_get_node(dag, ISD.AND, sd_vt(dag, src), src, mask);
    // Remove any bit flip.
    if xl_db_is_bitwise_not(dag, src) {
        src = sd_op(dag, src.node, 0);
        cc = ifx cc == ISD.SETEQ then cast(u32) ISD.SETNE else ISD.SETEQ;
    }
    // Attempt to create the X86ISD::BT node.
    bt := xl_get_bt(dag, st, src, bit_no);
    if sd_is_null(bt) return SD_NULL, 0;
    return bt, ifx cc == ISD.SETEQ then X86.COND_AE else X86.COND_B;
}
