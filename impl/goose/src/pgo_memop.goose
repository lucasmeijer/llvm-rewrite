// pgo_memop: memory intrinsic size specialization from value profiles (pgo-memop-opt, PGOMemOPSizeOpt). Ported
// from llvm/lib/Transforms/Instrumentation/PGOMemOPSizeOpt.cpp (MemOPSizeOpt::perform, visitMemIntrinsic,
// visitCallInst, isProfitable, getScaledCount, PGOMemOPSizeOptImpl, PGOMemOPSizeOpt::run) with
// InstrProfIsSingleValRange (llvm/include/llvm/ProfileData/InstrProfData.inc).
// The DominatorTree updates are not ported: the pass drops the cached tree instead (it is recomputed on demand,
// which gives the same tree).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_tli;
import tli;
import memloc;
import bfi;
import psi;
import sroa;
import domtree;
import pgo_gen;
import pgo_use;
import pgo_icp;

// InstrProfIsSingleValRange
fn pm_single_val_range(v: u64) -> bool {
    if v <= 8 { return true; }
    return (v & (v - 1)) == 0;
}
// isProfitable(Count, TotalCount)
fn pm_profitable(c: u64, total: u64) -> bool {
    if c < flag_u64("pgo-memop-count-threshold", 1000) { return false; }
    if c < total * flag_u64("pgo-memop-percent-threshold", 40) / 100 { return false; }
    return true;
}
// getScaledCount(Count, Num, Denom)
fn pm_scaled(c: u64, num: u64, den: u64) -> u64 {
    if !flag_bool("pgo-memop-scale-count", true) { return c; }
    // SaturatingMultiply
    var p: u64 = 0;
    if c != 0 && num > 0xFFFFFFFFFFFFFFFF / c { p = 0xFFFFFFFFFFFFFFFF; } else { p = c * num; }
    return p / den;
}

var pm_vd_val: u64[>..<];
var pm_vd_cnt: u64[>..<];

// getValueProfDataFromInst(I, IPVK_MemOPSize, MaxNumVals, TotalCount)
fn pm_value_prof_data(i: i32, maxn: i64) -> u64 {
    pm_vd_val.clear(); pm_vd_cnt.clear();
    let md = inst_get_md(i, MDK_PROF);
    if md < 0 || mds[md].nops < 5 || !pd_md_string_is(md_op(md, 0), "VP") { return 0; }
    let ko = md_op(md, 1);
    if ko < 0 || mds[ko].kind != MK_VALUE || vals[mds[ko].extra].kind != VK_CINT || cint_lo(mds[ko].extra) != 1 { return 0; }
    let to = md_op(md, 2);
    if to < 0 || mds[to].kind != MK_VALUE || vals[mds[to].extra].kind != VK_CINT { return 0; }
    let total = cint_lo(mds[to].extra);
    let n = mds[md].nops as i64;
    var k: i64 = 3;
    while k + 1 < n {
        if pm_vd_val.len >= maxn { break; }
        let vo = md_op(md, k);
        let co = md_op(md, k + 1);
        if vo < 0 || co < 0 || mds[vo].kind != MK_VALUE || mds[co].kind != MK_VALUE || vals[mds[vo].extra].kind != VK_CINT || vals[mds[co].extra].kind != VK_CINT {
            pm_vd_val.clear(); pm_vd_cnt.clear();
            return total;
        }
        let c = cint_lo(mds[co].extra);
        k += 2;
        if c == 0xFFFFFFFFFFFFFFFF { continue; }
        pm_vd_val.push(cint_lo(mds[vo].extra));
        pm_vd_cnt.push(c);
    }
    return total;
}

// MemOPSizeOpt::perform(MO)
fn pm_perform(mi: i32) -> bool {
    let id = inst_iid(mi) as i64;
    let is_mi = pg_is_mem_intrinsic(id);
    if id == IID_memmove { return false; }
    if !is_mi && !pg_memop_memcmp_bcmp() { return false; }
    let total0 = pm_value_prof_data(mi, 22);
    if pm_vd_val.len == 0 { return false; }
    var actual = total0;
    let saved_total = total0;
    let scale = flag_bool("pgo-memop-scale-count", true);
    if scale {
        let ok, c = bfi_block_profile_count(inst_parent(mi));
        if !ok { return false; }
        actual = c;
    }
    if actual < flag_u64("pgo-memop-count-threshold", 1000) { return false; }
    if total0 == 0 { return false; }
    let total = actual;
    var remain = total;
    var saved_remain = saved_total;
    var size_ids: u64[>..<] = [];
    var case_counts: u64[>..<] = [];
    var maxc: u64 = 0;
    var version: i64 = 0;
    case_counts.push(0);
    var rem_val: u64[>..<] = [];
    var rem_cnt: u64[>..<] = [];
    let maxv = flag_int("pgo-memop-max-version", 3);
    let max_opt = flag_u64("memop-value-prof-max-opt-size", 128);
    let n = pm_vd_val.len;
    var i: i64 = 0;
    while i < n {
        let v = pm_vd_val[i];
        var c = pm_vd_cnt[i];
        if scale { c = pm_scaled(c, actual, saved_total); }
        if !pm_single_val_range(v) || (v as! i64) > (max_opt as! i64) { rem_val.push(v); rem_cnt.push(pm_vd_cnt[i]); i++; continue; }
        if !pm_profitable(c, remain) {
            for j in i..n { rem_val.push(pm_vd_val[j]); rem_cnt.push(pm_vd_cnt[j]); }
            break;
        }
        size_ids.push(v);
        case_counts.push(c);
        if c > maxc { maxc = c; }
        remain = remain - c;
        saved_remain = saved_remain - pm_vd_cnt[i];
        version++;
        if version >= maxv && maxv != 0 {
            for j in i + 1..n { rem_val.push(pm_vd_val[j]); rem_cnt.push(pm_vd_cnt[j]); }
            break;
        }
        i++;
    }
    if version == 0 { return false; }
    case_counts[0] = remain;
    if remain > maxc { maxc = remain; }
    let bb = inst_parent(mi);
    let fv = block_func(bb);
    let orig_freq = bfi_freq(bb);
    // SplitBlock(BB, MO.I, DT) and SplitBlock(DefaultBB, next, DT): Old->getName() + ".split"
    let def = split_block(bb, mi, str(val_name(bb), ".split"));
    let nx = inst_next(mi);
    if nx < 0 { fatal("internal: pgo-memop-opt: a memop at the end of its block"); }
    let merge = split_block(def, nx, str(val_name(def), ".split"));
    set_name(merge, "MemOP.Merge");
    bfi_set_freq(merge, orig_freq);
    set_name(def, "MemOP.Default");
    inst_erase_from_parent(block_terminator(bb));
    let size_var = cb_arg(mi, 2);
    let sw = create_inst(OP_SWITCH, T_VOID, [size_var, def]);
    grow_ops(sw, 2 + 2 * size_ids.len);
    block_append_inst(bb, sw);
    let mty = vals[mi].ty;
    var phi: i32 = -1;
    if mty != T_VOID {
        irb_set_at(merge, first_non_phi(merge), false);
        irb_set_prefix("");
        phi = irb_phi(mty, size_ids.len + 1, "MemOP.RVMerge");
        rauw(mi, phi);
        phi_add_incoming(phi, mi, def);
    }
    inst_erase_md(mi, MDK_PROF);
    if saved_remain > 0 || version != n {
        // annotateValueSite(M, I, RemainingVDs, SavedRemainCount, IPVK_MemOPSize, VDs.size())
        pm_vd_val.clear(); pm_vd_cnt.clear();
        for k in rem_val.len { pm_vd_val.push(rem_val[k]); pm_vd_cnt.push(rem_cnt[k]); }
        pm_annotate(mi, saved_remain, n);
    }
    let lt = vals[size_var].ty;
    for sid in size_ids {
        var nm: u8[>..] = [];
        nm.append("MemOP.Case.");
        format_u64_dec(nm, sid);
        let cbb = create_block_before(fv, def, nm[..]);
        let nmo = inst_clone(mi);
        set_op(nmo, 2, c_int(lt, sid as! i64));
        block_append_inst(cbb, nmo);
        block_append_inst(cbb, create_inst(OP_BR, T_VOID, [merge]));
        sw_add_case_raw(sw, c_int(lt, sid as! i64), cbb);
        if mty != T_VOID { phi_add_incoming(phi, nmo, cbb); }
    }
    dt_invalidate(fv, DT_DOM);
    if maxc != 0 { pu_set_prof_metadata(sw, case_counts[..], maxc); }
    return true;
}

// annotateValueSite(M, Inst, VDs (pm_vd_*), Sum, IPVK_MemOPSize, MaxMDCount)
fn pm_annotate(inst: i32, sum: u64, max_md: i64) {
    if pm_vd_val.len == 0 { return; }
    var opsv: i32[>..<] = [];
    opsv.push(md_string("VP"));
    opsv.push(md_value(c_int(T_I32, 1)));
    opsv.push(md_value(c_int(T_I64, sum as! i64)));
    var mdc = max_md;
    var zero: u64 = 0;
    var seen: u64[>..<] = [];
    for j in pm_vd_val.len {
        let v = pm_vd_val[j];
        let c = pm_vd_cnt[j];
        var dup = false;
        for x in seen { if x == v { dup = true; } }
        if !dup { seen.push(v); }
        if v != 0 && dup { continue; }
        if v == 0 { zero = zero + c; }
        else { opsv.push(md_value(c_int(T_I64, v as! i64))); opsv.push(md_value(c_int(T_I64, c as! i64))); }
        mdc = mdc - 1;
        if mdc == 0 { break; }
    }
    if zero != 0 { opsv.push(md_value(c_int(T_I64, 0))); opsv.push(md_value(c_int(T_I64, zero as! i64))); }
    if opsv.len >= 5 { inst_set_md(inst, MDK_PROF, md_get(MK_TUPLE, -1, opsv, false)); }
}

// PGOMemOPSizeOpt::run
fn pgo_memop_opt_run(fv: i32) -> u32 {
    if flag_bool("disable-memop-opt", false) { return PA_ALL; }
    if func_has_fn_attr(fv, AK_OptimizeForSize) || func_has_fn_attr(fv, AK_MinSize) { return PA_ALL; }
    tli_cur_fn = fv;
    bfi_get(fv);
    // visit(Func): the work list
    var wl: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if iop(i) == OP_CALL {
                let id = inst_iid(i) as i64;
                if pg_is_mem_intrinsic(id) {
                    if vals[cb_arg(i, 2)].kind != VK_CINT { wl.push(i); }
                } else {
                    let lf = ml_call_libfunc(i);
                    if (lf == LF_memcmp || lf == LF_bcmp) && vals[cb_arg(i, 2)].kind != VK_CINT { wl.push(i); }
                }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    var changed = false;
    for mi in wl { if pm_perform(mi) { changed = true; } }
    if !changed { return PA_ALL; }
    return PA_NONE;
}
