// x86-lower-amx-type: a port of llvm/lib/Target/X86/X86LowerAMXType.cpp (X86LowerAMXTypePass::run /
// X86LowerAMXTypeLegacyPass, lowerAmxType, X86LowerAMXCast: combineAMXcast / combineLdSt / combineCastStore /
// combineLoadCast / combineTilezero / optimizeAMXCastFromPhi / transformAllAMXCast / transformAMXCast, X86LowerAMXType:
// visit / combineLoadBitcast / combineBitcastStore / transformBitcast, X86VolatileTileData (codegen opt level None),
// getShape, getRowFromCol, createTileStore, replaceWithTileLoad). Used by opt (-passes=x86-lower-amx-type) and by
// llc's IR pipeline.
//
// Loops over a value's uses that rewrite the use (replaceUsesOfWith) read the next use afterwards, like LLVM's
// range-for: a rewritten use has moved to the new value's list, which ends the loop there (impl/jai's use lists
// behave like LLVM's).

amx_is_amx_ty :: (t: Type_Id) -> bool { return type_kind(t) == .X86_AMX; }
amx_iid_name :: (i: Value_Id) -> string {
    if !is_inst(i) || inst_op(i) != .CALL return "";
    return iid_name(call_iid(i));
}
// isAMXCast
amx_is_cast :: (i: Value_Id) -> bool {
    n := amx_iid_name(i);
    return n == "llvm.x86.cast.vector.to.tile" || n == "llvm.x86.cast.tile.to.vector";
}
// isAMXIntrinsic
amx_is_intrinsic :: (v: Value_Id) -> bool {
    if !is_inst(v) || inst_op(v) != .CALL || call_iid(v) == NOT_INTRINSIC return false;
    if amx_is_cast(v) return false;
    if amx_is_amx_ty(vtype(v)) return true;
    for k: 0..cast(s64) call_num_args(v) - 1 if amx_is_amx_ty(vtype(call_arg(v, cast(u32) k))) return true;
    return false;
}
// containsAMXCode
amx_contains_code :: (f: Value_Id) -> bool {
    for b: fn_blocks(f) for i: block_insts(b) if amx_is_amx_ty(vtype(i)) return true;
    return false;
}
// the operand number of a use
amx_use_op_no :: (u: Use_Id) -> u32 { return cast(u32) (u - ir.v_ops[ir.u_user[u]]); }

// createAllocaInstAtEntry: at the entry block's beginning (head), aligned like x86_amx (64)
amx_create_alloca_at_entry :: (f: Value_Id, ty: Type_Id) -> Value_Id {
    a := create_alloca_unlinked(ty, dl_alloca_addrspace(), dl_pref_align(type_simple(.X86_AMX)));
    e := fn_entry(f);
    insert_at_position(a, e, block_first(e), true);
    return a;
}
amx_first_non_alloca_in_entry :: (f: Value_Id) -> Value_Id {
    for i: block_insts(fn_entry(f)) if inst_op(i) != .ALLOCA return i;
    fatal("x86-lower-amx-type: internal: no terminator in the entry block");
    return NONE;
}
amx_i16 :: (v: s64) -> Value_Id { return const_int(type_int(16), cast,no_check(u64) v); }
amx_i64 :: (v: u64) -> Value_Id { return const_int(ir.t_i64, v); }

// getRowFromCol
amx_row_from_col :: (ii: Value_Id, v: Value_Id, granularity: s64) -> Value_Id {
    if vkind(v) == .C_INT return amx_i16(const_int_sext(v) / granularity);
    if is_inst(v) {
        // created in front of V (with V's location), then moved right after it
        b: Irb; irb_set_before(*b, v);
        r := irb_binop(*b, .UDIV, v, amx_i16(4));
        if is_inst(r) {
            // Instruction::moveAfter(V): in front of the next instruction's debug records
            inst_move_before_dbg_head_after(r, v);
        }
        return r;
    }
    b: Irb; irb_set_before(*b, amx_first_non_alloca_in_entry(inst_fn(ii)));
    return irb_binop(*b, .UDIV, v, amx_i16(granularity));
}
// Instruction::moveAfter(Pos) (not preserving): r's own records fall onto its next instruction; it goes right after
// pos, in front of the records of the instruction that follows pos
inst_move_before_dbg_head_after :: (r: Value_Id, pos: Value_Id) {
    if inst(r).records {
        nx := inst_next(r);
        if nx != NONE records_prepend(nx, records_take(r));
    }
    inst_unlink(r);
    nx := inst_next(pos);
    if nx != NONE inst_insert_before(r, nx);
    else block_append_inst(inst_block(pos), r);
}

// getShape(IntrinsicInst *II, unsigned OpNo)
amx_get_shape :: (ii: Value_Id, op_no: u32) -> (Value_Id, Value_Id) {
    n := amx_iid_name(ii);
    row, col: Value_Id = NONE;
    if n == "llvm.x86.tileloadd64.internal" || n == "llvm.x86.tileloaddt164.internal" || n == "llvm.x86.tilestored64.internal" ||
       n == "llvm.x86.tileloaddrs64.internal" || n == "llvm.x86.tileloaddrst164.internal" {
        row = call_arg(ii, 0); col = call_arg(ii, 1);
    } else if n == "llvm.x86.tcmmimfp16ps.internal" || n == "llvm.x86.tcmmrlfp16ps.internal" || n == "llvm.x86.tdpbssd.internal" ||
              n == "llvm.x86.tdpbsud.internal" || n == "llvm.x86.tdpbusd.internal" || n == "llvm.x86.tdpbuud.internal" ||
              n == "llvm.x86.tdpbf16ps.internal" || n == "llvm.x86.tdpfp16ps.internal" || n == "llvm.x86.tdpbf8ps.internal" ||
              n == "llvm.x86.tdpbhf8ps.internal" || n == "llvm.x86.tdphbf8ps.internal" || n == "llvm.x86.tdphf8ps.internal" {
        if op_no == {
            case 3; row = call_arg(ii, 0); col = call_arg(ii, 1);
            case 4; row = call_arg(ii, 0); col = call_arg(ii, 2);
            case 5; row = amx_row_from_col(ii, call_arg(ii, 2), 4); col = call_arg(ii, 1);
        }
    } else if n == "llvm.x86.tcvtrowd2ps.internal" || n == "llvm.x86.tcvtrowps2bf16h.internal" || n == "llvm.x86.tcvtrowps2bf16l.internal" ||
              n == "llvm.x86.tcvtrowps2phh.internal" || n == "llvm.x86.tcvtrowps2phl.internal" || n == "llvm.x86.tilemovrow.internal" {
        row = call_arg(ii, 0); col = call_arg(ii, 1);
    } else {
        fatal("x86-lower-amx-type: the shape of '%' is not known (LLVM: unreachable)", n);
    }
    return row, col;
}
// getShape(PHINode *Phi): follow the first use
amx_get_shape_phi :: (phi: Value_Id) -> (Value_Id, Value_Id) {
    u := ir.v_first_use[phi];
    op_no := amx_use_op_no(u);
    v := ir.u_user[u];
    while v != NONE {
        if is_inst(v) && amx_is_cast(v) {
            if !has_uses(v) break;
            u2 := ir.v_first_use[v];
            op_no = amx_use_op_no(u2);
            v = ir.u_user[u2];
        } else if amx_is_intrinsic(v) {
            r, c := amx_get_shape(v, op_no);
            return r, c;
        } else if is_inst(v) && inst_op(v) == .PHI {
            if !has_uses(v) break;
            v = ir.u_user[ir.v_first_use[v]];
        } else break;
    }
    return NONE, NONE;
}

amx_intrinsic :: (b: *Irb, name: string, args: [] Value_Id, otys: [] Type_Id = .[]) -> Value_Id {
    return irb_intrinsic(b, name, otys, args);
}

// ---------------------------------------------------------------- X86LowerAMXType

// combineLoadBitcast
amx_combine_load_bitcast :: (ld: Value_Id, bc: Value_Id) {
    u := ir.v_first_use[bc];
    op_no := amx_use_op_no(u);
    ii := ir.u_user[u];
    row, col := amx_get_shape(ii, op_no);
    b: Irb; irb_set_before(*b, bc);
    ni := amx_intrinsic(*b, "llvm.x86.tileloadd64.internal", .[row, col, op(ld, 0), amx_i64(64)]);
    rauw_with_metadata(bc, ni);
}
// combineBitcastStore
amx_combine_bitcast_store :: (bc: Value_Id, st: Value_Id) {
    tile := op(bc, 0);
    row := op(tile, 0); col := op(tile, 1);
    b: Irb; irb_set_before(*b, st);
    amx_intrinsic(*b, "llvm.x86.tilestored64.internal", .[row, col, op(st, 1), amx_i64(64), tile]);
    if has_one_use(bc) return;
    vec := irb_load(*b, vtype(bc), op(st, 1), dl_abi_align(vtype(bc)));
    rauw_with_metadata(bc, vec);
}
// transformBitcast
amx_transform_bitcast :: (bc: Value_Id) -> bool {
    b: Irb; irb_set_before(*b, bc);
    src := op(bc, 0);
    f := inst_fn(bc);
    if amx_is_amx_ty(vtype(bc)) {
        u := ir.v_first_use[bc];
        op_no := amx_use_op_no(u);
        ii := ir.u_user[u];
        if !(is_inst(ii) && inst_op(ii) == .CALL && call_iid(ii) != NOT_INTRINSIC) return false;
        alloca := amx_create_alloca_at_entry(f, vtype(src));
        irb_store(*b, src, alloca, dl_abi_align(vtype(src)));
        row, col := amx_get_shape(ii, op_no);
        ni := amx_intrinsic(*b, "llvm.x86.tileloadd64.internal", .[row, col, alloca, amx_i64(64)]);
        rauw_with_metadata(bc, ni);
    } else {
        if !(is_inst(src) && inst_op(src) == .CALL && call_iid(src) != NOT_INTRINSIC) return false;
        alloca := amx_create_alloca_at_entry(f, vtype(bc));
        row := op(src, 0); col := op(src, 1);
        amx_intrinsic(*b, "llvm.x86.tilestored64.internal", .[row, col, alloca, amx_i64(64), src]);
        ni := irb_load(*b, vtype(bc), alloca, dl_abi_align(vtype(bc)));
        rauw_with_metadata(bc, ni);
    }
    return true;
}
// X86LowerAMXType::visit
amx_type_visit :: (f: Value_Id) -> bool {
    dead: [..] Value_Id; dead.allocator = temp;
    po: [..] Value_Id; po.allocator = temp;
    cfg_post_order(fn_entry(f), *po);
    for bb: po {
        // make_early_inc_range(reverse(*BB))
        i := block_last(bb);
        while i != NONE {
            cur := i;
            i = inst_prev(i);
            if inst_op(cur) != .BITCAST continue;
            src := op(cur, 0);
            if amx_is_amx_ty(vtype(cur)) {
                if !has_uses(cur) { array_add(*dead, cur); continue; }
                if !(is_inst(src) && inst_op(src) == .LOAD) {
                    if amx_transform_bitcast(cur) array_add(*dead, cur);
                    continue;
                }
                amx_combine_load_bitcast(src, cur);
                array_add(*dead, cur);
                if has_one_use(src) array_add(*dead, src);
            } else if amx_is_amx_ty(vtype(src)) {
                if !has_uses(cur) { array_add(*dead, cur); continue; }
                st: Value_Id = NONE;
                u := ir.v_first_use[cur];
                while u != NONE {
                    usr := ir.u_user[u];
                    if is_inst(usr) && inst_op(usr) == .STORE { st = usr; break; }
                    u = ir.u_next[u];
                }
                if st == NONE {
                    if amx_transform_bitcast(cur) array_add(*dead, cur);
                    continue;
                }
                amx_combine_bitcast_store(cur, st);
                array_add(*dead, st);
                array_add(*dead, cur);
            }
        }
    }
    changed := dead.count != 0;
    for dead erase_inst_with_metadata(it);
    return changed;
}

// ---------------------------------------------------------------- X86VolatileTileData

// getAllocaPos: a <256 x i32> alloca at the entry's beginning (the bitcast to ptr folds away)
amx_get_alloca_pos :: (bb: Value_Id) -> Value_Id {
    f := block_fn(bb);
    ty := type_vector(256, ir.t_i32, false);
    a := create_alloca_unlinked(ty, dl_alloca_addrspace(), dl_pref_align(ty));
    e := fn_entry(f);
    insert_at_position(a, e, block_first(e), true);
    return a;
}
// createTileStore: right after the tile's definition, with the location of the instruction that follows it
amx_create_tile_store :: (tile_def: Value_Id, ptr: Value_Id) -> Value_Id {
    row := op(tile_def, 0); col := op(tile_def, 1);
    nx := inst_next(tile_def);
    b: Irb; irb_set_at(*b, inst_block(tile_def), nx, false);
    f := get_or_insert_intrinsic_declaration(intrinsic_id_by_name("llvm.x86.tilestored64.internal"));
    return irb_call(*b, f, .[row, col, ptr, amx_i64(64), tile_def]);
}
// replaceWithTileLoad
amx_replace_with_tile_load :: (u: Use_Id, ptr: Value_Id, is_phi := false) {
    v := ir.u_val[u];
    ii := ifx is_phi then op(v, 0) else v;
    row := op(ii, 0); col := op(ii, 1);
    user := ir.u_user[u];
    b: Irb; irb_set_before(*b, user);
    tl := amx_intrinsic(*b, "llvm.x86.tileloadd64.internal", .[row, col, ptr, amx_i64(64)]);
    replace_uses_of_with(user, v, tl);
}
amx_is_incoming_of_phi :: (i: Value_Id) -> bool {
    u := ir.v_first_use[i];
    while u != NONE { usr := ir.u_user[u]; if is_inst(usr) && inst_op(usr) == .PHI return true; u = ir.u_next[u]; }
    return false;
}
// volatileTileNonPHI
amx_volatile_tile_non_phi :: (i: Value_Id) {
    ptr := amx_get_alloca_pos(inst_block(i));
    store := amx_create_tile_store(i, ptr);
    u := ir.v_first_use[i];
    while u != NONE {
        if ir.u_user[u] != store amx_replace_with_tile_load(u, ptr);
        u = ir.u_next[u];   // after the body, like LLVM's range-for
    }
}
// volatileTilePHI
amx_volatile_tile_phi :: (phi: Value_Id) {
    bb := inst_block(phi);
    incomings: [..] Value_Id; incomings.allocator = temp;
    for k: 0..phi_num_incoming(phi) - 1 {
        x := phi_value(phi, k);
        if !is_inst(x) fatal("x86-lower-amx-type: a phi of a non-instruction tile");
        array_add(*incomings, x);
    }
    // updatePhiIncomings
    ptr := amx_get_alloca_pos(bb);
    for i: incomings {
        store := amx_create_tile_store(i, ptr);
        u := ir.v_first_use[i];
        while u != NONE {
            usr := ir.u_user[u];
            if !((is_inst(usr) && inst_op(usr) == .PHI) || usr == store) amx_replace_with_tile_load(u, ptr);
            u = ir.u_next[u];
        }
    }
    // replacePhiDefWithLoad
    u := ir.v_first_use[phi];
    while u != NONE {
        amx_replace_with_tile_load(u, ptr, true);
        u = ir.u_next[u];
    }
    erase_inst_with_metadata(phi);
}
// volatileTileData
amx_volatile_tile_data :: (f: Value_Id) -> bool {
    changed := false;
    for bb: fn_blocks(f) {
        phis: [..] Value_Id; phis.allocator = temp;
        defs: [..] Value_Id; defs.allocator = temp;
        for i: block_insts(bb) {
            if !amx_is_amx_ty(vtype(i)) continue;
            if inst_op(i) == .PHI array_add(*phis, i); else array_add(*defs, i);
        }
        for i: defs {
            if amx_is_incoming_of_phi(i) continue;
            amx_volatile_tile_non_phi(i);
            changed = true;
        }
        for i: phis { amx_volatile_tile_phi(i); changed = true; }
    }
    return changed;
}

// ---------------------------------------------------------------- X86LowerAMXCast

Amx_Cast_State :: struct {
    f: Value_Id;
    dt: *Dom_Tree;   // created on demand (a fresh DominatorTree, not the analysis)
}
amxc: Amx_Cast_State;

// SmallSetVector<Instruction *, 16>
amx_set_insert :: (s: *[..] Value_Id, v: Value_Id) -> bool { for s.* if it == v return false; array_add(s, v); return true; }
amx_set_has :: (s: [] Value_Id, v: Value_Id) -> bool { for s if it == v return true; return false; }

// DCEInstruction
amx_dce_instruction :: (i: Value_Id, work: *[..] Value_Id) -> bool {
    if !is_instruction_trivially_dead(i) return false;
    salvage_debug_info(i);
    salvage_knowledge(i);
    n := nops(i);
    for k: 0..cast(s64) n - 1 {
        ov := op(i, cast(u32) k);
        set_op(i, cast(u32) k, NONE);
        if ov == NONE || has_uses(ov) || ov == i continue;
        if is_inst(ov) && is_instruction_trivially_dead(ov) amx_set_insert(work, ov);
    }
    erase_inst_with_metadata(i);
    return true;
}

// optimizeAMXCastFromPhi
amx_optimize_cast_from_phi :: (ci: Value_Id, pn: Value_Id, dead: *[..] Value_Id) -> bool {
    b: Irb; irb_set_before(*b, ci);
    src := op(ci, 0);
    src_ty := vtype(src);
    dest_ty := vtype(ci);
    worklist: [..] Value_Id; worklist.allocator = temp;
    old_phis: [..] Value_Id; old_phis.allocator = temp;   // SmallSetVector
    array_add(*worklist, pn);
    array_add(*old_phis, pn);
    while worklist.count {
        old := pop(*worklist);
        for k: 0..phi_num_incoming(old) - 1 {
            inc := phi_value(old, k);
            if is_constant_kind(vkind(inc)) {
                undef := vkind(inc) == .C_UNDEF || vkind(inc) == .C_POISON;
                if !undef && !is_null_value(inc) return false;
                row, col := amx_get_shape_phi(old);
                if row == NONE || col == NONE || !is_constant_kind(vkind(row)) || !is_constant_kind(vkind(col)) return false;
                blk := phi_block(old, k);
                term := block_terminator(blk);
                tz := get_or_insert_intrinsic_declaration(intrinsic_id_by_name("llvm.x86.tilezero.internal"));
                ni := irb_call(*b, tz, .[row, col]);
                inst_move_before_dbg(ni, term);
                cv := get_or_insert_intrinsic_declaration(intrinsic_id_by_name("llvm.x86.cast.tile.to.vector"), .[vtype(inc)]);
                ni2 := irb_call(*b, cv, .[ni]);
                inst_move_before_dbg(ni2, term);
                phi_set_value(old, k, ni2);
                inc = ni2;
            }
            if is_inst(inc) && inst_op(inc) == .PHI {
                if amx_set_insert(*old_phis, inc) array_add(*worklist, inc);
                continue;
            }
            if is_inst(inc) && amx_is_cast(inc) {
                if vtype(op(inc, 0)) != dest_ty || vtype(inc) != src_ty return false;
                continue;
            }
            return false;
        }
    }
    for old: old_phis {
        u := ir.v_first_use[old];
        while u != NONE {
            usr := ir.u_user[u];
            if is_inst(usr) && amx_is_cast(usr) {
                if vtype(usr) != dest_ty || vtype(op(usr, 0)) != src_ty return false;
            } else if is_inst(usr) && inst_op(usr) == .PHI {
                if !amx_set_has(old_phis, usr) return false;
            } else return false;
            u = ir.u_next[u];
        }
    }
    new_phis := NewArray(old_phis.count, Value_Id,, allocator = temp);
    for old, k: old_phis {
        irb_set_before(*b, old);
        np := create_phi(dest_ty, phi_num_incoming(old));
        new_phis[k] = irb_insert(*b, np);
    }
    index_of :: (s: [] Value_Id, v: Value_Id) -> s64 { for s if it == v return it_index; return -1; }
    for old, k: old_phis {
        np := new_phis[k];
        for j: 0..phi_num_incoming(old) - 1 {
            v := phi_value(old, j);
            nv: Value_Id = NONE;
            if is_inst(v) && amx_is_cast(v) nv = op(v, 0);
            else if is_inst(v) && inst_op(v) == .PHI nv = new_phis[index_of(old_phis, v)];
            phi_add_incoming(np, nv, phi_block(old, j));
        }
    }
    for old, k: old_phis {
        np := new_phis[k];
        u := ir.v_first_use[old];
        while u != NONE {
            nx := ir.u_next[u];   // make_early_inc_range
            usr := ir.u_user[u];
            if is_inst(usr) && amx_is_cast(usr) {
                rauw_with_metadata(usr, np);
                amx_set_insert(dead, usr);
            }
            u = nx;
        }
    }
    return true;
}

// combineCastStore
amx_combine_cast_store :: (cast_i: Value_Id, st: Value_Id) -> bool {
    tile := op(cast_i, 0);
    if !has_one_use(tile) return false;
    row := op(tile, 0); col := op(tile, 1);
    b: Irb; irb_set_before(*b, st);
    stride := irb_cast(*b, .SEXT, col, ir.t_i64);
    amx_intrinsic(*b, "llvm.x86.tilestored64.internal", .[row, col, op(st, 1), stride, tile]);
    return true;
}
// combineLoadCast
amx_combine_load_cast :: (cast_i: Value_Id, ld: Value_Id) -> bool {
    erase_load := true;
    u := ir.v_first_use[cast_i];
    op_no := amx_use_op_no(u);
    ii := ir.u_user[u];
    if !amx_is_intrinsic(ii) return false;
    row, col := amx_get_shape(ii, op_no);
    b: Irb; irb_set_before(*b, ld);
    ptr: Value_Id;
    if !amxc.dt { amxc.dt = dt_new(false); dt_recalculate(amxc.dt, amxc.f); }
    if !amx_dt_dominates(amxc.dt, row, ld) || !amx_dt_dominates(amxc.dt, col, ld) {
        alloca := amx_create_alloca_at_entry(inst_fn(cast_i), vtype(ld));
        irb_set_before(*b, inst_next(ld));
        irb_store(*b, ld, alloca, dl_abi_align(vtype(ld)));
        irb_set_before(*b, cast_i);
        ptr = alloca;
        erase_load = false;
    } else {
        ptr = op(ld, 0);
    }
    stride := irb_cast(*b, .SEXT, col, ir.t_i64);
    ni := amx_intrinsic(*b, "llvm.x86.tileloadd64.internal", .[row, col, ptr, stride]);
    rauw_with_metadata(cast_i, ni);
    return erase_load;
}
// DominatorTree::dominates(const Value *Def, const Instruction *User)
amx_dt_dominates :: (dt: *Dom_Tree, def: Value_Id, user: Value_Id) -> bool {
    if !is_inst(def) return true;
    return dt_dominates_inst(dt, def, user);
}
// combineTilezero
amx_combine_tilezero :: (cast_i: Value_Id) -> bool {
    u := ir.v_first_use[cast_i];
    op_no := amx_use_op_no(u);
    ii := ir.u_user[u];
    if !amx_is_intrinsic(ii) return false;
    row, col := amx_get_shape(ii, op_no);
    b: Irb; irb_set_before(*b, cast_i);
    ni := amx_intrinsic(*b, "llvm.x86.tilezero.internal", .[row, col]);
    rauw_with_metadata(cast_i, ni);
    return true;
}
// combineLdSt
amx_combine_ld_st :: (casts: [] Value_Id) -> bool {
    change := false;
    for c: casts {
        if amx_iid_name(c) == "llvm.x86.cast.tile.to.vector" {
            dead_stores: [..] Value_Id; dead_stores.allocator = temp;
            u := ir.v_first_use[c];
            while u != NONE {
                usr := ir.u_user[u];
                if is_inst(usr) && inst_op(usr) == .STORE && amx_combine_cast_store(c, usr) {
                    array_add(*dead_stores, usr);
                    change = true;
                }
                u = ir.u_next[u];
            }
            for dead_stores erase_inst_with_metadata(it);
        } else {
            src := op(c, 0);
            if vkind(src) == .C_ZERO {   // isa<ConstantAggregateZero>
                if amx_combine_tilezero(c) change = true;
                continue;
            }
            if !(is_inst(src) && inst_op(src) == .LOAD) || !has_one_use(src) continue;
            if amx_combine_load_cast(c, src) {
                set_op(c, 0, NONE);
                erase_inst_with_metadata(src);
                change = true;
            }
        }
    }
    return change;
}
// combineAMXcast
amx_combine_amx_cast :: (f: Value_Id) -> bool {
    change := false;
    vec2tile: [..] Value_Id; vec2tile.allocator = temp;
    tile2vec: [..] Value_Id; tile2vec.allocator = temp;
    dead: [..] Value_Id; dead.allocator = temp;
    for bb: fn_blocks(f) for i: block_insts(bb) {
        n := amx_iid_name(i);
        if n == "llvm.x86.cast.vector.to.tile" array_add(*vec2tile, i);
        else if n == "llvm.x86.cast.tile.to.vector" array_add(*tile2vec, i);
    }
    convert :: (insts: [] Value_Id, want: string, change: *bool) {
        for i: insts {
            u := ir.v_first_use[i];
            while u != NONE {
                usr := ir.u_user[u];
                if amx_iid_name(usr) == want { rauw_with_metadata(usr, op(i, 0)); change.* = true; }
                u = ir.u_next[u];
            }
        }
    }
    convert(vec2tile, "llvm.x86.cast.tile.to.vector", *change);
    convert(tile2vec, "llvm.x86.cast.vector.to.tile", *change);
    live: [..] Value_Id; live.allocator = temp;
    erase_dead :: (insts: [] Value_Id, live: *[..] Value_Id, change: *bool) {
        for insts {
            if !has_uses(it) { erase_inst_with_metadata(it); change.* = true; }
            else array_add(live, it);
        }
    }
    erase_dead(vec2tile, *live, *change);
    erase_dead(tile2vec, *live, *change);
    if amx_combine_ld_st(live) change = true;
    live2: [..] Value_Id; live2.allocator = temp;
    erase_dead(live, *live2, *change);   // EraseInst(LiveCasts) appends to LiveCasts again; the copies are unused
    phi_casts: [..] Value_Id; phi_casts.allocator = temp;
    for bb: fn_blocks(f) for i: block_insts(bb) {
        if amx_is_cast(i) && is_inst(op(i, 0)) && inst_op(op(i, 0)) == .PHI array_add(*phi_casts, i);
    }
    for i: phi_casts {
        if amx_set_has(dead, i) continue;
        pn := op(i, 0);
        if amx_optimize_cast_from_phi(i, pn, *dead) {
            amx_set_insert(*dead, pn);
            change = true;
        }
    }
    while dead.count {
        i := pop(*dead);
        if amx_dce_instruction(i, *dead) change = true;
    }
    return change;
}

// transformAMXCast
amx_transform_amx_cast :: (c: Value_Id) -> bool {
    b: Irb; irb_set_before(*b, c);
    src := op(c, 0);
    f := inst_fn(c);
    if amx_is_amx_ty(vtype(c)) {
        if !has_uses(c) { erase_inst_with_metadata(c); return true; }
        u := ir.v_first_use[c];
        op_no := amx_use_op_no(u);
        ii := ir.u_user[u];
        if !(is_inst(ii) && inst_op(ii) == .CALL && call_iid(ii) != NOT_INTRINSIC) return false;
        alloca := amx_create_alloca_at_entry(f, vtype(src));
        irb_store(*b, src, alloca, dl_abi_align(vtype(src)));
        row, col := amx_get_shape(ii, op_no);
        stride := irb_cast(*b, .SEXT, col, ir.t_i64);
        ni := amx_intrinsic(*b, "llvm.x86.tileloadd64.internal", .[row, col, alloca, stride]);
        rauw_with_metadata(c, ni);
        erase_inst_with_metadata(c);
    } else {
        if !has_uses(c) { erase_inst_with_metadata(c); return true; }
        if !(is_inst(src) && inst_op(src) == .CALL && call_iid(src) != NOT_INTRINSIC) return false;
        alloca := amx_create_alloca_at_entry(f, vtype(c));
        row := op(src, 0); col := op(src, 1);
        stride := irb_cast(*b, .SEXT, col, ir.t_i64);
        amx_intrinsic(*b, "llvm.x86.tilestored64.internal", .[row, col, alloca, stride, src]);
        ni := irb_load(*b, vtype(c), alloca, dl_abi_align(vtype(c)));
        rauw_with_metadata(c, ni);
        erase_inst_with_metadata(c);
    }
    return true;
}
amx_transform_all_amx_cast :: (f: Value_Id) -> bool {
    change := false;
    work: [..] Value_Id; work.allocator = temp;
    for bb: fn_blocks(f) for i: block_insts(bb) if amx_is_cast(i) array_add(*work, i);
    for work if amx_transform_amx_cast(it) change = true;
    return change;
}

// lowerAmxType
lower_amx_type :: (f: Value_Id) -> bool {
    if !amx_contains_code(f) return false;
    amxc = .{};
    amxc.f = f;
    defer if amxc.dt { dt_free(amxc.dt); amxc.dt = null; }
    c := false;
    if amx_combine_amx_cast(f) c = true;
    if amx_transform_all_amx_cast(f) c = true;
    if amx_type_visit(f) c = true;
    if cg_tm_opt_level == 0 && !fn_has_fn_attr(f, .OptimizeNone) {
        if amx_volatile_tile_data(f) c = true;
    }
    return c;
}
// X86LowerAMXTypePass::run
x86_lower_amx_type_run :: (f: Value_Id) -> Preserved {
    if !lower_amx_type(f) return PRESERVE_ALL;
    return preserved_cfg();
}
