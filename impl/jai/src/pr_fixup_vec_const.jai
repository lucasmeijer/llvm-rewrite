// X86FixupVectorConstants ("x86-fixup-vector-constants"): replace full-width vector constant-pool loads with smaller
// loads of a smaller constant (vzload MOVSS/MOVSD/MOVD/MOVQ when the upper bits are zero; SSE4.1 PMOVSX/PMOVZX when
// every element fits a narrower one).
// Ported from llvm/lib/Target/X86/X86FixupVectorConstants.cpp (extractConstantBits, rebuildConstant,
// rebuildZeroUpperCst, rebuildExtCst, processInstruction's SSE tables) and the constant sharing of
// llvm/lib/CodeGen/MachineFunction.cpp (CanShareConstantPoolEntry, MachineConstantPool::getConstantPoolIndex).
// Not ported: the AVX / AVX-512 tables (broadcasts, VEX/EVEX forms): with AVX the loads stay full width (correct,
// only a larger constant pool than llc). NewOpcPreferable's sched-model comparison is not modelled: for the SSE2 and
// SSE4.1 entries it prefers the new opcode on the default model (SandyBridge), checked with llc -run-pass on MIR
// with every entry of the MOVAPS and MOVDQA tables.

// up to 256 bits, little-endian words
Fvc_Bits :: struct { w: [4] u64; n: u32; }

fvc_get :: (b: *Fvc_Bits, bit: u32) -> bool { return (b.w[bit / 64] >> cast(u64) (bit % 64)) & 1 != 0; }

// APInt::insertBits(Src, Off)
fvc_insert :: (b: *Fvc_Bits, src: Fvc_Bits, off: u32) {
    for k: 0..cast(s64) src.n - 1 {
        bit := off + cast(u32) k;
        if bit >= b.n break;
        m := (cast(u64) 1) << cast(u64) (bit % 64);
        if fvc_get(*src, cast(u32) k) b.w[bit / 64] |= m; else b.w[bit / 64] &= ~m;
    }
}

// APInt::extractBits(NumBits, Off) for NumBits <= 64
fvc_extract64 :: (b: *Fvc_Bits, nbits: u32, off: u32) -> u64 {
    r: u64 = 0;
    for k: 0..cast(s64) nbits - 1 if fvc_get(b, off + cast(u32) k) r |= (cast(u64) 1) << cast(u64) k;
    return r;
}

fvc_from_words :: (words: [] u64, n: u32) -> Fvc_Bits {
    r: Fvc_Bits; r.n = n;
    for k: 0..cast(s64) n - 1 {
        if k / 64 >= words.count break;
        if (words[k / 64] >> cast(u64) (k % 64)) & 1 r.w[k / 64] |= (cast(u64) 1) << cast(u64) (k % 64);
    }
    return r;
}

// APInt::getSplat(NewLen, V)
fvc_splat :: (v: Fvc_Bits, n: u32) -> Fvc_Bits {
    r: Fvc_Bits; r.n = n;
    if v.n == 0 return r;
    off: u32 = 0;
    while off < n { fvc_insert(*r, v, off); off += v.n; }
    return r;
}

// Type::getPrimitiveSizeInBits
fvc_prim_bits :: (t: Type_Id) -> u32 {
    if is_vector_type(t) return cast(u32) type_count(t) * type_bits(type_elem(t));
    return type_bits(t);
}

fvc_is_undef :: (c: Value_Id) -> bool { k := vkind(c); return k == .C_UNDEF || k == .C_POISON; }

// extractConstantBits(C); zero_aggregate: also fold ConstantAggregateZero (as the bitcast constant folding of
// CanShareConstantPoolEntry does)
fvc_extract_bits :: (c: Value_Id, zero_aggregate := false) -> bool, Fvc_Bits {
    t := vtype(c);
    n := fvc_prim_bits(t);
    r: Fvc_Bits; r.n = n;
    if n == 0 || n > 256 return false, r;
    k := vkind(c);
    if fvc_is_undef(c) return true, r;
    if k == .C_ZERO {
        if is_vector_type(t) && !zero_aggregate return false, r;
        return true, r;
    }
    if k == .C_INT || k == .C_FP {
        e := fvc_from_words(ifx k == .C_INT then const_int_value(c) else const_fp_value(c), type_bits(scalar_type(t)));
        if is_vector_type(t) return true, fvc_splat(e, n);
        return true, e;
    }
    if k == .C_VECTOR {
        // getSplatValueAllowUndef
        splat: Value_Id = 0; has_splat := false; is_splat := true;
        for i: 0..cast(s64) nops(c) - 1 {
            e := op(c, cast(u32) i);
            if fvc_is_undef(e) continue;
            if !has_splat { splat = e; has_splat = true; }
            else if splat != e { is_splat = false; break; }
        }
        if has_splat && is_splat {
            ok, eb := fvc_extract_bits(splat, zero_aggregate);
            if ok return true, fvc_splat(eb, n);
        }
        for i: 0..cast(s64) nops(c) - 1 {
            ok, eb := fvc_extract_bits(op(c, cast(u32) i), zero_aggregate);
            if !ok return false, r;
            fvc_insert(*r, eb, cast(u32) i * eb.n);
        }
        return true, r;
    }
    if k == .C_DATA {
        et := scalar_type(t);
        ek := type_kind(et);
        if !(ek == .INT || ek == .HALF || ek == .BFLOAT || ek == .FLOAT || ek == .DOUBLE) return false, r;
        eb := type_bits(et);
        for i: 0..cast(s64) const_data_count(c) - 1 {
            w: [1] u64; w[0] = const_data_elt(c, cast(u64) i);
            fvc_insert(*r, fvc_from_words(w, eb), cast(u32) i * eb);
        }
        return true, r;
    }
    return false, r;
}

// Constant::containsUndefOrPoisonElement
fvc_contains_undef :: (c: Value_Id) -> bool {
    if fvc_is_undef(c) return true;
    if vkind(c) == .C_VECTOR for i: 0..cast(s64) nops(c) - 1 if fvc_is_undef(op(c, cast(u32) i)) return true;
    return false;
}

// rebuildConstant: a ConstantDataVector of BitWidth / NumSclBits elements
fvc_rebuild_constant :: (scl: Type_Id, bits: Fvc_Bits, nscl: u32) -> Value_Id {
    et: Type_Id;
    sk := type_kind(scl);
    if nscl == {
        case 8; et = type_int(8);
        case 16; et = ifx sk == .HALF || sk == .BFLOAT then scl else type_int(16);
        case 32; et = ifx sk == .FLOAT then scl else type_int(32);
        case 64; et = ifx sk == .DOUBLE then scl else type_int(64);
        case; return 0;
    }
    elts: [..] u64; elts.allocator = temp;
    all_zero := true;
    off: u32 = 0;
    while off < bits.n {
        v := fvc_extract64(*bits, nscl, off);
        if v != 0 all_zero = false;
        array_add(*elts, v);
        off += nscl;
    }
    vt := type_vector(cast(u64) elts.count, et, false);
    if all_zero return const_zero(vt);   // ConstantDataSequential::getImpl: all zero -> ConstantAggregateZero
    return const_data(vt, elts);
}

// rebuildZeroUpperCst
fvc_rebuild_zero_upper :: (c: Value_Id, nbits: u32, scalar_bits: u32) -> Value_Id {
    scl := scalar_type(vtype(c));
    nscl := type_bits(scl);
    if nbits <= scalar_bits return 0;
    ok, b := fvc_extract_bits(c);
    if !ok return 0;
    b = fvc_zext_or_trunc(b, nbits);
    for k: scalar_bits..nbits-1 if fvc_get(*b, k) return 0;   // countLeadingZeros >= NumBits - ScalarBitWidth
    if scalar_bits > nscl && nscl != 0 && scalar_bits % nscl == 0 return fvc_rebuild_constant(scl, b, nscl);
    raw := fvc_zext_or_trunc(b, scalar_bits);
    return const_int_words(type_int(scalar_bits), raw.w);
}

fvc_zext_or_trunc :: (b: Fvc_Bits, n: u32) -> Fvc_Bits {
    r: Fvc_Bits; r.n = n;
    for k: 0..cast(s64) min(n, b.n) - 1 if fvc_get(*b, cast(u32) k) r.w[k / 64] |= (cast(u64) 1) << cast(u64) (k % 64);
    return r;
}

// rebuildExtCst
fvc_rebuild_ext :: (c: Value_Id, is_sext: bool, nbits: u32, nelts: u32, src_bits: u32) -> Value_Id {
    dst_bits := nbits / nelts;
    ok, b := fvc_extract_bits(c);
    if !ok return 0;
    b = fvc_zext_or_trunc(b, nbits);
    trunc: Fvc_Bits; trunc.n = nelts * src_bits;
    for i: 0..nelts-1 {
        e := fvc_extract64(*b, dst_bits, i * dst_bits);
        if is_sext {
            // getSignificantBits() > SrcEltBitWidth: the value doesn't survive sign-extension from src_bits
            sh := cast(u64) (64 - src_bits);
            se := ifx dst_bits == 64 then e else (e << cast(u64) (64 - dst_bits));
            se_full := cast,no_check(s64) se >> cast(u64) (64 - dst_bits);   // sign-extended element
            if ((se_full << sh) >> sh) != se_full return 0;
        } else {
            if src_bits < 64 && (e >> cast(u64) src_bits) != 0 return 0;
        }
        w: [1] u64; w[0] = e;
        fvc_insert(*trunc, fvc_from_words(w, src_bits), i * src_bits);
    }
    return fvc_rebuild_constant(scalar_type(vtype(c)), trunc, src_bits);
}

// CanShareConstantPoolEntry(A, B)
fvc_can_share :: (a: Value_Id, b: Value_Id) -> bool {
    if a == b return true;
    ta := vtype(a); tb := vtype(b);
    if ta == tb return false;
    if is_aggregate(ta) || is_aggregate(tb) return false;
    sz := dl_type_store_size(ta);
    if sz != dl_type_store_size(tb) || sz > 128 return false;
    if fvc_contains_undef(a) || fvc_contains_undef(b) return false;   // folding B with undef lanes gives no ConstantInt
    oka, ba := fvc_extract_bits(a, true);
    okb, bb := fvc_extract_bits(b, true);
    if !oka || !okb return false;
    ba = fvc_zext_or_trunc(ba, cast(u32) sz * 8);
    bb = fvc_zext_or_trunc(bb, cast(u32) sz * 8);
    return ba.w[0] == bb.w[0] && ba.w[1] == bb.w[1] && ba.w[2] == bb.w[2] && ba.w[3] == bb.w[3];
}

// MachineConstantPool::getConstantPoolIndex(C, Alignment) with CanShareConstantPoolEntry
fvc_constant_pool_index :: (c: Value_Id, align_log2: u8) -> s32 {
    for * mfn.constant_pool {
        if fvc_can_share(it.value, c) {
            if it.align_log2 < align_log2 it.align_log2 = align_log2;
            return cast(s32) it_index;
        }
    }
    e: Mach_Constant_Pool_Entry;
    e.value = c; e.align_log2 = align_log2;
    array_add(*mfn.constant_pool, e);
    return cast(s32) (mfn.constant_pool.count - 1);
}

Fvc_Kind :: enum u8 { ZERO_UPPER; SEXT; ZEXT; }
Fvc_Fixup :: struct { opc: u32; ncst_elts: u32; mem_bits: u32; kind: Fvc_Kind; }

// FixupConstant(Fixups, RegBitWidth, OperandNo = 1)
fvc_fixup_constant :: (i: Mi, fixups: [] Fvc_Fixup, reg_bits: u32) -> bool {
    disp := mi_op(i, 1 + 3);   // X86::AddrDisp
    if disp.kind != .CONSTANT_POOL_INDEX || disp.imm != 0 return false;   // X86::getConstantFromPool
    c := mfn.constant_pool[disp.index].value;
    for f: fixups {
        if f.opc == 0 continue;
        nc: Value_Id;
        if f.kind == {
            case .ZERO_UPPER; nc = fvc_rebuild_zero_upper(c, reg_bits, f.mem_bits);
            case .SEXT; nc = fvc_rebuild_ext(c, true, reg_bits, f.ncst_elts, f.mem_bits);
            case .ZEXT; nc = fvc_rebuild_ext(c, false, reg_bits, f.ncst_elts, f.mem_bits);
        }
        if !nc continue;
        a: u8 = 0;
        while ((cast(u32) 1) << a) < f.mem_bits / 8 a += 1;
        idx := fvc_constant_pool_index(nc, a);
        mi(i).opcode = f.opc;
        mfn.operands[mfn.instrs[i].ops_start + 4].index = idx;
        return true;
    }
    return false;
}

pr_fixup_vector_constants_run :: () {
    xl := *tti_get(mfn.ir_func).xl;
    sse41 := st_hasSSE41(xl);
    b := mfn.first_block;
    while b != MI_NONE {
        i := mbb(b).first;
        while i != MI_NONE {
            opc := mfn.instrs[i].opcode;
            if opc == {
                case X86.MOVAPDrm; #through; case X86.MOVAPSrm; #through; case X86.MOVUPDrm; #through; case X86.MOVUPSrm;
                    // TODO (LLVM): SSE3 MOVDDUP
                    fx :: Fvc_Fixup.[.{X86.MOVSSrm, 1, 32, .ZERO_UPPER}, .{X86.MOVSDrm, 1, 64, .ZERO_UPPER}];
                    fvc_fixup_constant(i, fx, 128);
                case X86.MOVDQArm; #through; case X86.MOVDQUrm;
                    fx := Fvc_Fixup.[
                        .{ifx sse41 then cast(u32) X86.PMOVSXBQrm else 0, 2, 8, .SEXT},
                        .{ifx sse41 then cast(u32) X86.PMOVZXBQrm else 0, 2, 8, .ZEXT},
                        .{X86.MOVDI2PDIrm, 1, 32, .ZERO_UPPER},
                        .{ifx sse41 then cast(u32) X86.PMOVSXBDrm else 0, 4, 8, .SEXT},
                        .{ifx sse41 then cast(u32) X86.PMOVZXBDrm else 0, 4, 8, .ZEXT},
                        .{ifx sse41 then cast(u32) X86.PMOVSXWQrm else 0, 2, 16, .SEXT},
                        .{ifx sse41 then cast(u32) X86.PMOVZXWQrm else 0, 2, 16, .ZEXT},
                        .{X86.MOVQI2PQIrm, 1, 64, .ZERO_UPPER},
                        .{ifx sse41 then cast(u32) X86.PMOVSXBWrm else 0, 8, 8, .SEXT},
                        .{ifx sse41 then cast(u32) X86.PMOVZXBWrm else 0, 8, 8, .ZEXT},
                        .{ifx sse41 then cast(u32) X86.PMOVSXWDrm else 0, 4, 16, .SEXT},
                        .{ifx sse41 then cast(u32) X86.PMOVZXWDrm else 0, 4, 16, .ZEXT},
                        .{ifx sse41 then cast(u32) X86.PMOVSXDQrm else 0, 2, 32, .SEXT},
                        .{ifx sse41 then cast(u32) X86.PMOVZXDQrm else 0, 2, 32, .ZEXT}];
                    fvc_fixup_constant(i, fx, 128);
            }
            i = mfn.instrs[i].next;
        }
        b = mbb(b).next;
    }
}
