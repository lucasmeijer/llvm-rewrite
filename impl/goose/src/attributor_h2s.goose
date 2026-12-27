// AAHeapToStackFunction: a port of its part of llvm/lib/Transforms/IPO/AttributorAttributes.cpp. The
// initialization is ported (it registers the simplification callbacks of the allocation and free calls); a
// function with a removable allocation fails loudly (the conversion itself is not ported yet).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import local;
import memorybuiltins;
import tli;
import attributor;
import attributor_query;
import attributor_aas;

// aas[i].h0: the allocation calls (MapVector keys, insertion order), h1: the deallocation calls
recursive fn h2s_initialize(i: i32) {
    let allocs = av_new();
    let deallocs = av_new();
    aas[i].h0 = allocs;
    aas[i].h1 = deallocs;
    let f = irp_anchor_scope(aas[i].pos);
    tli_cur_fn = f;
    var uai = false;
    atr_check_call_like(i, uai, false, true) { cb =>
        let fo = get_freed_operand(cb);
        if fo >= 0 { av_insert(deallocs, cb as i64); }
        else if is_removable_alloc(cb) && mb_initial_value_of_allocation(cb, T_I8) >= 0 { av_insert(allocs, cb as i64); }
        true
    };
    for k in av_len(allocs) { atr_register_simplification_callback(irp_cs_returned(av_geti(allocs, k)), SCB_NULL, -1); }
    for k in av_len(deallocs) { atr_register_simplification_callback(irp_cs_returned(av_geti(deallocs, k)), SCB_NULL, -1); }
}
recursive fn h2s_update(i: i32) -> bool {
    if av_len(aas[i].h0) > 0 { atr_not_ported("AAHeapToStack's conversion (a function with a removable allocation)"); }
    return false;
}
fn h2s_manifest(i: i32) -> bool { return false; }
// isAssumedHeapToStack / isAssumedHeapToStackRemovedFree
fn h2s_is_assumed_heap_to_stack(i: i32, cb: i32) -> bool { if av_len(aas[i].h0) > 0 { atr_not_ported("AAHeapToStack queries"); } return false; }
fn h2s_is_assumed_removed_free(i: i32, cb: i32) -> bool { if av_len(aas[i].h0) > 0 { atr_not_ported("AAHeapToStack queries"); } return false; }
