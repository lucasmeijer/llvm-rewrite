// X86LowerAMXType: lowers loads, stores, bitcasts and the llvm.x86.cast.* intrinsics of x86_amx values to AMX tile
// loads / stores. Port of llvm/lib/Target/X86/X86LowerAMXType.cpp (lowerAmxType; X86LowerAMXCast: combineAMXcast,
// combineLdSt, combineCastStore, combineLoadCast, combineTilezero, optimizeAMXCastFromPhi, DCEInstruction,
// transformAMXCast, transformAllAMXCast; X86LowerAMXType: visit, combineLoadBitcast, combineBitcastStore,
// transformBitcast; X86VolatileTileData at -O0; getShape, getRowFromCol, createAllocaInstAtEntry, getAllocaPos,
// createTileStore, replaceWithTileLoad). The loops over use lists read the next use after their body, like LLVM's
// use_iterator, so a use moved to another value ends the walk the same way.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import gen_iids;
import gen_attrs;
import datalayout;
import domtree;
import analyses;
import sroa;
import salvage;
import local;

fn amx_np(what: const u8[:]) { fatal(str("x86-lower-amx-type: ", what, " is not ported yet")); }

fn amx_is_amx_ty(t: i32) -> bool { types[t].kind == TK_X86_AMX }
// isAMXCast(I)
fn amx_is_cast(i: i32) -> bool {
    if i < 0 || !is_inst(i) { return false; }
    let id = inst_iid(i);
    return id == IID_x86_cast_vector_to_tile || id == IID_x86_cast_tile_to_vector;
}
// isAMXIntrinsic(I): an intrinsic (not a cast) with an x86_amx result or argument
fn amx_is_intrinsic(i: i32) -> bool {
    if !is_inst(i) || iop(i) != OP_CALL || inst_iid(i) == 0 { return false; }
    if amx_is_cast(i) { return false; }
    if amx_is_amx_ty(vals[i].ty) { return true; }
    for k in cb_nargs(i) { if amx_is_amx_ty(vals[cb_arg(i, k)].ty) { return true; } }
    return false;
}
fn amx_has_one_use(v: i32) -> bool { let u = vals[v].first_use; u >= 0 && uses[u].next < 0 }
fn amx_use_opno(u: i32) -> i64 { (u - vals[uses[u].user].ops) as i64 }

// IRBuilder::CreateIntrinsic / CreateIntrinsicWithoutFolding of an AMX intrinsic at the builder position
fn amx_intrinsic(id: i32, ov: const i32[:], args: const i32[:]) -> i32 {
    let none: i32[0] = [];
    return irb_intrinsic_call(id as i64, ov, args, none[..]);
}

// createAllocaInstAtEntry(Builder, BB, Ty): at the start of the entry block, aligned like x86_amx
fn amx_alloca_at_entry(fv: i32, t: i32) -> i32 {
    let ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = t;
    sr_set_inst_align(ai, dl_align(ty_x86_amx(), false));
    let e = func_entry(fv);
    let f = block_first(e);
    // F.getEntryBlock().begin(): an iterator with the head bit, so in front of the debug records there
    if f >= 0 { inst_insert_before_head(ai, f); } else { block_append_inst(e, ai); }
    return ai;
}
fn ty_x86_amx() -> i32 { ty_get(Ty { kind: TK_X86_AMX, flags: 0, n: 0, a: 0, cnt: 0, name: -1, hash: 0 }) }

// getFirstNonAllocaInTheEntryBlock(F)
fn amx_first_non_alloca(fv: i32) -> i32 {
    var i = block_first(func_entry(fv));
    while i >= 0 && iop(i) == OP_ALLOCA { i = inst_next(i); }
    return i;
}

// getRowFromCol(II, V, Granularity)
fn amx_row_from_col(ii: i32, v: i32, gran: i64) -> i32 {
    if is_cint(v) { return c_int(ty_int(16), cint_sext(v) / gran); }
    let save_bb = irb_bb; let save_pos = irb_pos; let save_head = irb_head; let save_dl = irb_dl;
    var r: i32 = -1;
    if is_inst(v) {
        // CreateUDiv(V, 4) before V, then moved after it
        irb_set_before(v);
        r = irb_binop(OP_UDIV, v, c_int(ty_int(16), 4), "", false);
        if is_inst(r) { inst_remove_from_parent(r); inst_insert_after(r, v); }
    } else {
        irb_set_before(amx_first_non_alloca(inst_func(ii)));
        r = irb_binop(OP_UDIV, v, c_int(ty_int(16), gran), "", false);
    }
    irb_bb = save_bb; irb_pos = save_pos; irb_head = save_head; irb_dl = save_dl;
    return r;
}

// getShape(II, OpNo): (Row, Col)
fn amx_shape(ii: i32, opno: i64) -> i32, i32 {
    let id = inst_iid(ii);
    if id == IID_x86_tileloadd64_internal || id == IID_x86_tileloaddt164_internal || id == IID_x86_tilestored64_internal ||
       id == IID_x86_tileloaddrs64_internal || id == IID_x86_tileloaddrst164_internal {
        return cb_arg(ii, 0), cb_arg(ii, 1);
    }
    if id == IID_x86_tcmmimfp16ps_internal || id == IID_x86_tcmmrlfp16ps_internal || id == IID_x86_tdpbssd_internal ||
       id == IID_x86_tdpbsud_internal || id == IID_x86_tdpbusd_internal || id == IID_x86_tdpbuud_internal ||
       id == IID_x86_tdpbf16ps_internal || id == IID_x86_tdpfp16ps_internal || id == IID_x86_tdpbf8ps_internal ||
       id == IID_x86_tdpbhf8ps_internal || id == IID_x86_tdphbf8ps_internal || id == IID_x86_tdphf8ps_internal {
        if opno == 3 { return cb_arg(ii, 0), cb_arg(ii, 1); }
        if opno == 4 { return cb_arg(ii, 0), cb_arg(ii, 2); }
        if opno == 5 { return amx_row_from_col(ii, cb_arg(ii, 2), 4), cb_arg(ii, 1); }
        return -1, -1;
    }
    if id == IID_x86_tcvtrowd2ps_internal || id == IID_x86_tcvtrowps2bf16h_internal || id == IID_x86_tcvtrowps2bf16l_internal ||
       id == IID_x86_tcvtrowps2phh_internal || id == IID_x86_tcvtrowps2phl_internal || id == IID_x86_tilemovrow_internal {
        return cb_arg(ii, 0), cb_arg(ii, 1);
    }
    fatal("internal: x86-lower-amx-type: getShape of a non-AMX intrinsic");
    return -1, -1;
}
// getShape(PHI): through the first users only
fn amx_shape_phi(phi: i32) -> i32, i32 {
    var u = vals[phi].first_use;
    if u < 0 { return -1, -1; }
    var opno = amx_use_opno(u);
    var v = uses[u].user;
    loop {
        if amx_is_cast(v) {
            if vals[v].first_use < 0 { break; }
            let u2 = vals[v].first_use;
            opno = amx_use_opno(u2);
            v = uses[u2].user;
        } else if amx_is_intrinsic(v) {
            return amx_shape(v, opno);
        } else if is_inst_op(v, OP_PHI) {
            if vals[v].first_use < 0 { break; }
            v = uses[vals[v].first_use].user;
        } else {
            break;
        }
    }
    return -1, -1;
}

// ---------------------------------------------------------------------------------------------
// X86LowerAMXCast

var amx_dead: i32[>..<];     // SmallSetVector<Instruction *, 16> DeadInst
fn amx_dead_insert(i: i32) -> bool { if position(amx_dead, i) >= 0 { return false; } amx_dead.push(i); return true; }

// DCEInstruction(I, WorkList, TLI)
fn amx_dce_instruction(i: i32) -> bool {
    if !is_instruction_trivially_dead(i) { return false; }
    salvage_debug_info(i);
    if inst_iid(i) == IID_assume { amx_np("salvageKnowledge"); }
    for k in nops(i) {
        let o = op(i, k);
        set_op(i, k, -1);
        if o < 0 || vals[o].first_use >= 0 || i == o { continue; }
        if is_inst(o) && is_instruction_trivially_dead(o) { amx_dead_insert(o); }
    }
    inst_erase_from_parent(i);
    return true;
}

// optimizeAMXCastFromPhi(CI, PN, DeadInst)
fn amx_optimize_cast_from_phi(ci: i32, pn: i32) -> bool {
    irb_set_prefix("");
    irb_set_before(ci);
    let src = op(ci, 0);
    let src_ty = vals[src].ty;
    let dest_ty = vals[ci].ty;
    var work: i32[>..<] = [pn];
    var old: i32[>..<] = [pn];
    while work.len > 0 {
        let opn = work.pop();
        for k in phi_nincoming(opn) {
            var inc = phi_value(opn, k);
            if is_constant(inc) {
                let kk = vals[inc].kind;
                if !(kk == VK_UNDEF || kk == VK_POISON) && !is_null_value(inc) { return false; }
                let row, col = amx_shape_phi(opn);
                if row < 0 || col < 0 || !is_constant(row) || !is_constant(col) { return false; }
                let blk = phi_block(opn, k);
                let term = block_terminator(blk);
                let rc: i32[2] = [row, col];
                let none: i32[0] = [];
                var ni = amx_intrinsic(IID_x86_tilezero_internal, none[..], rc[..]);
                inst_remove_from_parent(ni); inst_insert_before(ni, term);
                let ov: i32[1] = [vals[inc].ty];
                let a1: i32[1] = [ni];
                ni = amx_intrinsic(IID_x86_cast_tile_to_vector, ov[..], a1[..]);
                inst_remove_from_parent(ni); inst_insert_before(ni, term);
                set_op(opn, k, ni);
                inc = ni;
            }
            if is_inst_op(inc, OP_PHI) {
                if position(old, inc) < 0 { old.push(inc); work.push(inc); }
                continue;
            }
            if amx_is_cast(inc) {
                if vals[op(inc, 0)].ty != dest_ty || vals[inc].ty != src_ty { return false; }
                continue;
            }
            return false;
        }
    }
    for o in old {
        var u = vals[o].first_use;
        while u >= 0 {
            let v = uses[u].user;
            u = uses[u].next;
            if amx_is_cast(v) {
                if vals[v].ty != dest_ty || vals[op(v, 0)].ty != src_ty { return false; }
            } else if is_inst_op(v, OP_PHI) {
                if position(old, v) < 0 { return false; }
            } else {
                return false;
            }
        }
    }
    var newp: i32[>..<] = [];
    for o in old {
        irb_set_before(o);
        newp.push(irb_phi(dest_ty, phi_nincoming(o), ""));
    }
    for j in old.len {
        let o = old[j];
        let np = newp[j];
        for k in phi_nincoming(o) {
            let v = phi_value(o, k);
            var nv: i32 = -1;
            if amx_is_cast(v) { nv = op(v, 0); }
            else if is_inst_op(v, OP_PHI) { nv = newp[position(old, v)]; }
            phi_add_incoming(np, nv, phi_block(o, k));
        }
    }
    for j in old.len {
        let o = old[j];
        let np = newp[j];
        var u = vals[o].first_use;
        while u >= 0 {
            let v = uses[u].user;
            u = uses[u].next;
            if amx_is_cast(v) {
                rauw(v, np);
                amx_dead_insert(v);
            }
        }
    }
    return true;
}

// combineCastStore(Cast, ST)
fn amx_combine_cast_store(cast: i32, st: i32) -> bool {
    let tile = op(cast, 0);
    if !amx_has_one_use(tile) { return false; }
    let row = op(tile, 0);
    let col = op(tile, 1);
    irb_set_prefix("");
    irb_set_before(st);
    let stride = irb_cast(OP_SEXT, col, T_I64, "", false);
    let p = op(st, 1);
    let args: i32[5] = [row, col, p, stride, tile];
    let none: i32[0] = [];
    amx_intrinsic(IID_x86_tilestored64_internal, none[..], args[..]);
    return true;
}
// combineLoadCast(Cast, LD): whether the load can be erased
fn amx_combine_load_cast(cast: i32, ld: i32) -> bool {
    var erase = true;
    let u = vals[cast].first_use;
    let opno = amx_use_opno(u);
    let ii = uses[u].user;
    if !amx_is_intrinsic(ii) { return false; }
    let row, col = amx_shape(ii, opno);
    irb_set_prefix("");
    irb_set_before(ld);
    let fv = inst_func(ld);
    dt_get(fv, DT_DOM);
    var p: i32 = -1;
    if !dt_value_dominates_inst(row, ld) || !dt_value_dominates_inst(col, ld) {
        let ai = amx_alloca_at_entry(fv, vals[ld].ty);
        irb_set_before(inst_next(ld));
        irb_store(ld, ai, dl_align(vals[ld].ty, true), false);
        irb_set_before(cast);
        p = ai;
        erase = false;
    } else {
        p = op(ld, 0);
    }
    let stride = irb_cast(OP_SEXT, col, T_I64, "", false);
    let args: i32[4] = [row, col, p, stride];
    let none: i32[0] = [];
    let ni = amx_intrinsic(IID_x86_tileloadd64_internal, none[..], args[..]);
    rauw(cast, ni);
    return erase;
}
// combineTilezero(Cast)
fn amx_combine_tilezero(cast: i32) -> bool {
    let u = vals[cast].first_use;
    let opno = amx_use_opno(u);
    let ii = uses[u].user;
    if !amx_is_intrinsic(ii) { return false; }
    let row, col = amx_shape(ii, opno);
    irb_set_prefix("");
    irb_set_before(cast);
    let rc: i32[2] = [row, col];
    let none: i32[0] = [];
    let ni = amx_intrinsic(IID_x86_tilezero_internal, none[..], rc[..]);
    rauw(cast, ni);
    return true;
}
// combineLdSt(Casts)
fn amx_combine_ld_st(casts: const i32[:]) -> bool {
    var change = false;
    for c in casts {
        if inst_iid(c) == IID_x86_cast_tile_to_vector {
            var dead: i32[>..<] = [];
            var u = vals[c].first_use;
            while u >= 0 {
                let us = uses[u].user;
                u = uses[u].next;
                if !is_inst_op(us, OP_STORE) { continue; }
                if amx_combine_cast_store(c, us) { dead.push(us); change = true; }
            }
            for s in dead { inst_erase_from_parent(s); }
        } else {
            if vals[op(c, 0)].kind == VK_AGGZERO {
                if amx_combine_tilezero(c) { change = true; }
                continue;
            }
            let ld = op(c, 0);
            if !is_inst_op(ld, OP_LOAD) || !amx_has_one_use(ld) { continue; }
            if amx_combine_load_cast(c, ld) {
                set_op(c, 0, -1);
                inst_erase_from_parent(ld);
                change = true;
            }
        }
    }
    return change;
}

fn amx_collect(fv: i32, id: i32, out: i32[>..<]&) {
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 { if inst_iid(i) == id { out.push(i); } i = inst_next(i); }
        b = block_next(b);
    }
}

fn amx_convert(lst: const i32[:], other: i32) -> bool {
    var change = false;
    for c in lst {
        var u = vals[c].first_use;
        while u >= 0 {
            let us = uses[u].user;
            u = uses[u].next;
            if inst_iid(us) != other { continue; }
            rauw(us, op(c, 0));
            change = true;
        }
    }
    return change;
}
// the EraseInst lambda: unused casts are erased, the others collected
fn amx_erase_unused(lst: const i32[:], live: i32[>..<]&) -> bool {
    var change = false;
    for c in lst { if vals[c].first_use < 0 { inst_erase_from_parent(c); change = true; } else { live.push(c); } }
    return change;
}

// combineAMXcast(TLI)
fn amx_combine_amx_cast(fv: i32) -> bool {
    var change = false;
    var v2t: i32[>..<] = [];
    var t2v: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            let id = inst_iid(i);
            if id == IID_x86_cast_vector_to_tile { v2t.push(i); } else if id == IID_x86_cast_tile_to_vector { t2v.push(i); }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    // Convert: tile2vec(vec2tile(x)) -> x and vec2tile(tile2vec(x)) -> x
    if amx_convert(v2t, IID_x86_cast_tile_to_vector) { change = true; }
    if amx_convert(t2v, IID_x86_cast_vector_to_tile) { change = true; }
    var live: i32[>..<] = [];
    if amx_erase_unused(v2t, live) { change = true; }
    if amx_erase_unused(t2v, live) { change = true; }
    if amx_combine_ld_st(live) { change = true; }
    // EraseInst(LiveCasts): appends the casts that are still used to LiveCasts again
    let n0 = live.len;
    for k in n0 {
        let c = live[k];
        if vals[c].first_use < 0 { inst_erase_from_parent(c); change = true; } else { live.push(c); }
    }
    var work: i32[>..<] = [];
    b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 { if amx_is_cast(i) && is_inst_op(op(i, 0), OP_PHI) { work.push(i); } i = inst_next(i); }
        b = block_next(b);
    }
    amx_dead.clear();
    for i in work {
        if position(amx_dead, i) >= 0 { continue; }
        let pn = op(i, 0);
        if amx_optimize_cast_from_phi(i, pn) {
            amx_dead_insert(pn);
            change = true;
        }
    }
    while amx_dead.len > 0 {
        let i = amx_dead.pop();
        if amx_dce_instruction(i) { change = true; }
    }
    return change;
}

// transformAMXCast(AMXCast)
fn amx_transform_cast(c: i32) -> bool {
    irb_set_prefix("");
    irb_set_before(c);
    let fv = inst_func(c);
    let src = op(c, 0);
    let none: i32[0] = [];
    if amx_is_amx_ty(vals[c].ty) {
        if vals[c].first_use < 0 { inst_erase_from_parent(c); return true; }
        let u = vals[c].first_use;
        let opno = amx_use_opno(u);
        let ii = uses[u].user;
        if !(is_inst(ii) && iop(ii) == OP_CALL && inst_iid(ii) != 0) { return false; }
        let ai = amx_alloca_at_entry(fv, vals[src].ty);
        irb_store(src, ai, dl_align(vals[src].ty, true), false);
        let row, col = amx_shape(ii, opno);
        let stride = irb_cast(OP_SEXT, col, T_I64, "", false);
        let args: i32[4] = [row, col, ai, stride];
        let ni = amx_intrinsic(IID_x86_tileloadd64_internal, none[..], args[..]);
        rauw(c, ni);
        inst_erase_from_parent(c);
    } else {
        if !(is_inst(src) && iop(src) == OP_CALL && inst_iid(src) != 0) { return false; }
        let ai = amx_alloca_at_entry(fv, vals[c].ty);
        let row = op(src, 0);
        let col = op(src, 1);
        let stride = irb_cast(OP_SEXT, col, T_I64, "", false);
        let args: i32[5] = [row, col, ai, stride, src];
        amx_intrinsic(IID_x86_tilestored64_internal, none[..], args[..]);
        let nl = irb_load(vals[c].ty, ai, dl_align(vals[c].ty, true), false, "", false);
        rauw(c, nl);
        inst_erase_from_parent(c);
    }
    return true;
}
// transformAllAMXCast()
fn amx_transform_all_casts(fv: i32) -> bool {
    var work: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 { if amx_is_cast(i) { work.push(i); } i = inst_next(i); }
        b = block_next(b);
    }
    var change = false;
    for i in work { if amx_transform_cast(i) { change = true; } }
    return change;
}

// ---------------------------------------------------------------------------------------------
// X86LowerAMXType

// combineLoadBitcast(LD, Bitcast)
fn amx_combine_load_bitcast(ld: i32, bc: i32) {
    let u = vals[bc].first_use;
    let opno = amx_use_opno(u);
    let ii = uses[u].user;
    let row, col = amx_shape(ii, opno);
    irb_set_prefix("");
    irb_set_before(bc);
    let args: i32[4] = [row, col, op(ld, 0), c_int(T_I64, 64)];
    let none: i32[0] = [];
    let ni = amx_intrinsic(IID_x86_tileloadd64_internal, none[..], args[..]);
    rauw(bc, ni);
}
// combineBitcastStore(Bitcast, ST)
fn amx_combine_bitcast_store(bc: i32, st: i32) {
    let tile = op(bc, 0);
    let row = op(tile, 0);
    let col = op(tile, 1);
    irb_set_prefix("");
    irb_set_before(st);
    let args: i32[5] = [row, col, op(st, 1), c_int(T_I64, 64), tile];
    let none: i32[0] = [];
    amx_intrinsic(IID_x86_tilestored64_internal, none[..], args[..]);
    if amx_has_one_use(bc) { return; }
    let v = irb_load(vals[bc].ty, op(st, 1), dl_align(vals[bc].ty, true), false, "", false);
    rauw(bc, v);
}
// transformBitcast(Bitcast)
fn amx_transform_bitcast(bc: i32) -> bool {
    irb_set_prefix("");
    irb_set_before(bc);
    let fv = inst_func(bc);
    let src = op(bc, 0);
    let none: i32[0] = [];
    if amx_is_amx_ty(vals[bc].ty) {
        let u = vals[bc].first_use;
        let opno = amx_use_opno(u);
        let ii = uses[u].user;
        if !(is_inst(ii) && iop(ii) == OP_CALL && inst_iid(ii) != 0) { return false; }
        let ai = amx_alloca_at_entry(fv, vals[src].ty);
        irb_store(src, ai, dl_align(vals[src].ty, true), false);
        let row, col = amx_shape(ii, opno);
        let args: i32[4] = [row, col, ai, c_int(T_I64, 64)];
        let ni = amx_intrinsic(IID_x86_tileloadd64_internal, none[..], args[..]);
        rauw(bc, ni);
    } else {
        if !(is_inst(src) && iop(src) == OP_CALL && inst_iid(src) != 0) { return false; }
        let ai = amx_alloca_at_entry(fv, vals[bc].ty);
        let args: i32[5] = [op(src, 0), op(src, 1), ai, c_int(T_I64, 64), src];
        amx_intrinsic(IID_x86_tilestored64_internal, none[..], args[..]);
        let nl = irb_load(vals[bc].ty, ai, dl_align(vals[bc].ty, true), false, "", false);
        rauw(bc, nl);
    }
    return true;
}

// post_order(&Func): blocks in DFS postorder (successors in order)
fn amx_post_order(fv: i32, out: i32[>..<]&) {
    var seen: i32[>..<] = [];
    var stack: i32[>..<] = [func_entry(fv)];
    var next: i64[>..<] = [0];
    seen.push(func_entry(fv));
    while stack.len > 0 {
        let bb = stack[stack.len - 1];
        let k = next[next.len - 1];
        if k < block_nsucc(bb) {
            next[next.len - 1] = k + 1;
            let s = block_succ(bb, k);
            if position(seen, s) < 0 { seen.push(s); stack.push(s); next.push(0); }
            continue;
        }
        out.push(bb);
        stack.pop();
        next.pop();
    }
}

// X86LowerAMXType::visit()
fn amx_visit(fv: i32) -> bool {
    var dead: i32[>..<] = [];
    var blocks: i32[>..<] = [];
    amx_post_order(fv, blocks);
    for bb in blocks {
        var i = block_last(bb);
        while i >= 0 {
            let prev = inst_prev(i);
            if iop(i) != OP_BITCAST { i = prev; continue; }
            let src = op(i, 0);
            if amx_is_amx_ty(vals[i].ty) {
                if vals[i].first_use < 0 { dead.push(i); i = prev; continue; }
                if !is_inst_op(src, OP_LOAD) {
                    if amx_transform_bitcast(i) { dead.push(i); }
                    i = prev;
                    continue;
                }
                amx_combine_load_bitcast(src, i);
                dead.push(i);
                if amx_has_one_use(src) { dead.push(src); }
            } else if amx_is_amx_ty(vals[src].ty) {
                if vals[i].first_use < 0 { dead.push(i); i = prev; continue; }
                var st: i32 = -1;
                var u = vals[i].first_use;
                while u >= 0 { let us = uses[u].user; if is_inst_op(us, OP_STORE) { st = us; break; } u = uses[u].next; }
                if st < 0 {
                    if amx_transform_bitcast(i) { dead.push(i); }
                    i = prev;
                    continue;
                }
                amx_combine_bitcast_store(i, st);
                dead.push(st);
                dead.push(i);
            }
            i = prev;
        }
    }
    for d in dead { inst_erase_from_parent(d); }
    return dead.len > 0;
}

// ---------------------------------------------------------------------------------------------
// X86VolatileTileData (-O0)

// getAllocaPos(BB): a <256 x i32> alloca at the start of the entry block
fn amx_alloca_pos(fv: i32) -> i32 {
    let vt = ty_vector(T_I32, 256, false);
    let ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = vt;
    sr_set_inst_align(ai, dl_align(vt, false));
    let e = func_entry(fv);
    let f = block_first(e);
    // F.getEntryBlock().begin(): an iterator with the head bit, so in front of the debug records there
    if f >= 0 { inst_insert_before_head(ai, f); } else { block_append_inst(e, ai); }
    return ai;
}
// createTileStore(TileDef, Ptr): right after the definition
fn amx_create_tile_store(def: i32, p: i32) -> i32 {
    irb_set_prefix("");
    irb_set_before(inst_next(def));
    let args: i32[5] = [op(def, 0), op(def, 1), p, c_int(T_I64, 64), def];
    let none: i32[0] = [];
    return amx_intrinsic(IID_x86_tilestored64_internal, none[..], args[..]);
}
// replaceWithTileLoad(U, Ptr, IsPHI)
fn amx_replace_with_tile_load(u: i32, p: i32, is_phi: bool) {
    let v = uses[u].val;
    let ii = if is_phi { phi_value(v, 0) } else { v };
    let user = uses[u].user;
    irb_set_prefix("");
    irb_set_before(user);
    let args: i32[4] = [op(ii, 0), op(ii, 1), p, c_int(T_I64, 64)];
    let none: i32[0] = [];
    let tl = amx_intrinsic(IID_x86_tileloadd64_internal, none[..], args[..]);
    // UserI->replaceUsesOfWith(V, TileLoad)
    for k in nops(user) { if op(user, k) == v { set_op(user, k, tl); } }
}
fn amx_is_incoming_of_phi(i: i32) -> bool {
    var u = vals[i].first_use;
    while u >= 0 { if is_inst_op(uses[u].user, OP_PHI) { return true; } u = uses[u].next; }
    return false;
}
// volatileTileNonPHI(I)
fn amx_volatile_non_phi(i: i32) {
    let p = amx_alloca_pos(inst_func(i));
    let store = amx_create_tile_store(i, p);
    var u = vals[i].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if us != store { amx_replace_with_tile_load(u, p, false); }
        u = uses[u].next;
    }
}
// volatileTilePHI(PHI): updatePhiIncomings + replacePhiDefWithLoad
fn amx_volatile_phi(phi: i32) {
    var incs: i32[>..<] = [];
    for k in phi_nincoming(phi) { incs.push(phi_value(phi, k)); }
    let p = amx_alloca_pos(inst_func(phi));
    for i in incs {
        let store = amx_create_tile_store(i, p);
        var u = vals[i].first_use;
        while u >= 0 {
            let us = uses[u].user;
            if !(is_inst_op(us, OP_PHI) || us == store) { amx_replace_with_tile_load(u, p, false); }
            u = uses[u].next;
        }
    }
    var u = vals[phi].first_use;
    while u >= 0 {
        amx_replace_with_tile_load(u, p, true);
        u = uses[u].next;
    }
    inst_erase_from_parent(phi);
}
// volatileTileData()
fn amx_volatile_tile_data(fv: i32) -> bool {
    var changed = false;
    var b = func_first_block(fv);
    while b >= 0 {
        var phis: i32[>..<] = [];
        var defs: i32[>..<] = [];
        var i = block_first(b);
        while i >= 0 {
            if amx_is_amx_ty(vals[i].ty) { if iop(i) == OP_PHI { phis.push(i); } else { defs.push(i); } }
            i = inst_next(i);
        }
        for d in defs { if amx_is_incoming_of_phi(d) { continue; } amx_volatile_non_phi(d); changed = true; }
        for p in phis { amx_volatile_phi(p); changed = true; }
        b = block_next(b);
    }
    return changed;
}

// lowerAmxType(F, TM, TLI)
fn x86_lower_amx_type_run(fv: i32, opt_none: bool) -> bool {
    var has = false;
    var b = func_first_block(fv);
    while b >= 0 && !has {
        var i = block_first(b);
        while i >= 0 { if amx_is_amx_ty(vals[i].ty) { has = true; break; } i = inst_next(i); }
        b = block_next(b);
    }
    if !has { return false; }
    var c = amx_combine_amx_cast(fv);
    if amx_transform_all_casts(fv) { c = true; }
    if amx_visit(fv) { c = true; }
    if opt_none && !func_has_fn_attr(fv, AK_OptimizeNone) {
        if amx_volatile_tile_data(fv) { c = true; }
    }
    return c;
}
