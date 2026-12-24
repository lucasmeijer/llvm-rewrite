// WholeProgramDevirt, module mode: devirtualization of the virtual calls guarded by llvm.assume(llvm.type.test)
// and llvm.type.checked.load[.relative]: single implementation devirtualization, uniform and unique return
// value optimization, virtual constant propagation and branch funnels, followed by the vtable rebuild.
// Ports of:
//   llvm/lib/Transforms/IPO/WholeProgramDevirt.cpp  (DevirtModule::run and everything it calls without
//     summaries; findLowestOffset, setBeforeReturnValues / setAfterReturnValues; updateVCallVisibilityInModule
//     and hasWholeProgramVisibility, which opt's driver calls before the pipeline)
//   llvm/include/llvm/Transforms/IPO/WholeProgramDevirt.h  (AccumBitVector, VTableBits, VirtualCallTarget)
//   llvm/lib/Analysis/TypeMetadataUtils.cpp  (findDevirtualizableCallsForTypeTest / TypeCheckedLoad,
//     getFunctionAtVTableOffset; the call walks are summary.goose's, getPointerAtOffset is inliner.goose's)
// Not ported (each fails loudly): the ThinLTO import / export phases (-wholeprogramdevirt-summary-action,
// -read-summary, -write-summary), DevirtIndex, -devirtualize-speculatively, -wholeprogramdevirt-check,
// -wholeprogramdevirt-skip, copyMetadata of a !dbg attachment at a nonzero offset.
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
import cfold;
import parser;
import autoupgrade;
import scev;
import sroa;
import ipoutil;
import ipo_globals;
import ipo_args;
import inline_function;
import inliner;
import summary;
import evaluator;
import function_attrs;
import bfi;
import psi;
import dinfo;
import mem2reg;
import loop_unroll;
import ltt;
import domtree;

fn wpd_fail(what: const u8[:]) {
    write_stderr(str("opt: wholeprogramdevirt: ", what, " is not implemented yet in the Goose opt\n"));
    exit(1);
}

// hasWholeProgramVisibility(WholeProgramVisibilityEnabledInLTO = false)
fn wpd_has_whole_program_visibility() -> bool {
    flag_bool("whole-program-visibility", false) && !flag_bool("disable-whole-program-visibility", false)
}

// optdriver.cpp before the pipeline: AssignGUIDPass::runOnModule with whole program visibility, then
// updateVCallVisibilityInModule(M, false, {}, false, ...): vtable definitions with public vcall visibility get
// linkage unit visibility
fn wpd_opt_startup(m: i32) {
    if !wpd_has_whole_program_visibility() { return; }
    assign_guid_run(m);
    var gv = modules[m].first_gvar;
    while gv >= 0 {
        if ig_get_md(gv, MDK_TYPE) >= 0 && wpd_vcall_visibility(gv) == 0 {
            // setVCallVisibilityMetadata: eraseMetadata, then addMetadata
            wpd_glob_erase_md(gv, MDK_VCALL_VISIBILITY);
            glob_add_md(gv, MDK_VCALL_VISIBILITY, md_get(MK_TUPLE, -1, [md_value(c_int(T_I64, 1))], false));
        }
        gv = globs[glob_of(gv)].next;
    }
}

// GlobalObject::getVCallVisibility: 0 public, 1 linkage unit, 2 translation unit
fn wpd_vcall_visibility(gv: i32) -> u64 {
    let n = ig_get_md(gv, MDK_VCALL_VISIBILITY);
    if n < 0 { return 0; }
    return cint_lo(mds[md_op(n, 0)].extra);
}

// GlobalObject::eraseMetadata(Kind)
fn wpd_glob_erase_md(v: i32, kind: i32) {
    let g = glob_of(v);
    let at = globs[g].md;
    let n = globs[g].nmd;
    var found = false;
    for k in n { if md_att[at + 2 * k] == kind { found = true; } }
    if !found { return; }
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
// State of one DevirtModule run

// VTableBits: the vtable, its size, and the Before / After AccumBitVectors (side 0 / 1, bytes in hash maps
// keyed by (2 * bits + side, position))
var wb_gv: i32[>..<];
var wb_size: u64[>..<];
var wb_len: i64[>..<];              // 2 * bits + side -> Bytes.size()
var wb_bytes = hm_new();
var wb_used = hm_new();

// TypeIdMap: type id -> std::set<TypeMemberInfo> ordered by (Bits, Offset)
var wti_tid: i32[>..<];
var wm_tidx: i32[>..<];
var wm_bits: i32[>..<];
var wm_off: u64[>..<];

// CallSiteInfo
var wc_all_devirted: bool[>..<];
var wc_first: i32[>..<];
var wc_last: i32[>..<];
// VirtualCallSite (linked per CallSiteInfo, in insertion order)
var wcs_vtable: i32[>..<];
var wcs_cb: i32[>..<];
var wcs_unsafe: i32[>..<];          // index into wu_* or -1
var wcs_next: i32[>..<];

// CallSlots (MapVector: insertion order): VTableSlot (type id, byte offset) and its CSInfo
var ws_tid: i32[>..<];
var ws_off: u64[>..<];
var ws_csi: i32[>..<];
// ConstCSInfo entries: (slot, argument vector, CallSiteInfo)
var wk_slot: i32[>..<];
var wk_args_at: i32[>..<];
var wk_nargs: i32[>..<];
var wk_csi: i32[>..<];
var wk_args: u64[>..<];

// NumUnsafeUsesForTypeTest
var wu_tt: i32[>..<];
var wu_n: i64[>..<];

var wpd_optimized = hm_new();       // OptimizedCalls
var wpd_ptrauth_removed: i32[>..<]; // CallsWithPtrAuthBundleRemoved
var wpd_remarks: bool = false;      // RemarksEnabled
var wpd_dt_name: i32[>..<];         // DevirtTargets (std::map by name): interned names
var wpd_dt_gv: i32[>..<];

// TargetsForSlot (VirtualCallTarget)
var wt_fn: i32[>..<];
var wt_bits: i32[>..<];
var wt_off: u64[>..<];
var wt_ret: u64[>..<];
var wt_devirt: bool[>..<];

var wpd_args_tmp: u64[>..<];
var wpd_klist: i32[>..<];

fn wpd_reset() {
    wb_gv.clear(); wb_size.clear(); wb_len.clear(); hm_clear(wb_bytes); hm_clear(wb_used);
    wti_tid.clear(); wm_tidx.clear(); wm_bits.clear(); wm_off.clear();
    wc_all_devirted.clear(); wc_first.clear(); wc_last.clear();
    wcs_vtable.clear(); wcs_cb.clear(); wcs_unsafe.clear(); wcs_next.clear();
    ws_tid.clear(); ws_off.clear(); ws_csi.clear();
    wk_slot.clear(); wk_args_at.clear(); wk_nargs.clear(); wk_csi.clear(); wk_args.clear();
    wu_tt.clear(); wu_n.clear();
    hm_clear(wpd_optimized);
    wpd_ptrauth_removed.clear();
    wpd_dt_name.clear(); wpd_dt_gv.clear();
}

fn wpd_new_csi() -> i32 {
    wc_all_devirted.push(true);
    wc_first.push(-1);
    wc_last.push(-1);
    return (wc_all_devirted.len - 1) as i32;
}

fn wpd_slot(tid: i32, off: u64) -> i32 {
    for t, k in ws_tid { if t == tid && ws_off[k] == off { return k as i32; } }
    ws_tid.push(tid);
    ws_off.push(off);
    ws_csi.push(wpd_new_csi());
    return (ws_tid.len - 1) as i32;
}

// std::vector<uint64_t> operator<
fn wpd_args_less(a: const u64[:], b: const u64[:]) -> bool {
    var k: i64 = 0;
    while k < a.len && k < b.len {
        if a[k] != b[k] { return a[k] < b[k]; }
        k++;
    }
    return a.len < b.len;
}
fn wpd_k_args(k: i32) -> const u64[:] {
    let a = wk_args_at[k] as i64;
    let b = a + wk_nargs[k] as i64;
    return wk_args[a..b];
}

// ConstCSInfo[Args]
fn wpd_const_csi(slot: i32, args: const u64[:]) -> i32 {
    for s, k in wk_slot {
        if s != slot { continue; }
        let a = wpd_k_args(k as i32);
        if !wpd_args_less(a, args) && !wpd_args_less(args, a) { return wk_csi[k]; }
    }
    wk_slot.push(slot);
    wk_args_at.push(wk_args.len as i32);
    wk_nargs.push(args.len as i32);
    for x in args { wk_args.push(x); }
    let c = wpd_new_csi();
    wk_csi.push(c);
    return c;
}

// The ConstCSInfo entries of a slot in std::map order (into wpd_klist)
fn wpd_const_list(slot: i32) {
    wpd_klist.clear();
    for s, k in wk_slot { if s == slot { wpd_klist.push(k as i32); } }
    var a: i64 = 1;
    while a < wpd_klist.len {
        let x = wpd_klist[a];
        var b = a;
        while b > 0 && wpd_args_less(wpd_k_args(x), wpd_k_args(wpd_klist[b - 1])) { wpd_klist[b] = wpd_klist[b - 1]; b--; }
        wpd_klist[b] = x;
        a++;
    }
}

// VTableSlotInfo::addCallSite (findCallSiteInfo)
fn wpd_add_call_site(slot: i32, vtable: i32, cb: i32, unsafe: i32) {
    var csi = ws_csi[slot];
    let rt = vals[cb].ty as i32;
    if ty_kind(rt) == TK_INT && ty_bits(rt) <= 64 && cb_nargs(cb) > 0 {
        wpd_args_tmp.clear();
        var all = true;
        for k in 1..cb_nargs(cb) {
            let a = cb_arg(cb, k);
            if vals[a].kind != VK_CINT || ty_bits(vals[a].ty) > 64 { all = false; break; }
            wpd_args_tmp.push(cint_lo(a));
        }
        if all { csi = wpd_const_csi(slot, wpd_args_tmp[..]); }
    }
    wc_all_devirted[csi] = false;
    wcs_vtable.push(vtable);
    wcs_cb.push(cb);
    wcs_unsafe.push(unsafe);
    wcs_next.push(-1);
    let s = (wcs_cb.len - 1) as i32;
    if wc_last[csi] >= 0 { wcs_next[wc_last[csi]] = s; } else { wc_first[csi] = s; }
    wc_last[csi] = s;
}

// ---------------------------------------------------------------------------------------------
// Optimization remarks (-pass-remarks=wholeprogramdevirt)

// DiagnosticInfoWithLocationBase::getLocationStr: file:line:col
fn wpd_loc_str(file: i32, line: i64, col: i64, out: u8[>..]&) {
    if file < 0 { out.append("<unknown>:0:0"); return; }
    out.append(di_str(file, "filename"));
    out.append(str(":", line, ":", col));
}
// VirtualCallSite::emitRemark: OptimizationRemark(DEBUG_TYPE, OptName, CB.getDebugLoc(), Block)
fn wpd_emit_call_remark(cb: i32, opt_name: const u8[:], target: const u8[:]) {
    let dl = inst_get_md(cb, 0);
    var s: u8[>..] = [];
    s.append("remark: ");
    if dl < 0 { wpd_loc_str(-1, 0, 0, s); }
    else { wpd_loc_str(di_scope_file(dil_scope(dl)), dil_line(dl), dil_col(dl), s); }
    s.append(str(": ", opt_name, ": devirtualized a call to ", target, "\n"));
    errbuf.append(s);
}
// OptimizationRemark(DEBUG_TYPE, "Devirtualized", F) << "devirtualized " << Name
fn wpd_emit_fn_remark(f: i32, name: const u8[:]) {
    let sp = func_subprogram(f);
    var s: u8[>..] = [];
    s.append("remark: ");
    if sp < 0 { wpd_loc_str(-1, 0, 0, s); } else { wpd_loc_str(di_slot(sp, "file"), di_int(sp, "scopeLine"), 0, s); }
    s.append(str(": devirtualized ", name, "\n"));
    errbuf.append(s);
}
// areRemarksEnabled: the first function with a body decides (the pass name against -pass-remarks)
fn wpd_are_remarks_enabled(m: i32) -> bool {
    var f = modules[m].first_func;
    while f >= 0 {
        if func_entry(f) >= 0 { return flag_str("pass-remarks") == "wholeprogramdevirt"; }
        f = globs[glob_of(f)].next;
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// AccumBitVector / findLowestOffset

fn wb_key(b: i32, side: i64) -> i64 { (b as i64) * 2 + side }
fn wb_get(hm: HMap&, b: i32, side: i64, pos: i64) -> u8 { hm_get(hm, hk2(wb_key(b, side) as i32, pos as i32), 0) as u8 }
// getPtrToData(Pos, Size): grows Bytes / BytesUsed to Pos + Size
fn wb_data(b: i32, side: i64, pos: u64, size: u64) {
    let k = wb_key(b, side);
    if (wb_len[k] as u64) < pos + size { wb_len[k] = (pos + size) as! i64; }
}
fn wb_set_byte(b: i32, side: i64, pos: i64, v: u8, used: u8) {
    let k = wb_key(b, side) as i32;
    hm_put(wb_bytes, hk2(k, pos as i32), v as i64);
    hm_put(wb_used, hk2(k, pos as i32), used as i64);
}
fn wb_set_le(b: i32, side: i64, pos: u64, val: u64, size: u64) {
    let p = pos / 8;
    wb_data(b, side, p, size);
    for i in size as i64 { wb_set_byte(b, side, (p as! i64) + i, (val >> ((i * 8) as u64)) as! u8, 0xff); }
}
fn wb_set_be(b: i32, side: i64, pos: u64, val: u64, size: u64) {
    let p = pos / 8;
    wb_data(b, side, p, size);
    let n = size as! i64;
    for i in n { wb_set_byte(b, side, (p as! i64) + n - i - 1, (val >> ((i * 8) as u64)) as! u8, 0xff); }
}
fn wb_set_bit(b: i32, side: i64, pos: u64, bit: bool) {
    let p = (pos / 8) as! i64;
    wb_data(b, side, pos / 8, 1);
    let mask: u8 = (1 as u8) << ((pos % 8) as u8);
    var v = wb_get(wb_bytes, b, side, p);
    if bit { v |= mask; }
    let u = wb_get(wb_used, b, side, p) | mask;
    wb_set_byte(b, side, p, v, u);
}

fn wt_min_before(t: i64) -> u64 { wt_off[t] }
fn wt_min_after(t: i64) -> u64 { wb_size[wt_bits[t]] - wt_off[t] }
fn wt_allocated_before(t: i64) -> u64 { wt_min_before(t) + wb_len[wb_key(wt_bits[t], 0)] as u64 }
fn wt_allocated_after(t: i64) -> u64 { wt_min_after(t) + wb_len[wb_key(wt_bits[t], 1)] as u64 }

// findLowestOffset
fn wpd_find_lowest_offset(is_after: bool, size: u64) -> u64 {
    let side: i64 = if is_after { 1 } else { 0 };
    var min_byte: u64 = 0;
    for t in wt_fn.len {
        let mb = if is_after { wt_min_after(t) } else { wt_min_before(t) };
        if mb > min_byte { min_byte = mb; }
    }
    // Used: (bits, start offset, length) of each target's BytesUsed slice
    var ub: i32[>..<] = [];
    var uo: i64[>..<] = [];
    var un: i64[>..<] = [];
    for t in wt_fn.len {
        let n = wb_len[wb_key(wt_bits[t], side)];
        let off = min_byte - (if is_after { wt_min_after(t) } else { wt_min_before(t) });
        if (n as u64) > off { ub.push(wt_bits[t]); uo.push(off as! i64); un.push(n - (off as! i64)); }
    }
    if size == 1 {
        var i: i64 = 0;
        loop {
            var bits_used: u8 = 0;
            for q in ub.len { if i < un[q] { bits_used |= wb_get(wb_used, ub[q], side, uo[q] + i); } }
            if bits_used != 0xff {
                let inv = ~bits_used;
                var tz: u64 = 0;
                while ((inv >> (tz as u8)) & 1) == 0 { tz++; }
                return (min_byte + (i as u64)) * 8 + tz;
            }
            i++;
        }
    }
    var i: i64 = 0;
    loop {
        var ok = true;
        for q in ub.len {
            var byte: i64 = 0;
            while i + byte < un[q] && (byte as u64) < size / 8 {
                if wb_get(wb_used, ub[q], side, uo[q] + i + byte) != 0 { ok = false; break; }
                byte++;
            }
            if !ok { break; }
        }
        if ok {
            let x = (min_byte + (i as u64)) * 8;
            return (x + size - 1) / size * size;
        }
        i++;
    }
    return 0;
}

// setBeforeReturnValues -> (OffsetByte, OffsetBit)
fn wpd_set_before_return_values(alloc_before: u64, bw: u64) -> i64, u64 {
    let offset_byte: i64 = if bw == 1 { 0 - ((alloc_before / 8) as! i64 + 1) } else { 0 - (((alloc_before + 7) / 8) as! i64 + ((bw + 7) / 8) as! i64) };
    let offset_bit = alloc_before % 8;
    for t in wt_fn.len {
        let pos = alloc_before - 8 * wt_min_before(t);
        if bw == 1 { wb_set_bit(wt_bits[t], 0, pos, wt_ret[t] != 0); }
        else if dl_big_endian { wb_set_le(wt_bits[t], 0, pos, wt_ret[t], (bw + 7) / 8); }
        else { wb_set_be(wt_bits[t], 0, pos, wt_ret[t], (bw + 7) / 8); }
    }
    return offset_byte, offset_bit;
}
// setAfterReturnValues
fn wpd_set_after_return_values(alloc_after: u64, bw: u64) -> i64, u64 {
    let offset_byte: i64 = if bw == 1 { (alloc_after / 8) as! i64 } else { ((alloc_after + 7) / 8) as! i64 };
    let offset_bit = alloc_after % 8;
    for t in wt_fn.len {
        let pos = alloc_after - 8 * wt_min_after(t);
        if bw == 1 { wb_set_bit(wt_bits[t], 1, pos, wt_ret[t] != 0); }
        else if dl_big_endian { wb_set_be(wt_bits[t], 1, pos, wt_ret[t], (bw + 7) / 8); }
        else { wb_set_le(wt_bits[t], 1, pos, wt_ret[t], (bw + 7) / 8); }
    }
    return offset_byte, offset_bit;
}

// ---------------------------------------------------------------------------------------------
// Scanning

// buildTypeIdentifierMap
fn wpd_build_type_identifier_map(m: i32) {
    var gv = modules[m].first_gvar;
    while gv >= 0 {
        let g = glob_of(gv);
        var has_type = false;
        for j in globs[g].nmd { if md_att[globs[g].md + 2 * j] == MDK_TYPE { has_type = true; } }
        if !ig_is_declaration(gv) && has_type {
            wb_gv.push(gv);
            wb_size.push(dl_alloc_size(vals[op(gv, 0)].ty as i32) as u64);
            wb_len.push(0);
            wb_len.push(0);
            let bi = (wb_gv.len - 1) as i32;
            for j in globs[g].nmd {
                if md_att[globs[g].md + 2 * j] != MDK_TYPE { continue; }
                let t = md_att[globs[g].md + 2 * j + 1];
                let tid = md_op(t, 1);
                let off = cint_lo(mds[md_op(t, 0)].extra);
                var ti: i64 = -1;
                for x, k in wti_tid { if x == tid { ti = k; } }
                if ti < 0 { wti_tid.push(tid); ti = wti_tid.len - 1; }
                var dup = false;
                for q in wm_tidx.len { if wm_tidx[q] as i64 == ti && wm_bits[q] == bi && wm_off[q] == off { dup = true; } }
                if !dup { wm_tidx.push(ti as i32); wm_bits.push(bi); wm_off.push(off); }
            }
        }
        gv = globs[g].next;
    }
}
fn wpd_tid_index(tid: i32) -> i64 { for x, k in wti_tid { if x == tid { return k; } } return -1; }
// The members of a type id in std::set order (indices into wm_*)
fn wpd_members(ti: i64, out: i32[>..<]&) {
    out.clear();
    for q in wm_tidx.len { if wm_tidx[q] as i64 == ti { out.push(q as i32); } }
    var a: i64 = 1;
    while a < out.len {
        let x = out[a];
        var b = a;
        while b > 0 {
            let y = out[b - 1];
            let less = wm_bits[x] < wm_bits[y] || (wm_bits[x] == wm_bits[y] && wm_off[x] < wm_off[y]);
            if !less { break; }
            out[b] = y;
            b--;
        }
        out[b] = x;
        a++;
    }
}

fn wpd_is_assume(v: i32) -> bool { is_inst(v) && iop(v) == OP_CALL && call_iid(v) == IID_assume }
fn wpd_md_of(v: i32) -> i32 {
    if vals[v].kind != VK_MDVAL { wpd_fail("a type id that is not metadata"); }
    return vals[v].sub;
}
// Value::hasUseList: ConstantData has none
fn wpd_has_use_list(v: i32) -> bool { let k = vals[v].kind; k < VK_UNDEF || k > VK_CTOKENNONE }

// scanTypeTestUsers
fn wpd_scan_type_test_users(tt: i32) {
    var users: i32[>..<] = [];
    var u = first_use(tt);
    while u >= 0 { users.push(use_user(u)); u = use_next(u); }
    for ci in users {
        if !is_inst(ci) || iop(ci) != OP_CALL { continue; }
        var assumes: i32[>..<] = [];
        var x = first_use(ci);
        while x >= 0 { if wpd_is_assume(use_user(x)) { assumes.push(use_user(x)); } x = use_next(x); }
        // findDevirtualizableCallsForTypeTest
        sm_dv_off.clear(); sm_dv_call.clear();
        dt_get(inst_func(ci), DT_DOM);
        if assumes.len > 0 {
            let vp = strip_pointer_casts(cb_arg(ci, 0));
            if wpd_has_use_list(vp) { sm_load_calls_at_offset(vp, 0, ci); }
        }
        let tid = wpd_md_of(cb_arg(ci, 1));
        if assumes.len > 0 {
            let ptr = strip_pointer_casts(cb_arg(ci, 0));
            for k in sm_dv_call.len { wpd_add_call_site(wpd_slot(tid, sm_dv_off[k]), ptr, sm_dv_call[k], -1); }
        }
        if wpd_tid_index(tid) < 0 {
            // RemoveTypeTestAssumes
            for a in assumes { inst_erase_from_parent(a); }
            if !has_uses(ci) { inst_erase_from_parent(ci); }
        }
    }
}

// scanTypeCheckedLoadUsers
fn wpd_scan_type_checked_load_users(tcl: i32) {
    let tt = au_get_declaration(IID_type_test as i64, []);
    let relative = func_iid(tcl) == IID_type_checked_load_relative as i64;
    var users: i32[>..<] = [];
    var u = first_use(tcl);
    while u >= 0 { users.push(use_user(u)); u = use_next(u); }
    for ci in users {
        if !is_inst(ci) || iop(ci) != OP_CALL { continue; }
        let ptr = cb_arg(ci, 0);
        let offset = cb_arg(ci, 1);
        let tidv = cb_arg(ci, 2);
        let tid = wpd_md_of(tidv);
        // findDevirtualizableCallsForTypeCheckedLoad
        sm_dv_off.clear(); sm_dv_call.clear();
        var loaded: i32[>..<] = [];
        var preds: i32[>..<] = [];
        var non_call = false;
        dt_get(inst_func(ci), DT_DOM);
        if vals[offset].kind != VK_CINT {
            non_call = true;
        } else {
            var x = first_use(ci);
            while x >= 0 {
                let us = use_user(x);
                x = use_next(x);
                if is_inst(us) && iop(us) == OP_EXTRACTVALUE && insts[inst_of(us)].naux == 1 {
                    let idx = ints[insts[inst_of(us)].aux];
                    if idx == 0 { loaded.push(us); continue; }
                    if idx == 1 { preds.push(us); continue; }
                }
                non_call = true;
            }
            for lp in loaded { sm_calls_at_offset(non_call, true, lp, cint_lo(offset), ci); }
        }
        irb_set_before(if loaded.len == 1 && !non_call { loaded[0] } else { ci });
        var lv: i32 = -1;
        if relative {
            lv = irb_intrinsic_call(IID_load_relative as i64, [T_I32], [ptr, offset], []);
        } else {
            let gep = irb_gep(T_I8, ptr, [offset], 0, "", false);
            let pt = ty_ptr(0);
            lv = irb_load(pt, gep, dl_align(pt, true), false, "", false);
        }
        for lp in loaded { rauw(lp, lv); inst_erase_from_parent(lp); }
        irb_set_before(if preds.len == 1 && !non_call { preds[0] } else { ci });
        let fty = globs[glob_of(tt)].vty;
        let call = create_inst(OP_CALL, ty_fn_ret(fty), [ptr, tidv, tt]);
        insts[inst_of(call)].ty2 = fty;
        let ttc = irb_insert(call, "", false);
        for p in preds { rauw(p, ttc); inst_erase_from_parent(p); }
        if has_uses(ci) {
            irb_set_before(ci);
            var pair = c_poison(vals[ci].ty as i32);
            pair = irb_insertvalue(pair, lv, [0], "");
            pair = irb_insertvalue(pair, ttc, [1], "");
            rauw(ci, pair);
        }
        wu_tt.push(ttc);
        let extra: i64 = if non_call { 1 } else { 0 };
        wu_n.push(sm_dv_call.len + extra);
        let ui = (wu_tt.len - 1) as i32;
        for k in sm_dv_call.len { wpd_add_call_site(wpd_slot(tid, sm_dv_off[k]), ptr, sm_dv_call[k], ui); }
        inst_erase_from_parent(ci);
    }
}

// ---------------------------------------------------------------------------------------------
// The optimizations

fn wpd_mark_optimized(cb: i32) -> bool {
    if hm_has(wpd_optimized, cb as u64) { return false; }
    hm_put(wpd_optimized, cb as u64, 1);
    return true;
}
fn wpd_unsafe_done(s: i32) { if wcs_unsafe[s] >= 0 { wu_n[wcs_unsafe[s]] -= 1; } }

// VirtualCallSite::replaceAndErase
fn wpd_replace_and_erase(s: i32, opt_name: const u8[:], fn_name: const u8[:], nv: i32) {
    let cb = wcs_cb[s];
    if wpd_remarks { wpd_emit_call_remark(cb, opt_name, fn_name); }
    rauw(cb, nv);
    if iop(cb) == OP_INVOKE {
        let br = create_inst(OP_BR, T_VOID, [invoke_normal_dest(cb)]);
        inst_insert_before(br, cb);
        block_remove_predecessor(invoke_unwind_dest(cb), inst_parent(cb), false);
    }
    inst_erase_from_parent(cb);
    wpd_unsafe_done(s);
}

fn wpd_fn_name(c: i32) -> const u8[:] { val_name(c) }

// applySingleImplDevirt
fn wpd_apply_single_impl_csi(csi: i32, the_fn: i32) {
    var s = wc_first[csi];
    while s >= 0 {
        let cb = wcs_cb[s];
        let next = wcs_next[s];
        if !wpd_mark_optimized(cb) { s = next; continue; }
        if wpd_remarks { wpd_emit_call_remark(cb, "single-impl", wpd_fn_name(strip_pointer_casts(the_fn))); }
        // Builder.CreateBitCast(TheFn, CB.getCalledOperand()->getType())
        if vals[cb_callee(cb)].ty != vals[the_fn].ty { wpd_fail("a devirtualized callee of another pointer type"); }
        set_op(cb, nops(cb) - 1, the_fn);
        inst_set_md(cb, MDK_PROF, -1);
        inst_set_md(cb, MDK_CALLEES, -1);
        var pa: i64 = -1;
        for k in cb_nbundles(cb) { if sbytes(cb_bundle_tag(cb, k)) == "ptrauth" { pa = k; } }
        if pa >= 0 {
            // CallBase::removeOperandBundle(&CB, OB_ptrauth, CB.getIterator())
            let nc = wpd_remove_operand_bundle_at(cb, pa);
            inst_insert_before(nc, cb);
            rauw(cb, nc);
            wpd_ptrauth_removed.push(cb);
        }
        wpd_unsafe_done(s);
        s = next;
    }
    wc_all_devirted[csi] = true;
}
fn wpd_apply_single_impl_devirt(slot: i32, the_fn: i32) {
    wpd_apply_single_impl_csi(ws_csi[slot], the_fn);
    wpd_const_list(slot);
    var ks: i32[>..<] = [];
    for k in wpd_klist { ks.push(k); }
    for k in ks { wpd_apply_single_impl_csi(wk_csi[k], the_fn); }
}

// trySingleImplDevirt without an export summary: applies, then reports false (nothing is exported)
fn wpd_try_single_impl_devirt(slot: i32) -> bool {
    let the_fn = wt_fn[0];
    for f in wt_fn { if f != the_fn { return false; } }
    if wpd_remarks { wt_devirt[0] = true; }
    wpd_apply_single_impl_devirt(slot, the_fn);
    return false;
}

// CallBase::removeOperandBundle -> CallInst::Create(CI, OpB): a new unattached call without bundle idx
fn wpd_remove_operand_bundle_at(ci: i32, idx: i64) -> i32 {
    if iop(ci) != OP_CALL { wpd_fail("removing the ptrauth bundle of an invoke"); }
    let na = cb_nargs(ci);
    var opsv: i32[>..<] = [];
    for k in na { opsv.push(cb_arg(ci, k)); }
    var pairs: i32[>..<] = [];
    for k in cb_nbundles(ci) {
        if k == idx { continue; }
        let b = cb_bundle_begin(ci, k);
        let n = cb_bundle_count(ci, k);
        for j in n { opsv.push(op(ci, b + j)); }
        pairs.push(cb_bundle_tag(ci, k));
        pairs.push(n as i32);
    }
    opsv.push(cb_callee(ci));
    let nc = create_inst(OP_CALL, vals[ci].ty, opsv);
    let ni = inst_of(nc);
    let oi = inst_of(ci);
    insts[ni].ty2 = insts[oi].ty2;
    insts[ni].pred = insts[oi].pred;
    insts[ni].cc = insts[oi].cc;
    insts[ni].fmf = insts[oi].fmf;
    insts[ni].flags = insts[oi].flags;
    insts[ni].attrs = insts[oi].attrs;
    cb_set_bundles(nc, na, pairs, 0);
    let dl = inst_get_md(ci, 0);
    if dl >= 0 { inst_set_md(nc, 0, dl); }
    if vals[ci].name >= 0 { var nm: u8[>..] = []; nm.append(val_name(ci)); set_name(nc, nm); }
    return nc;
}

// tryEvaluateFunctionsWithArgs
fn wpd_try_evaluate_functions_with_args(args: const u64[:]) -> bool {
    for t in wt_fn.len {
        let f = wt_fn[t];
        if vals[f].kind != VK_FUNC { return false; }
        if func_nargs(f) != args.len + 1 { return false; }
        let fty = globs[glob_of(f)].vty;
        // Evaluator Eval(DL, /*TLI=*/nullptr)
        ev_begin();
        let mark = ev_formals.len;
        ev_formals.push(c_null(ty_fn_param(fty, 0)));
        var ok = true;
        for i in args.len {
            let at = ty_fn_param(fty, i + 1);
            if ty_kind(at) != TK_INT { ok = false; break; }
            ev_formals.push(c_int_u64(at, args[i]));
        }
        if !ok { ev_end(); return false; }
        let save = sq_no_tli;
        sq_no_tli = true;
        let eok, rv = ev_evaluate_function(f, mark, args.len + 1);
        sq_no_tli = save;
        let good = eok && rv >= 0 && vals[rv].kind == VK_CINT;
        if good { wt_ret[t] = cint_lo(rv); }
        ev_end();
        if !good { return false; }
    }
    return true;
}
// ConstantInt::get(Ty, uint64_t V): V truncated to the width
fn c_int_u64(t: i32, v: u64) -> i32 {
    let w = ty_bits(t);
    let x = if w >= 64 { v } else { v & (((1 as u64) << (w as u64)) - 1) };
    return c_int(t, x as! i64);
}

// applyUniformRetValOpt
fn wpd_apply_uniform_ret_val_opt(csi: i32, fn_name: const u8[:], rv: u64) {
    var s = wc_first[csi];
    while s >= 0 {
        let next = wcs_next[s];
        let cb = wcs_cb[s];
        if wpd_mark_optimized(cb) { wpd_replace_and_erase(s, "uniform-ret-val", fn_name, c_int_u64(vals[cb].ty as i32, rv)); }
        s = next;
    }
    wc_all_devirted[csi] = true;
}
// tryUniformRetValOpt
fn wpd_try_uniform_ret_val_opt(csi: i32) -> bool {
    let rv = wt_ret[0];
    for r in wt_ret { if r != rv { return false; } }
    wpd_apply_uniform_ret_val_opt(csi, wpd_fn_name(wt_fn[0]), rv);
    if wpd_remarks { for t in wt_devirt.len { wt_devirt[t] = true; } }
    return true;
}

// getMemberAddr: ConstantExpr::getPtrAdd(GV, i64 Offset)
fn wpd_member_addr(bits: i32, off: u64) -> i32 { ce_gep(T_I8, wb_gv[bits], [c_int(T_I64, off as! i64)], 0, -1) }

// applyUniqueRetValOpt
fn wpd_apply_unique_ret_val_opt(csi: i32, fn_name: const u8[:], is_one: bool, addr: i32) {
    var s = wc_first[csi];
    while s >= 0 {
        let next = wcs_next[s];
        let cb = wcs_cb[s];
        if wpd_mark_optimized(cb) {
            irb_set_before(cb);
            let vt = wcs_vtable[s];
            let a = irb_cast(OP_BITCAST, addr, vals[vt].ty as i32, "", false);
            var cmp = lt_icmp(if is_one { P_EQ } else { P_NE }, vt, a);
            cmp = irb_cast(OP_ZEXT, cmp, vals[cb].ty as i32, "", false);
            wpd_replace_and_erase(s, "unique-ret-val", fn_name, cmp);
        }
        s = next;
    }
    wc_all_devirted[csi] = true;
}
// tryUniqueRetValOpt
fn wpd_try_unique_ret_val_opt(bw: u64, csi: i32) -> bool {
    if bw != 1 { return false; }
    for pass in 2 {
        let is_one = pass == 0;
        let want: u64 = if is_one { 1 } else { 0 };
        var um: i64 = -1;
        var unique = true;
        for t in wt_ret.len {
            if wt_ret[t] == want {
                if um >= 0 { unique = false; break; }
                um = t;
            }
        }
        if !unique { continue; }
        let addr = wpd_member_addr(wt_bits[um], wt_off[um]);
        wpd_apply_unique_ret_val_opt(csi, wpd_fn_name(wt_fn[0]), is_one, addr);
        if wpd_remarks { for t in wt_devirt.len { wt_devirt[t] = true; } }
        return true;
    }
    return false;
}

// applyVirtualConstProp
fn wpd_apply_virtual_const_prop(csi: i32, fn_name: const u8[:], byte: i32, bit: i32) {
    var s = wc_first[csi];
    while s >= 0 {
        let next = wcs_next[s];
        let cb = wcs_cb[s];
        if wpd_mark_optimized(cb) {
            let rt = vals[cb].ty as i32;
            irb_set_before(cb);
            let addr = irb_gep(T_I8, wcs_vtable[s], [byte], 0, "", false);
            if ty_bits(rt) == 1 {
                let bits = irb_load(T_I8, addr, 1, false, "", false);
                let bab = irb_binop(OP_AND, bits, bit, "", false);
                let is_set = lt_icmp(P_NE, bab, c_int(T_I8, 0));
                wpd_replace_and_erase(s, "virtual-const-prop-1-bit", fn_name, is_set);
            } else {
                let v = irb_load(rt, addr, dl_align(rt, true), false, "", false);
                wpd_replace_and_erase(s, "virtual-const-prop", fn_name, v);
            }
        }
        s = next;
    }
    wc_all_devirted[csi] = true;
}

// DataLayout::getValueOrABITypeAlignment(GV->getAlign(), GV->getValueType())
fn wpd_gv_align(gv: i32) -> u64 {
    let g = glob_of(gv);
    if globs[g].align != 0 { return (1 as u64) << ((globs[g].align - 1) as u64); }
    return dl_align(globs[g].vty, true) as u64;
}

// tryVirtualConstProp
fn wpd_try_virtual_const_prop(slot: i32) -> bool {
    let f0 = wt_fn[0];
    if vals[f0].kind != VK_FUNC { return false; }
    let rt = ty_fn_ret(globs[glob_of(f0)].vty);
    if ty_kind(rt) != TK_INT { return false; }
    let bw = ty_bits(rt) as u64;
    if bw > 64 { return false; }
    let type_align = dl_align(rt, true) as u64;
    for t in wt_fn.len {
        let f = wt_fn[t];
        if vals[f].kind != VK_FUNC { return false; }
        if ig_is_declaration(f) || gv_is_interposable(f, true) { return false; }
        let me, rec = fa_check_function_memory_access(f, true);
        let _ = rec;
        if me != 0 { return false; }
        if func_nargs(f) == 0 || has_uses(func_arg(f, 0)) || ty_fn_ret(globs[glob_of(f)].vty) != rt { return false; }
        if type_align > wpd_gv_align(wb_gv[wt_bits[t]]) { return false; }
    }
    wpd_const_list(slot);
    var ks: i32[>..<] = [];
    for k in wpd_klist { ks.push(k); }
    for k in ks {
        var args: u64[>..<] = [];
        for x in wpd_k_args(k) { args.push(x); }
        if !wpd_try_evaluate_functions_with_args(args[..]) { continue; }
        let csi = wk_csi[k];
        if wpd_try_uniform_ret_val_opt(csi) { continue; }
        if wpd_try_unique_ret_val_opt(bw, csi) { continue; }
        let alloc_before = wpd_find_lowest_offset(false, bw);
        let alloc_after = wpd_find_lowest_offset(true, bw);
        var pad_before: u64 = 0;
        var pad_after: u64 = 0;
        for t in wt_fn.len {
            let pb = ((alloc_before + 7) / 8) as! i64 - (wt_allocated_before(t) as! i64) - 1;
            if pb > 0 { pad_before += pb as u64; }
            let pa = ((alloc_after + 7) / 8) as! i64 - (wt_allocated_after(t) as! i64) - 1;
            if pa > 0 { pad_after += pa as u64; }
        }
        let mn = if pad_before < pad_after { pad_before } else { pad_after };
        if mn > 128 { continue; }
        var ob: i64 = 0;
        var obit: u64 = 0;
        if pad_before <= pad_after {
            let a, b = wpd_set_before_return_values(alloc_before, bw);
            ob = a; obit = b;
        } else {
            let a, b = wpd_set_after_return_values(alloc_after, bw);
            ob = a; obit = b;
        }
        if wpd_remarks { for t in wt_devirt.len { wt_devirt[t] = true; } }
        let byte_c = c_int(T_I32, ob);
        let bit_c = c_int_u64(T_I8, (1 as u64) << obit);
        wpd_apply_virtual_const_prop(csi, wpd_fn_name(wt_fn[0]), byte_c, bit_c);
    }
    return true;
}

// applyICallBranchFunnel for one CallSiteInfo
fn wpd_apply_branch_funnel_csi(csi: i32, jt: i32, counts: f64&, counted: bool&) {
    if wc_all_devirted[csi] { return; }
    var olds: i32[>..<] = [];
    var news: i32[>..<] = [];
    var s = wc_first[csi];
    while s >= 0 {
        let cb = wcs_cb[s];
        let next = wcs_next[s];
        if position(olds, cb) >= 0 { s = next; continue; }
        let caller = inst_func(cb);
        let fs = fn_str_attr(caller, "target-features");
        if fs < 0 || attrs[fs].sval < 0 || find(sbytes(attrs[fs].sval), "+retpoline") < 0 { s = next; continue; }
        if wpd_remarks { wpd_emit_call_remark(cb, "branch-funnel", val_name(jt)); }
        let cfty = insts[inst_of(cb)].ty2;
        let at = ints.len as i32;
        ints.push(ty_fn_ret(cfty));
        ints.push(ty_ptr(0));
        let np = ty_fn_nparams(cfty);
        for k in np { ints.push(ty_fn_param(cfty, k)); }
        let nfty = ty_func_run(at, np + 2, ty_fn_vararg(cfty));
        irb_set_before(cb);
        var opsv: i32[>..<] = [wcs_vtable[s]];
        for k in cb_nargs(cb) { opsv.push(cb_arg(cb, k)); }
        if !ig_is_declaration(jt) {
            // the funnel's entry count: the call's share of the caller's entry count
            bfi_get(caller);
            let ec = bfi_freq(func_entry(caller));
            let has_cc, cc = fn_entry_count(caller);
            var call_count: f64 = 0.0;
            if ec != 0 && has_cc && cc != 0 {
                let call_freq = (bfi_freq(inst_parent(cb)) as f64) / (ec as f64);
                call_count = call_freq * (cc as f64);
            }
            counts += call_count;
            counted = true;
        }
        var nc: i32 = -1;
        if iop(cb) == OP_CALL {
            opsv.push(jt);
            nc = create_inst(OP_CALL, ty_fn_ret(nfty), opsv);
        } else if iop(cb) == OP_INVOKE {
            opsv.push(invoke_normal_dest(cb));
            opsv.push(invoke_unwind_dest(cb));
            opsv.push(jt);
            nc = create_inst(OP_INVOKE, ty_fn_ret(nfty), opsv);
        } else {
            wpd_fail("a branch funnel for a callbr");
        }
        insts[inst_of(nc)].ty2 = nfty;
        irb_insert(nc, "", false);
        insts[inst_of(nc)].cc = insts[inst_of(cb)].cc;
        // the attributes: function and return sets kept, Nest on the new first parameter, then the parameter sets
        let l = insts[inst_of(cb)].attrs;
        var sets: i32[>..<] = [alist_fn(l), alist_ret(l), aset_get([attr_enum(AK_Nest)])];
        var i: i64 = 0;
        while l != 0 && i + 2 < alists[l].n as i64 { sets.push(alist_param(l, i)); i++; }
        insts[inst_of(nc)].attrs = alist_get(sets);
        olds.push(cb);
        news.push(nc);
        wpd_unsafe_done(s);
        s = next;
    }
    // std::map<CallBase *, CallBase *> CallBases: replaced and erased (the order does not show)
    for o, k in olds { rauw(o, news[k]); inst_erase_from_parent(o); }
}

// tryICallBranchFunnel
fn wpd_try_icall_branch_funnel(m: i32, slot: i32) {
    let t = if modules[m].triple >= 0 { sbytes(modules[m].triple) } else { "" };
    if !starts_with(t, "x86_64-") && t != "x86_64" && !starts_with(t, "amd64-") { return; }
    if (wt_fn.len as u64) > flag_int("wholeprogramdevirt-branch-funnel-threshold", 10) as u64 { return; }
    var has_non_devirt = !wc_all_devirted[ws_csi[slot]];
    if !has_non_devirt {
        for k, q in wk_slot { if k == slot && !wc_all_devirted[wk_csi[q]] { has_non_devirt = true; } }
    }
    if !has_non_devirt { return; }
    for b in wt_bits { if gv_linkage(wb_gv[b]) == LK_AVAILABLE_EXTERNALLY { return; } }
    let pt = ty_ptr(0);
    let at = ints.len as i32;
    ints.push(T_VOID);
    ints.push(pt);
    let fty = ty_func_run(at, 2, true);
    let tid = ws_tid[slot];
    var jt: i32 = -1;
    if mds[tid].kind == MK_STRING {
        jt = ig_new_function(m, fty, LK_EXTERNAL, 0);
        module_append_global(jt);
        set_name(jt, str("__typeid_", sbytes(mds[tid].extra), "_", ws_off[slot], "_branch_funnel"));
        ig_set_visibility(jt, 1);
    } else {
        jt = ig_new_function(m, fty, LK_INTERNAL, 0);
        module_append_global(jt);
        set_name(jt, "branch_funnel");
    }
    func_update_iid(jt);
    // JT->addParamAttr(0, Nest)
    let g = glob_of(jt);
    let l = globs[g].attrs;
    globs[g].attrs = alist_get([alist_fn(l), alist_ret(l), aset_get([attr_enum(AK_Nest)])]);
    var argsv: i32[>..<] = [func_arg(jt, 0)];
    for q in wt_fn.len {
        argsv.push(wpd_member_addr(wt_bits[q], wt_off[q]));
        argsv.push(wt_fn[q]);
    }
    let bb = new_block(-1);
    func_append_block(jt, bb);
    globs[g].is_decl = 0;
    let intr = au_get_declaration(IID_icall_branch_funnel as i64, []);
    let ifty = globs[glob_of(intr)].vty;
    argsv.push(intr);
    let ci = create_inst(OP_CALL, T_VOID, argsv);
    insts[inst_of(ci)].ty2 = ifty;
    insts[inst_of(ci)].pred = 2;      // musttail
    block_append_inst(bb, ci);
    block_append_inst(bb, create_inst(OP_RET, T_VOID, []));
    // applyICallBranchFunnel
    var counts: f64 = 0.0;
    var counted = false;
    wpd_apply_branch_funnel_csi(ws_csi[slot], jt, counts, counted);
    wpd_const_list(slot);
    var ks: i32[>..<] = [];
    for k in wpd_klist { ks.push(k); }
    for k in ks { wpd_apply_branch_funnel_csi(wk_csi[k], jt, counts, counted); }
    if counted { fn_set_entry_count(jt, round_f64_u64(counts)); }
    let has_ec, ec = fn_entry_count(jt);
    let _ = ec;
    if !has_ec {
        // setExplicitlyUnknownFunctionEntryCount(*JT, DEBUG_TYPE)
        glob_set_md(jt, MDK_PROF, md_get(MK_TUPLE, -1, [md_string("unknown"), md_string("wholeprogramdevirt")], false));
    }
}
// std::round to uint64_t (half away from zero)
fn round_f64_u64(x: f64) -> u64 {
    if x <= 0.0 { return 0; }
    let f = x as u64;
    let r = x - (f as f64);
    return if r >= 0.5 { f + 1 } else { f };
}

// mustBeUnreachableFunction (no export summary)
fn wpd_must_be_unreachable_function(f: i32) -> bool {
    if flag_bool("wholeprogramdevirt-keep-unreachable-function", true) { return false; }
    if !ig_is_declaration(f) { return iop(block_terminator(func_entry(f))) == OP_UNREACHABLE; }
    return false;
}

// getFunctionAtVTableOffset: (function, the constant in the vtable)
fn wpd_function_at_vtable_offset(gv: i32, off: u64) -> i32, i32 {
    let p = get_pointer_at_offset(op(gv, 0), off, gv);
    if p < 0 { return -1, -1; }
    let c = strip_pointer_casts(p);
    var f: i32 = -1;
    if vals[c].kind == VK_FUNC { f = c; }
    else if vals[c].kind == VK_ALIAS && vals[op(c, 0)].kind == VK_FUNC { f = op(c, 0); }
    if f < 0 { return -1, -1; }
    return f, c;
}

// tryFindVirtualCallTargets
fn wpd_try_find_virtual_call_targets(ti: i64, byte_offset: u64) -> bool {
    wt_fn.clear(); wt_bits.clear(); wt_off.clear(); wt_ret.clear(); wt_devirt.clear();
    if ti < 0 { return false; }
    var mems: i32[>..<] = [];
    wpd_members(ti, mems);
    for q in mems {
        let gv = wb_gv[wm_bits[q]];
        if globs[glob_of(gv)].is_const == 0 { return false; }
        if wpd_vcall_visibility(gv) == 0 { return false; }
        let f, c = wpd_function_at_vtable_offset(gv, wm_off[q] + byte_offset);
        if f < 0 { return false; }
        if val_name(f) == "__cxa_pure_virtual" { continue; }
        if wpd_must_be_unreachable_function(f) { continue; }
        wt_fn.push(c);
        wt_bits.push(wm_bits[q]);
        wt_off.push(wm_off[q]);
        wt_ret.push(0);
        wt_devirt.push(false);
    }
    return wt_fn.len > 0;
}

// removeRedundantTypeTests
fn wpd_remove_redundant_type_tests() {
    for tt, k in wu_tt {
        if wu_n[k] == 0 { rauw(tt, c_true()); inst_erase_from_parent(tt); }
    }
}

// GlobalObject::copyMetadata(Other, Offset)
fn wpd_copy_metadata(dst: i32, src: i32, offset: u64) {
    let g = glob_of(src);
    let at = globs[g].md;
    let n = globs[g].nmd;
    var kinds: i32[>..<] = [];
    var nodes: i32[>..<] = [];
    for k in n { kinds.push(md_att[at + 2 * k]); nodes.push(md_att[at + 2 * k + 1]); }
    for k in kinds.len {
        let kind = kinds[k];
        let node = nodes[k];
        if offset != 0 && kind == MDK_TYPE {
            let oc = mds[md_op(node, 0)].extra;
            let no = c_int_u64(vals[oc].ty as i32, cint_lo(oc) + offset);
            glob_add_md(dst, MDK_TYPE, md_get(MK_TUPLE, -1, [md_value(no), md_op(node, 1)], false));
            continue;
        }
        if offset != 0 && kind == MDK_DBG { wpd_fail("rebuilding a vtable with debug info (the DIExpression offset)"); }
        glob_add_md(dst, kind, node);
    }
}

// rebuildGlobal
fn wpd_rebuild_global(m: i32, b: i32) {
    let nb = wb_len[wb_key(b, 0)];
    let na = wb_len[wb_key(b, 1)];
    if nb == 0 && na == 0 { return; }
    let gv = wb_gv[b];
    let g = glob_of(gv);
    let al = wpd_gv_align(gv) as i64;
    let nb2 = (nb + al - 1) / al * al;
    // Before.Bytes resized to the alignment, then reversed
    var before: i32[>..<] = [];
    for i in nb2 {
        let src = nb2 - 1 - i;
        let v = if src < nb { wb_get(wb_bytes, b, 0, src) } else { 0 };
        before.push(c_int(T_I8, v as i64));
    }
    var after: i32[>..<] = [];
    for i in na { after.push(c_int(T_I8, wb_get(wb_bytes, b, 1, i) as i64)); }
    let bty = ty_array(T_I8, nb2);
    let aty = ty_array(T_I8, na);
    let init = op(gv, 0);
    let inits: i32[3] = [c_aggregate(bty, before), init, c_aggregate(aty, after)];
    let sat = ints.len as i32;
    for c in inits { ints.push(vals[c].ty as i32); }
    let sty = ty_struct_run(sat, 3, false);
    let ninit = c_aggregate(sty, inits[..]);
    let ngv = ig_new_gvar(m, sty, globs[g].is_const != 0, LK_PRIVATE, ninit, 0, 0);
    ig_insert_global_before(ngv, gv);
    let ng = glob_of(ngv);
    globs[ng].section = globs[g].section;
    globs[ng].comdat = globs[g].comdat;
    globs[ng].align = globs[g].align;
    wpd_copy_metadata(ngv, gv, nb2 as u64);
    let ep = ce_gep(sty, ngv, [c_int(T_I32, 0), c_int(T_I32, 1)], GEP_INBOUNDS, -1);
    let ga = lt_new_alias(m, vals[init].ty as i32, gv_linkage(gv), "", ep);
    ig_set_visibility(ga, globs[g].vis);
    ig_take_name(ga, gv);
    rauw_with_constants(gv, ga);
    ig_erase_global(gv, false);
}

// ---------------------------------------------------------------------------------------------
// DevirtModule::run (no summaries, DevirtSpeculatively = false)

fn wpd_run(m: i32) -> bool {
    let act = flag_str("wholeprogramdevirt-summary-action");
    if (act.len > 0 && act != "none") || flag_str("wholeprogramdevirt-read-summary").len > 0 || flag_str("wholeprogramdevirt-write-summary").len > 0 {
        wpd_fail("summary import / export (-wholeprogramdevirt-summary-action, -read-summary, -write-summary)");
    }
    if flag_bool("devirtualize-speculatively", false) { wpd_fail("-devirtualize-speculatively"); }
    let chk = flag_str("wholeprogramdevirt-check");
    if chk.len > 0 && chk != "none" { wpd_fail("-wholeprogramdevirt-check"); }
    if flag_given("wholeprogramdevirt-skip") { wpd_fail("-wholeprogramdevirt-skip"); }
    let tt = lto_get_intrinsic_wpd(m, "llvm.type.test");
    let tcl = lto_get_intrinsic_wpd(m, "llvm.type.checked.load");
    let tclr = lto_get_intrinsic_wpd(m, "llvm.type.checked.load.relative");
    let assume = lto_get_intrinsic_wpd(m, "llvm.assume");
    let used_tt = tt >= 0 && has_uses(tt);
    let used_assume = assume >= 0 && has_uses(assume);
    if (!used_tt || !used_assume) && !(tcl >= 0 && has_uses(tcl)) && !(tclr >= 0 && has_uses(tclr)) { return false; }
    wpd_reset();
    wpd_remarks = wpd_are_remarks_enabled(m);
    wpd_build_type_identifier_map(m);
    if tt >= 0 && assume >= 0 { wpd_scan_type_test_users(tt); }
    if tcl >= 0 { wpd_scan_type_checked_load_users(tcl); }
    if tclr >= 0 { wpd_scan_type_checked_load_users(tclr); }
    if wti_tid.len == 0 { return true; }
    var did_vcp = false;
    let nslots = ws_tid.len;
    for s in nslots {
        let slot = s as i32;
        let ti = wpd_tid_index(ws_tid[slot]);
        if wpd_try_find_virtual_call_targets(ti, ws_off[slot]) {
            let single = wpd_try_single_impl_devirt(slot);
            if !single {
                if wpd_try_virtual_const_prop(slot) { did_vcp = true; }
                wpd_try_icall_branch_funnel(m, slot);
            }
            if wpd_remarks {
                for t in wt_fn.len {
                    if !wt_devirt[t] { continue; }
                    let nm = val_name(wt_fn[t]);
                    var found = false;
                    let id = intern(nm);
                    for x, k in wpd_dt_name { if x == id { wpd_dt_gv[k] = wt_fn[t]; found = true; } }
                    if !found { wpd_dt_name.push(id); wpd_dt_gv.push(wt_fn[t]); }
                }
            }
        }
    }
    if wpd_remarks {
        // std::map<std::string, GlobalValue *>: by name
        var order: i64[>..<] = [];
        for k in wpd_dt_name.len { order.push(k); }
        var a: i64 = 1;
        while a < order.len {
            let x = order[a];
            var b = a;
            while b > 0 && str_less(sbytes(wpd_dt_name[x]), sbytes(wpd_dt_name[order[b - 1]])) { order[b] = order[b - 1]; b--; }
            order[b] = x;
            a++;
        }
        for k in order {
            var f = wpd_dt_gv[k];
            if vals[f].kind == VK_ALIAS { f = op(f, 0); }
            wpd_emit_fn_remark(f, sbytes(wpd_dt_name[k]));
        }
    }
    wpd_remove_redundant_type_tests();
    if did_vcp { for b in wb_gv.len { wpd_rebuild_global(m, b as i32); } }
    var gv = modules[m].first_gvar;
    while gv >= 0 { wpd_glob_erase_md(gv, MDK_VCALL_VISIBILITY); gv = globs[glob_of(gv)].next; }
    for c in wpd_ptrauth_removed { inst_erase_from_parent(c); }
    return true;
}

// StringRef / std::string operator< (bytewise)
fn str_less(a: const u8[:], b: const u8[:]) -> bool {
    var k: i64 = 0;
    while k < a.len && k < b.len {
        if a[k] != b[k] { return a[k] < b[k]; }
        k++;
    }
    return a.len < b.len;
}

// Intrinsic::getDeclarationIfExists for a non-overloaded intrinsic
fn lto_get_intrinsic_wpd(m: i32, name: const u8[:]) -> i32 {
    let f = symtab_lookup(modules[m].symtab, intern(name));
    if f < 0 || vals[f].kind != VK_FUNC { return -1; }
    return f;
}
