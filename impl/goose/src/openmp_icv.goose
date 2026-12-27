// AAICVTracker: a port of its part of llvm/lib/Transforms/IPO/OpenMPOpt.cpp (AAICVTrackerFunction,
// AAICVTrackerFunctionReturned, AAICVTrackerCallSite, AAICVTrackerCallSiteReturned). Only ICV_nthreads is
// trackable (TrackableICVs).
//
// Slots: the function position keeps ICVReplacementValuesMap[ICV_nthreads] (a DenseMap<Instruction *, Value *>,
// only looked up) as h0 = instructions, h1 = values (-1 nullptr). The other positions keep their
// std::optional<Value *> in u0 (OV_NOVAL: std::nullopt, -1: nullptr).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_omp_kinds;
import attributor;
import attributor_query;
import attributor_aas;
import attributor_pv;
import attributor_cleanup;
import openmp_opt;

fn icv_construct(i: i32) {
    if aas[i].pk == IPK_FUNCTION { aas[i].h0 = av_new(); aas[i].h1 = av_new(); }
    aas[i].u0 = OV_NOVAL as i64 as u64;
}
fn icv_opt(i: i32) -> i32 { aas[i].u0 as i64 as i32 }
fn icv_set_opt(i: i32, v: i32) { aas[i].u0 = v as i64 as u64; }
fn icv_map_find(i: i32, x: i32) -> i64 { av_find(aas[i].h0, x as i64) }
// ValuesMap.insert(pair): true if new
fn icv_map_insert(i: i32, x: i32, v: i32) -> bool {
    if icv_map_find(i, x) >= 0 { return false; }
    av_push(aas[i].h0, x as i64);
    av_push(aas[i].h1, v as i64);
    return true;
}

// AAICVTrackerCallSite::initialize: the getter of a trackable ICV
fn icv_initialize(i: i32) {
    if aas[i].pk != IPK_CALL_SITE { return; }
    let g = ICV_GETTERS[ICV_nthreads];
    let d = omp_rfi_decl[g];
    if d >= 0 && d == irp_assoc_fn(aas[i].pos) { return; }
    aa_pessimistic(i);
}

// getValueForCall (q: the AAICVTrackerFunction)
recursive fn icv_get_value_for_call(q: i32, x: i32) -> i32 {
    if !is_inst(x) || !is_callbase(x) { return OV_NOVAL; }
    if call_has_fn_str_attr(x, "no_openmp") || call_has_fn_str_attr(x, "no_openmp_routines") || call_has_fn_str_attr(x, "no_openmp_constructs") { return OV_NOVAL; }
    let getter = omp_rfi_decl[ICV_GETTERS[ICV_nthreads]];
    let setter = omp_rfi_decl[ICV_SETTERS[ICV_nthreads]];
    let cf = called_function(x);
    if cf < 0 { return -1; }
    if cf == getter { return OV_NOVAL; }
    if cf == setter {
        let k = icv_map_find(q, x);
        if k >= 0 { return av_geti(aas[q].h1, k); }
        return -1;
    }
    if func_is_decl(cf) { return -1; }
    let a = atr_get_aa(AAK_ICV_TRACKER, irp_cs_returned(x), q, DEP_REQUIRED);
    if a < 0 { omp_fail("an AAICVTracker that cannot be created"); }
    if aa_is_assumed_bool(a) {
        let urv = icv_opt(a);
        if urv == OV_NOVAL || (urv >= 0 && atr_is_valid_at_position(urv, x)) { return urv; }
    }
    return -1;
}

// AAICVTrackerFunction::getReplacementValue
recursive fn icv_get_replacement_value(q: i32, ii: i32) -> i32 {
    let k0 = icv_map_find(q, ii);
    if k0 >= 0 { return av_geti(aas[q].h1, k0); }
    let wl = av_new();
    let visited = av_new();
    av_push(wl, ii as i64);
    var repl = OV_NOVAL;
    while av_len(wl) > 0 {
        var cur = av_pop(wl) as i32;
        if !av_insert(visited, cur as i64) { continue; }
        let cbb = inst_parent(cur);
        loop {
            cur = inst_prev(cur);
            if cur < 0 { break; }
            let k = icv_map_find(q, cur);
            if k >= 0 {
                let nv = av_geti(aas[q].h1, k);
                if repl == OV_NOVAL { repl = nv; break; }
                if repl != nv { return -1; }
                break;
            }
            let nv = icv_get_value_for_call(q, cur);
            if nv == OV_NOVAL { continue; }
            if repl == OV_NOVAL { repl = nv; break; }
            if repl != nv { return -1; }
        }
        if cbb == inst_parent(ii) && repl != OV_NOVAL { return repl; }
        each_pred(cbb) { p => let t = block_terminator(p); if t >= 0 { av_push(wl, t as i64); } };
    }
    return repl;
}

recursive fn icv_update(i: i32) -> bool {
    let pk = aas[i].pk;
    if pk == IPK_FUNCTION { return icv_update_function(i); }
    if pk == IPK_RETURNED {
        let fa = atr_get_aa(AAK_ICV_TRACKER, irp_function(irp_anchor_scope(aas[i].pos)), i, DEP_REQUIRED);
        if fa < 0 || !aa_is_assumed_bool(fa) { aa_pessimistic(i); return true; }
        var unique = OV_NOVAL;
        var uai = false;
        let ops: i64[1] = [OP_RET];
        let ok = atr_check_insts(i, ops[..], uai, true, false) { x =>
            let nv = icv_get_replacement_value(fa, x);
            var good = true;
            if unique != OV_NOVAL && unique != nv { good = false; } else { unique = nv; }
            good
        };
        if !ok { unique = -1; }
        if unique == icv_opt(i) { return false; }
        icv_set_opt(i, unique);
        return true;
    }
    if pk == IPK_CALL_SITE {
        let fa = atr_get_aa(AAK_ICV_TRACKER, irp_function(irp_anchor_scope(aas[i].pos)), i, DEP_REQUIRED);
        if fa < 0 || !aa_is_assumed_bool(fa) { aa_pessimistic(i); return true; }
        let nv = icv_get_replacement_value(fa, irp_ctx_i(aas[i].pos));
        if nv == icv_opt(i) { return false; }
        icv_set_opt(i, nv);
        return true;
    }
    // IPK_CS_RETURNED
    let ra = atr_get_aa(AAK_ICV_TRACKER, irp_returned(irp_assoc_fn(aas[i].pos)), i, DEP_REQUIRED);
    if ra < 0 || !aa_is_assumed_bool(ra) { aa_pessimistic(i); return true; }
    let nv = icv_opt(ra);
    if nv == icv_opt(i) { return false; }
    icv_set_opt(i, nv);
    return true;
}

// AAICVTrackerFunction::updateImpl
recursive fn icv_update_function(i: i32) -> bool {
    var changed = false;
    let f = irp_anchor_scope(aas[i].pos);
    let sr = ICV_SETTERS[ICV_nthreads];
    omp_foreach_use_in(sr, f) { u, uf =>
        let ci = omp_call_if_regular_call_use(u, -1);
        if ci >= 0 { if icv_map_insert(i, ci, cb_arg(ci, 0)) { changed = true; } }
        false
    };
    var uai = false;
    let ops: i64[1] = [OP_CALL];
    atr_check_insts(i, ops[..], uai, true, false) { x =>
        let rv = icv_get_value_for_call(i, x);
        if rv != OV_NOVAL { if icv_map_insert(i, x, rv) { changed = true; } }
        true
    };
    if changed { icv_map_insert(i, block_first(func_entry(f)), -1); }
    return changed;
}

// AAICVTrackerCallSite::manifest
fn icv_manifest(i: i32) -> bool {
    if aas[i].pk != IPK_CALL_SITE { return false; }
    let v = icv_opt(i);
    if v < 0 { return false; }
    let cb = irp_ctx_i(aas[i].pos);
    atr_change_after_manifest(irp_inst(cb), v, true);
    atr_delete_inst_after_manifest(cb);
    return true;
}
