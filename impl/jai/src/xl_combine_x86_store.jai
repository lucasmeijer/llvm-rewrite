// X86 combineStore (the target DAG combine for STORE) for SSE-class x86-64: vXi1 stores as integers, scalar
// fabs/fneg load-store pairs done in integer registers, under-aligned XMM non-temporal stores scalarized,
// narrowBitOpRMW (bit set/clear/flip/insert on a wider-than-legal integer in memory as an i32 RMW).
// Ported from llvm/lib/Target/X86/X86ISelLowering.cpp (combineStore, narrowBitOpRMW, scalarizeVectorStore).
//
// Not ported (they need AVX or AVX-512, or 32-bit mode; with AVX they are only missed optimizations): the vXi1 mask
// store forms for AVX-512 (v1i1/v2i1/v4i1 widening, vXi1 constants), 256-bit slow-store splitting, the
// VTRUNC/VTRUNCS/VTRUNCUS truncating stores, the saturating truncstore patterns, APX CF's CSTORE, the
// i256/i512 vector stores (v4i64 is not legal without AVX), and the 32-bit-mode i64 store tricks.

xl_x86_combine_store :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag; st := c.st;
    st_vt := dag.n_mem_vt[n];
    stored := sd_op(dag, n, 1);
    vt := sd_vt(dag, stored);
    saved := dag.cur_order; dag.cur_order = dag.n_order[n]; defer dag.cur_order = saved;   // SDLoc(St)
    chain := sd_op(dag, n, 0);
    ptr := sd_op(dag, n, 2);
    is_trunc := sd_is_trunc_store(dag, n);

    // Convert a store of vXi1 into a store of iX and a bitcast.
    if !st_hasAVX512(st) && vt == st_vt && mvt_is_vector(vt) && mvt_vector_element_type(vt) == .i1 {
        new_vt := mvt_get_integer_vt(mvt_vector_num_elements(vt));
        if new_vt != .INVALID_SIMPLE_VALUE_TYPE {   // (i2/i4/...: extended EVTs, not representable here)
            v := sd_get_bitcast(dag, new_vt, stored);
            // getStore(Chain, dl, Val, Ptr, PtrInfo, BaseAlign, Flags): no AA info
            return sd_get_store(dag, chain, v, ptr, xl_x86_store_mmo(dag, n, 0, mvt_store_size(new_vt), sd_mmo(dag, n).align));
        }
    }

    // Convert scalar fabs/fneg load-store to integer equivalents.
    so := sd_vopc(dag, stored);
    if (vt == .f16 || vt == .bf16 || vt == .f32 || vt == .f64) && (so == ISD.FABS || so == ISD.FNEG) {
        src := sd_op(dag, stored.node, 0);
        if sd_vopc(dag, src) == ISD.LOAD && sd_load_ext_type(dag, src.node) == ISD.NON_EXTLOAD && sd_indexed_mode(dag, src.node) == ISD.UNINDEXED &&
           sd_value_has_one_use(dag, stored) && sd_value_has_one_use(dag, src) {
            int_vt := mvt_get_integer_vt(mvt_size_in_bits(vt));
            if xl_is_type_legal(st, int_vt) {
                bits := mvt_size_in_bits(vt);
                sign_mask := (cast(u64) 1) << (bits - 1);
                sign_op := ISD.XOR;
                if so == ISD.FABS { sign_mask = ~sign_mask & xl_db_mask(cast(s64) bits); sign_op = ISD.AND; }
                logic := sd_get_node(dag, cast(u32) sign_op, int_vt, sd_get_bitcast(dag, int_vt, src), sd_get_constant(dag, sign_mask, int_vt));
                return sd_get_store(dag, chain, logic, ptr, xl_x86_store_mmo(dag, n, 0, mvt_store_size(int_vt), sd_mmo(dag, n).align));
            }
        }
    }

    // Split under-aligned vector non-temporal stores: XMM nt-stores are scalarized to i64 (MOVNTI), or f64 on SSE4A.
    m := sd_mmo(dag, n);
    if (m.flags & SD_MMO_NONTEMPORAL) && st_vt == vt && xl_mmo_align(m) < mvt_store_size(vt) {
        if mvt_is_vector(vt) && mvt_size_in_bits(vt) == 128 && st_hasSSE2(st) {
            nt_vt := MVT.v2i64;
            if st_hasSSE4A(st) nt_vt = .v2f64;
            else if !xl_is_type_legal(st, .i64) nt_vt = .v4i32;
            return xl_x86_scalarize_vector_store(dag, n, nt_vt);
        }
    }

    // Optimize trunc store (of multiple scalars) to shuffle and store: the saturating patterns need a legal vector
    // truncstore, which SSE never has.
    if is_trunc && mvt_is_vector(vt) return SD_NULL;

    // (ptr32 / ptr64 address spaces: the casts are only needed when the pointer is not i64)
    if sd_vt(dag, ptr) != .i64 xl_fatal("unsupported: a store through a non-64-bit pointer (X86 ptr32 address spaces)");

    r := xl_x86_narrow_bit_op_rmw(c, n);
    if !sd_is_null(r) return r;

    // (Convert store(cmov(load(p), x, CC), p) to cstore: needs APX CF.)
    // All code below attempts to move stores to FPU (i256/i512 as vectors, 32-bit i64 tricks): nothing applies
    // to SSE-class x86-64.
    return SD_NULL;
}

// an MMO for getStore(..., St->getPointerInfo().getWithOffset(off), BaseAlign, St->getMemOperand()->getFlags()):
// the flags kept, no AA info
xl_x86_store_mmo :: (dag: *Sel_Dag, from: u32, off: s64, size: u64, base_align: u64) -> u32 {
    mm := sd_mmo(dag, from).*;
    mm.offset += off;
    mm.size = size;
    mm.align = base_align;
    mm.aa_tbaa = NONE;
    mm.ranges = NONE;
    return sd_new_mmo(dag, mm);
}

// scalarizeVectorStore
xl_x86_scalarize_vector_store :: (dag: *Sel_Dag, n: u32, store_vt: MVT) -> SDValue {
    stored := sd_get_bitcast(dag, store_vt, sd_op(dag, n, 1));
    // Splitting volatile memory ops is not allowed unless the operation was not legal to begin with.
    if !xl_mmo_is_simple(dag, n) return SD_NULL;
    svt := mvt_vector_element_type(store_vt);
    num := cast(s64) mvt_vector_num_elements(store_vt);
    scalar_size := cast(s64) mvt_store_size(svt);
    ptr := sd_op(dag, n, 2);
    pvt := sd_vt(dag, ptr);
    stores: [..] SDValue; stores.allocator = temp;
    for i: 0..num - 1 {
        off := i * scalar_size;
        p := ptr;
        if off != 0 p = sd_get_node(dag, ISD.ADD, pvt, ptr, sd_get_constant(dag, cast(u64) off, pvt));   // getMemBasePlusOffset
        scl := sd_get_node(dag, ISD.EXTRACT_VECTOR_ELT, svt, stored, sd_get_vector_idx_constant(dag, cast(u64) i));
        ch := sd_get_store(dag, sd_op(dag, n, 0), scl, p, xl_x86_store_mmo(dag, n, off, cast(u64) scalar_size, sd_mmo(dag, n).align));
        array_add(*stores, ch);
    }
    return sd_get_token_factor(dag, stores);
}

// narrowBitOpRMW: BTR / BTS / BTC / bit insert on a larger-than-legal scalar integer that is loaded from and stored
// back to the same address becomes an i32 RMW of the 32-bit block containing the bit.
xl_x86_narrow_bit_op_rmw :: (c: *Xl_Combiner, n: u32) -> SDValue {
    dag := c.dag;
    stored := sd_op(dag, n, 1);
    vt := sd_vt(dag, stored);
    // Only narrow normal stores of larger than legal scalar integers.
    if !xl_is_normal_store(dag, n) || !xl_mmo_is_simple(dag, n) || !mvt_is_scalar_integer(vt) || mvt_size_in_bits(vt) <= 64 return SD_NULL;
    is_one :: (dag: *Sel_Dag, v: SDValue) -> bool { return xl_is_one_constant(dag, v); }
    // (shl 1, ShAmt): ShAmt or SD_NULL
    shl_one :: (dag: *Sel_Dag, v: SDValue) -> SDValue {
        if sd_vopc(dag, v) == ISD.SHL && is_one(dag, sd_op(dag, v.node, 0)) return sd_op(dag, v.node, 1);
        return SD_NULL;
    }
    // (not (shl 1, ShAmt)): ShAmt or SD_NULL
    not_shl_one :: (dag: *Sel_Dag, v: SDValue) -> SDValue {
        if sd_vopc(dag, v) != ISD.XOR return SD_NULL;
        for k: 0..1 {
            a := sd_op(dag, v.node, cast(u32) k); b := sd_op(dag, v.node, cast(u32) (1 - k));
            if xl_is_all_ones_constant(dag, b) { s := shl_one(dag, a); if !sd_is_null(s) return s; }
        }
        return SD_NULL;
    }
    // BTR: X & ~(1 << ShAmt); BTS: X | (1 << ShAmt); BTC: X ^ (1 << ShAmt);
    // BitInsert: (X & ~(1 << ShAmt)) | (InsertBit << ShAmt). (m_And / m_Or / m_Xor match commutatively.)
    src_val := SD_NULL; insert_bit := SD_NULL; sh_amt := SD_NULL;
    so := sd_vopc(dag, stored);
    o0 := sd_op(dag, stored.node, 0); o1 := sd_op(dag, stored.node, 1);
    matched := false;
    if so == ISD.AND {
        for k: 0..1 {
            x := ifx k == 0 then o0 else o1; y := ifx k == 0 then o1 else o0;
            s := not_shl_one(dag, y);
            if !sd_is_null(s) { src_val = x; sh_amt = s; matched = true; break; }
        }
    }
    if !matched && (so == ISD.OR || so == ISD.XOR) {
        for k: 0..1 {
            x := ifx k == 0 then o0 else o1; y := ifx k == 0 then o1 else o0;
            s := shl_one(dag, y);
            if !sd_is_null(s) { src_val = x; sh_amt = s; matched = true; break; }
        }
    }
    if !matched && so == ISD.OR {
        for k: 0..1 {
            a := ifx k == 0 then o0 else o1; b := ifx k == 0 then o1 else o0;
            if sd_vopc(dag, a) != ISD.AND || sd_vopc(dag, b) != ISD.SHL continue;
            for j: 0..1 {
                x := sd_op(dag, a.node, cast(u32) j); y := sd_op(dag, a.node, cast(u32) (1 - j));
                s := not_shl_one(dag, y);
                if !sd_is_null(s) && sd_op(dag, b.node, 1) == s { src_val = x; sh_amt = s; insert_bit = sd_op(dag, b.node, 0); matched = true; break; }
            }
            if matched break;
        }
    }
    if !matched return SD_NULL;
    // SrcVal must be a matching normal load further up the chain.
    ld := xl_peek_through_bitcasts(dag, src_val);
    if sd_vopc(dag, ld) != ISD.LOAD || sd_load_ext_type(dag, ld.node) != ISD.NON_EXTLOAD || sd_indexed_mode(dag, ld.node) != ISD.UNINDEXED ||
       !xl_mmo_is_simple(dag, ld.node) || sd_op(dag, ld.node, 1) != sd_op(dag, n, 2) || sd_op(dag, ld.node, 2) != sd_op(dag, n, 3) ||
       !xl_reaches_chain_without_side_effects(dag, sd_op(dag, n, 0), .{ld.node, 1})
        return SD_NULL;
    // Ensure the shift amount is in bounds.
    if mvt_size_in_bits(sd_vt(dag, sh_amt)) > 64 return SD_NULL;
    ka := sd_compute_known_bits(dag, sh_amt);
    if kb_max_value(ka) >= cast(u64) mvt_size_in_bits(vt) return SD_NULL;
    // If we're inserting a bit then it must be the LSB. (Known bits are at most 64 bits wide here: an InsertBit
    // wider than that is accepted only as a zero extension of a value whose own top bits are known zero.)
    if !sd_is_null(insert_bit) {
        ib := insert_bit;
        lead: s64 = 0;
        if mvt_size_in_bits(sd_vt(dag, ib)) > 64 {
            if sd_vopc(dag, ib) != ISD.ZERO_EXTEND return SD_NULL;
            inner := sd_op(dag, ib.node, 0);
            if mvt_size_in_bits(sd_vt(dag, inner)) > 64 return SD_NULL;
            lead = cast(s64) (mvt_size_in_bits(sd_vt(dag, ib)) - mvt_size_in_bits(sd_vt(dag, inner))) + cast(s64) kb_count_min_leading_zeros(sd_compute_known_bits(dag, inner));
        } else {
            lead = cast(s64) kb_count_min_leading_zeros(sd_compute_known_bits(dag, ib));
        }
        if lead < cast(s64) mvt_size_in_bits(vt) - 1 return SD_NULL;
    }
    // Split the shift into an alignment shift that moves the active i32 block to the bottom bits for truncation and
    // a modulo shift that can act on the i32.
    amt_vt := sd_vt(dag, sh_amt);
    align_amt := sd_get_node(dag, ISD.AND, amt_vt, sh_amt, sd_get_constant(dag, cast,no_check(u64) (-32), amt_vt));
    modulo_amt := sd_get_node(dag, ISD.AND, amt_vt, sh_amt, sd_get_constant(dag, 31, amt_vt));
    modulo_amt = sd_get_zext_or_trunc(dag, modulo_amt, .i8);
    // Compute the byte offset for the i32 block that is changed by the RMW.
    ptr := sd_op(dag, n, 2);
    pvt := sd_vt(dag, ptr);
    ptr_bit_ofs := sd_get_zext_or_trunc(dag, align_amt, pvt);
    ptr_byte_ofs := sd_get_node(dag, ISD.SRL, pvt, ptr_bit_ofs, sd_get_constant(dag, 3, xl_shift_amount_ty(pvt)));
    new_ptr := sd_get_node_flags(dag, ISD.ADD, pvt, .[ptr, ptr_byte_ofs], SDF_NUW);   // getMemBasePlusOffset(.., NUW)
    // Reconstruct the BTC/BTR/BTS pattern for the i32 block and store.
    x := sd_get_node(dag, ISD.SRL, vt, src_val, align_amt);
    x = sd_get_node(dag, ISD.TRUNCATE, .i32, x);
    mask := sd_get_node(dag, ISD.SHL, .i32, sd_get_constant(dag, 1, .i32), modulo_amt);
    res: SDValue;
    if !sd_is_null(insert_bit) {
        bit_mask := sd_get_node(dag, ISD.SHL, .i32, sd_get_zext_or_trunc(dag, insert_bit, .i32), modulo_amt);
        res = sd_get_node(dag, ISD.AND, .i32, x, sd_get_not(dag, mask, .i32));
        res = sd_get_node(dag, ISD.OR, .i32, res, bit_mask);
    } else {
        if so == ISD.AND mask = sd_get_not(dag, mask, .i32);
        res = sd_get_node(dag, so, .i32, x, mask);
    }
    // getStore(.., MachinePointerInfo(AddrSpace), Align(), Flags): no pointer info, alignment 1
    mm := sd_mmo(dag, n).*;
    mm.ptr = NONE; mm.fi = -0x8000_0000; mm.psv = .NONE; mm.offset = 0;
    mm.size = 4; mm.align = 1; mm.aa_tbaa = NONE; mm.ranges = NONE;
    new_store := sd_get_store(dag, sd_op(dag, n, 0), res, new_ptr, sd_new_mmo(dag, mm));
    // If there are other uses of StoredVal, replace with a new load of the whole (updated) value.
    if !sd_value_has_one_use(dag, stored) {
        new_load := sd_get_load(dag, vt, new_store, sd_op(dag, ld.node, 1), dag.n_mmo[ld.node]);
        for sd_users(dag, stored.node) if it != SD_NULL_NODE xl_cmb_add(c, it);
        mark := dag.deleted_log.count;
        sd_replace_all_uses_with(dag, stored, new_load);
        for k: mark..dag.deleted_log.count - 1 xl_cmb_remove(c, dag.deleted_log[k].n);
    }
    return new_store;
}
