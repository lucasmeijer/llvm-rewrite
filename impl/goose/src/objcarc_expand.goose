// ObjCARCExpand: replaces the uses of forwarding ARC calls (retain, autorelease and friends) with their argument,
// to help the optimizer. Port of llvm/lib/Transforms/ObjCARC/ObjCARCExpand.cpp (runImpl, ObjCARCExpandPass::run).
import std;
import ir;
import irutil;
import flags;
import objcarc_util;

// runImpl(F): changed?
fn objcarc_expand_run(fv: i32) -> bool {
    if !flag_bool("enable-objc-arc-opts", true) { return false; }
    if !arc_module_has_arc(globs[glob_of(fv)].module) { return false; }
    var changed = false;
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            let k = arc_basic_kind(i);
            if k == ARC_RETAIN || k == ARC_RETAIN_RV || k == ARC_AUTORELEASE || k == ARC_AUTORELEASE_RV ||
               k == ARC_FUSED_RETAIN_AUTORELEASE || k == ARC_FUSED_RETAIN_AUTORELEASE_RV {
                changed = true;
                rauw(i, cb_arg(i, 0));
            }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    return changed;
}
