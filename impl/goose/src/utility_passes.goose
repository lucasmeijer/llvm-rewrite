// Utility passes of L1.extra.utility: ports of llvm/lib/Transforms/Utils/InstructionNamer.cpp (nameInstructions,
// InstructionNamerPass::run), llvm/lib/Transforms/Utils/StripConvergenceIntrinsics.cpp (stripConvergenceIntrinsics,
// StripConvergenceIntrinsicsPass::run, with CallBase::removeOperandBundle), llvm/lib/Transforms/Scalar/Reg2Mem.cpp
// (valueEscapes, runPass, RegToMemPass::run) and llvm/lib/Transforms/Utils/DemoteRegToStack.cpp (DemoteRegToStack,
// DemotePHIToStack).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import pm;
import gen_iids;
import datalayout;
import domtree;
import loopinfo;
import analyses;
import breakcrit;
import ic;
import ic_calls;
import sroa;
import instsimplify;
import printer;
import tli;
import flags;
import autoupgrade;
import debugify;
import ipoutil;

// ---------------------------------------------------------------------------------------------
// InstructionNamer

fn instnamer_run(fv: i32) -> u32 {
    for k in func_nargs(fv) {
        let a = func_arg(fv, k);
        if vals[a].name < 0 { set_name(a, "arg"); }
    }
    var bb = func_first_block(fv);
    while bb >= 0 {
        if vals[bb].name < 0 { set_name(bb, "bb"); }
        var i = block_first(bb);
        while i >= 0 {
            if vals[i].name < 0 && vals[i].ty != T_VOID { set_name(i, "i"); }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    return PA_ALL;
}

// ---------------------------------------------------------------------------------------------
// StripConvergenceIntrinsics

fn scv_bundle_index(ci: i32, tag: const u8[:]) -> i64 {
    for k in cb_nbundles(ci) { if sbytes(cb_bundle_tag(ci, k)) == tag { return k; } }
    return -1;
}

fn strip_convergence_intrinsics_run(fv: i32) -> u32 {
    var conv: i32[>..<] = [];
    var changed = false;
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let n = inst_next(i);
            if iop(i) != OP_CALL { i = n; continue; }
            var ci = i;
            let bi = scv_bundle_index(ci, "convergencectrl");
            if bi >= 0 {
                // CallBase::removeOperandBundle(CI, OB_convergencectrl, CI): Create(CI, Bundles, InsertPt)
                let nc = ic::cb_remove_operand_bundle_at(ci, bi);
                inst_insert_before(nc, ci);
                ic::inst_copy_metadata(nc, ci);
                rauw(ci, nc);
                inst_erase_from_parent(ci);
                ci = nc;
                changed = true;
            }
            let id = inst_iid(ci) as i64;
            if id == IID_experimental_convergence_entry || id == IID_experimental_convergence_loop || id == IID_experimental_convergence_anchor {
                conv.push(ci);
            }
            i = n;
        }
        bb = block_next(bb);
    }
    for c in conv { inst_erase_from_parent(c); }
    if conv.len > 0 { changed = true; }
    if !changed { return PA_ALL; }
    return PA_CFG;
}

// ---------------------------------------------------------------------------------------------
// Reg2Mem

fn r2m_alloca(t: i32, name_of: i32, before: i32) -> i32 {
    let as_ = dl_alloca_addr_space as i64;
    let ai = create_inst(OP_ALLOCA, ty_ptr(as_), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = t;
    insts[inst_of(ai)].as_ = as_ as i32;
    sr_set_inst_align(ai, dl_align(t, false));
    inst_insert_before(ai, before);
    var nm: u8[>..] = [];
    nm.append(val_name(name_of));
    nm.append(".reg2mem");
    set_name(ai, nm);
    return ai;
}
fn r2m_load(t: i32, p: i32, name_of: i32, before: i32) -> i32 {
    let li = create_inst(OP_LOAD, t, [p]);
    sr_set_inst_align(li, dl_align(t, true));
    inst_insert_before(li, before);
    var nm: u8[>..] = [];
    nm.append(val_name(name_of));
    nm.append(".reload");
    set_name(li, nm);
    return li;
}
fn r2m_store(v: i32, p: i32, before: i32) {
    let si = create_inst(OP_STORE, T_VOID, [v, p]);
    sr_set_inst_align(si, dl_align(vals[v].ty, true));
    inst_insert_before(si, before);
}
// GetSuccessorNumber + SplitCriticalEdge(TI, SuccNum) (default options: no analyses)
fn r2m_split_edge_to(t: i32, k: i64) {
    let nb = split_critical_edge(t, k, ces_opts(false, false, false), "");
    if nb < 0 { fatal("internal: Reg2Mem: unable to split a critical edge"); }
}

// DemoteRegToStack(I, VolatileLoads = false, AllocaPoint)
fn demote_reg_to_stack(i: i32, ap: i32) -> i32 {
    if vals[i].first_use < 0 { inst_erase_from_parent(i); return -1; }
    let slot = r2m_alloca(vals[i].ty, i, ap);
    if iop(i) == OP_INVOKE {
        let nd = term_succ(i, 0);
        if single_pred(nd) < 0 { r2m_split_edge_to(i, 0); }
    } else if iop(i) == OP_CALLBR {
        for k in term_nsucc(i) {
            if single_pred(term_succ(i, k)) < 0 { r2m_split_edge_to(i, k); }
        }
    }
    while vals[i].first_use >= 0 {
        let u = uses[vals[i].first_use].user;
        if iop(u) == OP_PHI {
            // Loads: DenseMap<BasicBlock *, Value *> (only looked up)
            var lb: i32[>..<] = [];
            var lv: i32[>..<] = [];
            for k in nops(u) {
                if op(u, k) != i { continue; }
                let ib = phi_block(u, k);
                var v: i32 = -1;
                for x in lb.len { if lb[x] == ib { v = lv[x]; } }
                if v < 0 {
                    v = r2m_load(vals[i].ty, slot, i, block_terminator(ib));
                    lb.push(ib); lv.push(v);
                }
                set_op(u, k, v);
            }
        } else {
            let v = r2m_load(vals[i].ty, slot, i, u);
            for k in nops(u) { if op(u, k) == i { set_op(u, k, v); } }
        }
    }
    if !is_terminator(i) {
        var ip = inst_next(i);
        while ip >= 0 && (iop(ip) == OP_PHI || inst_is_eh_pad(ip)) {
            if iop(ip) == OP_CATCHSWITCH { break; }
            ip = inst_next(ip);
        }
        if ip >= 0 && iop(ip) == OP_CATCHSWITCH {
            for k in term_nsucc(ip) { r2m_store(i, slot, ic::first_insertion_pt(term_succ(ip, k))); }
            return slot;
        }
        r2m_store(i, slot, ip);
        return slot;
    }
    if iop(i) == OP_INVOKE {
        r2m_store(i, slot, ic::first_insertion_pt(term_succ(i, 0)));
        return slot;
    }
    if iop(i) == OP_CALLBR {
        for k in term_nsucc(i) { r2m_store(i, slot, ic::first_insertion_pt(term_succ(i, k))); }
        return slot;
    }
    fatal("LLVM ERROR: Unsupported terminator for Reg2Mem");
    return slot;
}

// DemotePHIToStack(P, AllocaPoint)
fn demote_phi_to_stack(p: i32, ap: i32) -> i32 {
    if vals[p].first_use < 0 { inst_erase_from_parent(p); return -1; }
    let slot = r2m_alloca(vals[p].ty, p, ap);
    for k in nops(p) { r2m_store(op(p, k), slot, block_terminator(phi_block(p, k))); }
    var ip = p;
    while ip >= 0 && (iop(ip) == OP_PHI || inst_is_eh_pad(ip)) {
        if iop(ip) == OP_CATCHSWITCH { break; }
        ip = inst_next(ip);
    }
    if ip >= 0 && iop(ip) == OP_CATCHSWITCH {
        var users: i32[>..<] = [];
        var u = vals[p].first_use;
        while u >= 0 { users.push(uses[u].user); u = uses[u].next; }
        for us in users {
            let v = r2m_load(vals[p].ty, slot, p, us);
            for k in nops(us) { if op(us, k) == p { set_op(us, k, v); } }
        }
    } else {
        let v = r2m_load(vals[p].ty, slot, p, ip);
        rauw(p, v);
    }
    inst_erase_from_parent(p);
    return slot;
}

// Type::isSized: a target extension type is sized when its layout type is (instsimplify.goose's ty_is_sized
// treats it as sized)
recursive fn r2m_is_sized(t: i32) -> bool {
    if types[t].kind == TK_TARGETEXT { return r2m_is_sized(target_layout_type(t)); }
    return ty_is_sized(t);
}
// valueEscapes(Inst)
fn r2m_value_escapes(i: i32) -> bool {
    if !r2m_is_sized(vals[i].ty) { return false; }
    let bb = inst_parent(i);
    var u = vals[i].first_use;
    while u >= 0 {
        let us = uses[u].user;
        if inst_parent(us) != bb || iop(us) == OP_PHI { return true; }
        u = uses[u].next;
    }
    return false;
}

// RegToMemPass::run(F, AM)
fn reg2mem_run(fv: i32) -> u32 {
    dt_get(fv, DT_DOM);
    li_get(fv);
    let n = split_all_critical_edges(fv, ces_opts(true, true, false));
    // runPass(F)
    let entry = func_entry(fv);
    var i = block_first(entry);
    while i >= 0 && iop(i) == OP_ALLOCA { i = inst_next(i); }
    let ap = create_inst(OP_BITCAST, T_I32, [c_int(T_I32, 0)]);
    inst_insert_before(ap, i);
    set_name(ap, "reg2mem alloca point");
    var wl: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var x = block_first(bb);
        while x >= 0 {
            if !(iop(x) == OP_ALLOCA && inst_parent(x) == entry) && r2m_value_escapes(x) { wl.push(x); }
            x = inst_next(x);
        }
        bb = block_next(bb);
    }
    var k = wl.len;
    while k > 0 { k--; demote_reg_to_stack(wl[k], ap); }
    wl.clear();
    bb = func_first_block(fv);
    while bb >= 0 {
        var x = block_first(bb);
        while x >= 0 && iop(x) == OP_PHI { wl.push(x); x = inst_next(x); }
        bb = block_next(bb);
    }
    k = wl.len;
    while k > 0 { k--; demote_phi_to_stack(wl[k], ap); }
    return ((1 as u32) << A_DOMTREE) | ((1 as u32) << A_LOOPS);
}

// ---------------------------------------------------------------------------------------------
// MetaRenamer: port of llvm/lib/Transforms/Utils/MetaRenamer.cpp (PRNG, Renamer, parseExcludedPrefixes,
// MetaRenameOnlyInstructions, MetaRename (both), MetaRenamerPass::run)

let MR_NAMES: const u8[:][] = ["foo", "bar", "baz", "quux", "barney", "snork", "zot", "blam", "hoge",
                               "wibble", "wobble", "widget", "wombat", "ham", "eggs", "pluto", "spam"];
var mr_next: u64 = 0;
// PRNG::rand: next = next * 1103515245 + 12345 (unsigned long); (unsigned)(next / 65536) % 32768
fn mr_rand() -> u64 {
    mr_next = mr_next * 1103515245 + 12345;
    return ((mr_next / 65536) & 0xFFFFFFFF) % 32768;
}
fn mr_new_name() -> const u8[:] { MR_NAMES[(mr_rand() % (MR_NAMES.len as u64)) as i64] }

// parseExcludedPrefixes(PrefixesStr, ExcludedPrefixes) + IsNameExcluded(Name, ExcludedPrefixes)
fn mr_excluded(name: const u8[:], flag: const u8[:]) -> bool {
    var s = flag_str(flag);
    while true {
        var j: i64 = 0;
        while j < s.len && s[j] != ',' { j++; }
        let first = s[..j];
        if first.len == 0 { break; }
        if starts_with(name, first) { return true; }
        s = if j < s.len { s[j + 1..] } else { s[s.len..] };
    }
    return false;
}

fn mr_name_is_special(name: const u8[:]) -> bool { starts_with(name, "llvm.") || (name.len > 0 && name[0] == 1) }

// MetaRename(F)
fn mr_rename_function_body(f: i32, only_inst: bool) {
    if !only_inst {
        for k in func_nargs(f) {
            let a = func_arg(f, k);
            if vals[a].ty != T_VOID { set_name(a, "arg"); }
        }
    }
    var bb = func_first_block(f);
    while bb >= 0 {
        if !only_inst { set_name(bb, "bb"); }
        var i = block_first(bb);
        while i >= 0 {
            if vals[i].ty != T_VOID && (!only_inst || vals[i].name < 0) { set_name(i, opcode_name(iop(i))); }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
}

// MetaRename(M, GetTLI)
fn metarenamer_run(m: i32) -> u32 {
    var seed: u32 = 0;
    let mid = modules[m].module_id;
    if mid >= 0 { for c in sbytes(mid) { seed = seed + ((c as i8) as i32 as u32); } }
    mr_next = seed as u64;
    fn exclude_lib_func(f: i32) -> bool {
        let name = val_name(f);
        if globs[glob_of(f)].intrinsic != 0 { return true; }
        if name.len > 0 && name[0] == 1 { return true; }
        if tli_get_libfunc(f) >= 0 { return true; }
        return mr_excluded(name, "rename-exclude-function-prefixes");
    }
    if flag_bool("rename-only-inst", false) {
        var f = modules[m].first_func;
        while f >= 0 {
            if !exclude_lib_func(f) { mr_rename_function_body(f, true); }
            f = globs[glob_of(f)].next;
        }
        return PA_ALL;
    }
    var a = modules[m].first_alias;
    while a >= 0 {
        let name = val_name(a);
        if !(mr_name_is_special(name) || mr_excluded(name, "rename-exclude-alias-prefixes")) { set_name(a, "alias"); }
        a = globs[glob_of(a)].next;
    }
    var g = modules[m].first_gvar;
    while g >= 0 {
        let name = val_name(g);
        if !(mr_name_is_special(name) || mr_excluded(name, "rename-exclude-global-prefixes")) { set_name(g, "global"); }
        g = globs[glob_of(g)].next;
    }
    // TypeFinder::run(M, OnlyNamed = true)
    type_finder(m);
    var sts: i32[>..<] = [];
    for t in tf_structs { sts.push(t); }
    for t in sts {
        if (types[t].flags & TF_NAMED) == 0 || types[t].name < 0 { continue; }
        let name = sbytes(types[t].name);
        if name.len == 0 || mr_excluded(name, "rename-exclude-struct-prefixes") { continue; }
        var nm: u8[>..] = [];
        nm.append("struct.");
        nm.append(mr_new_name());
        ty_set_struct_name(t, nm);
    }
    var f = modules[m].first_func;
    while f >= 0 {
        if !exclude_lib_func(f) {
            if val_name(f) != "main" { set_name(f, mr_new_name()); }
            mr_rename_function_body(f, false);
        }
        f = globs[glob_of(f)].next;
    }
    return PA_ALL;
}

// ---------------------------------------------------------------------------------------------
// StripSymbols: port of llvm/lib/Transforms/IPO/StripSymbols.cpp (StripSymtab, StripTypeNames, findUsedValues,
// StripSymbolNames, StripSymbolsPass / StripNonDebugSymbolsPass / StripDeadCGProfilePass::run), with
// llvm::StripDebugInfo (autoupgrade.goose strip_debug_info)

fn ss_module_gvar(m: i32, name: const u8[:]) -> i32 {
    var g = modules[m].first_gvar;
    while g >= 0 { if val_name(g) == name { return g; } g = globs[glob_of(g)].next; }
    return -1;
}
// findUsedValues(LLVMUsed, UsedValues)
fn ss_find_used_values(gv: i32, used: HMap&) {
    if gv < 0 { return; }
    hm_put(used, gv as u64, 1);
    let init = op(gv, 0);
    if init < 0 || vals[init].kind != VK_CARRAY { fatal("internal: StripSymbols: llvm.used initializer that is not a ConstantArray"); }
    for k in nops(init) {
        let v = strip_pointer_casts(op(init, k));
        if is_global(v) { hm_put(used, v as u64, 1); }
    }
}
fn ss_local_linkage(v: i32) -> bool { let l = globs[glob_of(v)].linkage as i64; l == LK_INTERNAL || l == LK_PRIVATE }

// StripSymbolNames(M, PreserveDbgInfo)
fn ss_strip_symbol_names(m: i32, preserve_dbg: bool) {
    var used = hm_new();
    ss_find_used_values(ss_module_gvar(m, "llvm.used"), used);
    ss_find_used_values(ss_module_gvar(m, "llvm.compiler.used"), used);
    var g = modules[m].first_gvar;
    while g >= 0 {
        if ss_local_linkage(g) && !hm_has(used, g as u64) {
            if !preserve_dbg || !starts_with(val_name(g), "llvm.dbg") { set_name(g, ""); }
        }
        g = globs[glob_of(g)].next;
    }
    var f = modules[m].first_func;
    while f >= 0 {
        if ss_local_linkage(f) && !hm_has(used, f as u64) {
            if !preserve_dbg || !starts_with(val_name(f), "llvm.dbg") { set_name(f, ""); }
        }
        // StripSymtab(*F.getValueSymbolTable(), PreserveDbgInfo): every named argument, block and instruction
        if func_entry(f) >= 0 {
            for k in func_nargs(f) {
                let a = func_arg(f, k);
                if vals[a].name >= 0 && (!preserve_dbg || !starts_with(val_name(a), "llvm.dbg")) { set_name(a, ""); }
            }
            var bb = func_first_block(f);
            while bb >= 0 {
                if vals[bb].name >= 0 && (!preserve_dbg || !starts_with(val_name(bb), "llvm.dbg")) { set_name(bb, ""); }
                var i = block_first(bb);
                while i >= 0 {
                    if vals[i].name >= 0 && (!preserve_dbg || !starts_with(val_name(i), "llvm.dbg")) { set_name(i, ""); }
                    i = inst_next(i);
                }
                bb = block_next(bb);
            }
        }
        f = globs[glob_of(f)].next;
    }
    // StripTypeNames(M, PreserveDbgInfo): TypeFinder::run(M, false)
    type_finder(m);
    var sts: i32[>..<] = [];
    for t in tf_structs { sts.push(t); }
    for t in sts {
        if (types[t].flags & TF_NAMED) == 0 || types[t].name < 0 { continue; }
        if preserve_dbg && starts_with(sbytes(types[t].name), "llvm.dbg") { continue; }
        ty_set_struct_name(t, "");
    }
}

// StripSymbolsPass::run
fn strip_symbols_run(m: i32) -> u32 {
    if m != cur_module { fatal("internal: StripSymbols: strip_debug_info works on cur_module"); }
    strip_debug_info();
    ss_strip_symbol_names(m, false);
    return PA_CFG;
}
// StripNonDebugSymbolsPass::run
fn strip_nondebug_run(m: i32) -> u32 {
    ss_strip_symbol_names(m, true);
    return PA_CFG;
}

// StripDeadCGProfilePass::run
fn strip_dead_cg_profile_run(m: i32) -> u32 {
    let k = dbgify_named_md_find(m, "llvm.module.flags");
    if k < 0 { return PA_ALL; }
    var fj: i64 = -1;
    for j in named_mds[k].nops {
        let f = md_ops[named_mds[k].ops + j];
        if f < 0 || mds[f].kind != MK_TUPLE || mds[f].nops < 3 { continue; }
        let id = md_op(f, 1);
        if id >= 0 && mds[id].kind == MK_STRING && sbytes(mds[id].extra) == "CG Profile" { fj = j; break; }
    }
    if fj < 0 { return PA_ALL; }
    let flag = md_ops[named_mds[k].ops + fj];
    let prof = md_op(flag, 2);
    if prof < 0 || mds[prof].kind != MK_TUPLE { return PA_ALL; }
    var edges: i32[>..<] = [];
    for e in mds[prof].nops as i64 {
        let x = md_op(prof, e);
        if x < 0 || !md_is_node(x) { continue; }
        var has_null = false;
        for q in mds[x].nops as i64 { if md_op(x, q) < 0 { has_null = true; } }
        if !has_null { edges.push(x); }
    }
    let nv = md_get(MK_TUPLE, -1, edges, true);
    // setModuleFlag(Append, "CG Profile", Val): the flag exists, so Flag->replaceOperandWith(2, Val)
    var fo: i32[>..<] = [];
    for q in mds[flag].nops as i64 { fo.push(if q == 2 { nv } else { md_op(flag, q) }); }
    let nf = md_get(MK_TUPLE, -1, fo, false);
    md_ops[named_mds[k].ops + fj] = nf;
    return PA_NONE;
}
