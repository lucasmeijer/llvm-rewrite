// X86PartialReduction: port of llvm/lib/Target/X86/X86PartialReduction.cpp (run, matchAddReduction,
// isReachableFromPHI, collectLeaves, tryMAddReplacement, matchVPDPBUSDPattern's VNNI gate) as the legacy pass llc
// runs it. Not ported (fail loudly): trySADReplacement once a leaf is a |zext(vXi8) - zext(vXi8)| (psadbw), and the
// VNNI targets' matchVPDPBUSDPattern.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import analyses;
import gen_iids;
import gen_x86target;
import tti_x86;
import knownbits;
import vt;
import sroa;
import cgp_inst;

fn xpr_np(what: const u8[:]) { fatal(str("x86-partial-reduction: ", what, " is not ported yet")); }

fn xpr_n_uses(v: i32) -> i64 {
    var n: i64 = 0;
    var u = vals[v].first_use;
    while u >= 0 { n++; u = uses[u].next; }
    return n;
}
fn xpr_is_add(v: i32) -> bool { is_inst(v) && iop(v) == OP_ADD }

// matchAddReduction(EE, ReduceInOneBB): (root or -1, ReduceInOneBB)
fn xpr_match_add_reduction(ee: i32) -> i32, bool {
    var one_bb = true;
    let idx = op(ee, 1);
    if !is_cint(idx) || !is_null_value(idx) { return -1, one_bb; }
    let bo0 = op(ee, 0);
    if !xpr_is_add(bo0) || !cgp_one_use(bo0) { return -1, one_bb; }
    if inst_parent(ee) != inst_parent(bo0) { one_bb = false; }
    let ne = ty_count(vals[bo0].ty);
    if ne <= 0 || (ne & (ne - 1)) != 0 { return -1, one_bb; }
    var o = bo0;
    var stages: i64 = 0;
    var x = ne;
    while x > 1 { stages++; x = x >> 1; }
    for i in stages {
        let bo = o;
        if !xpr_is_add(bo) { return -1, one_bb; }
        if inst_parent(ee) != inst_parent(bo) { one_bb = false; }
        if i != 0 && xpr_n_uses(bo) != 2 { return -1, one_bb; }
        let l = op(bo, 0);
        let r = op(bo, 1);
        var sh = l;
        if is_inst(l) && iop(l) == OP_SHUFFLEVECTOR { o = r; }
        else { sh = r; o = l; }
        if !(is_inst(sh) && iop(sh) == OP_SHUFFLEVECTOR) || op(sh, 0) != o { return -1, one_bb; }
        let me = (1 as i64) << (i as u64);
        for k in me {
            if ints[insts[inst_of(sh)].aux + k] as i64 != me + k { return -1, one_bb; }
        }
    }
    return o, one_bb;
}

// isReachableFromPHI(Phi, BO)
fn xpr_reachable_from_phi(phi: i32, bo: i32) -> bool {
    if !cgp_one_use(phi) { return false; }
    var u = uses[vals[phi].first_use].user;
    if u == bo { return true; }
    while cgp_one_use(u) && iop(u) == iop(bo) { u = uses[vals[u].first_use].user; }
    return u == bo;
}

// collectLeaves(Root, Leaves)
fn xpr_collect_leaves(root: i32, leaves: i32[>..<]&) {
    var visited: i32[>..<] = [];
    var wl: i32[>..<] = [];
    wl.push(root);
    while wl.len > 0 {
        let v = wl.pop();
        if cgp_pos(visited, v) >= 0 { continue; }
        visited.push(v);
        if is_phi(v) {
            if xpr_n_uses(v) != (if v == root { 2 } else { 1 }) { break; }
            for k in nops(v) { wl.push(op(v, k)); }
            continue;
        }
        if xpr_is_add(v) {
            if xpr_n_uses(v) == (if v == root { 2 } else { 1 }) {
                wl.push(op(v, 0)); wl.push(op(v, 1));
                continue;
            }
            if xpr_n_uses(v) == (if v == root { 3 } else { 2 }) {
                var pn: i32 = -1;
                var u = vals[v].first_use;
                while u >= 0 {
                    let p = uses[u].user;
                    if is_phi(p) && cgp_pos(visited, p) < 0 { pn = p; }
                    u = uses[u].next;
                }
                if pn >= 0 && nops(pn) == 2 && xpr_reachable_from_phi(pn, v) {
                    wl.push(op(v, 0)); wl.push(op(v, 1));
                }
            }
        }
        if is_inst(v) {
            if xpr_n_uses(v) != (if v == root { 2 } else { 1 }) { continue; }
            leaves.push(v);
        }
    }
}

fn xpr_num_sign_bits(v: i32, cxt: i32) -> i64 {
    let sc = kb_cxt; let sdt = sq_no_dt; let sac = sq_no_ac;
    kb_cxt = cxt; sq_no_dt = true; sq_no_ac = true;
    let r = num_sign_bits(v, 0);
    kb_cxt = sc; sq_no_dt = sdt; sq_no_ac = sac;
    return r;
}

// IsFreeTruncation (CanShrinkOp's)
fn xpr_free_trunc(v: i32, mul: i32, bits: i64) -> bool {
    if is_inst(v) && is_cast_op(iop(v)) {
        if inst_parent(v) == inst_parent(mul) && (iop(v) == OP_SEXT || iop(v) == OP_ZEXT) &&
           ty_bits(ty_scalar(vals[op(v, 0)].ty)) <= bits { return true; }
    }
    return is_constant(v);
}
fn xpr_can_shrink(v: i32, mul: i32) -> bool {
    if xpr_free_trunc(v, mul, 16) && xpr_num_sign_bits(v, mul) > 16 { return true; }
    let o = if is_inst(v) { iop(v) } else { -1 };
    if o == OP_ADD || o == OP_SUB || o == OP_MUL || o == OP_AND || o == OP_OR || o == OP_XOR || o == OP_SHL ||
       o == OP_LSHR || o == OP_ASHR || o == OP_UDIV || o == OP_SDIV || o == OP_UREM || o == OP_SREM ||
       o == OP_FADD || o == OP_FSUB || o == OP_FMUL || o == OP_FDIV || o == OP_FREM {
        if inst_parent(v) == inst_parent(mul) && xpr_free_trunc(op(v, 0), mul, 16) && xpr_free_trunc(op(v, 1), mul, 16) &&
           xpr_num_sign_bits(v, mul) > 16 { return true; }
    }
    return false;
}

// tryMAddReplacement(Op, ReduceInOneBB)
fn xpr_try_madd(op0: i32, one_bb: bool) -> bool {
    if !x86_sse2() { return false; }
    let t = vals[op0].ty;
    if ty_count(t) < 8 { return false; }
    let et = ty_scalar(t);
    if !(ty_is_int(et) && ty_bits(et) == 32) { return false; }
    if iop(op0) != OP_MUL { return false; }
    let mul = op0;
    let l = op(mul, 0);
    let r = op(mul, 1);
    if one_bb && xpr_match_vpdpbusd(mul) { return false; }
    if x86_sse41() {
        if l == r {
            if !is_constant(l) && xpr_n_uses(l) != 2 { return false; }
        } else {
            if !is_constant(l) && !cgp_one_use(l) { return false; }
            if !is_constant(r) && !cgp_one_use(r) { return false; }
        }
    }
    if !xpr_can_shrink(l, mul) && !xpr_can_shrink(r, mul) { return false; }
    irb_set_prefix("");
    irb_set_before(mul);
    let n = ty_count(t);
    var even: i32[>..<] = [];
    var odd: i32[>..<] = [];
    for i in n / 2 { even.push((i * 2) as i32); odd.push((i * 2 + 1) as i32); }
    let nm = irb_binop(OP_MUL, op(mul, 0), op(mul, 1), "", false);
    let ev = irb_shuffle(nm, nm, even, "", false);
    let od = irb_shuffle(nm, nm, odd, "", false);
    let madd = irb_binop(OP_ADD, ev, od, "", false);
    var cm: i32[>..<] = [];
    for i in n { cm.push(i as i32); }
    let zero = c_null(vals[madd].ty);
    let cc = irb_shuffle(madd, zero, cm, "", false);
    rauw(mul, cc);
    inst_erase_from_parent(mul);
    return true;
}

// matchVPDPBUSDPattern(ST, Mul, DL): left for the VNNI dot-product patterns of the DAG
fn xpr_match_vpdpbusd(mul: i32) -> bool {
    if !xst_hasVNNI() && !xst_hasAVXVNNI() { return false; }
    var l = op(mul, 0);
    var r = op(mul, 1);
    if is_inst(l) && iop(l) == OP_SEXT { let t = l; l = r; r = t; }
    // computeKnownBits(LHS, DL) / ComputeMaxSignificantBits(RHS, DL): no context, assumptions or dominator tree
    let sc = kb_cxt; let sdt = sq_no_dt; let sac = sq_no_ac;
    kb_cxt = -1; sq_no_dt = true; sq_no_ac = true;
    var ok = false;
    if xpr_free_trunc(l, mul, 8) && kb_max_active_bits(kb_compute_all(l, 0)) <= 8 {
        if xpr_free_trunc(r, mul, 8) && max_significant_bits(r) <= 8 { ok = true; }
    }
    kb_cxt = sc; sq_no_dt = sdt; sq_no_ac = sac;
    return ok;
}

fn xpr_iota(start: i64, n: i64, out: i32[>..<]&) { out.clear(); for k in n { out.push((start + k) as i32); } }
// the widening mask: 0..sub-1, then (i % sub) + sub up to n
fn xpr_concat_mask(sub: i64, n: i64, out: i32[>..<]&) {
    out.clear();
    for i in sub { out.push(i as i32); }
    for i in sub..n { out.push(((i % sub) + sub) as i32); }
}

// trySADReplacement(Op): |zext(a) - zext(b)| of i8 lanes summed into i32 lanes becomes psadbw
fn xpr_try_sad(op0: i32) -> bool {
    if !x86_sse2() { return false; }
    let et = ty_scalar(vals[op0].ty);
    if !(ty_is_int(et) && ty_bits(et) == 32) { return false; }
    var lhs: i32 = -1;
    if inst_iid(op0) == IID_abs { lhs = cb_arg(op0, 0); }
    else {
        if iop(op0) != OP_SELECT { return false; }
        if match_select_pattern_v(op0, 0) != SPF_ABS { return false; }
        lhs = sp_lhs;
    }
    if !(is_inst(lhs) && iop(lhs) == OP_SUB) { return false; }
    fn zext8(v: i32) -> bool {
        return is_inst(v) && iop(v) == OP_ZEXT && ty_is_int(ty_scalar(vals[op(v, 0)].ty)) && ty_bits(ty_scalar(vals[op(v, 0)].ty)) == 8;
    }
    if !zext8(op(lhs, 0)) || !zext8(op(lhs, 1)) { return false; }
    var a = op(op(lhs, 0), 0);
    var bb = op(op(lhs, 1), 0);
    // IRBuilder<> Builder(Op)
    irb_set_prefix("");
    irb_set_before(op0);
    let ot = vals[op0].ty as i32;
    var n = ty_count(ot);
    var iid = IID_x86_sse2_psad_bw;
    var ine: i64 = 16;
    if x86_use_bwi_regs() && n >= 64 { iid = IID_x86_avx512_psad_bw_512; ine = 64; }
    else if x86_avx2() && n >= 32 { iid = IID_x86_avx2_psad_bw; ine = 32; }
    var m: i32[>..<] = [];
    if n < 16 {
        xpr_concat_mask(n, 16, m);
        let z = c_null(vals[a].ty as i32);
        a = irb_shuffle(a, z, m, "", false);
        bb = irb_shuffle(bb, z, m, "", false);
        n = 16;
    }
    let i32ty = ty_vector(T_I32, ine / 4, false);
    let splits = n / ine;
    var ops: i32[>..<] = [];
    let none: i32[0] = [];
    for i in splits {
        xpr_iota(i * ine, ine, m);
        let e0 = irb_shuffle(a, a, m, "", false);
        let e1 = irb_shuffle(bb, a, m, "", false);
        let c = irb_intrinsic_call(iid, none[..], [e0, e1], none[..]);
        ops.push(irb_cast(OP_BITCAST, c, i32ty, "", false));
    }
    var stages: i64 = 0;
    while (1 << stages) < splits { stages++; }
    var s = stages;
    while s > 0 {
        let nce = ty_count(vals[ops[0]].ty) * 2;
        for i in (1 << (s - 1)) {
            xpr_iota(0, nce, m);
            ops[i] = irb_shuffle(ops[i * 2], ops[i * 2 + 1], m, "", false);
        }
        s--;
    }
    let on = ty_count(ot);
    if on == 2 {
        let two: i32[2] = [0, 1];
        ops[0] = irb_shuffle(ops[0], ops[0], two[..], "", false);
    } else if on >= 8 {
        let sub = ty_count(vals[ops[0]].ty);
        xpr_concat_mask(sub, on, m);
        let z = c_null(vals[ops[0]].ty as i32);
        ops[0] = irb_shuffle(ops[0], z, m, "", false);
    }
    rauw(op0, ops[0]);
    inst_erase_from_parent(op0);
    return true;
}

fn x86_partial_reduction_run(fv: i32) -> u32 {
    var made = false;
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            if iop(i) == OP_EXTRACTELEMENT {
                let root, one_bb = xpr_match_add_reduction(i);
                if root >= 0 {
                    var leaves: i32[>..<] = [];
                    xpr_collect_leaves(root, leaves);
                    for l in leaves {
                        if xpr_try_madd(l, one_bb) { made = true; continue; }
                        if l != root && xpr_try_sad(l) { made = true; }
                    }
                }
            }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    if !made { return PA_ALL; }
    return PA_CFG;
}
