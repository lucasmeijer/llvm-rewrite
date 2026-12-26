// Pseudo probes: port of llvm/lib/Transforms/IPO/SampleProfileProbe.cpp (SampleProfileProber: computeBlocksToIgnore,
// findUnreachableBlocks, findInvokeNormalDests, getOriginalTerminator, computeCFGHash, computeProbeId,
// instrumentOneFunc; SampleProfileProbePass, PseudoProbeUpdatePass), computeEHOnlyBlocks
// (llvm/include/llvm/Analysis/EHUtils.h), llvm/lib/IR/PseudoProbe.cpp (extractProbe, setProbeDistributionFactor),
// PseudoProbeDwarfDiscriminator (llvm/include/llvm/IR/PseudoProbe.h) and the PseudoProbeManager of
// llvm/include/llvm/Transforms/Utils/SampleProfileLoaderBaseImpl.h.
// Not ported (fail loudly): -verify-pseudo-probe.
import std;
import ir;
import irutil;
import instinfo;
import analyses;
import flags;
import scev;
import md5;
import dinfo;
import mem2reg;
import discriminator;
import sroa;
import autoupgrade;
import debugify;
import pgo_gen;
import psi;
import bfi;
import sample_prof;
import add_discriminators;

// ---------------------------------------------------------------------------------------------
// PseudoProbeDwarfDiscriminator

fn ppd_pack(index: u32, ty: u32, flags: u32, factor: u32, has_base: bool, base: u32) -> u32 {
    var v = (index << 3) | (factor << 19) | (ty << 26) | 0x7;
    if index <= 0x1FFF && has_base && base <= 0x7 { v = v | ((1 as u32) << 28) | (base << 16); }
    return v;
}
fn ppd_base_encoded(v: u32) -> bool { (v & 0x10000000) != 0 }
fn ppd_index(v: u32) -> u32 { if ppd_base_encoded(v) { (v >> 3) & 0x1FFF } else { (v >> 3) & 0xFFFF } }
fn ppd_type(v: u32) -> u32 { (v >> 26) & 0x3 }
fn ppd_attr(v: u32) -> u32 { (v >> 29) & 0x7 }
fn ppd_factor(v: u32) -> u32 { (v >> 19) & 0x7F }
// DILocation::getBaseDiscriminator (getBaseDiscriminatorFromDiscriminator, no FS discriminators): a pseudo-probe
// discriminator gives its dwarf base discriminator if encoded, else its probe index
fn pp_base_discriminator(dl: i32) -> u32 {
    let d = dil_discriminator(dl);
    if dsc_is_pseudo_probe(d) {
        if ppd_base_encoded(d) { return (d >> 16) & 0x7; }
        return ppd_index(d);
    }
    return dsc_unsigned_from_prefix(d);
}

// ---------------------------------------------------------------------------------------------
// extractProbe: (has probe, id, type, attr, discriminator, factor)

var pp_id: u32 = 0;
var pp_type: u32 = 0;
var pp_attr: u32 = 0;
var pp_disc: u32 = 0;
var pp_factor: f32 = 1.0;
fn pp_is_probe_inst(i: i32) -> bool { iop(i) == OP_CALL && inst_iid(i) == IID_pseudoprobe }
fn pp_cint(v: i32) -> u64 { if vals[v].kind == VK_CINT { cint_lo(v) } else { 0 } }
fn pp_extract(i: i32) -> bool {
    if pp_is_probe_inst(i) {
        pp_id = (pp_cint(op(i, 1)) & 0xFFFFFFFF) as u32;
        pp_type = 0;
        pp_attr = (pp_cint(op(i, 2)) & 0xFFFFFFFF) as u32;
        // getZExtValue() / (float)UINT64_MAX
        let umax: u64 = 0xFFFFFFFFFFFFFFFF;
        pp_factor = (pp_cint(op(i, 3)) as f32) / (umax as f32);
        pp_disc = 0;
        let dl = inst_get_md(i, MDK_DBG);
        if dl >= 0 { pp_disc = dil_discriminator(dl); }
        return true;
    }
    if is_callbase(i) && !ad_is_intrinsic_cb(i) {
        let dl = inst_get_md(i, MDK_DBG);
        if dl < 0 { return false; }
        let d = dil_discriminator(dl);
        if !dsc_is_pseudo_probe(d) { return false; }
        pp_id = ppd_index(d);
        pp_type = ppd_type(d);
        pp_attr = ppd_attr(d);
        pp_factor = (ppd_factor(d) as f32) / (100 as f32);
        pp_disc = 0;
        return true;
    }
    return false;
}
// isa<IntrinsicInst> for any call base (an invoke is never an IntrinsicInst)
fn ad_is_intrinsic_cb(i: i32) -> bool { ad_is_intrinsic(i) }

// setProbeDistributionFactor
fn pp_set_factor(i: i32, factor: f32) {
    if pp_is_probe_inst(i) {
        var intf: u64 = 0xFFFFFFFFFFFFFFFF;
        let umax: u64 = 0xFFFFFFFFFFFFFFFF;
        if factor < 1.0 { intf = ((umax as f32) * factor) as! u64; }
        let oldc = op(i, 3);
        if intf != pp_cint(oldc) {
            let nc = c_int(T_I64, intf as! i64);
            // replaceUsesOfWith(getFactor(), C)
            for k in nops(i) { if op(i, k) == oldc { set_op(i, k, nc); } }
        }
        return;
    }
    if is_callbase(i) && !ad_is_intrinsic_cb(i) {
        let dl = inst_get_md(i, MDK_DBG);
        if dl < 0 { return; }
        let d = dil_discriminator(dl);
        if !dsc_is_pseudo_probe(d) { return; }
        var intf: u32 = 100;
        if factor < 1.0 { intf = ((100 as f32) * factor) as! u32; }
        let v = ppd_pack(ppd_index(d), ppd_type(d), ppd_attr(d), intf, ppd_base_encoded(d), (d >> 16) & 0x7);
        inst_set_md(i, MDK_DBG, dil_clone_with_discriminator(dl, v));
    }
}

// ---------------------------------------------------------------------------------------------
// SampleProfileProber

var ppr_ignore = hm_new();          // BlocksToIgnore
var ppr_ignore_calls = hm_new();    // BlocksAndCallsToIgnore
var ppr_block_id = hm_new();        // BlockProbeIds
var ppr_blocks: i32[>..];           // the blocks with an id, in id order
var ppr_calls: i32[>..];            // CallProbeIds: calls in id order
var ppr_call_ids: u32[>..];
var ppr_last: u32 = 0;

fn ppr_k(b: i32) -> u64 { (b as i64) as u64 }
// BasicBlock::isEHPad: the first non-PHI instruction is an EH pad
fn ppr_is_eh_pad(b: i32) -> bool { let fi = first_non_phi(b); fi >= 0 && inst_is_eh_pad(fi) }
fn ppr_pred_size(b: i32) -> i64 { pred_count(b) }

// computeEHOnlyBlocks: a monotone fixed point (the result does not depend on the DenseSet worklist order)
fn ppr_eh_only_blocks(fv: i32) {
    var st = hm_new();   // 0 unknown, 1 EH, 2 NonEH
    var wl: i32[>..<] = [];
    var inwl = hm_new();
    let start = func_entry(fv);
    hm_put(st, ppr_k(start), 2);
    ppr_add_succs(start, wl, inwl);
    var bb = func_first_block(fv);
    while bb >= 0 {
        if ppr_is_eh_pad(bb) { ppr_add_succs(bb, wl, inwl); hm_put(st, ppr_k(bb), 1); }
        bb = block_next(bb);
    }
    while wl.len > 0 {
        let b = wl.pop();
        hm_del(inwl, ppr_k(b));
        let old = hm_get(st, ppr_k(b), 0);
        var ns = old;
        each_pred(b) { p => let ps = hm_get(st, ppr_k(p), 0); if ps > ns { ns = ps; } };
        if ns != old { ppr_add_succs(b, wl, inwl); hm_put(st, ppr_k(b), ns); }
    }
    bb = func_first_block(fv);
    while bb >= 0 {
        if hm_get(st, ppr_k(bb), 0) == 1 { hm_put(ppr_ignore_calls, ppr_k(bb), 1); }
        bb = block_next(bb);
    }
}
fn ppr_add_succs(b: i32, wl: i32[>..<]&, inwl: HMap&) {
    for k in block_nsucc(b) {
        let s = block_succ(b, k);
        if ppr_is_eh_pad(s) { continue; }
        if !hm_has(inwl, ppr_k(s)) { hm_put(inwl, ppr_k(s), 1); wl.push(s); }
    }
}
// getOriginalTerminator
fn ppr_original_terminator(head0: i32) -> i32 {
    var head = head0;
    loop {
        let ti = block_terminator(head);
        if iop(ti) == OP_INVOKE { head = term_succ(ti, 0); continue; }
        if block_nsucc(head) == 1 && hm_has(ppr_ignore, ppr_k(block_succ(head, 0))) { head = block_succ(head, 0); continue; }
        return ti;
    }
    return -1;
}

// SampleProfileProber(F): ids and the CFG hash
fn ppr_compute(fv: i32) -> u64 {
    hm_clear(ppr_ignore); hm_clear(ppr_ignore_calls); hm_clear(ppr_block_id);
    ppr_blocks.resize(0); ppr_calls.resize(0); ppr_call_ids.resize(0);
    ppr_last = 0;
    // computeBlocksToIgnore
    ppr_eh_only_blocks(fv);
    let entry = func_entry(fv);
    var bb = func_first_block(fv);
    while bb >= 0 { if bb != entry && ppr_pred_size(bb) == 0 { hm_put(ppr_ignore_calls, ppr_k(bb), 1); } bb = block_next(bb); }
    bb = func_first_block(fv);
    while bb >= 0 { if hm_has(ppr_ignore_calls, ppr_k(bb)) { hm_put(ppr_ignore, ppr_k(bb), 1); } bb = block_next(bb); }
    // findInvokeNormalDests
    bb = func_first_block(fv);
    while bb >= 0 {
        let ti = block_terminator(bb);
        if ti >= 0 && iop(ti) == OP_INVOKE {
            var nd = term_succ(ti, 0);
            hm_put(ppr_ignore, ppr_k(nd), 1);
            while ppr_pred_size(nd) == 1 {
                let p = single_pred(nd);
                if block_nsucc(p) == 1 { hm_put(ppr_ignore, ppr_k(p), 1); nd = p; } else { break; }
            }
        }
        bb = block_next(bb);
    }
    // computeProbeId
    var stop = false;
    bb = func_first_block(fv);
    while bb >= 0 && !stop {
        if !hm_has(ppr_ignore, ppr_k(bb)) { ppr_last++; hm_put(ppr_block_id, ppr_k(bb), ppr_last as i64); ppr_blocks.push(bb); }
        if !hm_has(ppr_ignore_calls, ppr_k(bb)) {
            var i = block_first(bb);
            while i >= 0 {
                if is_callbase(i) && !ad_is_intrinsic_cb(i) {
                    if ppr_last >= 0xFFFF {
                        write_stderr(str("warning: ", sbytes(modules[globs[glob_of(fv)].module].module_id), ": Pseudo instrumentation incomplete for ", val_name(fv), " because it's too large\n"));
                        stop = true;
                        break;
                    }
                    ppr_last++;
                    ppr_calls.push(i);
                    ppr_call_ids.push(ppr_last);
                }
                i = inst_next(i);
            }
        }
        bb = block_next(bb);
    }
    // computeCFGHash
    var idx: u8[>..<] = [];
    bb = func_first_block(fv);
    while bb >= 0 {
        if !hm_has(ppr_ignore, ppr_k(bb)) {
            let ti = ppr_original_terminator(bb);
            for k in term_nsucc(ti) {
                let s = term_succ(ti, k);
                let id = hm_get(ppr_block_id, ppr_k(s), 0) as u32;
                if id == 0 { continue; }
                for j in 4 { idx.push(((id >> ((j * 8) as u32)) & 0xFF) as u8); }
            }
        }
        bb = block_next(bb);
    }
    let crc = pg_jamcrc(0xFFFFFFFF, idx[..]);
    var h: u64 = ((ppr_calls.len as u64) << 48) | ((idx.len as u64) << 32) | (crc as u64);
    h = h & 0x0FFFFFFFFFFFFFFF;
    return h;
}

// the function name for the GUID: the subprogram's linkage name, else its name, else the function's
fn ppr_fname(fv: i32) -> const u8[:] {
    let sp = dinfo_func_subprogram(fv);
    if sp >= 0 {
        let ln = di_str(sp, "linkageName");
        if ln.len > 0 { return ln; }
        return di_str(sp, "name");
    }
    return val_name(fv);
}
// AssignDebugLoc
fn ppr_assign_dl(fv: i32, i: i32) {
    if inst_get_md(i, MDK_DBG) >= 0 { return; }
    let sp = dinfo_func_subprogram(fv);
    if sp >= 0 { inst_set_md(i, MDK_DBG, di_location_get(0, 0, sp, -1, false)); }
}
// getFirstInsertionPt
fn ppr_first_insertion_pt(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && iop(i) == OP_PHI { i = inst_next(i); }
    if i >= 0 && inst_is_eh_pad(i) { i = inst_next(i); }
    return i;
}
// instrumentOneFunc
fn ppr_instrument(m: i32, fv: i32, nmd: i64) {
    let hash = ppr_compute(fv);
    let fname = intern(ppr_fname(fv));
    let guid = md5_hash_u64(sbytes(fname));
    for k in ppr_blocks.len {
        let bb = ppr_blocks[k];
        let index = hm_get(ppr_block_id, ppr_k(bb), 0);
        let term = block_terminator(bb);
        var j = ppr_first_insertion_pt(bb);
        while j != term && !(iop(j) != OP_PHI && !inst_is_lifetime_start_or_end(j) && inst_get_md(j, MDK_DBG) >= 0) {
            j = inst_next(j);
        }
        irb_set_before(j);
        irb_set_prefix("");
        let a0 = c_int(T_I64, guid as! i64);
        let a1 = c_int(T_I64, index);
        let a2 = c_int(T_I32, 0);
        let a3 = c_int(T_I64, -1);
        let none: i32[0] = [];
        let args: i32[4] = [a0, a1, a2, a3];
        let probe = irb_intrinsic_call(IID_pseudoprobe as i64, none[..], args[..], none[..]);
        ppr_assign_dl(fv, probe);
        let dl = inst_get_md(probe, MDK_DBG);
        if dl >= 0 && dil_discriminator(dl) != 0 { inst_set_md(probe, MDK_DBG, dil_clone_with_discriminator(dl, 0)); }
    }
    for k in ppr_calls.len {
        let c = ppr_calls[k];
        let index = ppr_call_ids[k];
        let ty: u32 = if called_function(c) >= 0 { 2 } else { 1 };
        ppr_assign_dl(fv, c);
        let dl = inst_get_md(c, MDK_DBG);
        if dl >= 0 {
            let base = pp_base_discriminator(dl);
            let v = ppd_pack(index, ty, 0, 100, true, base);
            inst_set_md(c, MDK_DBG, dil_clone_with_discriminator(dl, v));
        }
    }
    // createPseudoProbeDesc(Guid, Hash, FName)
    let g = c_int(T_I64, guid as! i64);
    let hh = c_int(T_I64, hash as! i64);
    let d = md_get(MK_TUPLE, -1, [md_value(g), md_value(hh), md_string(sbytes(fname))], false);
    dbgify_named_md_add(nmd, d);
}

// SampleProfileProbePass::run
fn pseudo_probe_run(m: i32) -> u32 {
    if flag_bool("verify-pseudo-probe", false) { fatal("pseudo-probe: -verify-pseudo-probe is not ported yet"); }
    let nmd = dbgify_named_md_get_or_insert(m, "llvm.pseudo_probe_desc");
    var fns: i32[>..<] = [];
    var f = modules[m].first_func;
    while f >= 0 { fns.push(f); f = globs[glob_of(f)].next; }
    for fv in fns {
        if func_is_decl(fv) { continue; }
        ppr_instrument(m, fv, nmd);
    }
    return PA_NONE;
}

// computeCallStackHash
fn pp_call_stack_hash(i: i32) -> u64 {
    var h: u64 = 0;
    let dl = inst_get_md(i, MDK_DBG);
    var ia = if dl >= 0 { di_slot(dl, "inlinedAt") } else { -1 };
    while ia >= 0 {
        h = h ^ md5_hash_u64(str(di_int(ia, "line")));
        h = h ^ md5_hash_u64(str(di_int(ia, "column")));
        // getSubprogramLinkageName
        let sp = di_scope_subprogram(di_slot(ia, "scope"));
        let ln = if sp >= 0 { di_str(sp, "linkageName") } else { "" };
        h = h ^ md5_hash_u64(ln);
        ia = di_slot(ia, "inlinedAt");
    }
    return h;
}

// PseudoProbeUpdatePass::run
fn pseudo_probe_update_run(m: i32) -> u32 {
    if !flag_bool("update-pseudo-probe", true) { return PA_NONE; }
    psi_get(m);
    var f = modules[m].first_func;
    while f >= 0 {
        if !func_is_decl(f) { ppu_run_on_function(f); }
        f = globs[glob_of(f)].next;
    }
    return PA_NONE;
}
var ppu_keys: u64[>..];
var ppu_hash: u64[>..];
var ppu_sum: f32[>..];
fn ppu_find(id: u64, h: u64) -> i64 { for k in ppu_keys.len { if ppu_keys[k] == id && ppu_hash[k] == h { return k; } } return -1; }
fn ppu_run_on_function(fv: i32) {
    bfi_get(fv);
    ppu_keys.resize(0); ppu_hash.resize(0); ppu_sum.resize(0);
    var bb = func_first_block(fv);
    while bb >= 0 {
        let ok, c0 = bfi_block_profile_count(bb);
        let c = if ok { c0 } else { 0 };
        var i = block_first(bb);
        while i >= 0 {
            if pp_extract(i) {
                let h = pp_call_stack_hash(i);
                var k = ppu_find(pp_id as u64, h);
                if k < 0 { ppu_keys.push(pp_id as u64); ppu_hash.push(h); ppu_sum.push(0.0); k = ppu_keys.len - 1; }
                ppu_sum[k] = ppu_sum[k] + (c as f32);
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    bb = func_first_block(fv);
    while bb >= 0 {
        let ok, c0 = bfi_block_profile_count(bb);
        let c = if ok { c0 } else { 0 };
        var i = block_first(bb);
        while i >= 0 {
            if pp_extract(i) {
                let k = ppu_find(pp_id as u64, pp_call_stack_hash(i));
                let sum = ppu_sum[k];
                if sum != 0.0 { pp_set_factor(i, (c as f32) / sum); }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
}

// ---------------------------------------------------------------------------------------------
// PseudoProbeManager

var ppm_desc = hm_new();        // GUID -> hash
var ppm_weak = hm_new();        // GUIDIsWeakSymbol
var ppm_probed: bool = false;   // moduleIsProbed
fn ppm_init(m: i32) {
    hm_clear(ppm_desc);
    hm_clear(ppm_weak);
    let k = dbgify_named_md_find(m, "llvm.pseudo_probe_desc");
    ppm_probed = k >= 0;
    if k < 0 { return; }
    for j in named_mds[k].nops {
        let d = md_ops[named_mds[k].ops + j];
        let g = cint_lo(mds[md_op(d, 0)].extra);
        let h = cint_lo(mds[md_op(d, 1)].extra);
        if !hm_has(ppm_desc, g) { hm_put(ppm_desc, g, h as! i64); }
    }
}
fn ppm_has_desc(g: u64) -> bool { hm_has(ppm_desc, g) }
fn ppm_desc_hash(g: u64) -> u64 { hm_get(ppm_desc, g, 0) as! u64 }
