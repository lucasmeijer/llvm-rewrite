// AddDiscriminatorsPass: port of llvm/lib/Transforms/Utils/AddDiscriminators.cpp (and
// DILocation::cloneWithBaseDiscriminator, llvm/include/llvm/IR/DebugInfoMetadata.h).
// -enable-fs-discriminator fails loudly (flow-sensitive discriminators are not ported).
import std;
import ir;
import irutil;
import instinfo;
import dinfo;
import mem2reg;
import discriminator;
import remarks;
import flags;
import scev;

// DILocation::cloneWithBaseDiscriminator(D): (ok, location)
fn dil_clone_with_base_discriminator(dl: i32, d: u32) -> bool, i32 {
    let cur = dil_discriminator(dl);
    if dsc_is_pseudo_probe(cur) { return true, dl; }
    let bd, df, ci = dsc_decode(cur);
    if d == bd { return true, dl; }
    let ok, enc = dsc_encode(d, df, ci);
    if !ok { return false, -1; }
    return true, dil_clone_with_discriminator(dl, enc);
}

// isa<IntrinsicInst>: a call whose callee is an intrinsic function
fn ad_is_intrinsic(i: i32) -> bool {
    if iop(i) != OP_CALL { return false; }
    let c = cb_callee(i);
    return c >= 0 && vals[c].kind == VK_FUNC && globs[glob_of(c)].intrinsic != 0;
}
fn ad_should_have_discriminator(i: i32) -> bool {
    return !ad_is_intrinsic(i) || is_mem_intrinsic_id(inst_iid(i));
}

// Location = (filename, line): the filename's MDString id (uniqued, so equal strings are equal ids)
fn ad_loc_key(dl: i32) -> u64 {
    let f = rm_loc_file(dl);
    var fs: i32 = -1;
    if f >= 0 { fs = di_slot(f, "filename"); }
    return hk2(fs, di_int(dl, "line") as! i32);
}

var ad_lbm = hm_new();     // (Location, block) -> 1: LBM's sets
var ad_lbm_n = hm_new();   // Location -> number of blocks in LBM[L]
var ad_ldm = hm_new();     // Location -> discriminator (LDM)
var ad_calls = hm_new();   // CallLocations of the current block
var ad_keys: u64[>..];     // Location keys by id
var ad_key_id = hm_new();  // Location key -> id

fn ad_loc_id(k: u64) -> i32 {
    let j = hm_get(ad_key_id, k, -1);
    if j >= 0 { return j as i32; }
    let n = ad_keys.len as i32;
    ad_keys.push(k);
    hm_put(ad_key_id, k, n as i64);
    return n;
}

fn add_discriminators_run(fv: i32) -> u32 {
    if flag_bool("no-discriminators", false) || dinfo_func_subprogram(fv) < 0 { return PA_ALL; }
    if flag_bool("enable-fs-discriminator", false) { fatal("add-discriminators: -enable-fs-discriminator is not ported yet"); }
    hm_clear(ad_lbm);
    hm_clear(ad_lbm_n);
    hm_clear(ad_ldm);
    hm_clear(ad_key_id);
    ad_keys.resize(0);
    var changed = false;
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let ni = inst_next(i);
            if ad_should_have_discriminator(i) {
                let dl = inst_get_md(i, 0);
                if dl >= 0 {
                    let l = ad_loc_id(ad_loc_key(dl));
                    let k = hk2(l, bb);
                    let inserted = !hm_has(ad_lbm, k);
                    if inserted {
                        hm_put(ad_lbm, k, 1);
                        hm_put(ad_lbm_n, l as u64, hm_get(ad_lbm_n, l as u64, 0) + 1);
                    }
                    if hm_get(ad_lbm_n, l as u64, 0) != 1 {
                        var d = hm_get(ad_ldm, l as u64, 0);
                        if inserted { d++; hm_put(ad_ldm, l as u64, d); }
                        let ok, nd = dil_clone_with_base_discriminator(dl, (d & 0xFFFFFFFF) as! u32);
                        if ok { inst_set_md(i, 0, nd); }
                        changed = true;
                    }
                }
            }
            i = ni;
        }
        bb = block_next(bb);
    }
    bb = func_first_block(fv);
    while bb >= 0 {
        hm_clear(ad_calls);
        var i = block_first(bb);
        while i >= 0 {
            let ni = inst_next(i);
            let o = iop(i);
            if o == OP_INVOKE || (o == OP_CALL && !ad_is_intrinsic(i)) {
                let dl = inst_get_md(i, 0);
                if dl >= 0 {
                    let l = ad_loc_id(ad_loc_key(dl));
                    if hm_has(ad_calls, l as u64) {
                        let d = hm_get(ad_ldm, l as u64, 0) + 1;
                        hm_put(ad_ldm, l as u64, d);
                        let ok, nd = dil_clone_with_base_discriminator(dl, (d & 0xFFFFFFFF) as! u32);
                        if ok { inst_set_md(i, 0, nd); changed = true; }
                    } else {
                        hm_put(ad_calls, l as u64, 1);
                    }
                }
            }
            i = ni;
        }
        bb = block_next(bb);
    }
    return if changed { PA_NONE } else { PA_ALL };
}
