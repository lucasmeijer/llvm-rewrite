// LowerTypeTests: lowering of !type metadata, llvm.type.test and the layout of llvm.icall.branch.funnel targets.
// Port of llvm/lib/Transforms/IPO/LowerTypeTests.cpp (BitSetBuilder, GlobalLayoutBuilder, ByteArrayBuilder,
// ScopedSaveAliaseesAndUsed, LowerTypeTestsModule::lower and the bit set / byte array / jump table builders) and
// the ModuleUtils helpers it uses (appendToUsed, appendToCompilerUsed, collectUsedGlobalVariables).
// Not ported (fail loudly): summary import / export (-lowertypetests-summary-action, ThinLTO), jump tables of
// non-x86 targets and WebAssembly, jump-table debug info, extern_weak members (replaceWeakDeclarationWith-
// JumpTablePtr), COFF comdats.
import std;
import os;
import ir;
import irutil;
import calls;
import instinfo;
import gen_iids;
import gen_attrs;
import flags;
import datalayout;
import vt;
import constfold;
import parser;
import autoupgrade;
import scev;
import sroa;
import jt;
import ipoutil;
import ipo_globals;
import ipo_args;
import inline_function;
import cfi;
import globalopt;

fn ltt_fail(what: const u8[:]) {
    write_stderr(str("opt: lowertypetests: ", what, " is not implemented yet in the Goose opt\n"));
    exit(1);
}
fn ltt_fatal(msg: const u8[:]) {
    // report_fatal_error
    write_stderr(str("LLVM ERROR: ", msg, "\n"));
    exit(1);
}

// TypeTestResolution::Kind
let TTR_UNSAT = 0;
let TTR_BYTE_ARRAY = 1;
let TTR_INLINE = 2;
let TTR_SINGLE = 3;
let TTR_ALL_ONES = 4;
let TTR_UNKNOWN = 5;

// ---------------------------------------------------------------------------------------------
// GlobalTypeMembers, type ids, the equivalence classes

var lt_gtm_go: i32[>..<];          // GlobalTypeMember: the global object
var lt_gtm_canon: bool[>..<];      // isJumpTableCanonical
var lt_gtm_types_at: i32[>..<];    // its !type nodes in lt_types
var lt_gtm_ntypes: i32[>..<];
var lt_types: i32[>..<];
var lt_gtm_of: HMap;               // global object -> GTM
// TypeIdInfo: type id metadata -> (UniqueId, RefGlobals run)
var lt_tid_uid: HMap;
var lt_tid_refs: HMap;             // tid -> head of a list in lt_ref_next (+1)
var lt_ref_gtm: i32[>..<];
var lt_ref_next: i32[>..<];
var lt_tid_ref_tail: HMap;
var lt_cur_uid: i64 = 0;
// TypeIdUsers: tid -> call sites list
var lt_users: HMap;                // tid -> 1 + index into lt_user_calls_head
var lt_cs_ci: i32[>..<];
var lt_cs_tid: i32[>..<];
// ICallBranchFunnels
var lt_bf_ci: i32[>..<];
var lt_bf_uid: i64[>..<];
var lt_bf_targets_at: i32[>..<];
var lt_bf_ntargets: i32[>..<];
var lt_bf_targets: i32[>..<];

// EquivalenceClasses over (kind, id): 0 = GTM, 1 = type id metadata, 2 = branch funnel
struct EcNode { kind: u8, id: i32, leader: i32, next: i32, end: i32, is_leader: bool }
var lt_ec: EcNode[>..<];
var lt_ec_map: HMap;
fn ec_key(kind: i64, id: i32) -> u64 { ((kind as u64) << 32) | ((id as! u32) as u64) }
fn ec_insert(kind: i64, id: i32) -> i32 {
    let k = ec_key(kind, id);
    let e = hm_get(lt_ec_map, k, -1);
    if e >= 0 { return e as i32; }
    let n = lt_ec.len as i32;
    lt_ec.push(EcNode { kind: kind as u8, id: id, leader: n, next: -1, end: n, is_leader: true });
    hm_put(lt_ec_map, k, n as i64);
    return n;
}
fn ec_find_leader(n0: i32) -> i32 {
    var n = n0;
    while !lt_ec[n].is_leader { n = lt_ec[n].leader; }
    // path compression (getLeader)
    var x = n0;
    while !lt_ec[x].is_leader { let nx = lt_ec[x].leader; lt_ec[x].leader = n; x = nx; }
    return n;
}
// unionSets(L1, L2): L2's list goes after L1's, L1 stays the leader
fn ec_union(l1: i32, l2: i32) -> i32 {
    if l1 == l2 { return l1; }
    let e1 = lt_ec[l1].end;
    lt_ec[e1].next = l2;
    lt_ec[l1].end = lt_ec[l2].end;
    lt_ec[l2].is_leader = false;
    lt_ec[l2].leader = l1;
    return l1;
}

fn lt_reset() {
    lt_gtm_go.clear(); lt_gtm_canon.clear(); lt_gtm_types_at.clear(); lt_gtm_ntypes.clear(); lt_types.clear();
    hm_clear(lt_gtm_of); hm_clear(lt_tid_uid); hm_clear(lt_tid_refs); hm_clear(lt_tid_ref_tail);
    lt_ref_gtm.clear(); lt_ref_next.clear(); lt_cur_uid = 0;
    hm_clear(lt_users); lt_cs_ci.clear(); lt_cs_tid.clear();
    lt_bf_ci.clear(); lt_bf_uid.clear(); lt_bf_targets_at.clear(); lt_bf_ntargets.clear(); lt_bf_targets.clear();
    lt_ec.clear(); hm_clear(lt_ec_map);
    lt_ba_bits.clear(); lt_ba_bits_at.clear(); lt_ba_nbits.clear(); lt_ba_size.clear(); lt_ba_global.clear(); lt_ba_mask.clear();
}

// the type id metadata of a !type node
fn lt_type_id(t: i32) -> i32 { md_op(t, 1) }
fn lt_type_offset(t: i32) -> u64 { cint_lo(mds[md_op(t, 0)].extra) }

// ---------------------------------------------------------------------------------------------
// BitSetBuilder / BitSetInfo

struct Bsi { byte_offset: u64, bit_size: u64, align_log2: u64, bits_at: i32, nbits: i32 }
var lt_bits: u64[>..<];            // the Bits sets (sorted, unique) of the BitSetInfos built so far

fn lt_build_bit_set(offsets0: const u64[:]) -> Bsi {
    var mn: u64 = 0xFFFFFFFFFFFFFFFF;
    var mx: u64 = 0;
    for o in offsets0 { if mn > o { mn = o; } if mx < o { mx = o; } }
    if mn > mx { mn = 0; }
    var mask: u64 = 0;
    var offs: u64[>..<] = [];
    for o in offsets0 { offs.push(o - mn); mask |= o - mn; }
    var al: u64 = 0;
    if mask != 0 { while ((mask >> al) & 1) == 0 { al++; } }
    let size = ((mx - mn) >> al) + 1;
    // Bits: a std::set (sorted, unique)
    var bs: u64[>..<] = [];
    for o in offs { bs.push(size - 1 - (o >> al)); }
    lt_sort_unique(bs);
    let at = lt_bits.len as i32;
    for b in bs { lt_bits.push(b); }
    return Bsi { byte_offset: mn, bit_size: size, align_log2: al, bits_at: at, nbits: bs.len as i32 };
}
fn lt_bsi_all_ones(b: Bsi) -> bool { b.nbits as u64 == b.bit_size }
fn lt_sort_unique(xs: u64[>..<]&) {
    var a: i64 = 1;
    while a < xs.len {
        let x = xs[a];
        var b = a;
        while b > 0 && xs[b - 1] > x { xs[b] = xs[b - 1]; b--; }
        xs[b] = x;
        a++;
    }
    var keep: i64 = 0;
    for k in xs.len { if keep == 0 || xs[keep - 1] != xs[k] { xs[keep] = xs[k]; keep++; } }
    xs.resize(keep);
}

// ---------------------------------------------------------------------------------------------
// ByteArrayInfo and allocateByteArrays

var lt_ba_bits: u64[>..<];
var lt_ba_bits_at: i32[>..<];
var lt_ba_nbits: i32[>..<];
var lt_ba_size: u64[>..<];
var lt_ba_global: i32[>..<];       // the ByteArray placeholder
var lt_ba_mask: i32[>..<];         // the MaskGlobal placeholder

fn lt_new_private_i8_global(m: i32) -> i32 {
    let g = ig_new_gvar(m, T_I8, true, LK_PRIVATE, -1, 0, 0);
    module_append_global(g);
    return g;
}

// createByteArray
fn lt_create_byte_array(m: i32, b: Bsi) -> i64 {
    let bag = lt_new_private_i8_global(m);
    let mg = lt_new_private_i8_global(m);
    let at = lt_ba_bits.len as i32;
    for k in b.nbits { lt_ba_bits.push(lt_bits[b.bits_at + k]); }
    lt_ba_bits_at.push(at);
    lt_ba_nbits.push(b.nbits);
    lt_ba_size.push(b.bit_size);
    lt_ba_global.push(bag);
    lt_ba_mask.push(mg);
    return lt_ba_size.len - 1;
}

// GlobalAlias::create(Ty, AddrSpace, Linkage, Name, Aliasee, &M)
fn lt_new_alias(m: i32, ty: i32, linkage: i64, name: const u8[:], aliasee: i32) -> i32 {
    let ga = new_glob(VK_ALIAS, ty_ptr(0), -1, 1);
    let ag = glob_of(ga);
    globs[ag].module = m;
    globs[ag].vty = ty;
    ig_set_linkage(ga, linkage);
    set_op(ga, 0, aliasee);
    module_append_global(ga);
    if name.len > 0 { set_name(ga, name); }
    return ga;
}

fn lt_allocate_byte_arrays(m: i32) {
    let n = lt_ba_size.len;
    if n == 0 && true {
        // still creates the (empty) byte array global below, like LLVM
    }
    // stable_sort by BitSize, largest first
    var order: i64[>..<] = [];
    for k in n { order.push(k); }
    var a: i64 = 1;
    while a < order.len {
        let x = order[a];
        var b = a;
        while b > 0 && lt_ba_size[order[b - 1]] < lt_ba_size[x] { order[b] = order[b - 1]; b--; }
        order[b] = x;
        a++;
    }
    // ByteArrayBuilder::allocate
    var allocs: u64[8] = [0, 0, 0, 0, 0, 0, 0, 0];
    var bytes: u8[>..<] = [];
    var offsets: u64[>..<] = [];
    offsets.resize(n, 0);
    for q in n {
        let i = order[q];
        var bit: i64 = 0;
        for j in 1..8 { if allocs[j] < allocs[bit] { bit = j; } }
        let off = allocs[bit];
        let req = off + lt_ba_size[i];
        allocs[bit] = req;
        while (bytes.len as u64) < req { bytes.push(0); }
        let mask: u8 = (1 as u8) << (bit as u8);
        for k in lt_ba_nbits[i] { let bb = lt_ba_bits[lt_ba_bits_at[i] + k]; bytes[(off + bb) as i64] |= mask; }
        offsets[q] = off;
        let mg = lt_ba_mask[i];
        rauw_with_constants(mg, ce_cast(OP_INTTOPTR, c_int(T_I8, mask as i64), ty_ptr(0)));
        ig_erase_global(mg, false);
    }
    // ConstantDataArray::get(Bytes)
    var elems: i32[>..<] = [];
    for x in bytes { elems.push(c_int(T_I8, x as i64)); }
    let aty = ty_array(T_I8, bytes.len);
    let bac = c_aggregate(aty, elems);
    let ba = ig_new_gvar(m, aty, true, LK_PRIVATE, bac, 0, 0);
    module_append_global(ba);
    let ipt = ty_int(dl_ptr(0).bits);
    for q in n {
        let i = order[q];
        let gep = ce_gep(T_I8, ba, [c_int(ipt, offsets[q] as! i64)], GEP_INBOUNDS, -1);
        let al = lt_new_alias(m, T_I8, LK_PRIVATE, "bits", gep);
        rauw_with_constants(lt_ba_global[i], al);
        ig_erase_global(lt_ba_global[i], false);
    }
}

// ---------------------------------------------------------------------------------------------
// TypeIdLowering and lowerTypeTestCall

struct Til { kind: i64, offseted_global: i32, align_log2: i32, size_m1: i32, byte_array: i32, bit_mask: i32, inline_bits: i32 }

fn lt_ipt() -> i32 { ty_int(dl_ptr(0).bits) }

// IRBuilder<> ICmp with the ConstantFolder
fn lt_icmp(p: i64, l: i32, r: i32) -> i32 {
    if is_constant(l) && is_constant(r) {
        let f = cf_compare(p, l, r);
        if f >= 0 { return f; }
    }
    let c = create_inst(OP_ICMP, T_I1, [l, r]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, "", false);
}
fn lt_zext_or_trunc(v: i32, t: i32) -> i32 {
    let w = ty_bits(vals[v].ty);
    let tw = ty_bits(t);
    if w < tw { return irb_cast(OP_ZEXT, v, t, "", false); }
    if w > tw { return irb_cast(OP_TRUNC, v, t, "", false); }
    return v;
}

// createMaskedBitTest
fn lt_masked_bit_test(bits: i32, off0: i32) -> i32 {
    let bt = vals[bits].ty as i32;
    let w = ty_bits(bt);
    let off = lt_zext_or_trunc(off0, bt);
    let idx = irb_binop(OP_AND, off, c_int(bt, w - 1), "", false);
    let mask = irb_binop(OP_SHL, c_int(bt, 1), idx, "", false);
    let masked = irb_binop(OP_AND, bits, mask, "", false);
    return lt_icmp(P_NE, masked, c_int(bt, 0));
}

// createBitSetTest
fn lt_bit_set_test(m: i32, til: Til, off: i32) -> i32 {
    if til.kind == TTR_INLINE { return lt_masked_bit_test(til.inline_bits, off); }
    var ba = til.byte_array;
    if flag_bool("lowertypetests-avoid-reuse", true) {
        ba = lt_new_alias(m, T_I8, LK_PRIVATE, "bits_use", ba);
    }
    let addr = irb_gep(T_I8, ba, [off], 0, "", false);
    let byte = irb_load(T_I8, addr, 1, false, "", false);
    let and = irb_binop(OP_AND, byte, ce_cast(OP_PTRTOINT, til.bit_mask, T_I8), "", false);
    return lt_icmp(P_NE, and, c_int(T_I8, 0));
}

// isKnownTypeIdMember
recursive fn lt_is_known_member(tid: i32, v: i32, coff: u64) -> bool {
    let k = vals[v].kind as i64;
    if k == VK_FUNC || k == VK_GVAR || k == VK_IFUNC {
        let tk = md_kind_id("type");
        let g = glob_of(v);
        for j in globs[g].nmd {
            if md_att[globs[g].md + 2 * j] != tk { continue; }
            let t = md_att[globs[g].md + 2 * j + 1];
            if lt_type_id(t) != tid { continue; }
            if lt_type_offset(t) == coff { return true; }
        }
        return false;
    }
    let is_gep = (k == VK_CEXPR && csts[vals[v].sub].op as i64 == OP_GEP) || (is_inst(v) && iop(v) == OP_GEP);
    if is_gep {
        let ok, off = gep_accumulate_constant_offset(v);
        if !ok { return false; }
        let w = dl_ptr(0).idx;
        let mask: u64 = if w >= 64 { 0xFFFFFFFFFFFFFFFF } else { ((1 as u64) << (w as u64)) - 1 };
        return lt_is_known_member(tid, op(v, 0), coff + ((off as! u64) & mask));
    }
    let o = if k == VK_CEXPR { csts[vals[v].sub].op as i64 } else if is_inst(v) { iop(v) } else { -1 };
    if o == OP_BITCAST { return lt_is_known_member(tid, op(v, 0), coff); }
    if o == OP_SELECT && is_inst(v) { return lt_is_known_member(tid, op(v, 1), coff) && lt_is_known_member(tid, op(v, 2), coff); }
    return false;
}

// lowerTypeTestCall: the replacement value, -1 for none
fn lt_lower_type_test_call(m: i32, tid: i32, ci: i32, til: Til) -> i32 {
    if til.kind == TTR_UNKNOWN { return -1; }
    if til.kind == TTR_UNSAT { return c_int(T_I1, 0); }
    let ptr = op(ci, 0);
    if lt_is_known_member(tid, ptr, 0) { return c_int(T_I1, 1); }
    let initial = inst_parent(ci);
    let ipt = lt_ipt();
    irb_set_before(ci);
    let pi = irb_cast(OP_PTRTOINT, ptr, ipt, "", false);
    let ogi = ce_cast(OP_PTRTOINT, til.offseted_global, ipt);
    if til.kind == TTR_SINGLE { return lt_icmp(P_EQ, pi, ogi); }
    let poff = irb_binop(OP_SUB, ogi, pi, "", false);
    let boff = irb_intrinsic_call(IID_fshr as i64, [ipt], [poff, poff, til.align_log2], []);
    let in_range = lt_icmp(P_ULE, boff, til.size_m1);
    if til.kind == TTR_ALL_ONES { return in_range; }
    // a conditional branch right after the test that is its only user: branch on the range check first
    let u = first_use(ci);
    if u >= 0 && use_next(u) < 0 {
        let br = use_user(u);
        if is_inst(br) && iop(br) == OP_CONDBR && inst_next(ci) == br {
            let then_b = split_block(initial, ci, "");
            let else_b = term_succ(br, 1);
            let nb = create_inst(OP_CONDBR, T_VOID, [in_range, then_b, else_b]);
            let prof = inst_get_md(br, MDK_PROF);
            if prof >= 0 { inst_set_md(nb, MDK_PROF, prof); }
            // ReplaceInstWithInst(InitialBB->getTerminator(), NewBr)
            let old = block_terminator(initial);
            if inst_get_md(nb, 0) < 0 { let d = inst_get_md(old, 0); if d >= 0 { inst_set_md(nb, 0, d); } }
            inst_insert_before(nb, old);
            rauw(old, nb);
            inst_erase_from_parent(old);
            var p = block_first(else_b);
            while p >= 0 && iop(p) == OP_PHI {
                let k = phi_block_index(p, then_b);
                phi_add_incoming(p, phi_value(p, k), initial);
                p = inst_next(p);
            }
            irb_set_before(ci);
            return lt_bit_set_test(m, til, boff);
        }
    }
    // SplitBlockAndInsertIfThen(OffsetInRange, CI, false, createLikelyBranchWeights())
    let weights = md_get(MK_TUPLE, -1, [md_string("branch_weights"), md_value(c_int(T_I32, 1048575)), md_value(c_int(T_I32, 1))], false);
    let then_term = jt_split_block_and_insert_if_then(in_range, ci, weights);
    irb_set_before(then_term);
    let bit = lt_bit_set_test(m, til, boff);
    let then_bb = inst_parent(then_term);
    irb_set_before(ci);
    let phi = irb_phi(T_I1, 2, "");
    phi_add_incoming(phi, c_int(T_I1, 0), initial);
    phi_add_incoming(phi, bit, then_bb);
    return phi;
}

// ---------------------------------------------------------------------------------------------
// buildBitSets / lowerTypeTestCalls

// layout: GTM -> offset (lt_layout_off, -1 = not laid out)
var lt_layout_off: i64[>..<];

fn lt_lower_type_test_calls(m: i32, tids: const i32[:], combined: i32) {
    let ipt = lt_ipt();
    for tid in tids {
        // the offsets of the members of tid (OffsetsByTypeID)
        var offs: u64[>..<] = [];
        for g in lt_gtm_go.len {
            if lt_layout_off[g] < 0 { continue; }
            for k in lt_gtm_ntypes[g] {
                let t = lt_types[lt_gtm_types_at[g] + k];
                if lt_type_id(t) != tid { continue; }
                offs.push((lt_layout_off[g] as u64) + lt_type_offset(t));
            }
        }
        let bsi = lt_build_bit_set(offs[..]);
        let goff = bsi.byte_offset + ((bsi.bit_size - 1) << bsi.align_log2);
        var til = Til { kind: TTR_UNKNOWN, offseted_global: ce_gep(T_I8, combined, [c_int(ipt, goff as! i64)], 0, -1),
            align_log2: c_int(ipt, bsi.align_log2 as! i64), size_m1: c_int(ipt, (bsi.bit_size - 1) as! i64),
            byte_array: -1, bit_mask: -1, inline_bits: -1 };
        if lt_bsi_all_ones(bsi) {
            til.kind = if bsi.bit_size == 1 { TTR_SINGLE } else { TTR_ALL_ONES };
        } else if bsi.bit_size <= ty_bits(ipt) as u64 {
            til.kind = TTR_INLINE;
            var ib: u64 = 0;
            for k in bsi.nbits { ib |= (1 as u64) << lt_bits[bsi.bits_at + k]; }
            if ib == 0 { til.kind = TTR_UNSAT; }
            else { til.inline_bits = c_int(if bsi.bit_size <= 32 { T_I32 } else { T_I64 }, ib as! i64); }
        } else {
            til.kind = TTR_BYTE_ARRAY;
            let bai = lt_create_byte_array(m, bsi);
            til.byte_array = lt_ba_global[bai];
            til.bit_mask = lt_ba_mask[bai];
        }
        let ui = hm_get(lt_users, tid as u64, -1);
        if ui < 0 { continue; }
        for q in lt_cs_ci.len {
            if lt_cs_tid[q] != tid { continue; }
            let ci = lt_cs_ci[q];
            let lowered = lt_lower_type_test_call(m, tid, ci, til);
            if lowered >= 0 {
                rauw(ci, lowered);
                inst_erase_from_parent(ci);
            }
        }
    }
}

// ---------------------------------------------------------------------------------------------
// buildBitSetsFromGlobalVariables

fn lt_next_pow2(a0: u64) -> u64 {
    // NextPowerOf2: the smallest power of two strictly greater than a0 (0 on overflow)
    var a = a0;
    a |= a >> 1; a |= a >> 2; a |= a >> 4; a |= a >> 8; a |= a >> 16; a |= a >> 32;
    return a + 1;
}
fn lt_align_to(x: u64, a: u64) -> u64 { if a <= 1 { x } else { (x + a - 1) / a * a } }

fn lt_bit_sets_from_global_variables(m: i32, tids: const i32[:], gtms: const i32[:]) {
    var inits: i32[>..<] = [];
    var max_align: u64 = 1;
    var cur: u64 = 0;
    var desired_pad: u64 = 0;
    for g in gtms {
        let gv = lt_gtm_go[g];
        let gg = glob_of(gv);
        let vty = globs[gg].vty;
        let al: u64 = if globs[gg].align != 0 { (1 as u64) << ((globs[gg].align - 1) as u64) } else { dl_align(vty, true) as u64 };
        if al > max_align { max_align = al; }
        let off = lt_align_to(cur + desired_pad, al);
        lt_layout_off[g] = off as! i64;
        if off != 0 {
            let padding = off - cur;
            inits.push(c_null(ty_array(T_I8, padding as! i64)));
        }
        inits.push(op(gv, 0));
        let size = dl_alloc_size(vty) as u64;
        cur = off + size;
        desired_pad = lt_next_pow2(size - 1) - size;
        if desired_pad > 32 { desired_pad = lt_align_to(size, 32) - size; }
    }
    // ConstantStruct::getAnon
    let at = ints.len as i32;
    for c in inits { ints.push(vals[c].ty as i32); }
    let sty = ty_struct_run(at, inits.len, false);
    let ninit = c_aggregate(sty, inits);
    let comb = ig_new_gvar(m, sty, true, LK_PRIVATE, ninit, 0, 0);
    module_append_global(comb);
    var la: u8 = 0;
    while ((1 as u64) << (la as u64)) < max_align { la++; }
    globs[glob_of(comb)].align = la + 1;
    lt_lower_type_test_calls(m, tids, comb);
    for i, k in gtms {
        let gv = lt_gtm_go[i];
        let gg = glob_of(gv);
        let ep = ce_gep(sty, comb, [c_int(T_I32, 0), c_int(T_I32, (k * 2) as i64)], GEP_INBOUNDS, -1);
        let ga = lt_new_alias(m, ints[types[sty].a + k * 2], gv_linkage(gv), "", ep);
        ig_set_visibility(ga, globs[gg].vis);
        ig_take_name(ga, gv);
        rauw_with_constants(gv, ga);
        ig_erase_global(gv, false);
    }
}

// ---------------------------------------------------------------------------------------------
// Jump tables (x86)

fn lt_module_flag_int(m: i32, key: const u8[:]) -> bool, u64 {
    for nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.module.flags" { continue; }
        for j in nm.nops {
            let f = md_ops[nm.ops + j];
            if f < 0 || mds[f].nops < 3 { continue; }
            let k = md_op(f, 1);
            if k < 0 || mds[k].kind != MK_STRING || sbytes(mds[k].extra) != key { continue; }
            let v = md_op(f, 2);
            if v >= 0 && mds[v].kind == MK_VALUE && vals[mds[v].extra].kind == VK_CINT { return true, cint_lo(mds[v].extra); }
            return false, 0;
        }
    }
    return false, 0;
}

fn lt_is_x86(m: i32) -> bool {
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    return starts_with(t, "x86_64") || starts_with(t, "i386") || starts_with(t, "i486") || starts_with(t, "i586") ||
        starts_with(t, "i686") || starts_with(t, "x86-");
}
fn lt_entry_size(m: i32) -> u64 {
    let ok, v = lt_module_flag_int(m, "cf-protection-branch");
    return if ok && v != 0 { 16 } else { 8 };
}

// replaceCfiUses
var lt_annotations: i32[>..<];     // the operands of @llvm.global.annotations' initializer
fn lt_replace_cfi_uses(old: i32, nw: i32, canon: bool) {
    var us: i32[>..<] = [];
    var u = first_use(old);
    while u >= 0 { us.push(u); u = use_next(u); }
    var consts: i32[>..<] = [];
    let dso = globs[glob_of(old)].dso_local != 0;
    for x in us {
        let user = use_user(x);
        if vals[user].kind == VK_NOCFI { continue; }
        // LLVM 23's BlockAddress names the block, not the function: it is no user of Old
        if vals[user].kind == VK_BLOCKADDR { continue; }
        // isDirectCall: the callee of a call instruction
        let direct = is_inst(user) && iop(user) == OP_CALL && (x as i64) == (vals[user].ops as i64) + nops(user) - 1;
        if direct && (dso || !canon) { continue; }
        var annot = false;
        for a in lt_annotations { if a == user { annot = true; } }
        if annot { continue; }
        if is_constant(user) && vals[user].kind > VK_GVAR {
            var dup = false;
            for c in consts { if c == user { dup = true; } }
            if !dup { consts.push(user); }
            continue;
        }
        use_set(x, nw);
    }
    for c in consts { const_handle_operand_change(c, old, nw); }
}

fn lt_add_fn_attr(f: i32, a: i32) {
    let g = glob_of(f);
    let s = alist_fn(globs[g].attrs);
    var xs: i32[>..<] = [];
    for j in aset_n(s) { xs.push(aset_attr(s, j)); }
    xs.push(a);
    globs[g].attrs = alist_with_fn(globs[g].attrs, aset_get(xs));
}

// createJumpTable
fn lt_create_jump_table(m: i32, f: i32, gtms: const i32[:], cross_dso: bool) {
    let es = lt_entry_size(m);
    if !cross_dso {
        let k = md_kind_id("elf_section_properties");
        glob_set_md(f, k, md_get(MK_TUPLE, -1, [md_value(c_int(T_I64, 0x6fff4c0e)), md_value(c_int(T_I64, es as! i64))], false));
    }
    let bb = cfi_new_block(f, "entry");
    globs[glob_of(f)].is_decl = 0;
    let dw_ok, dw = lt_module_flag_int(m, "Dwarf Version");
    if dw_ok && dw != 0 && flag_bool("lowertypetests-jump-table-debug-info", true) { ltt_fail("jump table debug info (createJumpTableDebugInfo)"); }
    // createJumpTableEntryAsm
    let endbr = es == 16;
    var asm_text: u8[>..] = [];
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    if endbr { asm_text.append(if starts_with(t, "x86_64") { "endbr64\n" } else { "endbr32\n" }); }
    asm_text.append("jmp ${0:c}@plt\n");
    if endbr { asm_text.append(".balign 16, 0xcc\n"); } else { asm_text.append("int3\nint3\nint3\n"); }
    let at = ints.len as i32;
    ints.push(T_VOID);
    ints.push(ty_ptr(0));
    let afty = ty_func_run(at, 2, false);
    let ia = get_inline_asm(afty, intern(asm_text), intern("s"), true, false, false, false);
    var all_nounwind = true;
    for g in gtms {
        let fn_ = lt_gtm_go[g];
        if !aset_has(alist_fn(globs[glob_of(fn_)].attrs), AK_NoUnwind) { all_nounwind = false; }
        let c = create_inst(OP_CALL, T_VOID, [fn_, ia]);
        insts[inst_of(c)].ty2 = afty;
        block_append_inst(bb, c);
    }
    block_append_inst(bb, create_inst(OP_UNREACHABLE, T_VOID, []));
    // setPreferredAlignment(Align(EntrySize))
    var pa: u8 = 0;
    while ((1 as u64) << (pa as u64)) < es { pa++; }
    globs[glob_of(f)].pref_align = pa + 1;
    lt_add_fn_attr(f, attr_enum(AK_Naked));
    lt_add_fn_attr(f, attr_enum(AK_NoCfCheck));
    if all_nounwind { lt_add_fn_attr(f, attr_enum(AK_NoUnwind)); }
    lt_add_fn_attr(f, attr_enum(AK_NoInline));
}

// maybeReplaceComdat: on COFF a comdat named after the function follows its renaming
fn lt_maybe_replace_comdat(m: i32, f: i32, orig: const u8[:]) {
    let c = globs[glob_of(f)].comdat;
    if c < 0 { return; }
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    let coff = find(t, "windows") >= 0 && find(t, "gnu") < 0 && find(t, "cygnus") < 0 && find(t, "elf") < 0;
    if !coff || sbytes(comdats[c].name) != orig { return; }
    // Module::getOrInsertComdat(F->getName())
    let nm = intern(val_name(f));
    var nc: i32 = -1;
    for x, k in comdats { if x.name == nm && lt_comdat_in_module(m, k as i32) { nc = k as i32; } }
    if nc < 0 {
        nc = comdats.len as i32;
        comdats.push(Comdat { name: nm, kind: comdats[c].kind });
        comdats[nc].kind = 0;   // a new Comdat is SelectionKind::Any
    }
    var lists: i32[3] = [modules[m].first_func, modules[m].first_gvar, modules[m].first_ifunc];
    for l in 3 {
        var go = lists[l];
        while go >= 0 { if globs[glob_of(go)].comdat == c { globs[glob_of(go)].comdat = nc; } go = globs[glob_of(go)].next; }
    }
}
fn lt_comdat_in_module(m: i32, c: i32) -> bool {
    var lists: i32[3] = [modules[m].first_func, modules[m].first_gvar, modules[m].first_ifunc];
    for l in 3 {
        var go = lists[l];
        while go >= 0 { if globs[glob_of(go)].comdat == c { return true; } go = globs[glob_of(go)].next; }
    }
    return false;
}

// buildBitSetsFromFunctionsNative
fn lt_bit_sets_from_functions(m: i32, tids: const i32[:], gtms: const i32[:], cross_dso: bool) {
    if !lt_is_x86(m) { ltt_fail("jump tables of non-x86 targets"); }
    let es = lt_entry_size(m);
    for g, i in gtms { lt_layout_off[g] = ((i as u64) * es) as! i64; }
    let vat = ints.len as i32;
    ints.push(T_VOID);
    let vfty = ty_func_run(vat, 1, false);
    let jtf = ig_new_function(m, vfty, LK_PRIVATE, 0);
    module_append_global(jtf);
    set_name(jtf, ".cfi.jumptable");
    let ety = ty_array(T_I8, es as! i64);
    let jty = ty_array(ety, gtms.len);
    let ipt = lt_ipt();
    lt_lower_type_test_calls(m, tids, jtf);
    for g, i in gtms {
        let f = lt_gtm_go[g];
        let canon = lt_gtm_canon[g];
        let ep = ce_gep(jty, jtf, [c_int(ipt, 0), c_int(ipt, i as i64)], GEP_INBOUNDS, -1);
        if !canon {
            let jta = lt_new_alias(m, ety, LK_INTERNAL, str(val_name(f), ".cfi_jt"), ep);
            lt_append_to_used(m, "llvm.used", [jta]);
        }
        if !canon {
            if gv_linkage(f) == LK_EXTERN_WEAK { ltt_fail("extern_weak members of a jump table (replaceWeakDeclarationWithJumpTablePtr)"); }
            lt_replace_cfi_uses(f, ep, canon);
        } else {
            let fa = lt_new_alias(m, ety, gv_linkage(f), "", ep);
            ig_set_visibility(fa, globs[glob_of(f)].vis);
            ig_take_name(fa, f);
            if vals[fa].name >= 0 && strs[vals[fa].name].len > 0 {
                set_name(f, str(val_name(fa), ".cfi"));
                func_update_iid(f);
                lt_maybe_replace_comdat(m, f, val_name(fa));
            }
            lt_replace_cfi_uses(f, fa, canon);
            if !gv_has_local_linkage(f) { ig_set_visibility(f, 1); }
        }
    }
    lt_create_jump_table(m, jtf, gtms, cross_dso);
}

// ---------------------------------------------------------------------------------------------
// buildBitSetsFromDisjointSet

fn lt_bit_sets_from_disjoint_set(m: i32, tids: const i32[:], gtms: const i32[:], funnels: const i32[:], cross_dso: bool) {
    // TypeMembers: per type id (and per funnel) the indices of its members in gtms (a std::set)
    var tm_at: i32[>..<] = [];
    var tm_n: i32[>..<] = [];
    var tm: i64[>..<] = [];
    for tid in tids {
        var xs: u64[>..<] = [];
        for g, gi in gtms {
            for k in lt_gtm_ntypes[g] { if lt_type_id(lt_types[lt_gtm_types_at[g] + k]) == tid { xs.push(gi as u64); } }
        }
        lt_sort_unique(xs);
        tm_at.push(tm.len as i32);
        tm_n.push(xs.len as i32);
        for x in xs { tm.push(x as! i64); }
    }
    for bf in funnels {
        var xs: u64[>..<] = [];
        for k in lt_bf_ntargets[bf] {
            let t = lt_bf_targets[lt_bf_targets_at[bf] + k];
            for g, gi in gtms { if g == t { xs.push(gi as u64); } }
        }
        lt_sort_unique(xs);
        tm_at.push(tm.len as i32);
        tm_n.push(xs.len as i32);
        for x in xs { tm.push(x as! i64); }
    }
    // stable_sort by size
    var order: i64[>..<] = [];
    for k in tm_n.len { order.push(k); }
    var a: i64 = 1;
    while a < order.len {
        let x = order[a];
        var b = a;
        while b > 0 && tm_n[order[b - 1]] > tm_n[x] { order[b] = order[b - 1]; b--; }
        order[b] = x;
        a++;
    }
    // GlobalLayoutBuilder (fragment 0 is the unused dummy)
    var frag_map: i64[>..<] = [];
    frag_map.resize(gtms.len, 0);
    var frag_at: i64[>..<] = [];    // fragments as runs in frag_items (rebuilt on merge)
    var frag_items: i64[>..<] = [];
    var frags: i64[>..<] = [];      // per fragment: start index in a list of runs; simpler: store each fragment separately
    var fr_start: i64[>..<] = [];
    var fr_len: i64[>..<] = [];
    fr_start.push(0); fr_len.push(0);
    for q in order {
        let st = frag_items.len;
        let fi = fr_start.len;
        for k in tm_n[q] {
            let obj = tm[tm_at[q] + k];
            let old = frag_map[obj];
            if old == 0 {
                frag_items.push(obj);
            } else {
                for j in fr_len[old] { frag_items.push(frag_items[fr_start[old] + j]); }
                fr_len[old] = 0;
            }
        }
        fr_start.push(st);
        fr_len.push(frag_items.len - st);
        for j in fr_len[fi] { frag_map[frag_items[st + j]] = fi; }
    }
    var is_global_set = gtms.len == 0 || vals[lt_gtm_go[gtms[0]]].kind == VK_GVAR;
    var ordered: i32[>..<] = [];
    for f in fr_start.len {
        for j in fr_len[f] {
            let gi = frag_items[fr_start[f] + j];
            let g = gtms[gi];
            if is_global_set != (vals[lt_gtm_go[g]].kind == VK_GVAR) {
                ltt_fatal("Type identifier may not contain both global variables and functions");
            }
            ordered.push(g);
        }
    }
    if is_global_set { lt_bit_sets_from_global_variables(m, tids, ordered[..]); }
    else { lt_bit_sets_from_functions(m, tids, ordered[..], cross_dso); }
}

// ---------------------------------------------------------------------------------------------
// ModuleUtils: appendToUsed / appendToCompilerUsed, collectUsedGlobalVariables

fn lt_append_to_used(m: i32, name: const u8[:], values: const i32[:]) {
    let gv = ig_module_gvar(m, name, false);
    var init: i32[>..<] = [];
    if gv >= 0 && ig_has_init(gv) {
        let ia = ig_init(gv);
        for k in nops(ia) {
            let c = op(ia, k);
            var dup = false;
            for x in init { if x == c { dup = true; } }
            if !dup { init.push(c); }
        }
    }
    if gv >= 0 { ig_erase_global(gv, false); }
    let pt = ty_ptr(0);
    for v in values {
        let c = ce_pointer_bitcast_or_addrspacecast(v, pt);
        var dup = false;
        for x in init { if x == c { dup = true; } }
        if !dup { init.push(c); }
    }
    if init.len == 0 { return; }
    let aty = ty_array(pt, init.len);
    let ng = ig_new_gvar(m, aty, false, LK_APPENDING, c_aggregate(aty, init), 0, 0);
    module_append_global(ng);
    set_name(ng, name);
    globs[glob_of(ng)].section = intern("llvm.metadata");
}

// ScopedSaveAliaseesAndUsed
var lt_saved_used: i32[>..<];
var lt_saved_cused: i32[>..<];
var lt_saved_alias: i32[>..<];
var lt_saved_alias_fn: i32[>..<];
var lt_saved_ifunc: i32[>..<];
var lt_saved_ifunc_fn: i32[>..<];
fn lt_collect_and_erase_used_functions(m: i32, name: const u8[:], out: i32[>..<]&) {
    out.clear();
    let gv = ig_module_gvar(m, name, false);
    if gv < 0 { return; }
    var vec: i32[>..<] = [];
    if ig_has_init(gv) {
        let ia = ig_init(gv);
        for k in nops(ia) { vec.push(strip_pointer_casts(op(ia, k))); }
    }
    ig_erase_global(gv, false);
    var non_fn: i32[>..<] = [];
    for v in vec { if vals[v].kind == VK_FUNC { out.push(v); } else { non_fn.push(v); } }
    lt_append_to_used(m, name, non_fn[..]);
}
fn lt_save_aliasees_and_used(m: i32) {
    lt_collect_and_erase_used_functions(m, "llvm.used", lt_saved_used);
    lt_collect_and_erase_used_functions(m, "llvm.compiler.used", lt_saved_cused);
    lt_saved_alias.clear(); lt_saved_alias_fn.clear(); lt_saved_ifunc.clear(); lt_saved_ifunc_fn.clear();
    var ga = modules[m].first_alias;
    while ga >= 0 {
        let f = strip_pointer_casts(op(ga, 0));
        if vals[f].kind == VK_FUNC { lt_saved_alias.push(ga); lt_saved_alias_fn.push(f); }
        ga = globs[glob_of(ga)].next;
    }
    var gi = modules[m].first_ifunc;
    while gi >= 0 {
        let f = strip_pointer_casts(op(gi, 0));
        if vals[f].kind == VK_FUNC { lt_saved_ifunc.push(gi); lt_saved_ifunc_fn.push(f); }
        gi = globs[glob_of(gi)].next;
    }
}
fn lt_restore_aliasees_and_used(m: i32) {
    lt_append_to_used(m, "llvm.used", lt_saved_used[..]);
    lt_append_to_used(m, "llvm.compiler.used", lt_saved_cused[..]);
    for a, k in lt_saved_alias { set_op(a, 0, lt_saved_alias_fn[k]); }
    for a, k in lt_saved_ifunc { set_op(a, 0, lt_saved_ifunc_fn[k]); }
}

// ---------------------------------------------------------------------------------------------
// lower()

// isJumpTableCanonical
fn lt_is_jump_table_canonical(m: i32, f: i32) -> bool {
    if ig_is_declaration_for_linker(f) { return false; }
    let ok, v = lt_module_flag_int(m, "CFI Canonical Jump Tables");
    if !ok || v != 0 { return true; }
    let s = alist_fn(globs[glob_of(f)].attrs);
    for j in aset_n(s) { let a = aset_attr(s, j); if attrs[a].kind == 0 && sbytes(attrs[a].skey) == "cfi-canonical-jump-table" { return true; } }
    return false;
}

fn lt_add_type_id_use(tid: i32) {
    if hm_has(lt_users, tid as u64) { return; }
    hm_put(lt_users, tid as u64, 1);
    var cur = ec_find_leader(ec_insert(1, tid));
    var r = (hm_get(lt_tid_refs, tid as u64, 0) - 1) as i32;
    while r >= 0 {
        cur = ec_union(cur, ec_find_leader(ec_insert(0, lt_ref_gtm[r])));
        r = lt_ref_next[r];
    }
}

// GetPointerBaseWithConstantOffset (the base only)
recursive fn lt_pointer_base(v: i32) -> i32 {
    let k = vals[v].kind as i64;
    let o = if k == VK_CEXPR { csts[vals[v].sub].op as i64 } else if is_inst(v) { iop(v) } else { -1 };
    if o == OP_GEP {
        let ok, off = gep_accumulate_constant_offset(v);
        if !ok { return v; }
        return lt_pointer_base(op(v, 0));
    }
    if o == OP_BITCAST || o == OP_ADDRSPACECAST { return lt_pointer_base(op(v, 0)); }
    return v;
}

fn ltt_lower(m: i32) -> bool {
    let tt = lto_get_intrinsic_ltt(m, "llvm.type.test");
    let bf = lto_get_intrinsic_ltt(m, "llvm.icall.branch.funnel");
    if (tt < 0 || !has_uses(tt)) && (bf < 0 || !has_uses(bf)) { return false; }
    lt_reset();
    let cross_dso = lto_module_flag_present(m, "Cross-DSO CFI");
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    if starts_with(t, "wasm") { ltt_fail("WebAssembly (buildBitSetsFromFunctionsWASM)"); }
    // FunctionAnnotations: the operands of @llvm.global.annotations' initializer
    lt_annotations.clear();
    let ann = ig_module_gvar(m, "llvm.global.annotations", false);
    if ann >= 0 && ig_has_init(ann) { let ia = ig_init(ann); for k in nops(ia) { lt_annotations.push(op(ia, k)); } }
    let tk = md_kind_id("type");
    // GlobalTypeMembers over M.global_objects(): functions, variables, ifuncs
    var lists: i32[3] = [modules[m].first_func, modules[m].first_gvar, modules[m].first_ifunc];
    for l in 3 {
        var go = lists[l];
        while go >= 0 {
            let g = glob_of(go);
            let next = globs[g].next;
            if vals[go].kind == VK_GVAR && ig_is_declaration_for_linker(go) { go = next; continue; }
            var canon = false;
            if vals[go].kind == VK_FUNC {
                canon = lt_is_jump_table_canonical(m, go);
                if !ia_has_address_taken(go) {
                    if !cross_dso || !canon || gv_has_local_linkage(go) { go = next; continue; }
                }
            }
            let gi = lt_gtm_go.len as i32;
            lt_gtm_go.push(go);
            lt_gtm_canon.push(canon);
            lt_gtm_types_at.push(lt_types.len as i32);
            var nt: i32 = 0;
            for j in globs[g].nmd {
                if md_att[globs[g].md + 2 * j] != tk { continue; }
                lt_types.push(md_att[globs[g].md + 2 * j + 1]);
                nt++;
            }
            lt_gtm_ntypes.push(nt);
            hm_put(lt_gtm_of, go as u64, gi as i64);
            if vals[go].kind == VK_IFUNC && nt > 0 { ltt_fail("!type metadata on an ifunc"); }
            for k in nt {
                let ty = lt_types[lt_gtm_types_at[gi] + k];
                // verifyTypeMDNode
                if mds[ty].nops != 2 { ltt_fatal("All operands of type metadata must have 2 elements"); }
                if globs[g].tls != 0 { ltt_fatal("Bit set element may not be thread-local"); }
                if vals[go].kind == VK_GVAR && globs[g].section >= 0 { ltt_fatal("A member of a type identifier may not have an explicit section"); }
                let om = md_op(ty, 0);
                if om < 0 || mds[om].kind != MK_VALUE || !is_constant(mds[om].extra) { ltt_fatal("Type offset must be a constant"); }
                if vals[mds[om].extra].kind != VK_CINT { ltt_fatal("Type offset must be an integer constant"); }
                let tid = lt_type_id(ty);
                lt_cur_uid++;
                hm_put(lt_tid_uid, tid as u64, lt_cur_uid);
                // Info.RefGlobals.push_back(GTM)
                let r = lt_ref_gtm.len as i32;
                lt_ref_gtm.push(gi);
                lt_ref_next.push(-1);
                let tail = hm_get(lt_tid_ref_tail, tid as u64, -1);
                if tail < 0 { hm_put(lt_tid_refs, tid as u64, (r + 1) as i64); } else { lt_ref_next[tail] = r; }
                hm_put(lt_tid_ref_tail, tid as u64, r as i64);
            }
            go = next;
        }
    }
    if tt >= 0 {
        var u = first_use(tt);
        while u >= 0 {
            let ci = use_user(u);
            u = use_next(u);
            var only_assume = has_uses(ci);
            var w = first_use(ci);
            while w >= 0 {
                let x = use_user(w);
                if !(is_inst(x) && iop(x) == OP_CALL && call_iid(x) == IID_assume) { only_assume = false; break; }
                w = use_next(w);
            }
            if only_assume { continue; }
            let a1 = op(ci, 1);
            if a1 < 0 || vals[a1].kind != VK_MDVAL { ltt_fatal("Second argument of llvm.type.test must be metadata"); }
            let tid = vals[a1].sub;
            lt_add_type_id_use(tid);
            lt_cs_ci.push(ci);
            lt_cs_tid.push(tid);
        }
    }
    if bf >= 0 {
        var u = first_use(bf);
        while u >= 0 {
            let ci = use_user(u);
            u = use_next(u);
            if !starts_with(t, "x86_64") { ltt_fatal("llvm.icall.branch.funnel not supported on this target"); }
            let na = cb_nargs(ci);
            if na % 2 != 1 { ltt_fatal("number of arguments should be odd"); }
            let bi = lt_bf_ci.len as i32;
            lt_bf_ci.push(ci);
            lt_bf_targets_at.push(lt_bf_targets.len as i32);
            var cur: i32 = -1;
            var i: i64 = 1;
            while i < na {
                let base = lt_pointer_base(op(ci, i));
                let bk = vals[base].kind as i64;
                if !(bk == VK_FUNC || bk == VK_GVAR || bk == VK_IFUNC) { ltt_fatal("Expected branch funnel operand to be global value"); }
                let gi = hm_get(lt_gtm_of, base as u64, -1);
                if gi < 0 { ltt_fail("a branch funnel target without type metadata (a null GlobalTypeMember)"); }
                lt_bf_targets.push(gi as i32);
                let ns = ec_find_leader(ec_insert(0, gi as i32));
                if i == 1 { cur = ns; } else { cur = ec_union(cur, ns); }
                i += 2;
            }
            lt_bf_ntargets.push((lt_bf_targets.len as i32) - lt_bf_targets_at[bi]);
            lt_cur_uid++;
            lt_bf_uid.push(lt_cur_uid);
            ec_union(cur, ec_find_leader(ec_insert(2, bi)));
        }
    }
    if lt_ec.len == 0 { return false; }
    lt_layout_off.clear();
    lt_layout_off.resize(lt_gtm_go.len, -1);
    lt_save_aliasees_and_used(m);
    for c in lt_ec.len {
        if !lt_ec[c].is_leader { continue; }
        var tids: i32[>..<] = [];
        var gtms: i32[>..<] = [];
        var funnels: i32[>..<] = [];
        var x = c as i32;
        while x >= 0 {
            let n = lt_ec[x];
            if n.kind == 1 { tids.push(n.id); } else if n.kind == 0 { gtms.push(n.id); } else { funnels.push(n.id); }
            x = n.next;
        }
        // sort type ids by TypeIdInfo UniqueId, funnels by UniqueId
        var a: i64 = 1;
        while a < tids.len {
            let v = tids[a];
            var b = a;
            while b > 0 && hm_get(lt_tid_uid, tids[b - 1] as u64, 0) > hm_get(lt_tid_uid, v as u64, 0) { tids[b] = tids[b - 1]; b--; }
            tids[b] = v;
            a++;
        }
        a = 1;
        while a < funnels.len {
            let v = funnels[a];
            var b = a;
            while b > 0 && lt_bf_uid[funnels[b - 1]] > lt_bf_uid[v] { funnels[b] = funnels[b - 1]; b--; }
            funnels[b] = v;
            a++;
        }
        lt_bit_sets_from_disjoint_set(m, tids[..], gtms[..], funnels[..], cross_dso);
    }
    lt_restore_aliasees_and_used(m);
    lt_allocate_byte_arrays(m);
    return true;
}

fn lto_get_intrinsic_ltt(m: i32, name: const u8[:]) -> i32 {
    let f = symtab_lookup(modules[m].symtab, intern(name));
    if f < 0 || vals[f].kind != VK_FUNC { return -1; }
    return f;
}
