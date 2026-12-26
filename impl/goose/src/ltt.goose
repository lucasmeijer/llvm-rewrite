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
import summary_yaml;
import psi;
import dinfo;
import mem2reg;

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

// ExportSummary / ImportSummary (summary_yaml's index), TypeIdUserInfo::IsExported, GlobalTypeMember::IsExported,
// ExportedFunctions (a MapVector: name -> (CfiFunctionLinkage, the !cfi.functions node)), ByteArrayInfo::MaskPtr
var lt_export: bool = false;
var lt_import: bool = false;
var lt_tid_exported: HMap;
var lt_gtm_exported: bool[>..<];
var lt_ef_name: i32[>..<];
var lt_ef_linkage: u64[>..<];
var lt_ef_md: i32[>..<];
var lt_ef_live: bool[>..<];        // false once erased
var lt_ba_maskptr: i64[>..<];      // the TypeIdMap entry whose TTRes.BitMask gets the mask, or -1
var lt_tid_order: i32[>..<];       // TypeIdInfo's type ids, first seen first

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
    hm_clear(lt_tid_exported); lt_gtm_exported.clear(); lt_tid_order.clear();
    lt_ef_name.clear(); lt_ef_linkage.clear(); lt_ef_md.clear(); lt_ef_live.clear(); lt_ba_maskptr.clear();
}
// ExportedFunctions.find(Name)
fn lt_ef_find(name: const u8[:]) -> i64 {
    let id = intern(name);
    for x, k in lt_ef_name { if x == id && lt_ef_live[k] { return k; } }
    return -1;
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
    lt_ba_maskptr.push(-1);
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
        if lt_ba_maskptr[i] >= 0 { st_bitmask[lt_ba_maskptr[i]] = mask as u64; }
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
    if flag_bool("lowertypetests-avoid-reuse", true) && !lt_import {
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
// Summaries: exportTypeId, importTypeId, importTypeTest, importFunction

// shouldExportConstantsAsAbsoluteSymbols: x86 with ELF objects
fn lt_export_constants_as_absolute_symbols(m: i32) -> bool {
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    let e = find(t, "-");
    let arch = if e < 0 { t } else { t[..e] };
    let x86 = arch == "x86_64" || arch == "amd64" || arch == "x86_64h" || arch == "i386" || arch == "i486" || arch == "i586" || arch == "i686" || arch == "i786" || arch == "i886" || arch == "i986";
    if !x86 { return false; }
    if ends_with(t, "-elf") { return true; }
    if find(t, "apple") >= 0 || find(t, "darwin") >= 0 || find(t, "macos") >= 0 || find(t, "ios") >= 0 { return false; }
    if find(t, "windows") >= 0 || find(t, "win32") >= 0 || find(t, "mingw") >= 0 || find(t, "cygwin") >= 0 || find(t, "uefi") >= 0 { return false; }
    return true;
}
fn lt_export_global(m: i32, tid: const u8[:], name: const u8[:], c: i32) {
    let ga = lt_new_alias(m, T_I8, LK_EXTERNAL, str("__typeid_", tid, "_", name), c);
    ig_set_visibility(ga, 1);
}
// exportTypeId: the TypeIdMap entry when the bit mask is still to be stored (MaskPtr), else -1
fn lt_export_type_id(m: i32, tid: const u8[:], til: Til) -> i64 {
    let t = sy_get_or_insert_type_id(tid);
    st_kind[t] = til.kind as u8;
    let abs = lt_export_constants_as_absolute_symbols(m);
    if til.kind != TTR_UNSAT { lt_export_global(m, tid, "global_addr", til.offseted_global); }
    if til.kind == TTR_BYTE_ARRAY || til.kind == TTR_INLINE || til.kind == TTR_ALL_ONES {
        if abs { lt_export_global(m, tid, "align", ce_cast(OP_INTTOPTR, til.align_log2, ty_ptr(0))); } else { st_align[t] = cint_lo(til.align_log2); }
        if abs { lt_export_global(m, tid, "size_m1", ce_cast(OP_INTTOPTR, til.size_m1, ty_ptr(0))); } else { st_sizem1[t] = cint_lo(til.size_m1); }
        let bit_size = cint_lo(til.size_m1) + 1;
        if til.kind == TTR_INLINE { st_smbw[t] = if bit_size <= 32 { 5 } else { 6 }; }
        else { st_smbw[t] = if bit_size <= 128 { 7 } else { 32 }; }
    }
    if til.kind == TTR_BYTE_ARRAY {
        lt_export_global(m, tid, "byte_array", til.byte_array);
        if abs { lt_export_global(m, tid, "bit_mask", til.bit_mask); } else { return t; }
    }
    if til.kind == TTR_INLINE {
        if abs { lt_export_global(m, tid, "inline_bits", ce_cast(OP_INTTOPTR, til.inline_bits, ty_ptr(0))); } else { st_inline[t] = cint_lo(til.inline_bits); }
    }
    return -1;
}
// ImportGlobal: M.getOrInsertGlobal("__typeid_<tid>_<name>", [0 x i8]), hidden
fn lt_import_global(m: i32, tid: const u8[:], name: const u8[:]) -> i32 {
    let nm = str("__typeid_", tid, "_", name);
    var gv = symtab_lookup(modules[m].symtab, intern(nm));
    if gv < 0 {
        gv = ig_new_gvar(m, ty_array(T_I8, 0), false, LK_EXTERNAL, -1, 0, 0);
        module_append_global(gv);
        set_name(gv, nm);
    } else if vals[gv].kind != VK_GVAR {
        ltt_fail("importing a type id global whose name is taken by a function or alias");
    }
    ig_set_visibility(gv, 1);
    return gv;
}
// ImportConstant
fn lt_import_constant(m: i32, tid: const u8[:], name: const u8[:], cnst: u64, abs_width: u64, ty: i32) -> i32 {
    let ipt = lt_ipt();
    if !lt_export_constants_as_absolute_symbols(m) {
        if ty_kind(ty) == TK_INT { return lt_c_u64(ty, cnst); }
        return ce_cast(OP_INTTOPTR, lt_c_u64(T_I64, cnst), ty);
    }
    let gv = lt_import_global(m, tid, name);
    var c = gv;
    if ty_kind(ty) == TK_INT { c = ce_cast(OP_PTRTOINT, gv, ty); }
    if ig_get_md(gv, MDK_ABSOLUTE_SYMBOL) >= 0 { return c; }
    var mn: u64 = 0;
    var mx: u64 = 0;
    let pw = ty_bits(ipt) as u64;
    if abs_width == pw {
        let ones = if pw >= 64 { 0xFFFFFFFFFFFFFFFF } else { ((1 as u64) << pw) - 1 };
        mn = ones; mx = ones;
    } else {
        mx = (1 as u64) << abs_width;
    }
    glob_set_md(gv, MDK_ABSOLUTE_SYMBOL, md_get(MK_TUPLE, -1, [md_value(lt_c_u64(ipt, mn)), md_value(lt_c_u64(ipt, mx))], false));
    return c;
}
fn lt_c_u64(t: i32, v: u64) -> i32 {
    let w = ty_bits(t);
    let x = if w >= 64 { v } else { v & (((1 as u64) << (w as u64)) - 1) };
    return c_int(t, x as! i64);
}
// importTypeId
fn lt_import_type_id(m: i32, tid: const u8[:]) -> Til {
    var til = Til { kind: TTR_UNSAT, offseted_global: -1, align_log2: -1, size_m1: -1, byte_array: -1, bit_mask: -1, inline_bits: -1 };
    let t = sy_type_id_summary(tid);
    if t < 0 { return til; }
    til.kind = st_kind[t] as i64;
    let ipt = lt_ipt();
    if til.kind != TTR_UNSAT {
        let gv = lt_import_global(m, tid, "global_addr");
        globs[glob_of(gv)].code_model = 2;    // CodeModel::Small
        til.offseted_global = gv;
    }
    if til.kind == TTR_BYTE_ARRAY || til.kind == TTR_INLINE || til.kind == TTR_ALL_ONES {
        til.align_log2 = lt_import_constant(m, tid, "align", st_align[t], 8, ipt);
        til.size_m1 = lt_import_constant(m, tid, "size_m1", st_sizem1[t], st_smbw[t], ipt);
    }
    if til.kind == TTR_BYTE_ARRAY {
        til.byte_array = lt_import_global(m, tid, "byte_array");
        til.bit_mask = lt_import_constant(m, tid, "bit_mask", st_bitmask[t], 8, ty_ptr(0));
    }
    if til.kind == TTR_INLINE {
        til.inline_bits = lt_import_constant(m, tid, "inline_bits", st_inline[t], (1 as u64) << st_smbw[t], if st_smbw[t] <= 5 { T_I32 } else { T_I64 });
    }
    return til;
}
// importTypeTest
fn lt_import_type_test(m: i32, ci: i32) {
    let a1 = op(ci, 1);
    if a1 < 0 || vals[a1].kind != VK_MDVAL { ltt_fatal("Second argument of llvm.type.test must be metadata"); }
    let tid = vals[a1].sub;
    if tid < 0 || mds[tid].kind != MK_STRING { return; }
    let til = lt_import_type_id(m, sbytes(mds[tid].extra));
    let lowered = lt_lower_type_test_call(m, tid, ci, til);
    if lowered >= 0 {
        rauw(ci, lowered);
        inst_erase_from_parent(ci);
    }
}
// Function::Create(F's type, ExternalLinkage, Name, &M)
fn lt_new_function_like(m: i32, f: i32, name: const u8[:]) -> i32 {
    let nf = ig_new_function(m, globs[glob_of(f)].vty, LK_EXTERNAL, 0);
    module_append_global(nf);
    if name.len > 0 { set_name(nf, name); }
    func_update_iid(nf);
    return nf;
}
// replaceDirectCalls: Old->replaceUsesWithIf(New, isDirectCall)
fn lt_replace_direct_calls(old: i32, nw: i32) {
    var us: i32[>..<] = [];
    var u = first_use(old);
    while u >= 0 { us.push(u); u = use_next(u); }
    for x in us {
        let user = use_user(x);
        if is_inst(user) && iop(user) == OP_CALL && (x as i64) == (vals[user].ops as i64) + nops(user) - 1 { use_set(x, nw); }
    }
}
// importFunction
fn lt_import_function(m: i32, f: i32, canon: bool) {
    let g = glob_of(f);
    var vis = globs[g].vis;
    var name: u8[>..] = [];
    name.append(val_name(f));
    if ig_is_declaration_for_linker(f) && canon {
        if globs[g].dso_local != 0 {
            let rf = lt_new_function_like(m, f, str(name, ".cfi"));
            ig_set_visibility(rf, 1);
            lt_replace_direct_calls(f, rf);
        }
        return;
    }
    var fdecl: i32 = -1;
    if !canon {
        fdecl = lt_new_function_like(m, f, str(name, ".cfi_jt"));
        ig_set_visibility(fdecl, 1);
    } else {
        set_name(f, str(name, ".cfi"));
        func_update_iid(f);
        lt_maybe_replace_comdat(m, f, name);
        fdecl = lt_new_function_like(m, f, name);
        ig_set_visibility(fdecl, vis);
        vis = 1;
        var us: i32[>..<] = [];
        var u = first_use(f);
        while u >= 0 { us.push(use_user(u)); u = use_next(u); }
        for a in us {
            if vals[a].kind != VK_ALIAS { continue; }
            let an = str(val_name(a), ".cfi");
            let ad = lt_new_function_like(m, f, "");
            ig_take_name(ad, a);
            func_update_iid(ad);
            rauw_with_constants(a, ad);
            set_name(a, an);
        }
    }
    if gv_linkage(f) == LK_EXTERN_WEAK { lt_replace_weak_declaration_with_jump_table_ptr(m, f, fdecl, canon); }
    else { lt_replace_cfi_uses(f, fdecl, canon); }
    ig_set_visibility(f, vis);
}

// The import phase of lower()
fn lt_lower_import(m: i32, tt: i32, bf: i32) -> bool {
    if tt >= 0 {
        var us: i32[>..<] = [];
        var u = first_use(tt);
        while u >= 0 { us.push(use_user(u)); u = use_next(u); }
        for ci in us { lt_import_type_test(m, ci); }
    }
    if bf >= 0 && has_uses(bf) { ltt_fatal("unexpected call to llvm.icall.branch.funnel during import phase"); }
    var defs: i32[>..<] = [];
    var decls: i32[>..<] = [];
    var f = modules[m].first_func;
    while f >= 0 {
        if !gv_has_local_linkage(f) {
            if sy_cfi_contains(false, val_name(f)) { defs.push(f); }
            else if sy_cfi_contains(true, val_name(f)) { decls.push(f); }
        }
        f = globs[glob_of(f)].next;
    }
    lt_save_aliasees_and_used(m);
    for x in defs { lt_import_function(m, x, true); }
    for x in decls { lt_import_function(m, x, false); }
    lt_restore_aliasees_and_used(m);
    return true;
}

// GlobalValue::getGUID: the !guid attachment, else the GUID of the global identifier
fn lt_guid_of(v: i32) -> u64 {
    let gm = ig_get_md(v, MDK_GUID);
    if gm >= 0 { return cint_lo(mds[md_op(gm, 0)].extra); }
    var id: u8[>..] = [];
    ig_global_identifier(v, id);
    return md5_hash_u64(id);
}

fn lt_md_int(n: i32, k: i64) -> u64 { cint_lo(mds[md_op(n, k)].extra) }
fn lt_named_md(m: i32, name: const u8[:]) -> i64 {
    for x, k in named_mds { if x.module == m && sbytes(x.name) == name { return k; } }
    return -1;
}

// The export phase before the GlobalTypeMembers: !cfi.functions -> ExportedFunctions, then !aliases
var lt_alias_fn: i32[>..<];        // AliasesToCreate: the alias function ...
var lt_alias_target: i32[>..<];    // ... and the target name
fn lt_export_cfi_functions(m: i32, cross_dso: bool) {
    lt_alias_fn.clear(); lt_alias_target.clear();
    let cf = lt_named_md(m, "cfi.functions");
    if cf >= 0 {
        // AddressTaken: the refs of live summaries (and the aliasees of aliases among them)
        var taken = hm_new();
        for s in ss_gv.len {
            if !ss_live[s] { continue; }
            for r in sy_refs(s as i64) {
                hm_put(taken, r, 1);
                let ri = sy_gv_index(r);
                if ri < 0 { continue; }
                for g, rs in ss_gv { if g as i64 == ri && ss_alias[rs] { hm_put(taken, ss_aliasee[rs], 1); } }
            }
        }
        let nm = named_mds[cf];
        for j in nm.nops {
            let fm = md_ops[nm.ops + j];
            let fname = sbytes(mds[md_op(fm, 0)].extra);
            let linkage = lt_md_int(fm, 1);
            let guid = lt_md_int(fm, 2);
            if !sy_guid_live(guid) { continue; }
            // IsAddressTaken
            var at = hm_has(taken, guid);
            let vi = sy_gv_index(guid);
            if !at && vi >= 0 {
                for g, x in ss_gv { if g as i64 == vi && ss_alias[x] && hm_has(taken, ss_aliasee[x]) { at = true; } }
            }
            if !at {
                if !cross_dso || linkage != 0 { continue; }
                var exported = false;
                if vi >= 0 {
                    for g, x in ss_gv {
                        if g as i64 == vi && ss_live[x] && ss_linkage[x] != LK_INTERNAL as u64 && ss_linkage[x] != LK_PRIVATE as u64 { exported = true; }
                    }
                }
                if !exported { continue; }
            }
            let k = lt_ef_find(fname);
            if k < 0 {
                lt_ef_name.push(intern(fname)); lt_ef_linkage.push(linkage); lt_ef_md.push(fm); lt_ef_live.push(true);
            } else if lt_ef_linkage[k] != 0 {
                lt_ef_linkage[k] = linkage;
                lt_ef_md[k] = fm;
            }
        }
        for k in lt_ef_name.len {
            if !lt_ef_live[k] { continue; }
            let fname = sbytes(lt_ef_name[k]);
            let linkage = lt_ef_linkage[k];
            let fm = lt_ef_md[k];
            var f = ig_module_function(m, fname);
            if f >= 0 && gv_has_local_linkage(f) {
                set_name(f, str(fname, ".1"));
                func_update_iid(f);
                f = -1;
            }
            if f < 0 {
                let vat = ints.len as i32;
                ints.push(T_VOID);
                let vfty = ty_func_run(vat, 1, false);
                f = ig_new_function(m, vfty, LK_EXTERNAL, 0);
                module_append_global(f);
                set_name(f, fname);
                func_update_iid(f);
                glob_set_md(f, MDK_GUID, md_get(MK_TUPLE, -1, [md_op(fm, 2)], false));
            }
            if gv_linkage(f) == LK_AVAILABLE_EXTERNALLY {
                let og = ig_get_md(f, MDK_GUID);
                ig_set_linkage(f, LK_EXTERNAL);
                ig_delete_body(f);
                globs[glob_of(f)].comdat = -1;
                globs[glob_of(f)].nmd = 0;
                if og >= 0 { glob_set_md(f, MDK_GUID, og); }
            }
            if linkage == 0 && gv_linkage(f) == LK_EXTERN_WEAK { ig_set_linkage(f, LK_EXTERNAL); }
            if ig_is_declaration(f) {
                if linkage == 2 { ig_set_linkage(f, LK_EXTERN_WEAK); }
                lt_glob_erase_md(f, MDK_TYPE);
                for q in 3..(mds[fm].nops as i64) { glob_add_md(f, MDK_TYPE, md_op(fm, q)); }
            }
        }
    }
    let am = lt_named_md(m, "aliases");
    if am >= 0 {
        let nm = named_mds[am];
        for j in nm.nops {
            let amd = md_ops[nm.ops + j];
            var als: i32[>..<] = [];
            for q in mds[amd].nops as i64 {
                let x = md_op(amd, q);
                if x < 0 || mds[x].kind != MK_STRING { continue; }
                let an = sbytes(mds[x].extra);
                if lt_ef_find(an) < 0 { continue; }
                let af = ig_module_function(m, an);
                if af >= 0 { als.push(af); }
            }
            if als.len == 0 { continue; }
            for q in 1..als.len {
                let k = lt_ef_find(val_name(als[q]));
                if k >= 0 { lt_ef_live[k] = false; }
                lt_alias_fn.push(als[q]);
                lt_alias_target.push(intern(val_name(als[0])));
            }
        }
    }
}
fn lt_glob_erase_md(v: i32, kind: i32) {
    let g = glob_of(v);
    let at = globs[g].md;
    let n = globs[g].nmd;
    let nat = md_att.len as i32;
    var cnt: i32 = 0;
    for k in n {
        if md_att[at + 2 * k] == kind { continue; }
        md_att.push(md_att[at + 2 * k]);
        md_att.push(md_att[at + 2 * k + 1]);
        cnt++;
    }
    globs[g].md = nat;
    globs[g].nmd = cnt;
}

// ---------------------------------------------------------------------------------------------
// replaceWeakDeclarationWithJumpTablePtr (with moveInitializerToModuleConstructor, appendToGlobalCtors from
// llvm/lib/Transforms/Utils/ModuleUtils.cpp and convertUsersOfConstantsToInstructions from
// llvm/lib/IR/ReplaceConstant.cpp)

var lt_weak_init_fn: i32 = -1;     // WeakInitializerFn

// appendToGlobalCtors(M, F, Priority, nullptr)
fn lt_append_to_global_ctors(m: i32, f: i32, prio: i64) {
    var cur: i32[>..<] = [];
    var elt: i32 = -1;
    let old = ig_module_gvar(m, "llvm.global_ctors", true);
    let pt = ty_ptr(0);
    if old >= 0 {
        elt = ty_elem(globs[glob_of(old)].vty);
        if ig_has_init(old) { let ia = ig_init(old); for k in nops(ia) { cur.push(op(ia, k)); } }
        ig_erase_global(old, false);
    } else {
        let at = ints.len as i32;
        ints.push(T_I32); ints.push(ty_ptr(ig_addrspace(f))); ints.push(pt);
        elt = ty_struct_run(at, 3, false);
    }
    var cs: i32[>..<] = [c_int(T_I32, prio), f, c_null(pt)];
    cs.resize(types[elt].cnt, -1);
    cur.push(c_aggregate(elt, cs));
    let aty = ty_array(elt, cur.len);
    let init = c_aggregate(aty, cur);
    let gv = ig_new_gvar(m, aty, false, LK_APPENDING, init, 0, 0);
    module_append_global(gv);
    set_name(gv, "llvm.global_ctors");
}

// moveInitializerToModuleConstructor
fn lt_move_initializer_to_module_constructor(m: i32, gv: i32) {
    if lt_weak_init_fn < 0 {
        let vat = ints.len as i32;
        ints.push(T_VOID);
        let vfty = ty_func_run(vat, 1, false);
        let wf = ig_new_function(m, vfty, LK_INTERNAL, 0);
        module_append_global(wf);
        set_name(wf, "__cfi_global_var_init");
        func_update_iid(wf);
        let bb = cfi_new_block(wf, "entry");
        globs[glob_of(wf)].is_decl = 0;
        block_append_inst(bb, create_inst(OP_RET, T_VOID, []));
        let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
        let macho = find(t, "apple") >= 0 || find(t, "darwin") >= 0 || find(t, "macos") >= 0;
        globs[glob_of(wf)].section = intern(if macho { "__TEXT,__StaticInit,regular,pure_instructions" } else { ".text.startup" });
        lt_append_to_global_ctors(m, wf, 0);
        lt_weak_init_fn = wf;
    }
    irb_set_before(block_terminator(func_entry(lt_weak_init_fn)));
    let g = glob_of(gv);
    globs[g].is_const = 0;
    let init = ig_init(gv);
    let al: i64 = if globs[g].align != 0 { (1 as i64) << ((globs[g].align - 1) as i64) } else { dl_align(vals[init].ty as i32, true) };
    irb_store(init, gv, al, false);
    ig_set_initializer(gv, c_null(globs[g].vty));
}

// findGlobalVariableUsersOf (a SetVector, in use-list order of the walk)
recursive fn lt_find_global_variable_users_of(c: i32, out: i32[>..<]&) {
    var u = first_use(c);
    while u >= 0 {
        let us = use_user(u);
        u = use_next(u);
        if vals[us].kind == VK_GVAR {
            var dup = false;
            for x in out { if x == us { dup = true; } }
            if !dup { out.push(us); }
        } else if is_constant(us) {
            lt_find_global_variable_users_of(us, out);
        }
    }
}

// ConstantExpr::getAsInstruction (unattached)
fn lt_ce_as_instruction(c: i32) -> i32 {
    let x = csts[vals[c].sub];
    let o = x.op as i64;
    var opsv: i32[>..<] = [];
    for k in nops(c) { opsv.push(op(c, k)); }
    if o == OP_GEP {
        let iv = create_inst(OP_GEP, vals[c].ty as i32, opsv);
        insts[inst_of(iv)].ty2 = x.ty2;
        insts[inst_of(iv)].flags = x.flags;
        return iv;
    }
    if o == OP_TRUNC || o == OP_PTRTOINT || o == OP_PTRTOADDR || o == OP_INTTOPTR || o == OP_BITCAST || o == OP_ADDRSPACECAST {
        return create_inst(o, vals[c].ty as i32, opsv);
    }
    if o == OP_ADD || o == OP_SUB || o == OP_XOR {
        let iv = create_inst(o, vals[c].ty as i32, opsv);
        insts[inst_of(iv)].flags = x.flags;
        return iv;
    }
    ltt_fail(str("expanding a constant expression with opcode ", o, " (getAsInstruction)"));
    return -1;
}
fn lt_is_expandable_user(v: i32) -> bool { let k = vals[v].kind; k == VK_CEXPR || k == VK_CARRAY || k == VK_CSTRUCT || k == VK_CVECTOR }
// BasicBlock::getFirstInsertionPt
fn lt_first_insertion_pt(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 {
        let o = iop(i);
        if o != OP_PHI && o != OP_LANDINGPAD && o != OP_CLEANUPPAD && o != OP_CATCHPAD && o != OP_CATCHSWITCH { return i; }
        i = inst_next(i);
    }
    return -1;
}
// expandUser: the instructions computing C, inserted before `at` (into lt_new_insts)
var lt_new_insts: i32[>..<];
fn lt_expand_user(at: i32, c: i32) {
    lt_new_insts.clear();
    let k = vals[c].kind;
    if k == VK_CEXPR {
        let iv = lt_ce_as_instruction(c);
        inst_insert_before(iv, at);
        lt_new_insts.push(iv);
        return;
    }
    var v = c_poison(vals[c].ty as i32);
    for q in nops(c) {
        var iv: i32 = -1;
        if k == VK_CVECTOR {
            iv = create_inst(OP_INSERTELEMENT, vals[c].ty as i32, [v, op(c, q), c_int(T_I32, q)]);
        } else {
            iv = create_inst(OP_INSERTVALUE, vals[c].ty as i32, [v, op(c, q)]);
            let ia = ints.len as i32;
            ints.push(q as i32);
            insts[inst_of(iv)].aux = ia;
            insts[inst_of(iv)].naux = 1;
        }
        inst_insert_before(iv, at);
        lt_new_insts.push(iv);
        v = iv;
    }
}
// convertUsersOfConstantsToInstructions({C}) with RemoveDeadConstants
fn lt_convert_users_of_constants_to_instructions(c: i32) {
    var stack: i32[>..<] = [];
    var u = first_use(c);
    while u >= 0 { let us = use_user(u); if lt_is_expandable_user(us) { stack.push(us); } u = use_next(u); }
    var exp: i32[>..<] = [];       // ExpandableUsers (SetVector)
    var in_exp = hm_new();
    while stack.len > 0 {
        let x = stack[stack.len - 1];
        stack.pop();
        if hm_has(in_exp, x as u64) { continue; }
        hm_put(in_exp, x as u64, 1);
        exp.push(x);
        var w = first_use(x);
        while w >= 0 { let us = use_user(w); if lt_is_expandable_user(us) { stack.push(us); } w = use_next(w); }
    }
    var wl: i32[>..<] = [];        // InstructionWorklist (SetVector)
    var in_wl = hm_new();
    for x in exp {
        var w = first_use(x);
        while w >= 0 {
            let us = use_user(w);
            if is_inst(us) && !hm_has(in_wl, us as u64) { hm_put(in_wl, us as u64, 1); wl.push(us); }
            w = use_next(w);
        }
    }
    // ConstantToInstructionMap: (constant, block) -> instructions
    var map_key_c: i32[>..<] = [];
    var map_key_b: i32[>..<] = [];
    var map_at: i32[>..<] = [];
    var map_n: i32[>..<] = [];
    var map_insts: i32[>..<] = [];
    while wl.len > 0 {
        let i = wl[wl.len - 1];
        wl.pop();
        hm_del(in_wl, i as u64);
        let dl = inst_get_md(i, 0);
        for k in nops(i) {
            let oc = op(i, k);
            var at = i;
            if iop(i) == OP_PHI { at = lt_first_insertion_pt(phi_block(i, k)); }
            if oc < 0 || !is_constant(oc) || !hm_has(in_exp, oc as u64) { continue; }
            let bb = inst_parent(at);
            var mi: i64 = -1;
            for x, q in map_key_c { if x == oc && map_key_b[q] == bb { mi = q; } }
            var need = mi < 0;
            if mi >= 0 { need = comes_before(at, map_insts[map_at[mi]]); }
            if need {
                lt_expand_user(at, oc);
                if mi < 0 { map_key_c.push(oc); map_key_b.push(bb); map_at.push(0); map_n.push(0); mi = map_key_c.len - 1; }
                map_at[mi] = map_insts.len as i32;
                map_n[mi] = lt_new_insts.len as i32;
                for x in lt_new_insts { map_insts.push(x); }
            }
            let a = map_at[mi] as i64;
            let n = map_n[mi] as i64;
            for q in n {
                let ni = map_insts[a + q];
                if dl >= 0 { inst_set_md(ni, 0, dl); } else { inst_set_md(ni, 0, -1); }
                if !hm_has(in_wl, ni as u64) { hm_put(in_wl, ni as u64, 1); wl.push(ni); }
            }
            set_op(i, k, map_insts[a + n - 1]);
        }
    }
    ig_remove_dead_constant_users(c);
}

fn lt_replace_weak_declaration_with_jump_table_ptr(m: i32, f: i32, jt: i32, canon: bool) {
    var gvs: i32[>..<] = [];
    lt_find_global_variable_users_of(f, gvs);
    let ann = ig_module_gvar(m, "llvm.global.annotations", false);
    for gv in gvs {
        if gv == ann { continue; }
        lt_move_initializer_to_module_constructor(m, gv);
    }
    // a placeholder: F cannot be replaced by an expression that uses F
    let ph = ig_new_function(m, globs[glob_of(f)].vty, LK_EXTERN_WEAK, ig_addrspace(f));
    module_append_global(ph);
    lt_replace_cfi_uses(f, ph, canon);
    lt_convert_users_of_constants_to_instructions(ph);
    let null_f = c_null(vals[f].ty as i32);
    while first_use(ph) >= 0 {
        let u = first_use(ph);
        var at = use_user(u);
        if !is_inst(at) { ltt_fail("a non-instruction user left after convertUsersOfConstantsToInstructions"); }
        let pn = if iop(at) == OP_PHI { at } else { -1 };
        let k = (u - vals[at].ops) as i64;
        if pn >= 0 { at = block_terminator(phi_block(pn, k)); }
        irb_set_before(at);
        let cmp = lt_icmp(P_NE, f, null_f);
        var sel: i32 = -1;
        if is_constant(cmp) {
            sel = if vals[cmp].kind == VK_CINT && cint_lo(cmp) != 0 { jt } else { null_f };
        } else {
            sel = create_inst(OP_SELECT, vals[jt].ty as i32, [cmp, jt, null_f]);
            irb_insert(sel, "", false);
            // setExplicitlyUnknownBranchWeightsIfProfiled
            let has_ec, ec = fn_entry_count(inst_func(sel));
            if has_ec && ec > 0 {
                inst_set_md(sel, MDK_PROF, md_get(MK_TUPLE, -1, [md_string("unknown"), md_string("lowertypetests")], false));
            }
        }
        if pn >= 0 {
            // setIncomingValueForBlock: every entry of the block
            let b = inst_parent(at);
            for q in phi_nincoming(pn) { if phi_block(pn, q) == b { set_op(pn, q, sel); } }
        } else {
            use_set(u, sel);
        }
    }
    ig_erase_global(ph, false);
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
            if hm_has(lt_tid_exported, tid as u64) { lt_ba_maskptr[bai] = lt_export_type_id(m, sbytes(mds[tid].extra), til); }
        } 
        if til.kind != TTR_BYTE_ARRAY && hm_has(lt_tid_exported, tid as u64) { lt_export_type_id(m, sbytes(mds[tid].extra), til); }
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
    var locs: i32[>..<] = [];
    if dw_ok && dw != 0 && flag_bool("lowertypetests-jump-table-debug-info", true) { lt_create_jump_table_debug_info(m, f, gtms, locs); }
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
    var cur_loc: i32 = -1;
    for g, q in gtms {
        let fn_ = lt_gtm_go[g];
        if !aset_has(alist_fn(globs[glob_of(fn_)].attrs), AK_NoUnwind) { all_nounwind = false; }
        let c = create_inst(OP_CALL, T_VOID, [fn_, ia]);
        insts[inst_of(c)].ty2 = afty;
        block_append_inst(bb, c);
        if locs.len > 0 { cur_loc = locs[q]; }
        if cur_loc >= 0 { inst_set_md(c, 0, cur_loc); }
    }
    let ur = create_inst(OP_UNREACHABLE, T_VOID, []);
    block_append_inst(bb, ur);
    if cur_loc >= 0 { inst_set_md(ur, 0, cur_loc); }
    // setPreferredAlignment(Align(EntrySize))
    var pa: u8 = 0;
    while ((1 as u64) << (pa as u64)) < es { pa++; }
    globs[glob_of(f)].pref_align = pa + 1;
    lt_add_fn_attr(f, attr_enum(AK_Naked));
    lt_add_fn_attr(f, attr_enum(AK_NoCfCheck));
    if all_nounwind { lt_add_fn_attr(f, attr_enum(AK_NoUnwind)); }
    lt_add_fn_attr(f, attr_enum(AK_NoInline));
}

// A DI node of the given kind with the named fields set (as the parser builds it)
fn lt_di_node(kind: i64, names: const u8[:][:], slots: const i32[:], distinct: bool) -> i32 {
    di_init();
    var opsv: i32[>..<] = [];
    opsv.resize(dik_count[kind] as i64, -1);
    for nm, k in names { opsv[di_field_index(kind, nm)] = slots[k]; }
    return md_get(MK_DI, kind as i32, opsv, distinct);
}
// createJumpTableDebugInfo: the DILocation of each jump table entry (into locs)
fn lt_create_jump_table_debug_info(m: i32, f: i32, gtms: const i32[:], locs: i32[>..<]&) {
    var cu: i32 = -1;
    var cu_nm: i64 = -1;
    for x, k in named_mds { if x.module == m && sbytes(x.name) == "llvm.dbg.cu" { cu_nm = k; } }
    if cu_nm >= 0 && named_mds[cu_nm].nops > 0 { cu = md_ops[named_mds[cu_nm].ops]; }
    // DIBuilder::createFile("ubsan_interface.h", "sanitizer")
    let file = lt_di_node(DIK_FILE, ["filename", "directory"], [md_string("ubsan_interface.h"), md_string("sanitizer")], false);
    if cu < 0 {
        // createCompileUnit(DW_LANG_C, File, "llvm", isOptimized, "", 0, "", LineTablesOnly): appended to !llvm.dbg.cu
        cu = lt_di_node(DIK_COMPILEUNIT, ["file", "language", "producer", "isOptimized", "emissionKind"],
            [file, md_int(2), md_string("llvm"), md_int(1), md_int(2)], true);
        if cu_nm < 0 {
            named_mds.push(NamedMd { name: intern("llvm.dbg.cu"), ops: md_ops.len as i32, nops: 0, module: m });
            cu_nm = named_mds.len - 1;
        }
        // NamedMDNode::addOperand
        let old_at = named_mds[cu_nm].ops as i64;
        let old_n = named_mds[cu_nm].nops as i64;
        let nat = md_ops.len as i32;
        for k in old_n { let x = md_ops[old_at + k]; md_ops.push(x); }
        md_ops.push(cu);
        named_mds[cu_nm].ops = nat;
        named_mds[cu_nm].nops = (old_n + 1) as i32;
    }
    // createSubroutineType(nullptr)
    let fty = lt_di_node(DIK_SUBROUTINETYPE, [], [], false);
    // createFunction(CU, Name, {}, File, 0, Ty, 0, FlagArtificial, SPFlagDefinition)
    let ubsan = lt_di_node(DIK_SUBPROGRAM, ["name", "file", "type", "flags", "spFlags", "unit"],
        [md_string("__ubsan_check_cfi_icall_jt"), file, fty, md_int(64), md_int(8), cu], true);
    glob_set_md(f, MDK_DBG, ubsan);
    let ubsan_loc = di_location_get(0, 0, ubsan, -1, false);
    locs.clear();
    for g in gtms {
        var nm = val_name(lt_gtm_go[g]);
        if ends_with(nm, ".cfi") { nm = nm[..nm.len - 4]; }
        let sp = lt_di_node(DIK_SUBPROGRAM, ["name", "file", "type", "flags", "spFlags", "unit"],
            [md_string(str(nm, ".cfi_jt")), file, fty, md_int(64), md_int(8), cu], true);
        locs.push(di_location_get(0, 0, sp, ubsan_loc, false));
    }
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
        let exported = lt_gtm_exported[g];
        if !canon {
            let jta = lt_new_alias(m, ety, if exported { LK_EXTERNAL } else { LK_INTERNAL }, str(val_name(f), ".cfi_jt"), ep);
            if exported { ig_set_visibility(jta, 1); } else { lt_append_to_used(m, "llvm.used", [jta]); }
        }
        if exported { sy_cfi_add(!canon, val_name(f), lt_guid_of(f)); }
        if !canon {
            if gv_linkage(f) == LK_EXTERN_WEAK { lt_replace_weak_declaration_with_jump_table_ptr(m, f, ep, canon); }
            else { lt_replace_cfi_uses(f, ep, canon); }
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
    let ng = ig_new_gvar(m, aty, false, LK_APPENDING, c_aggregate(aty, init), 0, dl_globals_as);   // new GlobalVariable(M, ...)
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
    if (tt < 0 || !has_uses(tt)) && (bf < 0 || !has_uses(bf)) && !lt_export && !lt_import { return false; }
    lt_reset();
    let cross_dso = lto_module_flag_present(m, "Cross-DSO CFI");
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    if starts_with(t, "wasm") { ltt_fail("WebAssembly (buildBitSetsFromFunctionsWASM)"); }
    // FunctionAnnotations: the operands of @llvm.global.annotations' initializer
    lt_annotations.clear();
    let ann = ig_module_gvar(m, "llvm.global.annotations", false);
    if ann >= 0 && ig_has_init(ann) { let ia = ig_init(ann); for k in nops(ia) { lt_annotations.push(op(ia, k)); } }
    lt_weak_init_fn = -1;
    if lt_import { return lt_lower_import(m, tt, bf); }
    lt_alias_fn.clear(); lt_alias_target.clear();
    lt_weak_init_fn = -1;
    if lt_export { lt_export_cfi_functions(m, cross_dso); }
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
            var exported = false;
            if vals[go].kind == VK_FUNC {
                canon = lt_is_jump_table_canonical(m, go);
                let ek = lt_ef_find(val_name(go));
                if ek >= 0 {
                    if lt_ef_linkage[ek] == 0 { canon = true; }
                    exported = true;
                } else if !ia_has_address_taken(go) {
                    if !cross_dso || !canon || gv_has_local_linkage(go) { go = next; continue; }
                }
            }
            let gi = lt_gtm_go.len as i32;
            lt_gtm_go.push(go);
            lt_gtm_canon.push(canon);
            lt_gtm_exported.push(exported);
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
                if !hm_has(lt_tid_uid, tid as u64) { lt_tid_order.push(tid); }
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
    if lt_export {
        // the type ids the summary's live function summaries test are exported (MetadataByGUID: MDString type ids
        // of TypeIdInfo)
        for gi in sg_guid.len {
            for g, s in ss_gv {
                if g as i64 != gi || !sy_summary_live(s as i64) { continue; }
                // getBaseObject: an alias stands for its aliasee's (first) summary
                var b = s as i64;
                if ss_alias[s] {
                    b = -1;
                    let ai = sy_gv_index(ss_aliasee[s]);
                    for g2, s2 in ss_gv { if b < 0 && g2 as i64 == ai { b = s2 as i64; } }
                    if b < 0 || ss_alias[b] { continue; }
                }
                for gt in sy_type_tests(b) {
                    for q in lt_tid_order.len {
                        let tid = lt_tid_order[q];
                        if mds[tid].kind != MK_STRING || sy_guid_of_name(sbytes(mds[tid].extra)) != gt { continue; }
                        lt_add_type_id_use(tid);
                        hm_put(lt_tid_exported, tid as u64, 1);
                    }
                }
            }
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
    // AliasesToCreate
    for af, k in lt_alias_fn {
        let target = symtab_lookup(modules[m].symtab, lt_alias_target[k]);
        if target < 0 || vals[target].kind != VK_ALIAS { continue; }
        let ga = lt_new_alias(m, globs[glob_of(target)].vty, gv_linkage(target), "", target);
        ig_set_visibility(ga, globs[glob_of(af)].vis);
        ig_set_linkage(ga, gv_linkage(af));
        ig_take_name(ga, af);
        rauw_with_constants(af, ga);
        ig_erase_global(af, false);
    }
    if lt_export {
        let sv = lt_named_md(m, "symvers");
        if sv >= 0 {
            let nm = named_mds[sv];
            for j in nm.nops {
                let x = md_ops[nm.ops + j];
                let sym = sbytes(mds[md_op(x, 0)].extra);
                let al = sbytes(mds[md_op(x, 1)].extra);
                if lt_ef_find(sym) < 0 { continue; }
                module_append_asm(m, str(".symver ", sym, ", ", al, "\n"), "", "");
            }
        }
    }
    return true;
}

fn lto_get_intrinsic_ltt(m: i32, name: const u8[:]) -> i32 {
    let f = symtab_lookup(modules[m].symtab, intern(name));
    if f < 0 || vals[f].kind != VK_FUNC { return -1; }
    return f;
}

// ---------------------------------------------------------------------------------------------
// SimplifyTypeTestsPass (LowerTypeTests.cpp): type tests lowered in the import phase whose address became a
// constant known member of the type id

fn lt_may_simplify_ptr(m: i32, tid: i32, p0: i32) -> bool {
    var p = p0;
    if ig_is_gv(p) {
        let c = symtab_lookup(modules[m].symtab, intern(str(val_name(p), ".cfi")));
        if c >= 0 { p = c; }
    }
    return lt_is_known_member(tid, p, 0);
}
fn lt_may_simplify_int(m: i32, tid: i32, v: i32) -> bool {
    if vals[v].kind != VK_CEXPR || csts[vals[v].sub].op as i64 != OP_PTRTOINT { return false; }
    return lt_may_simplify_ptr(m, tid, op(v, 0));
}
fn simplify_type_tests_run(m: i32) -> bool {
    var changed = false;
    var gv = modules[m].first_gvar;
    while gv >= 0 {
        let next = globs[glob_of(gv)].next;
        let nm = val_name(gv);
        if starts_with(nm, "__typeid_") && ends_with(nm, "_global_addr") {
            let tid = md_string(nm[9..nm.len - 12]);
            var us: i32[>..<] = [];
            var u = first_use(gv);
            while u >= 0 { us.push(use_user(u)); u = use_next(u); }
            for x in us {
                if vals[x].kind == VK_DEAD { continue; }
                if is_inst(x) && iop(x) == OP_ICMP {
                    if insts[inst_of(x)].pred as i64 == P_EQ && lt_may_simplify_ptr(m, tid, op(x, 0)) {
                        rauw(x, c_true());
                        inst_erase_from_parent(x);
                        changed = true;
                        continue;
                    }
                }
                if vals[x].kind != VK_CEXPR || csts[vals[x].sub].op as i64 != OP_PTRTOINT { continue; }
                // the uses of the ptrtoint (early increment)
                var cus: i32[>..<] = [];
                var w = first_use(x);
                while w >= 0 { cus.push(w); w = use_next(w); }
                for cu in cus {
                    let us2 = use_user(cu);
                    if vals[us2].kind == VK_DEAD { continue; }
                    let opno = (cu - vals[us2].ops) as i64;
                    if opno == 0 && vals[us2].kind == VK_CEXPR && csts[vals[us2].sub].op as i64 == OP_SUB && lt_may_simplify_int(m, tid, op(us2, 1)) {
                        rauw_with_constants(us2, c_int(vals[us2].ty as i32, 0));
                        changed = true;
                    }
                    if opno == 1 && is_inst(us2) && iop(us2) == OP_ICMP && insts[inst_of(us2)].pred as i64 == P_EQ && lt_may_simplify_int(m, tid, op(us2, 0)) {
                        rauw(us2, c_true());
                        inst_erase_from_parent(us2);
                        changed = true;
                    }
                }
            }
        }
        gv = next;
    }
    return changed;
}
