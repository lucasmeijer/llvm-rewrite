// Utility passes of L1.extra.utility: ports of llvm/lib/Transforms/Utils/InstructionNamer.cpp (nameInstructions,
// InstructionNamerPass::run), llvm/lib/Transforms/Utils/StripConvergenceIntrinsics.cpp (stripConvergenceIntrinsics,
// StripConvergenceIntrinsicsPass::run, with CallBase::removeOperandBundle), llvm/lib/Transforms/Scalar/Reg2Mem.cpp
// (valueEscapes, runPass, RegToMemPass::run) and llvm/lib/Transforms/Utils/DemoteRegToStack.cpp (DemoteRegToStack,
// DemotePHIToStack).
// Also here (each section names what it ports; the partial ones are in port-progress.txt): MetaRenamer, StripSymbols,
// LowerGlobalDtors, LowerIFunc, FatLTOCleanup, HipStdPar, llvm/lib/Analysis/ModuleDebugInfoPrinter.cpp,
// llvm/lib/Analysis/CFGSCCPrinter.cpp, llvm/lib/Transforms/Utils/StripGCRelocates.cpp, LowerEmuTLS, CFGuard,
// llvm/lib/Transforms/Utils/FlattenCFG.cpp, llvm/lib/Transforms/Scalar/FlattenCFGPass.cpp, AssumeBundleBuilder,
// UniformityAnalysis, IRPrintingPasses, llvm/lib/Transforms/Utils/HelloWorld.cpp, InlineAsmPrepare, SjLjEHPrepare,
// GCRootLowering, ShadowStackGCLowering, llvm/lib/Transforms/Utils/EscapeEnumerator.cpp, LowerInvoke, LowerAtomic,
// IndirectBrExpandPass, GlobalMerge.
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
import ipo_globals;
import ipo_args;
import cfi;
import intrinsics;
import apint;
import stdsort;
import implied;
import dinfo;
import mem2reg;
import loop_unroll;
import gen_dwarf;
import knowledge;
import assume;
import aa;
import memloc;
import speculate;
import cfgutil;
import knownbits;
import vt;
import inline_cost;
import subtarget;
import psi;
import cg_atomic;
import tti;
import tti_x86;
import gen_x86target;
import profdata;
import parser;
import cg_simple;
import local;
import ssaupdater;
import inline_function;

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

// before = -1: AllocaPoint is null, so the slot goes to F->getEntryBlock().begin() (head bit: in front of the
// debug records there)
fn r2m_alloca(t: i32, name_of: i32, before: i32) -> i32 {
    let as_ = dl_alloca_addr_space as i64;
    let ai = create_inst(OP_ALLOCA, ty_ptr(as_), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = t;
    insts[inst_of(ai)].as_ = as_ as i32;
    sr_set_inst_align(ai, dl_align(t, false));
    if before < 0 { inst_insert_before_head(ai, block_first(func_entry(inst_func(name_of)))); }
    else { inst_insert_before(ai, before); }
    var nm: u8[>..] = [];
    nm.append(val_name(name_of));
    nm.append(".reg2mem");
    set_name(ai, nm);
    return ai;
}
// DemoteRegToStack's VolatileLoads (SjLjEHPrepare)
var r2m_volatile_loads: bool = false;
fn r2m_load(t: i32, p: i32, name_of: i32, before: i32) -> i32 {
    let li = create_inst(OP_LOAD, t, [p]);
    sr_set_inst_align(li, dl_align(t, true));
    if r2m_volatile_loads { insts[inst_of(li)].bits = 1; }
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
// a store at BB->getFirstInsertionPt(): that iterator has the head bit (in front of the debug records there)
fn r2m_store_at_first_insertion_pt(v: i32, p: i32, bb: i32) {
    let si = create_inst(OP_STORE, T_VOID, [v, p]);
    sr_set_inst_align(si, dl_align(vals[v].ty, true));
    inst_insert_before_head(si, ic::first_insertion_pt(bb));
}
// GetSuccessorNumber + SplitCriticalEdge(TI, SuccNum) (default options: no analyses)
// (LLVM only asserts that the split worked: a callbr whose single successor has other predecessors is not a
// critical edge, so nothing is split and the release build goes on)
fn r2m_split_edge_to(t: i32, k: i64) {
    split_critical_edge(t, k, ces_opts(false, false, false), "");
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
            for k in term_nsucc(ip) { r2m_store_at_first_insertion_pt(i, slot, term_succ(ip, k)); }
            return slot;
        }
        r2m_store(i, slot, ip);
        return slot;
    }
    if iop(i) == OP_INVOKE {
        r2m_store_at_first_insertion_pt(i, slot, term_succ(i, 0));
        return slot;
    }
    if iop(i) == OP_CALLBR {
        for k in term_nsucc(i) { r2m_store_at_first_insertion_pt(i, slot, term_succ(i, k)); }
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
    var stepped = false;
    while i >= 0 && iop(i) == OP_ALLOCA { i = inst_next(i); stepped = true; }
    let ap = create_inst(OP_BITCAST, T_I32, [c_int(T_I32, 0)]);
    // BBEntry->begin() carries the head bit (in front of the first instruction's debug records); ++I drops it
    if stepped { inst_insert_before(ap, i); } else { inst_insert_before_head(ap, i); }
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

// ---------------------------------------------------------------------------------------------
// appendToGlobalCtors(M, F, Priority, Data) (llvm/lib/Transforms/Utils/ModuleUtils.cpp appendToGlobalArray)

fn ut_append_to_global_ctors(m: i32, f: i32, prio: i64, data: i32) {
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
    let d = if data >= 0 { data } else { c_null(pt) };
    if vals[d].ty != pt { fatal("LowerGlobalDtors: a non-ptr global ctor data value (ConstantExpr::getPointerCast) is not ported yet"); }
    var cs: i32[>..<] = [c_int(T_I32, prio), f, d];
    cs.resize(types[elt].cnt, -1);
    cur.push(c_aggregate(elt, cs));
    let aty = ty_array(elt, cur.len);
    let init = c_aggregate(aty, cur);
    let gv = ig_new_gvar(m, aty, false, LK_APPENDING, init, 0, 0);
    module_append_global(gv);
    set_name(gv, "llvm.global_ctors");
}

fn ut_new_function(m: i32, fty: i32, linkage: i64, as_: i64, name: const u8[:]) -> i32 {
    let f = ig_new_function(m, fty, linkage, as_);
    module_append_global(f);
    if name.len > 0 { set_name(f, name); }
    func_update_iid(f);
    globs[glob_of(f)].is_decl = 0;
    return f;
}
fn ut_fn_ty(ret: i32, params: const i32[:]) -> i32 {
    let at = ints.len as i32;
    ints.push(ret);
    for p in params { ints.push(p); }
    return ty_func_run(at, (params.len + 1) as i64, false);
}
fn ut_call(bb: i32, f: i32, fty: i32, argsv: const i32[:], name: const u8[:]) -> i32 {
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(f);
    let iv = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(iv)].ty2 = fty;
    block_append_inst(bb, iv);
    if name.len > 0 { set_name(iv, name); }
    return iv;
}

// ---------------------------------------------------------------------------------------------
// LowerGlobalDtors: port of llvm/lib/Transforms/Utils/LowerGlobalDtors.cpp (runImpl, LowerGlobalDtorsPass::run)

fn lower_global_dtors_run(m: i32) -> u32 {
    let gv = ig_module_gvar(m, "llvm.global_dtors", false);
    if gv < 0 || !ig_has_init(gv) { return PA_ALL; }
    let il = ig_init(gv);
    if vals[il].kind != VK_CARRAY { return PA_ALL; }
    let et = ty_elem(vals[il].ty);
    if ty_kind(et) != TK_STRUCT || ty_count(et) != 3 || ty_kind(ty_field(et, 0)) != TK_INT ||
       ty_kind(ty_field(et, 1)) != TK_PTR || ty_kind(ty_field(et, 2)) != TK_PTR { return PA_ALL; }
    // std::map<uint16_t, vector<pair<Associated, vector<Dtor>>>>: entries (prio, assoc, first dtor index)
    var e_prio: i64[>..<] = [];
    var e_assoc: i32[>..<] = [];
    var e_dtors_at: i64[>..<] = [];
    var e_dtors_n: i64[>..<] = [];
    var dtors: i32[>..<] = [];
    // the vectors can grow out of order: store each pair's dtors as a linked run
    var d_val: i32[>..<] = [];
    var d_next: i64[>..<] = [];
    var e_last: i64[>..<] = [];
    for k in nops(il) {
        let cs = op(il, k);
        if vals[cs].kind != VK_CSTRUCT { continue; }
        let pr = op(cs, 0);
        if vals[pr].kind != VK_CINT { continue; }
        let pv = ap_limited(ci_ap(pr), 65535) as i64;
        let df = op(cs, 1);
        if is_null_value(df) { break; }
        let assoc = strip_pointer_casts(op(cs, 2));
        // AtThisPriority = DtorFuncs[PriorityValue]; its last pair
        var last: i64 = -1;
        for j in e_prio.len { if e_prio[j] == pv { last = j; } }
        if last < 0 || e_assoc[last] != assoc {
            e_prio.push(pv); e_assoc.push(assoc); e_dtors_at.push(d_val.len); e_dtors_n.push(1); e_last.push(d_val.len);
            d_val.push(df); d_next.push(-1);
        } else {
            d_val.push(df); d_next.push(-1);
            d_next[e_last[last]] = d_val.len - 1;
            e_last[last] = d_val.len - 1;
            e_dtors_n[last] = e_dtors_n[last] + 1;
        }
    }
    if e_prio.len == 0 { return PA_ALL; }
    let pt = ty_ptr(0);
    let at_exit_ty = ut_fn_ty(T_VOID, [pt]);
    let atexit = cfi_get_or_insert_function(m, "__cxa_atexit", T_I32, [pt, pt, pt]);
    if !func_is_decl(atexit) {
        let l = globs[glob_of(atexit)].linkage as i64;
        let exact = !(l == LK_LINKONCE_ANY || l == LK_LINKONCE_ODR || l == LK_WEAK_ANY || l == LK_WEAK_ODR || l == LK_AVAILABLE_EXTERNALLY || l == LK_EXTERN_WEAK || l == LK_COMMON);
        if exact && vals[func_arg(atexit, 0)].first_use < 0 {
            ig_erase_global(gv, false);
            return PA_CFG;
        }
    }
    // getOrInsertGlobal("__dso_handle", i8, ...)
    var dso = ss_module_gvar(m, "__dso_handle");
    if dso < 0 {
        dso = ig_new_gvar(m, T_I8, true, LK_EXTERN_WEAK, -1, 0, 0);
        module_append_global(dso);
        set_name(dso, "__dso_handle");
        globs[glob_of(dso)].vis = 1;
    }
    let vv = ut_fn_ty(T_VOID, []);
    // the priorities in ascending order (std::map), each priority's pairs in insertion order
    var prios: i64[>..<] = [];
    for p in e_prio { var dup = false; for q in prios { if q == p { dup = true; } } if !dup { prios.push(p); } }
    std_sort(prios, 0, prios.len) { a, b => a < b };
    for pv in prios {
        var cnt: i64 = 0;
        for p in e_prio { if p == pv { cnt++; } }
        var id: i64 = 0;
        for j in e_prio.len {
            if e_prio[j] != pv { continue; }
            let assoc = e_assoc[j];
            let this_id = id;
            id++;
            var sfx: u8[>..] = [];
            if pv != 65535 { format(sfx, ".", pv); }
            if cnt > 1 { format(sfx, "$", this_id); }
            if !is_null_value(assoc) { sfx.push('.'); sfx.append(val_name(assoc)); }
            var n1: u8[>..] = [];
            n1.append("call_dtors"); n1.append(sfx);
            let cd = ut_new_function(m, at_exit_ty, LK_PRIVATE, 0, n1);
            let body = cfi_new_block(cd, "body");
            // reverse(AssociatedAndMore.second)
            var ds: i32[>..<] = [];
            var x = e_dtors_at[j];
            while x >= 0 { ds.push(d_val[x]); x = d_next[x]; }
            var r = ds.len;
            while r > 0 { r--; ut_call(body, ds[r], vv, [], ""); }
            block_append_inst(body, create_inst(OP_RET, T_VOID, []));
            var n2: u8[>..] = [];
            n2.append("register_call_dtors"); n2.append(sfx);
            let rc = ut_new_function(m, vv, LK_PRIVATE, 0, n2);
            let eb = cfi_new_block(rc, "entry");
            let fb = cfi_new_block(rc, "fail");
            let rb = cfi_new_block(rc, "return");
            let res = ut_call(eb, atexit, globs[glob_of(atexit)].vty, [cd, c_null(pt), dso], "call");
            let cmp = create_inst(OP_ICMP, T_I1, [res, c_null(vals[res].ty)]);
            insts[inst_of(cmp)].pred = P_NE as u8;
            block_append_inst(eb, cmp);
            block_append_inst(eb, create_inst(OP_CONDBR, T_VOID, [cmp, fb, rb]));
            let trap = au_get_declaration(IID_trap, []);
            ut_call(fb, trap, globs[glob_of(trap)].vty, [], "");
            block_append_inst(fb, create_inst(OP_UNREACHABLE, T_VOID, []));
            block_append_inst(rb, create_inst(OP_RET, T_VOID, []));
            ut_append_to_global_ctors(m, rc, pv, assoc);
        }
    }
    ig_erase_global(gv, false);
    return PA_CFG;
}

// ---------------------------------------------------------------------------------------------
// LowerIFunc: port of llvm/lib/Transforms/Utils/LowerIFunc.cpp with lowerGlobalIFuncUsersAsGlobalCtor
// (llvm/lib/Transforms/Utils/ModuleUtils.cpp)

fn lower_ifunc_run(m: i32) -> u32 {
    if modules[m].first_ifunc < 0 { return PA_ALL; }
    var ifs: i32[>..<] = [];
    var gi = modules[m].first_ifunc;
    while gi >= 0 { ifs.push(gi); gi = globs[glob_of(gi)].next; }
    let te = ty_ptr(dl_prog_as);
    let tt = ty_array(te, ifs.len);
    let pal = dl_align(te, true);
    let tab = ig_new_gvar(m, tt, false, LK_INTERNAL, c_poison(tt), 0, 0);
    module_append_global(tab);
    globs[glob_of(tab)].align = (log2_exact(pal) + 1) as u8;
    let ctor = ut_new_function(m, ut_fn_ty(T_VOID, []), LK_INTERNAL, dl_prog_as, "");
    let bb = cfi_new_block(ctor, "");
    var idx: i64 = 0;
    for g in ifs {
        let rf = ut_strip_casts_and_aliases(op(g, 0));
        if vals[rf].kind != VK_FUNC { fatal("LowerIFunc: an ifunc resolver that is not a function is not ported yet"); }
        if ty_fn_nparams(globs[glob_of(rf)].vty) != 0 { continue; }
        let rv = ut_call(bb, rf, globs[glob_of(rf)].vty, [], "");
        irb_set_end(bb);
        irb_dl = -1;
        irb_set_prefix("");
        let casted = irb_ptr_cast(rv, te, "");
        let gep = irb_gep(tt, tab, [c_int(T_I32, 0), c_int(T_I32, idx)], GEP_INBOUNDS | GEP_NUSW, "", true);
        idx++;
        irb_store(casted, gep, pal, false);
        var u = first_use(g);
        while u >= 0 {
            let nx = uses[u].next;
            let us = uses[u].user;
            if is_inst(us) {
                irb_set_before(us);
                irb_set_prefix("");
                let ld = irb_load(te, gep, pal, false, "", true);
                let rc = irb_ptr_cast(ld, vals[g].ty, "");
                for k in nops(us) { if op(us, k) == g { set_op(us, k, rc); } }
            }
            u = nx;
        }
        if first_use(g) < 0 { ig_erase_global(g, false); }
    }
    block_append_inst(bb, create_inst(OP_RET, T_VOID, []));
    ut_append_to_global_ctors(m, ctor, 10, c_null(ty_ptr(0)));
    return PA_NONE;
}

// Value::stripPointerCastsAndAliases (an interposable alias stops the walk)
fn ut_strip_casts_and_aliases(v0: i32) -> i32 {
    var v = v0;
    while true {
        v = strip_pointer_casts(v);
        if vals[v].kind == VK_ALIAS && !gv_is_interposable(v, false) { v = op(v, 0); continue; }
        break;
    }
    return v;
}

// ---------------------------------------------------------------------------------------------
// FatLtoCleanup: port of llvm/lib/Transforms/IPO/FatLTOCleanup.cpp (cleanUpTypeCheckedLoad, FatLtoCleanup::run)

fn fatlto_cleanup_type_checked_load(m: i32, f: i32, rel: bool) -> bool {
    var changed = false;
    var u = first_use(f);
    while u >= 0 {
        let nx = uses[u].next;
        let i = uses[u].user;
        if !is_inst(i) { u = nx; continue; }
        irb_set_before(i);
        irb_set_prefix("");
        let p = cb_arg(i, 0);
        let off = cb_arg(i, 1);
        let pt = ty_field(vals[i].ty, 0);
        var ld: i32 = -1;
        if rel {
            // CreateIntrinsicWithoutFolding(load_relative, {Offset type}, {Ptr, Offset}, nullptr, "rel_load")
            ld = irb_intrinsic_call(IID_load_relative, [vals[off].ty as i32], [p, off], []);
            set_name(ld, "rel_load");
        } else {
            let pa = irb_gep(T_I8, p, [off], 0, "", true);
            ld = irb_load(pt, pa, dl_align(pt, true), false, "vfunc", true);
        }
        // CreateInsertValue folds the constant one (ConstantFolder::FoldInsertValue)
        var r = cf_insertvalue(c_poison(vals[i].ty), c_true(), [1]);
        if r < 0 { fatal("internal: FatLTOCleanup: insertvalue did not fold"); }
        r = irb_insertvalue(r, ld, [0], "");
        rauw(i, r);
        inst_erase_from_parent(i);
        changed = true;
        u = nx;
    }
    if changed { func_erase_from_parent(f); }
    return changed;
}

fn fatlto_cleanup_run(m: i32) -> u32 {
    let f1 = ut_intrinsic_decl_if_exists(m, IID_type_checked_load);
    let f2 = ut_intrinsic_decl_if_exists(m, IID_type_checked_load_relative);
    var changed = false;
    if f1 >= 0 && fatlto_cleanup_type_checked_load(m, f1, false) { changed = true; }
    if f2 >= 0 && fatlto_cleanup_type_checked_load(m, f2, true) { changed = true; }
    return if changed { PA_NONE } else { PA_ALL };
}
// Intrinsic::getDeclarationIfExists(M, ID) for a non-overloaded intrinsic
fn ut_intrinsic_decl_if_exists(m: i32, id: i64) -> i32 {
    var f = modules[m].first_func;
    while f >= 0 { if func_iid(f) == id { return f; } f = globs[glob_of(f)].next; }
    return -1;
}

// ---------------------------------------------------------------------------------------------
// StripDeadDebugInfoPass (stripDeadDebugInfoImpl) with the part of DebugInfoFinder (llvm/lib/IR/DebugInfo.cpp:
// processModule, processCompileUnit, processType, processImportedEntity, processScope, processSubprogram,
// processVariable, processLocation, processDbgRecord, processInstruction) that finds the compile units.

var dif_seen = hm_new();       // NodesSeen
var dif_cus: i32[>..<];         // CUs, in discovery order
var dif_sps: i32[>..<];         // SPs
var dif_gvs: i32[>..<];         // GVs (DIGlobalVariableExpressions)
var dif_tys: i32[>..<];         // TYs
var dif_mac: i32[>..<];         // Macros: (DIMacro, DIMacroFile or -1) pairs
fn dif_reset() { hm_clear(dif_seen); dif_cus.clear(); dif_sps.clear(); dif_gvs.clear(); dif_tys.clear(); dif_mac.clear(); }
fn dif_insert(n: i32) -> bool { if hm_has(dif_seen, n as u64) { return false; } hm_put(dif_seen, n as u64, 1); return true; }
fn dif_is_di(n: i32) -> bool { n >= 0 && mds[n].kind == MK_DI }
fn dif_is_type(n: i32) -> bool {
    if !dif_is_di(n) { return false; }
    let k = di_kind(n);
    return k == DIK_BASICTYPE || k == DIK_FIXEDPOINTTYPE || k == DIK_STRINGTYPE || k == DIK_DERIVEDTYPE ||
           k == DIK_COMPOSITETYPE || k == DIK_SUBROUTINETYPE || k == DIK_SUBRANGETYPE;
}
fn dif_is_kind(n: i32, k: i64) -> bool { dif_is_di(n) && di_kind(n) == k }
fn dif_tuple_ops(t: i32, out: i32[>..<]&) {
    if t < 0 { return; }
    for k in mds[t].nops as i64 { out.push(md_op(t, k)); }
}

fn dif_nops(t: i32) -> i64 { if t < 0 { 0 } else { mds[t].nops as i64 } }
// a field the node's kind may not have (DIType::getScope of a DIBasicType is null)
fn dif_slot(m: i32, name: const u8[:]) -> i32 {
    if m < 0 || mds[m].kind != MK_DI { return -1; }
    let k = di_field_index(di_kind(m), name);
    if k < 0 { return -1; }
    return md_op(m, k);
}
recursive fn dif_process_cu(cu: i32) {
    if cu < 0 || !dif_insert(cu) { return; }
    dif_cus.push(cu);
    let gs = dif_slot(cu, "globals");
    for k in dif_nops(gs) { dif_process_gve(md_op(gs, k)); }
    let es = dif_slot(cu, "enums");
    for k in dif_nops(es) { dif_process_type(md_op(es, k)); }
    let rs = dif_slot(cu, "retainedTypes");
    for k in dif_nops(rs) {
        let r = md_op(rs, k);
        if dif_is_type(r) { dif_process_type(r); } else { dif_process_subprogram(r); }
    }
    let is = dif_slot(cu, "imports");
    for k in dif_nops(is) { dif_process_imported(md_op(is, k)); }
    let ms = dif_slot(cu, "macros");
    for k in dif_nops(ms) { dif_process_macro_node(md_op(ms, k), -1); }
}
// processGlobalVariableExpression(GVE)
recursive fn dif_process_gve(g: i32) {
    if g < 0 || !dif_insert(g) { return; }
    dif_gvs.push(g);
    let gv = dif_slot(g, "var");
    if gv >= 0 { dif_process_scope(dif_slot(gv, "scope")); dif_process_type(dif_slot(gv, "type")); }
}
// processImportedEntity(Import)
recursive fn dif_process_imported(i: i32) {
    if i < 0 { return; }
    let ent = dif_slot(i, "entity");
    if dif_is_type(ent) { dif_process_type(ent); }
    else if dif_is_kind(ent, DIK_SUBPROGRAM) { dif_process_subprogram(ent); }
    else if dif_is_kind(ent, DIK_NAMESPACE) || dif_is_kind(ent, DIK_MODULE) { dif_process_scope(dif_slot(ent, "scope")); }
}
// processMacroNode(Macro, CurrentMacroFile)
recursive fn dif_process_macro_node(m: i32, mf: i32) {
    if m < 0 { return; }
    if dif_is_kind(m, DIK_MACRO) {
        if dif_insert(m) { dif_mac.push(m); dif_mac.push(mf); }
        return;
    }
    if !dif_insert(m) { return; }
    let el = dif_slot(m, "nodes");
    for k in dif_nops(el) { dif_process_macro_node(md_op(el, k), m); }
}
recursive fn dif_process_type(t: i32) {
    if t < 0 || !dif_is_type(t) || !dif_insert(t) { return; }
    dif_tys.push(t);
    dif_process_scope(dif_slot(t, "scope"));
    let k = di_kind(t);
    if k == DIK_SUBROUTINETYPE {
        let ts = dif_slot(t, "types");
        for j in dif_nops(ts) { dif_process_type(md_op(ts, j)); }
        return;
    }
    if k == DIK_COMPOSITETYPE {
        dif_process_type(dif_slot(t, "baseType"));
        dif_process_type(dif_slot(t, "vtableHolder"));
        dif_process_type(dif_slot(t, "discriminator"));
        dif_process_type(dif_slot(t, "specification"));
        dif_process_variable_any(dif_slot(t, "dataLocation"));
        dif_process_variable_any(dif_slot(t, "associated"));
        dif_process_variable_any(dif_slot(t, "allocated"));
        let el = dif_slot(t, "elements");
        for j in dif_nops(el) {
            let x = md_op(el, j);
            if dif_is_type(x) { dif_process_type(x); } else if dif_is_kind(x, DIK_SUBPROGRAM) { dif_process_subprogram(x); }
            else if dif_is_kind(x, DIK_SUBRANGE) || dif_is_kind(x, DIK_GENERICSUBRANGE) {
                dif_process_variable_any(dif_slot(x, "lowerBound"));
                dif_process_variable_any(dif_slot(x, "count"));
                dif_process_variable_any(dif_slot(x, "upperBound"));
                dif_process_variable_any(dif_slot(x, "stride"));
            }
        }
        return;
    }
    if k == DIK_STRINGTYPE { dif_process_variable_any(dif_slot(t, "stringLength")); return; }
    if k == DIK_SUBRANGETYPE {
        dif_process_type(dif_slot(t, "baseType"));
        for f in ["lowerBound", "upperBound", "stride", "bias"] {
            let b = dif_slot(t, f);
            if dif_is_kind(b, DIK_LOCALVARIABLE) || dif_is_kind(b, DIK_GLOBALVARIABLE) { dif_process_variable_any(b); }
            else if dif_is_kind(b, DIK_DERIVEDTYPE) { dif_process_type(b); }
        }
        return;
    }
    if k == DIK_DERIVEDTYPE { dif_process_type(dif_slot(t, "baseType")); }
}
recursive fn dif_process_scope(s: i32) {
    if s < 0 || !dif_is_di(s) { return; }
    if dif_is_type(s) { dif_process_type(s); return; }
    let k = di_kind(s);
    if k == DIK_COMPILEUNIT { if dif_insert(s) { dif_cus.push(s); } return; }
    if k == DIK_SUBPROGRAM { dif_process_subprogram(s); return; }
    // addScope: a scope with no operands is treated as null
    if mds[s].nops == 0 || !dif_insert(s) { return; }
    if k == DIK_LEXICALBLOCK || k == DIK_LEXICALBLOCKFILE || k == DIK_NAMESPACE || k == DIK_MODULE { dif_process_scope(dif_slot(s, "scope")); }
}
recursive fn dif_process_subprogram(sp: i32) {
    if sp < 0 || !dif_insert(sp) { return; }
    dif_sps.push(sp);
    dif_process_scope(dif_slot(sp, "scope"));
    dif_process_cu(dif_slot(sp, "unit"));
    dif_process_type(dif_slot(sp, "type"));
    let tp = dif_slot(sp, "templateParams");
    for j in dif_nops(tp) {
        let x = md_op(tp, j);
        if x >= 0 && (dif_is_kind(x, DIK_TEMPLATETYPEPARAM) || dif_is_kind(x, DIK_TEMPLATEVALUEPARAM)) { dif_process_type(dif_slot(x, "type")); }
    }
    // forEachRetainedNode: local variables, labels, imported entities, types, global variable expressions
    let rn = dif_slot(sp, "retainedNodes");
    for j in dif_nops(rn) {
        let x = md_op(rn, j);
        if x < 0 { continue; }
        if dif_is_kind(x, DIK_LOCALVARIABLE) { dif_process_variable(x); }
        else if dif_is_kind(x, DIK_LABEL) { }
        else if dif_is_kind(x, DIK_IMPORTEDENTITY) { dif_process_imported(x); }
        else if dif_is_type(x) { dif_process_type(x); }
        else if dif_is_kind(x, DIK_GLOBALVAREXPR) { dif_process_gve(x); }
        else { fatal("LLVM ERROR: Unexpected retained node!"); }
    }
}
// processVariable(DIVariable *): only a DILocalVariable is walked
recursive fn dif_process_variable_any(v: i32) { if dif_is_kind(v, DIK_LOCALVARIABLE) { dif_process_variable(v); } }
recursive fn dif_process_variable(v: i32) {
    if v < 0 || !dif_insert(v) { return; }
    dif_process_scope(dif_slot(v, "scope"));
    dif_process_type(dif_slot(v, "type"));
}
recursive fn dif_process_location(l: i32) {
    if l < 0 { return; }
    dif_process_scope(dif_slot(l, "scope"));
    dif_process_location(dif_slot(l, "inlinedAt"));
}
fn dif_process_instruction(i: i32) {
    let dl = inst_get_md(i, 0);
    if dl >= 0 { dif_process_location(dl); }
    var r = inst_first_dbg(i);
    while r >= 0 {
        if dbgrecs[r].kind as i64 != DR_LABEL { dif_process_variable(dbgrecs[r].dvar); }
        dif_process_location(dbgrecs[r].dl);
        r = dbgrecs[r].next;
    }
}
fn dif_process_function(f: i32) {
    let sp = func_subprogram(f);
    if sp >= 0 { dif_process_subprogram(sp); }
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { dif_process_instruction(i); i = inst_next(i); }
        bb = block_next(bb);
    }
}

// DIExpression::isConstant()
fn ut_diexpr_is_constant(e: i32) -> bool {
    if e < 0 { return false; }
    let n = diexpr_nelems(e);
    if (n != 2 && n != 3 && n != 6) { return false; }
    let e0 = diexpr_elem(e, 0);
    if e0 != 0x11 && e0 != 0x10 { return false; }
    if n == 2 && e0 == 0x11 { return true; }
    if n == 3 && diexpr_elem(e, 2) != 0x9f { return false; }
    if n == 6 && (diexpr_elem(e, 2) != 0x9f || diexpr_elem(e, 3) != DW_OP_LLVM_fragment) { return false; }
    return true;
}

fn strip_dead_debug_info_run(m: i32) -> u32 {
    var changed = false;
    // F.processModule(M)
    dif_reset();
    let k = dbgify_named_md_find(m, "llvm.dbg.cu");
    // M.debug_compile_units(): SkipNoDebugCUs leaves out the emissionKind NoDebug ones
    if k >= 0 {
        for j in named_mds[k].nops {
            let cu = md_ops[named_mds[k].ops + j];
            if cu >= 0 && dif_is_kind(cu, DIK_COMPILEUNIT) && di_int(cu, "emissionKind") == 0 { continue; }
            dif_process_cu(cu);
        }
    }
    var f = modules[m].first_func;
    while f >= 0 { dif_process_function(f); f = globs[glob_of(f)].next; }
    var all_cus: i32[>..<] = [];
    for c in dif_cus { all_cus.push(c); }
    // LiveGVs: the !dbg attachments of the globals
    var live_gvs = hm_new();
    var g = modules[m].first_gvar;
    while g >= 0 {
        let gg = globs[glob_of(g)];
        for a in gg.nmd { if md_att[gg.md + 2 * a] == 0 { hm_put(live_gvs, md_att[gg.md + 2 * a + 1] as u64, 1); } }
        g = globs[glob_of(g)].next;
    }
    // LiveCUs (std::set<DICompileUnit *>: in creation order here)
    dif_reset();
    f = modules[m].first_func;
    while f >= 0 { dif_process_function(f); f = globs[glob_of(f)].next; }
    var live_cus = hm_new();
    for c in dif_cus { hm_put(live_cus, c as u64, 1); }
    let strip_consts = flag_bool("strip-global-constants", false);
    var visited = hm_new();
    var dead_cus = false;
    for cu in all_cus {
        var change = false;
        var live: i32[>..<] = [];
        var gs: i32[>..<] = [];
        dif_tuple_ops(di_slot(cu, "globals"), gs);
        for dig in gs {
            if dig < 0 { continue; }
            let ex = di_slot(dig, "expr");
            if ut_diexpr_is_constant(ex) && !strip_consts { hm_put(live_gvs, dig as u64, 1); }
            if hm_has(visited, dig as u64) { continue; }
            hm_put(visited, dig as u64, 1);
            if hm_has(live_gvs, dig as u64) { live.push(dig); } else { change = true; }
        }
        if live.len > 0 { hm_put(live_cus, cu as u64, 1); }
        else if !hm_has(live_cus, cu as u64) { dead_cus = true; }
        if change {
            // DIC->replaceGlobalVariables(MDTuple::get(C, LiveGlobalVariables))
            let t = md_get(MK_TUPLE, -1, live, false);
            md_ops[mds[cu].ops + di_field_index(DIK_COMPILEUNIT, "globals")] = t;
            changed = true;
        }
    }
    if dead_cus {
        let nk = dbgify_named_md_get_or_insert(m, "llvm.dbg.cu");
        named_mds[nk].nops = 0;
        var cs: i32[>..<] = [];
        for c in all_cus { if hm_has(live_cus, c as u64) { cs.push(c); } }
        for c in dif_cus { if hm_has(live_cus, c as u64) { var dup = false; for x in cs { if x == c { dup = true; } } if !dup { cs.push(c); } } }
        std_sort(cs, 0, cs.len) { a, b => a < b };
        for c in cs { dbgify_named_md_add(nk, c); }
        changed = true;
    }
    return PA_CFG;
}

// ---------------------------------------------------------------------------------------------
// HipStdPar: port of HipStdParAllocationInterpositionPass::run and HipStdParMathFixupPass::run
// (llvm/lib/Transforms/HipStdPar/HipStdPar.cpp, with eraseFromModule and the ReplaceMap / HiddenMap /
// MathLibToHipStdPar tables)

let HSP_REPLACE: const u8[:][] = [
    "aligned_alloc", "__hipstdpar_aligned_alloc", "calloc", "__hipstdpar_calloc", "free", "__hipstdpar_free",
    "malloc", "__hipstdpar_malloc", "memalign", "__hipstdpar_aligned_alloc", "mmap", "__hipstdpar_mmap",
    "munmap", "__hipstdpar_munmap", "posix_memalign", "__hipstdpar_posix_aligned_alloc", "realloc", "__hipstdpar_realloc",
    "reallocarray", "__hipstdpar_realloc_array", "_ZdaPv", "__hipstdpar_operator_delete", "_ZdaPvm", "__hipstdpar_operator_delete_sized",
    "_ZdaPvSt11align_val_t", "__hipstdpar_operator_delete_aligned", "_ZdaPvmSt11align_val_t", "__hipstdpar_operator_delete_aligned_sized",
    "_ZdlPv", "__hipstdpar_operator_delete", "_ZdlPvm", "__hipstdpar_operator_delete_sized",
    "_ZdlPvSt11align_val_t", "__hipstdpar_operator_delete_aligned", "_ZdlPvmSt11align_val_t", "__hipstdpar_operator_delete_aligned_sized",
    "_Znam", "__hipstdpar_operator_new", "_ZnamRKSt9nothrow_t", "__hipstdpar_operator_new_nothrow",
    "_ZnamSt11align_val_t", "__hipstdpar_operator_new_aligned", "_ZnamSt11align_val_tRKSt9nothrow_t", "__hipstdpar_operator_new_aligned_nothrow",
    "_Znwm", "__hipstdpar_operator_new", "_ZnwmRKSt9nothrow_t", "__hipstdpar_operator_new_nothrow",
    "_ZnwmSt11align_val_t", "__hipstdpar_operator_new_aligned", "_ZnwmSt11align_val_tRKSt9nothrow_t", "__hipstdpar_operator_new_aligned_nothrow",
    "__builtin_calloc", "__hipstdpar_calloc", "__builtin_free", "__hipstdpar_free", "__builtin_malloc", "__hipstdpar_malloc",
    "__builtin_operator_delete", "__hipstdpar_operator_delete", "__builtin_operator_new", "__hipstdpar_operator_new",
    "__builtin_realloc", "__hipstdpar_realloc", "__libc_calloc", "__hipstdpar_calloc", "__libc_free", "__hipstdpar_free",
    "__libc_malloc", "__hipstdpar_malloc", "__libc_memalign", "__hipstdpar_aligned_alloc", "__libc_realloc", "__hipstdpar_realloc"];
let HSP_HIDDEN: const u8[:][] = [
    "__hipstdpar_hidden_malloc", "__libc_malloc", "__hipstdpar_hidden_free", "__libc_free",
    "__hipstdpar_hidden_memalign", "__libc_memalign", "__hipstdpar_hidden_mmap", "mmap", "__hipstdpar_hidden_munmap", "munmap"];

fn hsp_get_or_insert_function(m: i32, name: const u8[:], fty: i32, al: i32) -> i32 {
    let ex = symtab_lookup(modules[m].symtab, intern(name));
    if ex >= 0 {
        if vals[ex].kind != VK_FUNC { fatal("HipStdPar: getOrInsertFunction of a name used by a non-function is not ported yet"); }
        return ex;
    }
    let f = ig_new_function(m, fty, LK_EXTERNAL, dl_prog_as);
    module_append_global(f);
    set_name(f, name);
    func_update_iid(f);
    if al >= 0 { globs[glob_of(f)].attrs = al; }
    return f;
}

fn hipstdpar_interpose_alloc_run(m: i32) -> u32 {
    var f = modules[m].first_func;
    while f >= 0 {
        let nx = globs[glob_of(f)].next;
        if vals[f].name >= 0 {
            let name = val_name(f);
            var j: i64 = 0;
            while j < HSP_REPLACE.len { if HSP_REPLACE[j] == name { break; } j += 2; }
            if j < HSP_REPLACE.len {
                let r = ig_module_function(m, HSP_REPLACE[j + 1]);
                if r >= 0 { rauw(f, r); }
                else {
                    // DiagnosticInfoUnsupported(F, W, F.getSubprogram(), DS_Warning)
                    var w: u8[>..] = [];
                    w.append("warning: ");
                    let sp = func_subprogram(f);
                    if sp < 0 { w.append("<unknown>:0:0"); }
                    else { w.append(di_str(di_slot(sp, "file"), "filename")); w.append(str(":", di_int(sp, "scopeLine"), ":0")); }
                    w.append(": in function ");
                    w.append(name);
                    w.push(' ');
                    let mark = out.len;
                    put_type(globs[glob_of(f)].vty);
                    w.append(out[mark..]);
                    out.resize(mark);
                    w.append(": cannot be interposed, missing: ");
                    w.append(HSP_REPLACE[j + 1]);
                    w.append(". Tried to run the allocation interposition pass without the replacement functions available.\n\n");
                    errbuf.append(w);
                }
            }
        }
        f = nx;
    }
    var k: i64 = 0;
    while k < HSP_HIDDEN.len {
        let hf = ig_module_function(m, HSP_HIDDEN[k]);
        if hf >= 0 {
            let r = hsp_get_or_insert_function(m, HSP_HIDDEN[k + 1], globs[glob_of(hf)].vty, globs[glob_of(hf)].attrs);
            rauw(hf, r);
            // eraseFromModule(*F)
            if first_use(hf) >= 0 { rauw(hf, c_poison(vals[hf].ty)); }
            func_erase_from_parent(hf);
        }
        k += 2;
    }
    return PA_NONE;
}

let HSP_MATH: const u8[:][] = [
    "acosh", "__hipstdpar_acosh_f64", "acoshf", "__hipstdpar_acosh_f32", "asinh", "__hipstdpar_asinh_f64",
    "asinhf", "__hipstdpar_asinh_f32", "atanh", "__hipstdpar_atanh_f64", "atanhf", "__hipstdpar_atanh_f32",
    "cbrt", "__hipstdpar_cbrt_f64", "cbrtf", "__hipstdpar_cbrt_f32", "erf", "__hipstdpar_erf_f64",
    "erff", "__hipstdpar_erf_f32", "erfc", "__hipstdpar_erfc_f64", "erfcf", "__hipstdpar_erfc_f32",
    "fdim", "__hipstdpar_fdim_f64", "fdimf", "__hipstdpar_fdim_f32", "expm1", "__hipstdpar_expm1_f64",
    "expm1f", "__hipstdpar_expm1_f32", "hypot", "__hipstdpar_hypot_f64", "hypotf", "__hipstdpar_hypot_f32",
    "ilogb", "__hipstdpar_ilogb_f64", "ilogbf", "__hipstdpar_ilogb_f32", "lgamma", "__hipstdpar_lgamma_f64",
    "lgammaf", "__hipstdpar_lgamma_f32", "log1p", "__hipstdpar_log1p_f64", "log1pf", "__hipstdpar_log1p_f32",
    "logb", "__hipstdpar_logb_f64", "logbf", "__hipstdpar_logb_f32", "nextafter", "__hipstdpar_nextafter_f64",
    "nextafterf", "__hipstdpar_nextafter_f32", "nexttoward", "__hipstdpar_nexttoward_f64", "nexttowardf", "__hipstdpar_nexttoward_f32",
    "remainder", "__hipstdpar_remainder_f64", "remainderf", "__hipstdpar_remainder_f32", "remquo", "__hipstdpar_remquo_f64",
    "remquof", "__hipstdpar_remquo_f32", "scalbln", "__hipstdpar_scalbln_f64", "scalblnf", "__hipstdpar_scalbln_f32",
    "scalbn", "__hipstdpar_scalbn_f64", "scalbnf", "__hipstdpar_scalbn_f32", "tgamma", "__hipstdpar_tgamma_f64",
    "tgammaf", "__hipstdpar_tgamma_f32"];

fn hipstdpar_math_fixup_run(m: i32) -> u32 {
    if modules[m].first_func < 0 { return PA_ALL; }
    var fs: i32[>..<] = [];
    var names: u8[>..] = [];
    var nat: i64[>..<] = [];
    var f = modules[m].first_func;
    while f >= 0 {
        if vals[f].name >= 0 {
            let n = val_name(f);
            let id = func_iid(f);
            var target: i64 = -1;    // -1 skip, 0 the table entry in `tj`, 1 the renamed intrinsic
            var tj: i64 = -1;
            if id == 0 {
                var j: i64 = 0;
                while j < HSP_MATH.len { if HSP_MATH[j] == n { tj = j + 1; break; } j += 2; }
                if tj >= 0 { target = 0; }
            } else if id == IID_acos || id == IID_asin || id == IID_atan || id == IID_atan2 || id == IID_cosh ||
                      id == IID_modf || id == IID_sinh || id == IID_tan || id == IID_tanh {
                target = 1;
            } else if ty_fn_ret(globs[glob_of(f)].vty) == T_DOUBLE &&
                      (id == IID_cos || id == IID_exp || id == IID_exp2 || id == IID_log || id == IID_log10 ||
                       id == IID_log2 || id == IID_pow || id == IID_sin) {
                target = 1;
            }
            if target >= 0 {
                // case not_intrinsic: emplace_back(&F, It->second) and `break` out of the switch, so the
                // emplace_back(&F, N) after it runs too (LLVM 23)
                if target == 0 {
                    fs.push(f);
                    nat.push(names.len);
                    names.append(HSP_MATH[tj]);
                    nat.push(names.len);
                }
                fs.push(f);
                nat.push(names.len);
                // llvm::replace(Name, '.', '_'); Name.replace(0, strlen("llvm"), "__hipstdpar")
                names.append("__hipstdpar");
                let cut: i64 = if n.len < 4 { n.len } else { 4 };
                for c in n[cut..] { names.push(if c == '.' { '_' } else { c }); }
                nat.push(names.len);
            }
        }
        f = globs[glob_of(f)].next;
    }
    for k in fs.len {
        let nm = names[nat[2 * k]..nat[2 * k + 1]];
        let r = hsp_get_or_insert_function(m, nm, globs[glob_of(fs[k])].vty, -1);
        rauw(fs[k], r);
    }
    return PA_NONE;
}

// ---------------------------------------------------------------------------------------------
// ModuleDebugInfoPrinterPass: port of llvm/lib/Analysis/ModuleDebugInfoPrinter.cpp (printFile,
// printModuleDebugInfo, run) over DebugInfoFinder::processModule (dif_*)

fn mdp_int(m: i32, name: const u8[:]) -> i64 {
    if m < 0 || mds[m].kind != MK_DI || di_field_index(di_kind(m), name) < 0 { return 0; }
    return di_int(m, name);
}
fn mdp_str(m: i32, name: const u8[:]) -> const u8[:] {
    if m < 0 || mds[m].kind != MK_DI || di_field_index(di_kind(m), name) < 0 { return ""; }
    return di_str(m, name);
}
// printFile(O, Filename, Directory, Line)
fn mdp_print_file(o: u8[>..]&, file: i32, line: i64) {
    let fname = mdp_str(file, "filename");
    if fname.len == 0 { return; }
    o.append(" from ");
    let dir = mdp_str(file, "directory");
    if dir.len > 0 { o.append(dir); o.push('/'); }
    o.append(fname);
    if line != 0 { o.append(str(":", line)); }
}
// DIType::getTag()
fn mdp_tag(t: i32) -> i64 {
    let k = di_kind(t);
    if di_field_index(k, "tag") >= 0 { return di_int(t, "tag"); }
    if k == DIK_SUBROUTINETYPE { return 0x15; }
    if k == DIK_BASICTYPE || k == DIK_FIXEDPOINTTYPE { return 0x24; }
    if k == DIK_STRINGTYPE { return 0x12; }
    if k == DIK_SUBRANGETYPE { return 0x21; }
    return 0;
}

fn module_debuginfo_print(m: i32) {
    dif_reset();
    // processModule: M.debug_compile_units() (without the NoDebug ones), then each function
    let k = dbgify_named_md_find(m, "llvm.dbg.cu");
    if k >= 0 {
        for j in named_mds[k].nops {
            let cu = md_ops[named_mds[k].ops + j];
            if cu >= 0 && dif_is_kind(cu, DIK_COMPILEUNIT) && di_int(cu, "emissionKind") == 0 { continue; }
            dif_process_cu(cu);
        }
    }
    var f = modules[m].first_func;
    while f >= 0 { dif_process_function(f); f = globs[glob_of(f)].next; }
    var o: u8[>..] = [];
    for cu in dif_cus {
        o.append("Compile unit: ");
        var ls: const u8[:] = "";
        var lv: i64 = 0;
        if di_has(cu, "sourceLanguageName") { lv = di_int(cu, "sourceLanguageName"); ls = dw_name(NAME_LNAME, VAL_LNAME, lv); }
        else { lv = di_int(cu, "language"); ls = dw_name(NAME_LANG, VAL_LANG, lv); }
        if ls.len > 0 { o.append(ls); } else { o.append(str("unknown-language(", lv, ")")); }
        mdp_print_file(o, dif_slot(cu, "file"), 0);
        o.push('\n');
    }
    for sp in dif_sps {
        o.append("Subprogram: ");
        o.append(mdp_str(sp, "name"));
        mdp_print_file(o, dif_slot(sp, "file"), mdp_int(sp, "line"));
        let ln = mdp_str(sp, "linkageName");
        if ln.len > 0 { o.append(" ('"); o.append(ln); o.append("')"); }
        o.push('\n');
    }
    for g in dif_gvs {
        let gv = dif_slot(g, "var");
        o.append("Global variable: ");
        o.append(mdp_str(gv, "name"));
        mdp_print_file(o, dif_slot(gv, "file"), mdp_int(gv, "line"));
        let ln = mdp_str(gv, "linkageName");
        if ln.len > 0 { o.append(" ('"); o.append(ln); o.append("')"); }
        o.push('\n');
    }
    for t in dif_tys {
        o.append("Type:");
        let nm = mdp_str(t, "name");
        if nm.len > 0 { o.push(' '); o.append(nm); }
        mdp_print_file(o, dif_slot(t, "file"), mdp_int(t, "line"));
        let tk = di_kind(t);
        if tk == DIK_BASICTYPE || tk == DIK_FIXEDPOINTTYPE {
            o.push(' ');
            let e = mdp_int(t, "encoding");
            let es = dw_name(NAME_ATE, VAL_ATE, e);
            if es.len > 0 { o.append(es); } else { o.append(str("unknown-encoding(", e, ")")); }
        } else {
            o.push(' ');
            let tg = mdp_tag(t);
            let ts = dw_name(NAME_TAG, VAL_TAG, tg);
            if ts.len > 0 { o.append(ts); } else { o.append(str("unknown-tag(", tg, ")")); }
        }
        if tk == DIK_COMPOSITETYPE {
            let id = dif_slot(t, "identifier");
            if id >= 0 { o.append(" (identifier: '"); o.append(sbytes(mds[id].extra)); o.append("')"); }
        }
        o.push('\n');
    }
    var q: i64 = 0;
    while q < dif_mac.len {
        let mac = dif_mac[q];
        let mf = dif_mac[q + 1];
        q += 2;
        o.append("Macro: ");
        let mt = mdp_int(mac, "type");
        let ms = dw_name(NAME_MACINFO, VAL_MACINFO, mt);
        if ms.len > 0 { o.append(ms); } else { o.append(str("unknown-macinfo(", mt, ")")); }
        o.append(" '"); o.append(mdp_str(mac, "name")); o.push('\'');
        let mv = mdp_str(mac, "value");
        if mv.len > 0 { o.append(" = '"); o.append(mv); o.push('\''); }
        let mff = if mf >= 0 { dif_slot(mf, "file") } else { -1 };
        if mf >= 0 && mff >= 0 { mdp_print_file(o, mff, mdp_int(mf, "line")); }
        else { o.append(str(" at line ", mdp_int(mac, "line"))); }
        o.push('\n');
    }
    errbuf.append(o);
}

// ---------------------------------------------------------------------------------------------
// CFGSCCPrinterPass: port of llvm/lib/Analysis/CFGSCCPrinter.cpp over scc_iterator<Function *>
// (llvm/include/llvm/ADT/SCCIterator.h: DFSVisitOne, DFSVisitChildren, GetNextSCC, hasCycle)

// Tarjan from the entry block: SCCs appended to `out` with their sizes in `sizes`
fn cfg_scc_blocks(fv: i32, out: i32[>..<]&, sizes: i64[>..<]&) {
    var num = hm_new();
    var visit_num: i64 = 0;
    var scc_stack: i32[>..<] = [];
    var vs_node: i32[>..<] = [];
    var vs_next: i64[>..<] = [];
    var vs_min: i64[>..<] = [];
    let entry = func_entry(fv);
    visit_num++;
    hm_put(num, entry as u64, visit_num);
    scc_stack.push(entry);
    vs_node.push(entry); vs_next.push(0); vs_min.push(visit_num);
    while vs_node.len > 0 {
        var got = false;
        while vs_node.len > 0 && !got {
            while true {
                let t = vs_node.len - 1;
                let n = vs_node[t];
                if vs_next[t] >= block_nsucc(n) { break; }
                let child = block_succ(n, vs_next[t]);
                vs_next[t] = vs_next[t] + 1;
                let cn = hm_get(num, child as u64, -1);
                if cn < 0 {
                    visit_num++;
                    hm_put(num, child as u64, visit_num);
                    scc_stack.push(child);
                    vs_node.push(child); vs_next.push(0); vs_min.push(visit_num);
                    continue;
                }
                if vs_min[t] > cn { vs_min[t] = cn; }
            }
            let t = vs_node.len - 1;
            let vn = vs_node[t];
            let mn = vs_min[t];
            vs_node.pop(); vs_next.pop(); vs_min.pop();
            if vs_node.len > 0 && vs_min[vs_node.len - 1] > mn { vs_min[vs_node.len - 1] = mn; }
            if mn != hm_get(num, vn as u64, -1) { continue; }
            let start = out.len;
            while true {
                let x = scc_stack[scc_stack.len - 1];
                scc_stack.pop();
                out.push(x);
                hm_put(num, x as u64, 0x7FFFFFFF);
                if x == vn { break; }
            }
            sizes.push(out.len - start);
            got = true;
        }
    }
}

// BasicBlock::printAsOperand(OS, false): "%name", or the function slot number of an unnamed block
fn cfg_block_operand(fv: i32, bb: i32, o: u8[>..]&) {
    if vals[bb].name >= 0 {
        let mark = out.len;
        put_operand(bb, false);
        o.append(out[mark..]);
        out.resize(mark);
        return;
    }
    // SlotTracker::processFunction: unnamed arguments, then each block and its unnamed non-void instructions
    var slot: i64 = 0;
    for k in func_nargs(fv) { if vals[func_arg(fv, k)].name < 0 { slot++; } }
    var b = func_first_block(fv);
    while b >= 0 {
        if vals[b].name < 0 {
            if b == bb { o.append(str("%", slot)); return; }
            slot++;
        }
        var i = block_first(b);
        while i >= 0 { if vals[i].name < 0 && vals[i].ty != T_VOID { slot++; } i = inst_next(i); }
        b = block_next(b);
    }
}

fn cfg_sccs_print(fv: i32) {
    var o: u8[>..] = [];
    o.append("SCCs for Function ");
    o.append(val_name(fv));
    o.append(" in PostOrder:");
    var bs: i32[>..<] = [];
    var sz: i64[>..<] = [];
    cfg_scc_blocks(fv, bs, sz);
    var at: i64 = 0;
    for k in sz.len {
        o.append(str("\nSCC #", k + 1, ": "));
        for j in sz[k] {
            if j > 0 { o.append(", "); }
            cfg_block_operand(fv, bs[at + j], o);
        }
        if sz[k] == 1 {
            let n = bs[at];
            var self_loop = false;
            for q in block_nsucc(n) { if block_succ(n, q) == n { self_loop = true; } }
            if self_loop { o.append(" (Has self-loop)."); }
        }
        at += sz[k];
    }
    o.push('\n');
    errbuf.append(o);
}

// ---------------------------------------------------------------------------------------------
// StripGCRelocates: port of llvm/lib/Transforms/Utils/StripGCRelocates.cpp (stripGCRelocates, run)

// intrinsic id of a CallBase's direct callee (0 if not an intrinsic call)
fn sgr_callee_iid(v: i32) -> i64 {
    if !is_callbase(v) { return 0; }
    let c = cb_callee(v);
    if vals[c].kind != VK_FUNC { return 0; }
    return func_iid(c);
}

fn strip_gc_relocates_run(fv: i32) -> u32 {
    if func_entry(fv) < 0 { return PA_ALL; }
    var rels: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if sgr_callee_iid(i) == IID_experimental_gc_relocate {
                if sgr_callee_iid(op(i, 0)) == IID_experimental_gc_statepoint { rels.push(i); }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    for r in rels {
        // GCRelocateInst::getDerivedPtr()
        let orig = gc_ptr_operand(r, 2);
        if orig < 0 { fatal("internal: StripGCRelocates: no derived pointer"); }
        var rep = orig;
        if vals[r].ty != vals[orig].ty {
            rep = create_inst(OP_BITCAST, vals[r].ty, [orig]);
            inst_insert_before(rep, r);
            set_name(rep, "cast");
        }
        rauw(r, rep);
        inst_erase_from_parent(r);
    }
    if rels.len == 0 { return PA_ALL; }
    return PA_CFG;
}

// ---------------------------------------------------------------------------------------------
// LowerEmuTLS: port of llvm/lib/CodeGen/LowerEmuTLS.cpp (LowerEmuTLSPass::run, addEmuTlsVar,
// copyLinkageVisibility)

fn let_log2_plus1(a: i64) -> u8 { var k: u8 = 1; var x = a; while x > 1 { x = x / 2; k += 1; } return k; }

// Module::getOrInsertComdat (opt has one module: every comdat is in its symbol table)
fn let_get_or_insert_comdat(m: i32, name: i32) -> i32 {
    for x, k in comdats { if x.name == name { return k as i32; } }
    comdats.push(Comdat { name: name, kind: 0 });
    return (comdats.len - 1) as i32;
}

fn let_copy_linkage_visibility(m: i32, from: i32, to: i32) {
    ig_set_linkage(to, globs[glob_of(from)].linkage as i64);
    ig_set_visibility(to, globs[glob_of(from)].vis);
    // setDSOLocal
    globs[glob_of(to)].dso_local = globs[glob_of(from)].dso_local;
    let fc = globs[glob_of(from)].comdat;
    if fc >= 0 {
        let c = let_get_or_insert_comdat(m, vals[to].name);
        globs[glob_of(to)].comdat = c;
        comdats[c].kind = comdats[fc].kind;
    }
}

// Module::getOrInsertGlobal(Name, Ty) for a name that getNamedGlobal did not find
fn let_insert_global(m: i32, name: const u8[:], ty: i32) -> i32 {
    if symtab_lookup(modules[m].symtab, intern(name)) >= 0 {
        fatal(str("LowerEmuTLS: a local-linkage global or other value already named ", name, " is not supported"));
    }
    let gv = ig_new_gvar(m, ty, false, LK_EXTERNAL, -1, 0, 0);
    module_append_global(gv);
    set_name(gv, name);
    return gv;
}

fn let_add_emutls_var(m: i32, gv: i32) -> bool {
    var vn: u8[>..] = [];
    vn.append("__emutls_v.");
    vn.append(sbytes(vals[gv].name));
    if ig_module_gvar(m, vn, false) >= 0 { return false; }
    let np = c_null(T_PTR);
    let has_init = nops(gv) > 0;
    var init: i32 = -1;
    if has_init {
        init = op(gv, 0);
        let k = vals[init].kind;
        if k == VK_AGGZERO || (k == VK_CINT && ap_is_zero(ci_ap(init))) { init = -1; }
    }
    let wt = ty_int(dl_ptr(0).bits);
    let at = ints.len as i32;
    ints.push(wt); ints.push(wt); ints.push(T_PTR); ints.push(T_PTR);
    let st = ty_named_struct(-1);
    ty_set_body(st, at, 4, false);
    let ev = let_insert_global(m, vn, st);
    let_copy_linkage_visibility(m, gv, ev);
    if !has_init { return true; }
    let gvt = globs[glob_of(gv)].vty;
    let gva = pointer_alignment(gv);
    var tv: i32 = -1;
    if init >= 0 {
        var tn: u8[>..] = [];
        tn.append("__emutls_t.");
        tn.append(sbytes(vals[gv].name));
        if ig_module_gvar(m, tn, false) >= 0 { fatal("LowerEmuTLS: an existing __emutls_t. global is not supported"); }
        tv = let_insert_global(m, tn, gvt);
        globs[glob_of(tv)].is_const = 1;
        ig_set_initializer(tv, init);
        globs[glob_of(tv)].align = let_log2_plus1(gva);
        let_copy_linkage_visibility(m, gv, tv);
    }
    let e0 = c_int(wt, dl_store_size(gvt));
    let e1 = c_int(wt, gva);
    let e3 = if tv >= 0 { tv } else { np };
    ig_set_initializer(ev, c_aggregate(st, [e0, e1, np, e3]));
    let maxa = max(dl_align(wt, true), dl_align(T_PTR, true));
    globs[glob_of(ev)].align = let_log2_plus1(maxa);
    return true;
}

fn lower_emutls_run(m: i32) -> u32 {
    var tls: i32[>..<] = [];
    var g = modules[m].first_gvar;
    while g >= 0 { if globs[glob_of(g)].tls != 0 { tls.push(g); } g = globs[glob_of(g)].next; }
    var changed = false;
    for v in tls { if let_add_emutls_var(m, v) { changed = true; } }
    // PA.abandon<GlobalsAA, ModuleSummaryIndexAnalysis, StackSafetyGlobalAnalysis>
    return if changed { PA_NONE } else { PA_ALL };
}

// the module's target triple ("" if none)
fn ut_triple(m: i32) -> const u8[:] { let t = modules[m].triple; if t >= 0 { sbytes(t) } else { "" } }

// ---------------------------------------------------------------------------------------------
// CFGuard: port of llvm/lib/Transforms/CFGuard/CFGuard.cpp (CFGuardPass::run, CFGuardImpl)

fn cfg_insert_guard_check(gfn: i32, cb: i32) {
    irb_set_prefix("");
    irb_set_before(cb);
    let callee = cb_callee(cb);
    let ld = irb_load(T_PTR, gfn, dl_align(T_PTR, true), false, "", false);
    var opsv: i32[>..<] = [];
    opsv.push(callee);
    var pairs: i32[>..<] = [];
    for k in cb_nbundles(cb) {
        if sbytes(cb_bundle_tag(cb, k)) == "funclet" {
            let b = cb_bundle_begin(cb, k);
            for j in cb_bundle_count(cb, k) { opsv.push(op(cb, b + j)); }
            pairs.push(cb_bundle_tag(cb, k));
            pairs.push(cb_bundle_count(cb, k) as i32);
            break;
        }
    }
    opsv.push(ld);
    let ci = create_inst(OP_CALL, T_VOID, opsv);
    insts[inst_of(ci)].ty2 = ty_func_of(T_VOID, [T_PTR], false);
    cb_set_bundles(ci, 1, pairs, 0);
    insts[inst_of(ci)].cc = 19; // CallingConv::CFGuard_Check
    irb_insert(ci, "", false);
}

// CallInst/InvokeInst::Create(CB, Bundles, CB) with the "cfguardtarget" bundle, then setCalledOperand
fn cfg_insert_guard_dispatch(gfn: i32, cb: i32) {
    let o = iop(cb);
    if o != OP_CALL && o != OP_INVOKE { fatal("CFGuard: Unknown indirect call type (callbr)"); }
    irb_set_prefix("");
    irb_set_before(cb);
    let callee = cb_callee(cb);
    let ld = irb_load(vals[callee].ty, gfn, dl_align(vals[callee].ty, true), false, "", false);
    let na = cb_nargs(cb);
    var opsv: i32[>..<] = [];
    for k in na { opsv.push(cb_arg(cb, k)); }
    var pairs: i32[>..<] = [];
    for k in cb_nbundles(cb) {
        let b = cb_bundle_begin(cb, k);
        let n = cb_bundle_count(cb, k);
        for j in n { opsv.push(op(cb, b + j)); }
        pairs.push(cb_bundle_tag(cb, k));
        pairs.push(n as i32);
    }
    opsv.push(callee);
    pairs.push(intern("cfguardtarget"));
    pairs.push(1);
    if o == OP_INVOKE { opsv.push(invoke_normal_dest(cb)); opsv.push(invoke_unwind_dest(cb)); }
    opsv.push(ld);
    let nc = create_inst(o, vals[cb].ty, opsv);
    let ni = inst_of(nc);
    let oi = inst_of(cb);
    insts[ni].ty2 = insts[oi].ty2;
    if o == OP_CALL { insts[ni].pred = insts[oi].pred; }
    insts[ni].cc = insts[oi].cc;
    insts[ni].fmf = insts[oi].fmf;
    insts[ni].flags = insts[oi].flags;
    insts[ni].attrs = insts[oi].attrs;
    cb_set_bundles(nc, na, pairs, 0);
    inst_insert_before(nc, cb);
    let dl = inst_get_md(cb, 0);
    if dl >= 0 { inst_set_md(nc, 0, dl); }
    if vals[cb].name >= 0 { var nm: u8[>..] = []; nm.append(val_name(cb)); set_name(nc, nm); }
    rauw(cb, nc);
    inst_erase_from_parent(cb);
}

fn cfguard_run(fv: i32) -> u32 {
    let m = globs[glob_of(fv)].module;
    // CFGuardImpl::doInitialization
    if tli_module_flag_int(m, "cfguard") != 2 { return PA_ALL; }
    let mech = tli_module_flag_int(m, "cfguard-mechanism");
    var dispatch = false;
    if mech == 1 { dispatch = false; }
    else if mech == 2 { dispatch = true; }
    else { let tr = ut_triple(m); dispatch = starts_with(tr, "x86_64") || starts_with(tr, "amd64"); }
    let gname = if dispatch { "__guard_dispatch_icall_fptr" } else { "__guard_check_icall_fptr" };
    var gfn = symtab_lookup(modules[m].symtab, intern(gname));
    if gfn >= 0 && vals[gfn].kind != VK_GVAR { fatal(str("CFGuard: a non-variable named ", gname, " is not supported")); }
    if gfn < 0 {
        gfn = ig_new_gvar(m, T_PTR, false, LK_EXTERNAL, -1, 0, 0);
        module_append_global(gfn);
        set_name(gfn, gname);
        globs[glob_of(gfn)].dso_local = 1;
    }
    // CFGuardImpl::runOnFunction
    var calls: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if is_callbase(i) && cfg_is_indirect_call(i) && aset_find_str(alist_fn(insts[inst_of(i)].attrs), "guard_nocf") < 0 { calls.push(i); }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    for c in calls { if dispatch { cfg_insert_guard_dispatch(gfn, c); } else { cfg_insert_guard_check(gfn, c); } }
    return PA_NONE;
}

// CallBase::isIndirectCall
fn cfg_is_indirect_call(cb: i32) -> bool {
    let v = cb_callee(cb);
    if is_constant(v) || vals[v].kind == VK_FUNC { return false; }
    return vals[v].kind != VK_INLINEASM;
}

// ---------------------------------------------------------------------------------------------
// FlattenCFG: port of llvm/lib/Transforms/Utils/FlattenCFG.cpp (FlattenParallelAndOr, CompareIfRegionBlock,
// MergeIfRegion) and llvm/lib/Transforms/Scalar/FlattenCFGPass.cpp (iterativelyFlattenCFG, run)

fn fcfg_contains(xs: const i32[:], b: i32) -> bool { for x in xs { if x == b { return true; } } return false; }
fn fcfg_one_use(v: i32) -> bool { if is_constant_data(v) { return false; } let u = vals[v].first_use; return u >= 0 && uses[u].next < 0; }

// splice(end(), FromBB): every instruction (and the trailing records) of `from` to the end of `to`
fn fcfg_splice_all(to: i32, from: i32) {
    block_splice(to, -1, false, from, block_first(from), true, -1, false);
}

fn fcfg_parallel_and_or(bb: i32) -> bool {
    let f0 = block_first(bb);
    if f0 >= 0 && iop(f0) == OP_PHI { return false; }
    var last_cond: i32 = -1;
    var first_cond: i32 = -1;
    var uncond: i32 = -1;
    var idx: i64 = -1;
    // SmallPtrSet<BasicBlock *, 16> Preds(predecessors(BB)): insertion order while small
    var preds: i32[>..<] = [];
    each_pred(bb) { p => if !fcfg_contains(preds, p) { preds.push(p); } };
    // Past 16 elements the set iterates in pointer order. Every early exit below depends only on the set, not on
    // the order; only LastCondBlock (the last candidate seen) does, so more than one candidate fails loudly then.
    var n_last: i64 = 0;
    for pi in preds.len {
        let pred = preds[pi];
        let pp = single_pred(pred);
        let pt = block_terminator(pred);
        if iop(pt) == OP_BR {
            if uncond >= 0 || pp < 0 || !fcfg_contains(preds, pp) || cu_has_address_taken(pred) { return false; }
            uncond = pred;
            continue;
        }
        if iop(pt) != OP_CONDBR { return false; }
        let pc = op(pt, 0);
        if !fcfg_one_use(pc) { return false; }
        if pp >= 0 && fcfg_contains(preds, pp) {
            if cu_has_address_taken(pred) { return false; }
            var ci = block_first(pred);
            while ci >= 0 && ci != pt {
                if iop(ci) == OP_PHI || !spec_safe(ci, -1, false) { return false; }
                ci = inst_next(ci);
            }
        } else {
            if first_cond >= 0 { return false; }
            first_cond = pred;
        }
        let ps1 = term_succ(pt, 0);
        let ps2 = term_succ(pt, 1);
        let ps = if ps1 == bb { ps2 } else { ps1 };
        let cidx: i64 = if ps1 == bb { 0 } else { 1 };
        if idx == -1 { idx = cidx; } else if cidx != idx { return false; }
        if !fcfg_contains(preds, ps) { last_cond = pred; n_last++; }
        else if iop(block_terminator(ps)) == OP_BR { last_cond = pred; n_last++; }
    }
    if preds.len > 16 && n_last > 1 { fatal("FlattenCFG: more than 16 predecessors (SmallPtrSet pointer order) with several last-condition candidates is not supported"); }
    if first_cond < 0 || last_cond < 0 || first_cond == last_cond { return false; }
    let tbb = block_terminator(last_cond);
    let ps1 = term_succ(tbb, 0);
    let ps2 = term_succ(tbb, 1);
    let t1 = block_terminator(ps1);
    let t2 = block_terminator(ps2);
    let pbi1 = iop(t1) == OP_BR;
    let pbi2 = iop(t2) == OP_BR;
    if !pbi1 || term_succ(t1, 0) != ps2 {
        if !pbi2 || term_succ(t2, 0) != ps1 { return false; }
        var cur = last_cond;
        var ever = false;
        while cur != first_cond {
            let bi = block_terminator(cur);
            let ci = op(bi, 0);
            if is_inst(ci) && (iop(ci) == OP_ICMP || iop(ci) == OP_FCMP) {
                let p = inst_pred(ci);
                if p == 33 || p == 6 { // ICMP_NE, FCMP_ONE
                    insts[inst_of(ci)].pred = cmp_inverse_pred(p) as u8;
                    cu_swap_successors(bi);
                    ever = true;
                }
            }
            cur = single_pred(cur);
            if cur < 0 { fatal("internal: FlattenCFG: the condition chain lost its single predecessor"); }
        }
        return ever;
    }
    let p2f = block_first(ps2);
    if p2f >= 0 && iop(p2f) == OP_PHI { return false; }
    var pbi = block_terminator(first_cond);
    var pc = op(pbi, 0);
    irb_set_prefix("");
    loop {
        let cb = term_succ(pbi, 1 - idx);
        inst_erase_from_parent(block_terminator(first_cond));
        fcfg_splice_all(first_cond, cb);
        pbi = block_terminator(first_cond);
        let cc = op(pbi, 0);
        irb_set_before(pbi);
        let nc = irb_binop(if idx == 0 { OP_OR } else { OP_AND }, pc, cc, "", false);
        ic::replace_uses_of_with(pbi, cc, nc);
        pc = nc;
        // CB->dropAllReferences() (empty now); new UnreachableInst(CB)
        block_append_inst(cb, create_inst(OP_UNREACHABLE, T_VOID, []));
        if cb == last_cond { break; }
    }
    return true;
}

fn fcfg_compare_if_region_block(b1: i32, b2: i32, head2: i32) -> bool {
    let pti2 = block_terminator(head2);
    let pbi2 = block_first(head2);
    var i1 = block_first(b1);
    let e1 = block_terminator(b1);
    var i2 = block_first(b2);
    let e2 = block_terminator(b2);
    loop {
        if i1 == e1 {
            if i2 != e2 { return false; }
            break;
        }
        // iter2 may reach end2 first: isIdenticalTo then compares against the terminator
        if !ic::is_identical_to(i1, i2) { return false; }
        if inst_may_have_side_effects(i1) {
            if iop(i1) != OP_STORE || insts[inst_of(i1)].bits != 0 { return false; }
        }
        if inst_may_read_memory(i1) { return false; }
        if inst_may_write_memory(i1) {
            var bi = pbi2;
            while bi != pti2 {
                if inst_may_read_memory(bi) || inst_may_write_memory(bi) {
                    if aa_inst_inst_mr_simple(i1, bi) != MR_NO { return false; }
                }
                bi = inst_next(bi);
            }
        }
        i1 = inst_next(i1);
        i2 = inst_next(i2);
    }
    return true;
}

fn fcfg_merge_if_region(bb: i32) -> bool {
    let f0 = block_first(bb);
    if iop(f0) == OP_PHI { return false; }
    var dom2, it2, if2 = cu_get_if_condition(bb);
    if dom2 < 0 { return false; }
    let cinst2 = op(dom2, 0);
    if !is_inst(cinst2) { return false; }
    let second = inst_parent(cinst2);
    if cu_has_address_taken(second) { return false; }
    let dom1, it1, if1 = cu_get_if_condition(second);
    if dom1 < 0 { return false; }
    let cinst1 = op(dom1, 0);
    if !is_inst(cinst1) { return false; }
    let first = inst_parent(cinst1);
    if first == second { return false; }
    var invert2 = false;
    var comb: i64 = 0;
    if if1 == first {
        comb = OP_OR;
        if if2 != second {
            if it2 != second { return false; }
            invert2 = true;
            let t = it2; it2 = if2; if2 = t;
        }
        if !fcfg_compare_if_region_block(it1, it2, second) { return false; }
    } else if it1 == first {
        comb = OP_AND;
        if it2 != second {
            if if2 != second { return false; }
            invert2 = true;
            let t = it2; it2 = if2; if2 = t;
        }
        if !fcfg_compare_if_region_block(if1, if2, second) { return false; }
    } else {
        return false;
    }
    let pti2 = block_terminator(second);
    var ci = block_first(second);
    while ci != pti2 {
        if iop(ci) == OP_PHI || inst_may_have_side_effects(ci) || !spec_safe(ci, -1, false) { return false; }
        ci = inst_next(ci);
    }
    inst_erase_from_parent(block_terminator(first));
    fcfg_splice_all(first, second);
    let pbi = block_terminator(first);
    if invert2 { cu_invert_branch(pbi); }
    irb_set_prefix("");
    irb_set_before(pbi);
    let nc = irb_binop(comb, cinst1, op(pbi, 0), "", false);
    ic::replace_uses_of_with(pbi, op(pbi, 0), nc);
    if it1 != first { block_erase(it1); }
    if if1 != first { block_erase(if1); }
    block_erase(second);
    return true;
}

fn flatten_cfg_iterative(fv: i32) -> bool {
    // std::vector<WeakVH> Blocks: erased blocks become null
    var blocks: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 { blocks.push(b); b = block_next(b); }
    var changed = false;
    var local = true;
    while local {
        local = false;
        for k in blocks.len {
            let bb = blocks[k];
            if vals[bb].kind != VK_BLOCK { continue; }
            if fcfg_parallel_and_or(bb) || fcfg_merge_if_region(bb) { local = true; }
        }
        if local { changed = true; }
    }
    return changed;
}

fn flatten_cfg_run(fv: i32) -> u32 {
    aa_begin(fv);
    tli_cur_fn = fv;
    var ever = false;
    while flatten_cfg_iterative(fv) {
        cu_remove_unreachable_blocks(fv);
        ever = true;
    }
    return if ever { PA_NONE } else { PA_ALL };
}

// ---------------------------------------------------------------------------------------------
// AssumeBuilderPass: port of llvm/lib/Transforms/Utils/AssumeBundleBuilder.cpp (AssumeBuilderPass::run; the
// AssumeBuilderState / salvageKnowledge port is in knowledge.goose)

fn assume_builder_run(fv: i32) -> u32 {
    tli_cur_fn = fv;
    ac_build(fv);
    kn_use_dt = dt_valid(fv, DT_DOM);
    var insts_: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { insts_.push(i); i = inst_next(i); }
        bb = block_next(bb);
    }
    for i in insts_ { salvage_knowledge(i, true); }
    kn_use_dt = false;
    return PA_CFG;
}

// ---------------------------------------------------------------------------------------------
// AssumeSimplifyPass: port of llvm/lib/Transforms/Utils/AssumeBundleBuilder.cpp (struct AssumeSimplify:
// buildMapping, RunCleanup, dropRedundantKnowledge, mergeRange, mergeAssumes; simplifyAssumes)

var asf_todo: i32[>..<];          // CleanupToDo (a set: erase order does not matter)
var asf_bb: i32[>..<];            // BBToAssume: (block, assume) pairs, grouped and sorted by asf_build_mapping
var asf_as: i32[>..<];
var asf_changed: bool = false;
// Knowledge: (WasOn, kind) -> [(assume, arg, bundle)]
var asf_k_on: i32[>..<];
var asf_k_kind: i64[>..<];
var asf_k_asm: i32[>..<];
var asf_k_arg: u64[>..<];
var asf_k_bundle: i64[>..<];

fn asf_todo_insert(a: i32) { for x in asf_todo { if x == a { return; } } asf_todo.push(a); }

fn asf_build_mapping(fv: i32, filter_bool: bool) {
    asf_bb.clear();
    asf_as.clear();
    var all: i32[>..<] = [];
    ac_assumptions(fv, all);
    // per block (first-seen order of the blocks; the blocks are independent), each sorted by comesBefore
    var blocks: i32[>..<] = [];
    for a in all {
        if filter_bool {
            let c = op(a, 0);
            if vals[c].kind != VK_CINT || cint_is_zero(c) { continue; }
        }
        let b = inst_parent(a);
        if !fcfg_contains(blocks, b) { blocks.push(b); }
    }
    for b in blocks {
        var i = block_first(b);
        while i >= 0 {
            for a in all {
                if a != i { continue; }
                if filter_bool { let c = op(a, 0); if vals[c].kind != VK_CINT || cint_is_zero(c) { continue; } }
                asf_bb.push(b);
                asf_as.push(a);
            }
            i = inst_next(i);
        }
    }
}

fn asf_is_assume_with_empty_bundle(a: i32) -> bool {
    for k in cb_nbundles(a) { if sbytes(cb_bundle_tag(a, k)) != "ignore" { return false; } }
    return true;
}

fn asf_run_cleanup(force: bool) {
    for a in asf_todo {
        if is_dead(a) { continue; }
        let c = op(a, 0);
        if vals[c].kind != VK_CINT || cint_is_zero(c) || (!force && !asf_is_assume_with_empty_bundle(a)) { continue; }
        asf_changed = true;
        inst_erase_from_parent(a);
    }
    asf_todo.clear();
}

fn asf_remove_from_assume(a: i32, k: i64) {
    asf_todo_insert(a);
    if cb_bundle_count(a, k) > 0 {
        let b = cb_bundle_begin(a, k);
        set_op(a, b, c_poison(vals[op(a, b)].ty));
    }
    ints[insts[inst_of(a)].aux + 2 + 3 * k] = intern("ignore");
}

fn asf_valid(inv: i32, cx: i32, use_dt: bool) -> bool {
    let save = sq_no_dt;
    sq_no_dt = !use_dt;
    let r = valid_assume_for_context(inv, cx);
    sq_no_dt = save;
    return r;
}

// depth_first(&F): preorder, successors in order
fn asf_dfs_blocks(fv: i32, out: i32[>..<]&) {
    var seen: i32[>..<] = [];
    var st_b: i32[>..<] = [];
    var st_i: i64[>..<] = [];
    let e = func_entry(fv);
    out.push(e);
    seen.push(e);
    st_b.push(e);
    st_i.push(0);
    while st_b.len > 0 {
        let top = st_b.len - 1;
        let b = st_b[top];
        let k = st_i[top];
        if k >= block_nsucc(b) { st_b.pop(); st_i.pop(); continue; }
        st_i[top] = k + 1;
        let s = block_succ(b, k);
        if fcfg_contains(seen, s) { continue; }
        seen.push(s);
        out.push(s);
        st_b.push(s);
        st_i.push(0);
    }
}

fn asf_drop_redundant_knowledge(fv: i32, use_dt: bool) {
    asf_build_mapping(fv, false);
    asf_k_on.clear(); asf_k_kind.clear(); asf_k_asm.clear(); asf_k_arg.clear(); asf_k_bundle.clear();
    let entry_ip = ic::first_insertion_pt(func_entry(fv));
    var dfs: i32[>..<] = [];
    asf_dfs_blocks(fv, dfs);
    for bb in dfs {
        for j in asf_as.len {
            if asf_bb[j] != bb { continue; }
            let a = asf_as[j];
            for k in cb_nbundles(a) {
                if sbytes(cb_bundle_tag(a, k)) == "ignore" { asf_todo_insert(a); continue; }
                var kind, on, arg = kn_from_bundle(a, k);
                if kind == 0 {
                    // a tag that is not an attribute (e.g. separate_storage): AttrKind None, WasOn = first operand
                    if cb_bundle_count(a, k) > 0 { on = op(a, cb_bundle_begin(a, k)); }
                    arg = 0;
                }
                if on >= 0 && vals[on].kind == VK_ARG {
                    let s = arg_attrs(on);
                    let at = if kind == 0 { -1 } else { aset_find(s, kind) };
                    let same = at >= 0;
                    if same && (!kn_is_int_attr_kind(kind) || attrs[at].i1 >= arg) { asf_remove_from_assume(a, k); continue; }
                    if asf_valid(a, entry_ip, false) || a == entry_ip {
                        if kind == 0 { fatal("AssumeSimplify: Argument::addAttr of Attribute::None (a non-attribute bundle tag on an argument) is not supported"); }
                        let f = args_parent[vals[on].sub];
                        let no = args_no[vals[on].sub] as i64;
                        let l = globs[glob_of(f)].attrs;
                        let na = if kn_is_int_attr_kind(kind) { attr_int(kind, arg) } else { attr_enum(kind) };
                        globs[glob_of(f)].attrs = alist_set_param(l, no, aset_with(alist_param(l, no), na));
                        asf_changed = true;
                        asf_remove_from_assume(a, k);
                        continue;
                    }
                }
                for e in asf_k_on.len {
                    if asf_k_on[e] != on || asf_k_kind[e] != kind { continue; }
                    let ea = asf_k_asm[e];
                    if !asf_valid(ea, a, use_dt) { continue; }
                    if asf_k_arg[e] >= arg {
                        asf_remove_from_assume(a, k);
                        continue;
                    } else if asf_valid(a, ea, use_dt) {
                        set_op(ea, cb_bundle_begin(ea, asf_k_bundle[e]) + 1, c_int(T_I64, arg as! i64));
                        asf_changed = true;
                        asf_remove_from_assume(a, k);
                        continue;
                    }
                }
                asf_k_on.push(on); asf_k_kind.push(kind); asf_k_asm.push(a); asf_k_arg.push(arg); asf_k_bundle.push(k);
            }
        }
    }
}

// mergeRange(BB, Begin, End) over asf_as[lo..hi]
fn asf_merge_range(bb: i32, lo: i64, hi: i64) {
    if hi - lo < 2 { return; }
    kn_kind.clear();
    kn_on.clear();
    kn_arg.clear();
    kn_inst = -1;
    kn_use_ac = false;
    var ip = first_non_phi(bb);
    if iop(ip) == OP_LANDINGPAD { ip = inst_next(ip); }
    for j in lo..hi {
        let a = asf_as[j];
        asf_todo_insert(a);
        for k in cb_nbundles(a) {
            let kind, on, arg = kn_from_bundle(a, k);
            if kind == 0 { continue; }
            kn_add_knowledge(kind, on, arg);
            if on >= 0 && is_inst(on) && inst_parent(on) == inst_parent(ip) && (comes_before(ip, on) || ip == on) {
                ip = inst_next(on);
                if ip < 0 { fatal("internal: AssumeSimplify: insertion point past a terminator"); }
            }
        }
    }
    let first = asf_as[lo];
    if comes_before(ip, first) {
        var it = first;
        while it != ip {
            if !guaranteed_to_transfer(it) { ip = inst_next(it); break; }
            it = inst_prev(it);
        }
    }
    let m = kn_build();
    if m < 0 { return; }
    asf_changed = true;
    inst_insert_before(m, ip);
    ac_register_assumption(m);
}

fn asf_merge_assumes(fv: i32) {
    asf_build_mapping(fv, true);
    var lo: i64 = 0;
    while lo < asf_as.len {
        var hi = lo;
        while hi < asf_as.len && asf_bb[hi] == asf_bb[lo] { hi++; }
        let bb = asf_bb[lo];
        if hi - lo >= 2 {
            var splits: i64[>..<] = [];
            splits.push(lo);
            var last = lo;
            var it = asf_as[lo];
            let e = asf_as[hi - 1];
            while it != e {
                if !guaranteed_to_transfer(it) {
                    while comes_before(asf_as[last], it) { last++; }
                    if splits[splits.len - 1] != last { splits.push(last); }
                }
                it = inst_next(it);
            }
            splits.push(hi);
            for s in splits.len - 1 { asf_merge_range(bb, splits[s], splits[s + 1]); }
        }
        lo = hi;
    }
}

fn assume_simplify_run(fv: i32) -> u32 {
    if !kn_enabled() { return PA_ALL; }
    tli_cur_fn = fv;
    ac_build(fv);
    let use_dt = dt_valid(fv, DT_DOM);
    asf_changed = false;
    asf_todo.clear();
    asf_drop_redundant_knowledge(fv, use_dt);
    asf_run_cleanup(false);
    asf_merge_assumes(fv);
    asf_run_cleanup(true);
    return if asf_changed { PA_CFG } else { PA_ALL };
}

// ---------------------------------------------------------------------------------------------
// UniformityInfoPrinterPass (llvm/lib/Analysis/UniformityAnalysis.cpp) without branch divergence:
// UniformityInfoAnalysis::run returns an empty UniformityInfo when !TTI.hasBranchDivergence(&F) (false for X86 and
// the no-target TTI), and GenericUniformityInfo::print (llvm/include/llvm/ADT/GenericUniformityImpl.h) prints a
// fixed line then.

fn uniformity_check_target(fv: i32) {
    let tr = ut_triple(globs[glob_of(fv)].module);
    if starts_with(tr, "amdgcn") || starts_with(tr, "r600") || starts_with(tr, "nvptx") || starts_with(tr, "spirv") {
        fatal("UniformityInfo: a target with branch divergence is not ported");
    }
}

fn uniformity_print(fv: i32) {
    uniformity_check_target(fv);
    errs("UniformityInfo for function '");
    errs(sbytes(vals[fv].name));
    errs("':\n  Uniformity analysis not computed (no branch divergence).\n");
}

// InlineAdvisorAnalysisPrinterPass::run(Module) (llvm/lib/Analysis/InlineAdvisor.cpp): an InlineAdvisorAnalysis
// result is cached only by require<inline-advisor> (the inliner wrapper abandons its own).
var xp_inline_advisor_cached: bool = false;
fn inline_advisor_print() {
    if xp_inline_advisor_cached || flag_bool("keep-inline-advisor-for-printing", false) {
        fatal("InlineAdvisorAnalysisPrinterPass: printing a cached InlineAdvisor is not ported");
    }
    errs("No Inline Advisor\n");
}

// ---------------------------------------------------------------------------------------------
// PrintModulePass / PrintFunctionPass: port of llvm/lib/IRPrinter/IRPrintingPasses.cpp (Banner ""), PrintLoopPass with
// llvm::printLoop (llvm/lib/Analysis/LoopInfo.cpp), HelloWorldPass (llvm/lib/Transforms/Utils/HelloWorld.cpp).
// Value::print (llvm/lib/IR/AsmWriter.cpp) makes a fresh ModuleSlotTracker per call; for a Function it initializes
// all metadata (processModule numbers every function's metadata), for a BasicBlock it incorporates the parent
// function only.

fn pr_check_print_flags() {
    if flag_bool("print-module-scope", false) { fatal("print: -print-module-scope is not supported"); }
    if flag_bool("print-loop-func-scope", false) { fatal("print: -print-loop-func-scope is not supported"); }
    if flag_str("filter-print-funcs").len > 0 { fatal("print: -filter-print-funcs is not supported"); }
}

fn pr_flush_to_errs() { errs(out); out.clear(); }

fn print_module_pass(m: i32) {
    pr_check_print_flags();
    print_module(m);
    pr_flush_to_errs();
}

fn print_function_pass(fv: i32) {
    pr_check_print_flags();
    let m = globs[glob_of(fv)].module;
    out.clear();
    printer_reset_slots();
    pr_init_all_md = true;
    process_module(m);
    pr_init_all_md = false;
    type_finder(m);
    putc('\n');
    print_function(fv);
    pr_flush_to_errs();
}

// BasicBlock::print
fn pr_print_block_value(fv: i32, b: i32) {
    let m = globs[glob_of(fv)].module;
    printer_reset_slots();
    process_module(m);
    type_finder(m);
    process_function(fv);
    print_block(fv, b);
    purge_function();
}

fn print_loop_pass(l: i32) {
    pr_check_print_flags();
    let fv = blocks[block_of(loop_header(l))].parent;
    out.clear();
    let ph = loop_preheader(l);
    if ph >= 0 {
        put("\n; Preheader:");
        pr_print_block_value(fv, ph);
        put("\n; Loop:");
    }
    for k in loop_nblocks(l) { pr_print_block_value(fv, loop_block(l, k)); }
    var ex: i32[>..<] = [];
    loop_exit_blocks(l, ex);
    if ex.len > 0 {
        put("\n; Exit blocks");
        for b in ex { pr_print_block_value(fv, b); }
    }
    pr_flush_to_errs();
}

fn helloworld_run(fv: i32) -> u32 {
    errs(sbytes(vals[fv].name));
    errs("\n");
    return PA_ALL;
}

// ---------------------------------------------------------------------------------------------
// InlineAsmPrepare: port of llvm/lib/CodeGen/InlineAsmPrepare.cpp (InlineAsmPreparePass::run, findCallBrs,
// processCallBrInst, splitCriticalEdges, insertIntrinsicCalls, updateSSA)

fn iap_bb_dominates_use(a: i32, u: i32) -> bool {
    let user = uses[u].user;
    if iop(user) == OP_PHI { return dt_dominates_block(DT_DOM, a, use_aux[u]); }
    let ub = inst_parent(user);
    return a != ub && dt_dominates_block(DT_DOM, a, ub);
}

fn iap_update_ssa(cbr: i32, intr: i32) {
    let dd = term_succ(cbr, 0);
    let lp = inst_parent(intr);
    var us: i32[>..<] = [];
    var u = vals[cbr].first_use;
    while u >= 0 { us.push(u); u = uses[u].next; }
    for x in us {
        let user = uses[x].user;
        if !is_inst(user) { continue; }
        if sgr_callee_iid(user) == IID_callbr_landingpad { continue; }
        if inst_parent(user) == lp { use_set(x, intr); continue; }
        if iap_bb_dominates_use(dd, x) { continue; }
        ssa_rewrite_use(x);
    }
}

fn iap_process(cbr: i32) -> bool {
    var changed = false;
    var o = ces_opts(true, false, false);
    o.merge_identical = true;
    let e = term_nsucc(cbr);
    for i in 1..e {
        if term_succ(cbr, i) == term_succ(cbr, 0) || is_critical_edge(cbr, i, true) {
            if split_known_critical_edge(cbr, i, o, "") >= 0 { changed = true; }
        }
    }
    let nind = cb_nindirect(cbr);
    if nind == 0 { return changed; }
    var nm: u8[>..] = [];
    nm.append(val_name(cbr));
    ssa_init(vals[cbr].ty, nm);
    ssa_add_available_value(inst_parent(cbr), cbr);
    ssa_add_available_value(term_succ(cbr, 0), cbr);
    var seen: i32[>..<] = [];
    for k in nind {
        let d = callbr_indirect_dest(cbr, k);
        if fcfg_contains(seen, d) { continue; }
        seen.push(d);
        let rt: i32 = vals[cbr].ty;
        let f = au_get_declaration(IID_callbr_landingpad, [rt]);
        let ci = create_inst(OP_CALL, vals[cbr].ty, [cbr, f]);
        insts[inst_of(ci)].ty2 = globs[glob_of(f)].vty;
        irb_set_prefix("");
        irb_set_before(block_first(d));
        irb_insert(ci, "", false);
        ssa_add_available_value(d, ci);
        iap_update_ssa(cbr, ci);
        changed = true;
    }
    return changed;
}

fn inline_asm_prepare_run(fv: i32) -> u32 {
    var cbrs: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        let t = block_terminator(bb);
        if t >= 0 && iop(t) == OP_CALLBR && vals[t].ty != T_VOID && vals[t].first_use >= 0 { cbrs.push(t); }
        bb = block_next(bb);
    }
    if cbrs.len == 0 { return PA_ALL; }
    dt_get(fv, DT_DOM);
    var changed = false;
    for c in cbrs { if iap_process(c) { changed = true; } }
    // PA.preserve<DominatorTreeAnalysis>()
    return if changed { (1 << A_DOMTREE) as u32 } else { PA_ALL };
}

// ---------------------------------------------------------------------------------------------
// SjLjEHPrepare: port of llvm/lib/CodeGen/SjLjEHPrepare.cpp (SjLjEHPreparePass::run, SjLjEHPrepareImpl:
// doInitialization, runOnFunction, setupEntryBlockAndCallSites, lowerIncomingArguments, lowerAcrossUnwindEdges,
// setupFunctionContext, substituteLPadValues, insertCallSiteStore, MarkBlocksLiveIn). The TargetMachine's
// getSjLjDataSize is the default 32 on X86.

var sjl_data_ty: i32 = -1;
var sjl_data4_ty: i32 = -1;
var sjl_jbuf_ty: i32 = -1;
var sjl_fctx_ty: i32 = -1;
var sjl_fctx: i32 = -1;

fn sjl_call(f: i32, argsv: const i32[:], name: const u8[:]) -> i32 {
    let fty = globs[glob_of(f)].vty;
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(f);
    let iv = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(iv)].ty2 = fty;
    return irb_insert(iv, name, name.len > 0);
}
// CreateConstGEP2_32(Ty, Ptr, 0, i, Name)
fn sjl_gep2(ty: i32, p: i32, i: i64, name: const u8[:]) -> i32 {
    return irb_gep(ty, p, [c_int(T_I32, 0), c_int(T_I32, i)], 0, name, true);
}
fn sjl_store_volatile(v: i32, p: i32) { irb_store(v, p, dl_align(vals[v].ty, true), true); }

fn sjl_insert_call_site_store(i: i32, n: i64) {
    irb_set_before(i);
    let cs = irb_gep(sjl_fctx_ty, sjl_fctx, [c_int(T_I32, 0), c_int(T_I32, 1)], 0, "call_site", true);
    sjl_store_volatile(c_int(sjl_data_ty, n), cs);
}

// MarkBlocksLiveIn: BB and every block that reaches it
fn sjl_mark_live_in(bb: i32, live: i32[>..<]&) {
    if fcfg_contains(live, bb) { return; }
    var seen: i32[>..<] = [];
    var st: i32[>..<] = [];
    st.push(bb);
    seen.push(bb);
    while st.len > 0 {
        let b = st.pop();
        if !fcfg_contains(live, b) { live.push(b); }
        each_pred(b) { p => if !fcfg_contains(seen, p) { seen.push(p); st.push(p); } };
    }
}

fn sjl_substitute_lpad_values(lpi: i32, exn: i32, sel: i32) {
    var wl: i32[>..<] = [];
    var u = vals[lpi].first_use;
    while u >= 0 { wl.push(uses[u].user); u = uses[u].next; }
    while wl.len > 0 {
        let v = wl.pop();
        if !is_inst(v) || iop(v) != OP_EXTRACTVALUE || is_dead(v) { continue; }
        if insts[inst_of(v)].naux != 1 { continue; }
        let idx = ints[insts[inst_of(v)].aux];
        if idx == 0 { rauw(v, exn); } else if idx == 1 { rauw(v, sel); }
        if vals[v].first_use < 0 { inst_erase_from_parent(v); }
    }
    if vals[lpi].first_use < 0 { return; }
    irb_set_before(inst_next(sel));
    var lv = c_poison(vals[lpi].ty);
    lv = irb_insertvalue(lv, exn, [0], "lpad.val");
    lv = irb_insertvalue(lv, sel, [1], "lpad.val");
    rauw(lpi, lv);
}

fn sjl_setup_function_context(fv: i32, lpads: const i32[:]) {
    let entry = func_entry(fv);
    let ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space as i64), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = sjl_fctx_ty;
    insts[inst_of(ai)].as_ = dl_alloca_addr_space as i32;
    sr_set_inst_align(ai, dl_align(sjl_fctx_ty, false));
    inst_insert_before_head(ai, block_first(entry));
    set_name(ai, "fn_context");
    sjl_fctx = ai;
    for lpi in lpads {
        let b = inst_parent(lpi);
        irb_set_at(b, ic::first_insertion_pt(b), true);
        let fcd = sjl_gep2(sjl_fctx_ty, ai, 2, "__data");
        let ea = sjl_gep2(sjl_data4_ty, fcd, 0, "exception_gep");
        var exn = irb_load(sjl_data_ty, ea, dl_align(sjl_data_ty, true), true, "exn_val", true);
        exn = irb_cast(OP_INTTOPTR, exn, T_PTR, "", false);
        let sa = sjl_gep2(sjl_data4_ty, fcd, 1, "exn_selector_gep");
        var sel = irb_load(sjl_data_ty, sa, dl_align(sjl_data_ty, true), true, "exn_selector_val", true);
        sel = irb_cast(OP_TRUNC, sel, T_I32, "", false);
        sjl_substitute_lpad_values(lpi, exn, sel);
    }
    irb_set_before(block_terminator(entry));
    let pers = op(fv, 0);
    let pg = sjl_gep2(sjl_fctx_ty, ai, 3, "pers_fn_gep");
    sjl_store_volatile(pers, pg);
    let lsda = sjl_call(au_get_declaration(IID_eh_sjlj_lsda, []), [], "lsda_addr");
    let lg = sjl_gep2(sjl_fctx_ty, ai, 4, "lsda_gep");
    sjl_store_volatile(lsda, lg);
}

fn sjl_lower_incoming_arguments(fv: i32) {
    var ip = block_first(func_entry(fv));
    while ip >= 0 && iop(ip) == OP_ALLOCA && is_static_alloca(ip) { ip = inst_next(ip); }
    for k in func_nargs(fv) {
        let a = func_arg(fv, k);
        if aset_has(arg_attrs(a), AK_SwiftError) { continue; }
        let t = vals[a].ty;
        let si = create_inst(OP_SELECT, t, [c_true(), a, c_poison(t)]);
        inst_insert_before(si, ip);
        var nm: u8[>..] = [];
        nm.append(val_name(a));
        nm.append(".tmp");
        set_name(si, nm);
        rauw(a, si);
        set_op(si, 1, a);
    }
}

fn sjl_lower_across_unwind_edges(fv: i32, invokes: const i32[:]) {
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let fu = vals[i].first_use;
            if fu < 0 { i = inst_next(i); continue; }
            if uses[fu].next < 0 {
                let ub = uses[fu].user;
                if is_inst(ub) && inst_parent(ub) == bb && iop(ub) != OP_PHI { i = inst_next(i); continue; }
            }
            if iop(i) == OP_ALLOCA && is_static_alloca(i) { i = inst_next(i); continue; }
            var users: i32[>..<] = [];
            var u = fu;
            while u >= 0 {
                let ui = uses[u].user;
                if is_inst(ui) && (inst_parent(ui) != bb || iop(ui) == OP_PHI) { users.push(ui); }
                u = uses[u].next;
            }
            var live: i32[>..<] = [];
            live.push(bb);
            while users.len > 0 {
                let x = users.pop();
                if iop(x) != OP_PHI { sjl_mark_live_in(inst_parent(x), live); }
                else {
                    for k in nops(x) { if op(x, k) == i { sjl_mark_live_in(phi_block(x, k), live); } }
                }
            }
            var spill = false;
            for inv in invokes {
                let ub = invoke_unwind_dest(inv);
                if ub != bb && fcfg_contains(live, ub) { spill = true; break; }
            }
            if spill {
                r2m_volatile_loads = true;
                demote_reg_to_stack(i, -1);
                r2m_volatile_loads = false;
            }
            // the range-for's ++ after the body: the store DemoteRegToStack put after I is next
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    for inv in invokes {
        let ub = invoke_unwind_dest(inv);
        let lpi = first_non_phi(ub);
        var phis: i32[>..<] = [];
        var p = block_first(ub);
        while p >= 0 && iop(p) == OP_PHI { phis.push(p); p = inst_next(p); }
        if phis.len == 0 { continue; }
        if phis.len > 8 { fatal("SjLjEHPrepare: more than 8 PHIs in a landing pad (SmallPtrSet pointer order) is not supported"); }
        for x in phis { demote_phi_to_stack(x, -1); }
        // LPI->moveBefore(UnwindBlock->begin())
        inst_remove_from_parent(lpi);
        inst_insert_before_head(lpi, block_first(ub));
    }
}

fn sjl_setup_entry_block_and_call_sites(fv: i32) -> bool {
    var returns: i32[>..<] = [];
    var invokes: i32[>..<] = [];
    var lpads: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        let t = block_terminator(bb);
        if t >= 0 && iop(t) == OP_INVOKE {
            if sgr_callee_iid(t) == IID_donothing {
                let br = create_inst(OP_BR, T_VOID, [invoke_normal_dest(t)]);
                inst_insert_before(br, t);
                inst_erase_from_parent(t);
                bb = block_next(bb);
                continue;
            }
            invokes.push(t);
            let lp = first_non_phi(invoke_unwind_dest(t));
            if lp < 0 || iop(lp) != OP_LANDINGPAD { fatal("SjLjEHPrepare: an invoke that does not unwind to a landingpad is not supported"); }
            if !fcfg_contains(lpads, lp) { lpads.push(lp); }
        } else if t >= 0 && iop(t) == OP_RET {
            returns.push(t);
        }
        bb = block_next(bb);
    }
    if invokes.len == 0 { return false; }
    sjl_lower_incoming_arguments(fv);
    sjl_lower_across_unwind_edges(fv, invokes);
    sjl_setup_function_context(fv, lpads);
    let entry = func_entry(fv);
    irb_set_before(block_terminator(entry));
    let fctx = sjl_fctx;
    let jb = sjl_gep2(sjl_fctx_ty, fctx, 5, "jbuf_gep");
    let fpp = sjl_gep2(sjl_jbuf_ty, jb, 0, "jbuf_fp_gep");
    let ap: i32 = ty_ptr(dl_alloca_addr_space as i64);
    let frame_fn = au_get_declaration(IID_frameaddress, [ap]);
    let save_fn = au_get_declaration(IID_stacksave, [ap]);
    let restore_fn = au_get_declaration(IID_stackrestore, [ap]);
    var v = sjl_call(frame_fn, [c_int(T_I32, 0)], "fp");
    sjl_store_volatile(v, fpp);
    let spp = sjl_gep2(sjl_jbuf_ty, jb, 2, "jbuf_sp_gep");
    v = sjl_call(save_fn, [], "sp");
    sjl_store_volatile(v, spp);
    sjl_call(au_get_declaration(IID_eh_sjlj_setup_dispatch, []), [], "");
    sjl_call(au_get_declaration(IID_eh_sjlj_functioncontext, []), [fctx], "");
    let m = globs[glob_of(fv)].module;
    let reg = sjl_call(ig_module_function(m, "_Unwind_SjLj_Register"), [fctx], "");
    cb_add_fn_attr_enum(reg, AK_NoUnwind);
    let csfn = au_get_declaration(IID_eh_sjlj_callsite, []);
    for k in invokes.len {
        sjl_insert_call_site_store(invokes[k], k as i64 + 1);
        let c = create_inst(OP_CALL, T_VOID, [c_int(T_I32, k as i64 + 1), csfn]);
        insts[inst_of(c)].ty2 = globs[glob_of(csfn)].vty;
        inst_insert_before(c, invokes[k]);
    }
    bb = block_next(entry);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let next = inst_next(i);
            if iop(i) != OP_INVOKE && inst_may_throw(i) { sjl_insert_call_site_store(i, -1); }
            i = next;
        }
        bb = block_next(bb);
    }
    bb = block_next(entry);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            var hit = false;
            if iop(i) == OP_CALL { hit = cb_callee(i) == restore_fn; }
            else if iop(i) == OP_ALLOCA { hit = true; }
            if hit {
                let sa = create_inst(OP_CALL, ap, [save_fn]);
                insts[inst_of(sa)].ty2 = globs[glob_of(save_fn)].vty;
                inst_insert_after(sa, i);
                set_name(sa, "sp");
                let st = create_inst(OP_STORE, T_VOID, [sa, spp]);
                sr_set_inst_align(st, dl_align(ap, true));
                insts[inst_of(st)].bits = 1;
                inst_insert_after(st, sa);
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    let unreg = ig_module_function(m, "_Unwind_SjLj_Unregister");
    for r in returns {
        var ip = r;
        let mt = sjl_terminating_musttail(inst_parent(r));
        if mt >= 0 { ip = mt; }
        let c = create_inst(OP_CALL, T_VOID, [fctx, unreg]);
        insts[inst_of(c)].ty2 = globs[glob_of(unreg)].vty;
        inst_insert_before(c, ip);
    }
    return true;
}

// BasicBlock::getTerminatingMustTailCall
fn sjl_terminating_musttail(bb: i32) -> i32 {
    let r = block_terminator(bb);
    if r < 0 || iop(r) != OP_RET || r == block_first(bb) { return -1; }
    var prev = inst_prev(r);
    if prev < 0 { return -1; }
    if nops(r) > 0 {
        var rv = op(r, 0);
        if rv != prev { return -1; }
        if iop(prev) == OP_BITCAST {
            rv = op(prev, 0);
            prev = inst_prev(prev);
            if prev < 0 || rv != prev { return -1; }
        }
    }
    if iop(prev) == OP_CALL && ic::call_is_musttail(prev) { return prev; }
    return -1;
}

fn sjlj_eh_prepare_run(fv: i32) -> u32 {
    let m = globs[glob_of(fv)].module;
    // doInitialization
    sjl_data_ty = ty_int(32);
    sjl_data4_ty = ty_array(sjl_data_ty, 4);
    sjl_jbuf_ty = ty_array(T_PTR, 5);
    let at = ints.len as i32;
    ints.push(T_PTR); ints.push(sjl_data_ty); ints.push(sjl_data4_ty); ints.push(T_PTR); ints.push(T_PTR); ints.push(sjl_jbuf_ty);
    sjl_fctx_ty = ty_struct_run(at, 6, false);
    // runOnFunction: the declarations, in this order
    let vfty = ty_func_of(T_VOID, [T_PTR], false);
    hsp_get_or_insert_function(m, "_Unwind_SjLj_Register", vfty, -1);
    hsp_get_or_insert_function(m, "_Unwind_SjLj_Unregister", vfty, -1);
    let ap: i32 = ty_ptr(dl_alloca_addr_space as i64);
    au_get_declaration(IID_frameaddress, [ap]);
    au_get_declaration(IID_stacksave, [ap]);
    au_get_declaration(IID_stackrestore, [ap]);
    au_get_declaration(IID_eh_sjlj_setup_dispatch, []);
    au_get_declaration(IID_eh_sjlj_lsda, []);
    au_get_declaration(IID_eh_sjlj_callsite, []);
    au_get_declaration(IID_eh_sjlj_functioncontext, []);
    irb_set_prefix("");
    let changed = sjl_setup_entry_block_and_call_sites(fv);
    sjl_fctx = -1;
    return if changed { PA_NONE } else { PA_ALL };
}

// ---------------------------------------------------------------------------------------------
// GCLowering: port of llvm/lib/CodeGen/GCRootLowering.cpp's GCLoweringPass::run (DoLowering is goose_cgir's, in
// cg_simple.goose), with CollectorMetadataAnalysis / GCFunctionAnalysis (llvm/lib/CodeGen/GCMetadata.cpp)
// and getGCStrategy (llvm/lib/IR/GCStrategy.cpp, the builtin strategies of llvm/lib/IR/BuiltinGCs.cpp).

var xp_collector_metadata_cached: bool = false;

fn gc_check_strategy(name: const u8[:]) {
    if name == "erlang" || name == "ocaml" || name == "shadow-stack" || name == "statepoint-example" || name == "coreclr" { return; }
    fatal(str("unsupported GC: ", name));
}

// CollectorMetadataAnalysis::run: a strategy for each GC name of a defined function
fn collector_metadata_run(m: i32) {
    var f = modules[m].first_func;
    while f >= 0 {
        let g = globs[glob_of(f)];
        if g.is_decl == 0 && g.gc >= 0 { gc_check_strategy(sbytes(g.gc)); }
        f = g.next;
    }
}

fn gc_root_alloca(ci: i32) -> i32 {
    let a = strip_ptr_casts(cb_arg(ci, 0));
    if !is_inst_op(a, OP_ALLOCA) { fatal("GCLowering: llvm.gcroot of something that is not an alloca (cast<AllocaInst> fails)"); }
    return a;
}

// GCLoweringPass::run; DoLowering is goose_cgir's gc_lowering_run (cg_simple.goose, llc's LowerIntrinsics)
fn gc_lowering_opt_run(fv: i32) -> u32 {
    let g = globs[glob_of(fv)];
    if g.gc < 0 { return PA_ALL; }
    // GCFunctionAnalysis asserts that the module's collector-metadata is cached
    if !xp_collector_metadata_cached { fatal("GCLowering: the collector-metadata module analysis is not cached (run require<collector-metadata> first)"); }
    gc_check_strategy(sbytes(g.gc));
    if !gc_lowering_run(fv) { return PA_ALL; }
    return (1 << A_DOMTREE) as u32;
}

// ---------------------------------------------------------------------------------------------
// ShadowStackGCLowering: port of llvm/lib/CodeGen/ShadowStackGCLowering.cpp (ShadowStackGCLoweringPass::run,
// doInitialization, CollectRoots, ComputeFrameLayout, GetFrameMap, runOnFunction) with EscapeEnumerator::Next
// (llvm/lib/Transforms/Utils/EscapeEnumerator.cpp, HandleExceptions = true).

var ssg_head: i32 = -1;
var ssg_frame_map_ty: i32 = -1;
var ssg_root_calls: i32[>..<];
var ssg_root_allocas: i32[>..<];
var ssg_root_off: i64[>..<];
var ssg_root_size: i64[>..<];

// StructType::create(Elements, Name)
fn ssg_struct_named(name: const u8[:], es: const i32[:]) -> i32 {
    let at = ints.len as i32;
    for e in es { ints.push(e); }
    let t = ty_named_struct(intern(name));
    ty_set_body(t, at, es.len, false);
    return t;
}

fn ssg_do_initialization(m: i32) -> bool {
    var active = false;
    var f = modules[m].first_func;
    while f >= 0 {
        let g = globs[glob_of(f)];
        if g.gc >= 0 && sbytes(g.gc) == "shadow-stack" { active = true; break; }
        f = g.next;
    }
    if !active { return false; }
    ssg_frame_map_ty = ssg_struct_named("gc_map", [T_I32, T_I32]);
    let ex = symtab_lookup(modules[m].symtab, intern("llvm_gc_root_chain"));
    var head = ig_module_gvar(m, "llvm_gc_root_chain", false);
    if head < 0 {
        if ex >= 0 { fatal("ShadowStackGCLowering: a local or non-variable llvm_gc_root_chain is not supported"); }
        head = ig_new_gvar(m, T_PTR, false, LK_LINKONCE_ANY, c_null(T_PTR), 0, 0);
        module_append_global(head);
        set_name(head, "llvm_gc_root_chain");
    } else if globs[glob_of(head)].linkage as i64 == LK_EXTERNAL && nops(head) == 0 {
        ig_set_initializer(head, c_null(T_PTR));
        ig_set_linkage(head, LK_LINKONCE_ANY);
    }
    ssg_head = head;
    return true;
}

fn ssg_collect_roots(fv: i32) {
    ssg_root_calls.clear();
    ssg_root_allocas.clear();
    var meta_c: i32[>..<] = [];
    var meta_a: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if iop(i) == OP_CALL && sgr_callee_iid(i) == IID_gcroot {
                let a = gc_root_alloca(i);
                let md = cb_arg(i, 1);
                if is_constant(md) && is_null_value(md) { ssg_root_calls.push(i); ssg_root_allocas.push(a); }
                else { meta_c.push(i); meta_a.push(a); }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    // Roots.insert(Roots.begin(), MetaRoots...)
    var rc: i32[>..<] = [];
    var ra: i32[>..<] = [];
    for k in meta_c.len { rc.push(meta_c[k]); ra.push(meta_a[k]); }
    for k in ssg_root_calls.len { rc.push(ssg_root_calls[k]); ra.push(ssg_root_allocas[k]); }
    ssg_root_calls.clear();
    ssg_root_allocas.clear();
    for k in rc.len { ssg_root_calls.push(rc[k]); ssg_root_allocas.push(ra[k]); }
}

// ComputeFrameLayout: (FrameSize, FrameAlign)
fn ssg_compute_frame_layout() -> i64, i64 {
    let ps = dl_ptr(0).bits / 8;
    let pa = dl_align(T_PTR, true);
    ssg_root_off.clear();
    ssg_root_size.clear();
    var maxa = pa;
    var off = 2 * ps;
    for a in ssg_root_allocas {
        let n = op(a, 0);
        if vals[n].kind != VK_CINT || ty_is_vector(vals[n].ty) { fatal("Intrinsic::gcroot requires a fixed size stack object"); }
        let t = insts[inst_of(a)].ty2;
        if types[t].kind == TK_SVEC { fatal("Intrinsic::gcroot requires a fixed size stack object"); }
        let size = dl_alloc_size(t) * (cint_lo(n) as! i64);
        let al = insts[inst_of(a)].align;
        let ra: i64 = if al == 0 { 1 } else { 1 << (al - 1) };
        if ra > maxa { maxa = ra; }
        let ao = align_to(off, ra);
        ssg_root_off.push(ao);
        ssg_root_size.push(size);
        off = ao + size;
    }
    return align_to(off, maxa), maxa;
}

fn ssg_get_frame_map(fv: i32, size_in_ptrs: i64) -> i32 {
    var nmeta: i64 = 0;
    var md: i32[>..<] = [];
    for k in ssg_root_calls.len {
        let c = cb_arg(ssg_root_calls[k], 1);
        if !is_constant(c) { fatal("ShadowStackGCLowering: a non-constant gcroot metadata (cast<Constant>) is not supported"); }
        if !is_null_value(c) { nmeta = k as i64 + 1; }
        md.push(c);
    }
    md.resize(nmeta);
    let base = c_aggregate(ssg_frame_map_ty, [c_int(T_I32, size_in_ptrs), c_int(T_I32, nmeta)]);
    let aty = ty_array(T_PTR, nmeta);
    let arr = c_aggregate(aty, md);
    var nm: u8[>..] = [];
    nm.append("gc_map.");
    format_u64_dec(nm, nmeta as u64);
    let sty = ssg_struct_named(nm, [ssg_frame_map_ty, aty]);
    let fm = c_aggregate(sty, [base, arr]);
    let m = globs[glob_of(fv)].module;
    let gv = ig_new_gvar(m, sty, true, LK_INTERNAL, fm, 0, 0);
    module_append_global(gv);
    var gn: u8[>..] = [];
    gn.append("__gc_");
    gn.append(sbytes(vals[fv].name));
    set_name(gv, gn);
    return gv;
}

fn ssg_ptr_add(base: i32, off: i64, name: const u8[:]) -> i32 {
    return irb_gep(T_I8, base, [c_int(T_I64, off)], 0, name, name.len > 0);
}

// EscapeEnumerator(F, "gc_cleanup", HandleExceptions = true): the insertion points, in order (-1 ends)
fn ssg_escape_points(fv: i32, out: i32[>..<]&) {
    var bb = func_first_block(fv);
    while bb >= 0 {
        let t = block_terminator(bb);
        if t >= 0 && (iop(t) == OP_RET || iop(t) == OP_RESUME) {
            var ti = t;
            let mt = sjl_terminating_musttail(bb);
            if mt >= 0 { ti = mt; }
            out.push(ti);
        }
        bb = block_next(bb);
    }
    if func_has_fn_attr(fv, AK_NoUnwind) { return; }
    var calls: i32[>..<] = [];
    bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if iop(i) == OP_CALL && !call_has_fn_attr(i, AK_NoUnwind) && !ic::call_is_musttail(i) { calls.push(i); }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    if calls.len == 0 { return; }
    let cb = new_block(intern("gc_cleanup"));
    func_append_block(fv, cb);
    let exn_at = ints.len as i32;
    ints.push(T_PTR); ints.push(T_I32);
    let exn_ty = ty_struct_run(exn_at, 2, false);
    if globs[glob_of(fv)].has_personality == 0 {
        let m = globs[glob_of(fv)].module;
        let pf = hsp_get_or_insert_function(m, "__gcc_personality_v0", ty_func_of(T_I32, [], true), -1);
        if_set_personality(fv, pf);
    }
    // isScopedEHPersonality
    let ep = ic::classify_eh_personality(fv);
    if ep == ic::EHP_MSVC_X86SEH || ep == ic::EHP_MSVC_TABLESEH || ep == ic::EHP_MSVC_CXX || ep == ic::EHP_CORECLR || ep >= ic::EHP_WASM_CXX {
        fatal("LLVM ERROR: Scoped EH not supported");
    }
    let lp = new_inst(OP_LANDINGPAD, exn_ty, 0);
    insts[inst_of(lp)].bits = 1;
    block_append_inst(cb, lp);
    set_name(lp, "cleanup.lpad");
    let ri = create_inst(OP_RESUME, T_VOID, [lp]);
    block_append_inst(cb, ri);
    var k = calls.len;
    while k > 0 { k--; change_to_invoke_and_split(calls[k], cb); }
    out.push(ri);
}

fn ssg_run_on_function(fv: i32) -> bool {
    let g = globs[glob_of(fv)];
    if g.gc < 0 || sbytes(g.gc) != "shadow-stack" { return false; }
    ssg_collect_roots(fv);
    if ssg_root_calls.len == 0 { return false; }
    let fs, fa = ssg_compute_frame_layout();
    let ps = dl_ptr(0).bits / 8;
    let fmap = ssg_get_frame_map(fv, fs / ps - 2);
    let entry = func_entry(fv);
    irb_set_prefix("");
    irb_set_at(entry, block_first(entry), true);
    let ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space as i64), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = ty_array(T_I8, fs);
    insts[inst_of(ai)].as_ = dl_alloca_addr_space as i32;
    sr_set_inst_align(ai, fa);
    irb_insert(ai, "gc_frame", true);
    // SetInsertPointPastAllocas (the debug location stays)
    irb_bb = entry;
    irb_pos = ic::first_non_phi_or_dbg_or_alloca(entry);
    irb_head = false;
    var ip = irb_pos;
    let cur = irb_load(T_PTR, ssg_head, dl_align(T_PTR, true), false, "gc_currhead", true);
    let emp = ssg_ptr_add(ai, ps, "gc_frame.map");
    irb_store(fmap, emp, dl_align(T_PTR, true), false);
    var last_end = 2 * ps;
    for k in ssg_root_calls.len {
        let ro = ssg_root_off[k];
        let rs = ssg_root_size[k];
        if ro > last_end {
            let pp = ssg_ptr_add(ai, last_end, "");
            irb_memset(pp, c_int(T_I8, 0), c_int(T_I64, ro - last_end), 1, false);
        }
        let sp = ssg_ptr_add(ai, ro, "gc_root");
        let oa = ssg_root_allocas[k];
        // SlotPtr->takeName(OriginalAlloca)
        if vals[oa].name >= 0 { var nm: u8[>..] = []; nm.append(val_name(oa)); set_name(oa, ""); set_name(sp, nm); }
        else { set_name(sp, ""); }
        rauw(oa, sp);
        last_end = ro + rs;
    }
    if fs > last_end {
        let pp = ssg_ptr_add(ai, last_end, "");
        irb_memset(pp, c_int(T_I8, 0), c_int(T_I64, fs - last_end), 1, false);
    }
    while ip >= 0 && iop(ip) == OP_STORE { ip = inst_next(ip); }
    irb_set_at(entry, ip, false);
    irb_store(cur, ai, dl_align(T_PTR, true), false);
    irb_store(ai, ssg_head, dl_align(T_PTR, true), false);
    var exits: i32[>..<] = [];
    ssg_escape_points(fv, exits);
    for x in exits {
        irb_set_before(x);
        let sh = irb_load(T_PTR, ai, dl_align(T_PTR, true), false, "gc_savedhead", true);
        irb_store(sh, ssg_head, dl_align(T_PTR, true), false);
    }
    for k in ssg_root_calls.len {
        inst_erase_from_parent(ssg_root_calls[k]);
        inst_erase_from_parent(ssg_root_allocas[k]);
    }
    ssg_root_calls.clear();
    ssg_root_allocas.clear();
    return true;
}

fn shadow_stack_gc_lowering_run(m: i32) -> u32 {
    // MAM.getResult<CollectorMetadataAnalysis>(M); Map.contains("shadow-stack")
    collector_metadata_run(m);
    var has = false;
    var f = modules[m].first_func;
    while f >= 0 {
        let g = globs[glob_of(f)];
        if g.is_decl == 0 && g.gc >= 0 && sbytes(g.gc) == "shadow-stack" { has = true; }
        f = g.next;
    }
    if !has { return PA_ALL; }
    var changed = ssg_do_initialization(m);
    f = modules[m].first_func;
    while f >= 0 {
        if ssg_run_on_function(f) { changed = true; }
        f = globs[glob_of(f)].next;
    }
    return if changed { PA_NONE } else { PA_ALL };
}

// ---------------------------------------------------------------------------------------------
// LowerInvoke: port of llvm/lib/Transforms/Utils/LowerInvoke.cpp (runImpl, LowerInvokePass::run); the call is
// createCallMatchingInvoke (cfgutil.goose's cu_change_to_call does the same steps, plus a debug location on the
// branch that LowerInvoke does not set).

fn lower_invoke_run(fv: i32) -> u32 {
    var changed = false;
    var bb = func_first_block(fv);
    while bb >= 0 {
        let t = block_terminator(bb);
        if t >= 0 && iop(t) == OP_INVOKE {
            cu_change_to_call(t);
            // UncondBrInst::Create(NormalDest, II): unlike changeToCall, no debug location on the branch
            inst_erase_md(block_terminator(bb), MDK_DBG);
            changed = true;
        }
        bb = block_next(bb);
    }
    return if changed { PA_NONE } else { PA_ALL };
}

// ---------------------------------------------------------------------------------------------
// LowerAtomic: port of llvm/lib/Transforms/Scalar/LowerAtomicPass.cpp (runOnBasicBlock, lowerAtomics,
// LowerAtomicPass::run) and llvm/lib/Transforms/Utils/LowerAtomic.cpp (lowerAtomicCmpXchgInst,
// buildCmpXchgValue, buildAtomicRMWValue, lowerAtomicRMWInst) with a plain IRBuilder (ConstantFolder).

fn la_icmp(p: i64, a: i32, b: i32) -> i32 {
    if is_constant(a) && is_constant(b) { fatal("LowerAtomic: a constant-folded icmp in the IRBuilder is not ported"); }
    let c = create_inst(OP_ICMP, T_I1, [a, b]);
    insts[inst_of(c)].pred = p as u8;
    return irb_insert(c, "", false);
}
fn la_select(c: i32, a: i32, b: i32, name: const u8[:]) -> i32 { irb_select(c, a, b, name, -1) }
fn la_intrinsic(id: i64, a: i32, b: i32, name: const u8[:]) -> i32 {
    if is_constant(a) && is_constant(b) { fatal("LowerAtomic: a constant-folded intrinsic in the IRBuilder is not ported"); }
    let t: i32 = vals[a].ty;
    let c = irb_intrinsic_call(id, [t], [a, b], []);
    if name.len > 0 { set_name(c, name); }
    return c;
}

fn la_rmw_value(rop: i64, l: i32, v: i32) -> i32 {
    let t: i32 = vals[l].ty;
    if rop == RMW_XCHG { return v; }
    if rop == RMW_ADD { return irb_binop(OP_ADD, l, v, "new", true); }
    if rop == RMW_SUB { return irb_binop(OP_SUB, l, v, "new", true); }
    if rop == RMW_AND { return irb_binop(OP_AND, l, v, "new", true); }
    if rop == RMW_NAND {
        let a = irb_binop(OP_AND, l, v, "", false);
        return irb_binop(OP_XOR, a, c_all_ones(vals[a].ty), "new", true);
    }
    if rop == RMW_OR { return irb_binop(OP_OR, l, v, "new", true); }
    if rop == RMW_XOR { return irb_binop(OP_XOR, l, v, "new", true); }
    if rop == RMW_MAX { return la_select(la_icmp(P_SGT, l, v), l, v, "new"); }
    if rop == RMW_MIN { return la_select(la_icmp(P_SLE, l, v), l, v, "new"); }
    if rop == RMW_UMAX { return la_select(la_icmp(P_UGT, l, v), l, v, "new"); }
    if rop == RMW_UMIN { return la_select(la_icmp(P_ULE, l, v), l, v, "new"); }
    if rop == RMW_FADD { return irb_binop(OP_FADD, l, v, "new", true); }
    if rop == RMW_FSUB { return irb_binop(OP_FSUB, l, v, "new", true); }
    if rop == RMW_FMAX { return la_intrinsic(IID_maxnum, l, v, ""); }
    if rop == RMW_FMIN { return la_intrinsic(IID_minnum, l, v, ""); }
    if rop == RMW_FMAXIMUM { return la_intrinsic(IID_maximum, l, v, ""); }
    if rop == RMW_FMINIMUM { return la_intrinsic(IID_minimum, l, v, ""); }
    if rop == RMW_UINC_WRAP {
        let inc = irb_binop(OP_ADD, l, c_int(t, 1), "", false);
        let cmp = la_icmp(P_UGE, l, v);
        return la_select(cmp, c_int(t, 0), inc, "new");
    }
    if rop == RMW_UDEC_WRAP {
        let dec = irb_binop(OP_SUB, l, c_int(t, 1), "", false);
        let eq0 = la_icmp(P_EQ, l, c_int(t, 0));
        let gt = la_icmp(P_UGT, l, v);
        let o = irb_binop(OP_OR, eq0, gt, "", false);
        return la_select(o, v, dec, "new");
    }
    if rop == RMW_USUB_COND {
        let cmp = la_icmp(P_UGE, l, v);
        let sub = irb_binop(OP_SUB, l, v, "", false);
        return la_select(cmp, sub, l, "new");
    }
    if rop == RMW_USUB_SAT { return la_intrinsic(IID_usub_sat, l, v, "new"); }
    fatal("LowerAtomic: this atomicrmw operation is not ported");
    return v;
}

fn lower_atomic_run(fv: i32) -> u32 {
    let strict = func_has_fn_attr(fv, AK_StrictFP);
    var changed = false;
    irb_set_prefix("");
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let next = inst_next(i);
            let o = iop(i);
            if o == OP_FENCE {
                inst_erase_from_parent(i);
                changed = true;
            } else if o == OP_CMPXCHG {
                irb_set_before(i);
                let p = op(i, 0);
                let c = op(i, 1);
                let v = op(i, 2);
                let al = insts[inst_of(i)].align;
                let orig = irb_load(vals[v].ty, p, if al == 0 { 1 } else { 1 << (al - 1) }, false, "", false);
                let eq = la_icmp(P_EQ, orig, c);
                let r = la_select(eq, v, orig, "");
                irb_store(r, p, if al == 0 { 1 } else { 1 << (al - 1) }, false);
                var res = irb_insertvalue(c_poison(vals[i].ty), orig, [0], "");
                res = irb_insertvalue(res, eq, [1], "");
                rauw(i, res);
                inst_erase_from_parent(i);
                changed = true;
            } else if o == OP_ATOMICRMW {
                irb_set_before(i);
                let rop = insts[inst_of(i)].pred as i64;
                if strict && (rop == RMW_FADD || rop == RMW_FSUB || rop == RMW_FMAX || rop == RMW_FMIN || rop == RMW_FMAXIMUM || rop == RMW_FMINIMUM) {
                    fatal("LowerAtomic: a floating-point atomicrmw in a strictfp function (constrained IRBuilder) is not ported");
                }
                let p = op(i, 0);
                let v = op(i, 1);
                let orig = irb_load(vals[v].ty, p, dl_align(vals[v].ty, true), false, "", false);
                let r = la_rmw_value(rop, orig, v);
                irb_store(r, p, dl_align(vals[r].ty, true), false);
                rauw(i, orig);
                inst_erase_from_parent(i);
                changed = true;
            } else if (o == OP_LOAD || o == OP_STORE) && insts[inst_of(i)].ord != 0 {
                // setAtomic(NotAtomic): the ordering and the syncscope (System); not reported as a change
                insts[inst_of(i)].ord = 0;
                insts[inst_of(i)].ss = -1;
            }
            i = next;
        }
        bb = block_next(bb);
    }
    return if changed { PA_NONE } else { PA_ALL };
}

// ---------------------------------------------------------------------------------------------
// IndirectBrExpand: port of llvm/lib/CodeGen/IndirectBrExpandPass.cpp (IndirectBrExpandPass::run, runImpl) with
// X86Subtarget::enableIndirectBrExpand (useIndirectThunkBranches: retpoline-indirect-branches or lvi-cfi) and
// Constant::isConstantUsed. The cached DominatorTree is not updated: the pass reports nothing preserved.

recursive fn ibe_constant_used(c: i32) -> bool {
    var u = vals[c].first_use;
    while u >= 0 {
        let user = uses[u].user;
        if !is_constant(user) || is_global(user) { return true; }
        if ibe_constant_used(user) { return true; }
        u = uses[u].next;
    }
    return false;
}

fn ibe_replace_with_unreachable(ibr: i32) {
    let un = create_inst(OP_UNREACHABLE, T_VOID, []);
    inst_insert_before(un, ibr);
    inst_erase_from_parent(ibr);
}

fn ibe_switch_value(ibr: i32, ity: i32) -> i32 {
    let a = op(ibr, 0);
    let c = create_inst(OP_PTRTOINT, ity, [a]);
    inst_insert_before(c, ibr);
    var nm: u8[>..] = [];
    nm.append(val_name(a));
    nm.append(".switch_cast");
    set_name(c, nm);
    return c;
}

fn indirectbr_expand_run(fv: i32) -> u32 {
    let m = globs[glob_of(fv)].module;
    tti_init_function(fv, m);
    if tti_kind != TTI_X86 { fatal("indirectbr-expand needs an X86 target machine"); }
    if !(xst_useRetpolineIndirectBranches() || xst_useLVIControlFlowIntegrity()) { return PA_ALL; }
    var ibrs: i32[>..<] = [];
    var succs: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        let t = block_terminator(bb);
        if t >= 0 && iop(t) == OP_INDIRECTBR {
            if term_nsucc(t) == 0 { ibe_replace_with_unreachable(t); }
            else {
                ibrs.push(t);
                for k in term_nsucc(t) { let s = term_succ(t, k); if !fcfg_contains(succs, s) { succs.push(s); } }
            }
        }
        bb = block_next(bb);
    }
    if ibrs.len == 0 { return PA_ALL; }
    var bbs: i32[>..<] = [];
    bb = func_first_block(fv);
    while bb >= 0 {
        if fcfg_contains(succs, bb) {
            let ba = cu_block_address(bb);
            if ba >= 0 && ibe_constant_used(ba) {
                let idx = bbs.len as i64 + 1;
                bbs.push(bb);
                let ity = ty_int(dl_ptr(ptr_as(vals[ba].ty)).bits);
                rauw_with_constants(ba, ce_cast(OP_INTTOPTR, c_int(ity, idx), vals[ba].ty));
            }
        }
        bb = block_next(bb);
    }
    if bbs.len == 0 {
        for t in ibrs { ibe_replace_with_unreachable(t); }
        return PA_NONE;
    }
    var cty: i32 = -1;
    for t in ibrs {
        let ity = ty_int(dl_ptr(ptr_as(vals[op(t, 0)].ty)).bits);
        if cty < 0 || ty_bits(ity) > ty_bits(cty) { cty = ity; }
    }
    var sbb: i32 = -1;
    var sv: i32 = -1;
    if ibrs.len == 1 {
        let t = ibrs[0];
        sbb = inst_parent(t);
        sv = ibe_switch_value(t, cty);
        inst_erase_from_parent(t);
    } else {
        sbb = new_block(intern("switch_bb"));
        func_append_block(fv, sbb);
        let pn = new_inst(OP_PHI, cty, ibrs.len);
        vals[pn].nops = 0;
        block_append_inst(sbb, pn);
        set_name(pn, "switch_value_phi");
        sv = pn;
        for t in ibrs {
            let v = ibe_switch_value(t, cty);
            phi_add_incoming(pn, v, inst_parent(t));
            let br = create_inst(OP_BR, T_VOID, [sbb]);
            inst_insert_before(br, t);
            inst_erase_from_parent(t);
        }
    }
    let si = create_inst(OP_SWITCH, T_VOID, [sv, bbs[0]]);
    // SwitchInst::Create(Value, Default, NumCases): ReservedSpace 2 + NumCases
    let reserved = 2 + bbs.len;
    grow_ops(si, 2 * reserved - 2);
    block_append_inst(sbb, si);
    for i in 1..bbs.len { sw_add_case_raw(si, c_int(cty, i as i64 + 1), bbs[i]); }
    return PA_NONE;
}

// ---------------------------------------------------------------------------------------------
// GlobalMerge: port of llvm/lib/CodeGen/GlobalMerge.cpp (GlobalMergePass::run, GlobalMergeImpl::run, both
// doMerge, setMustKeepGlobalVariables, collectUsedGlobalVariables; parseGlobalMergeOptions of
// llvm/lib/Passes/PassBuilder.cpp) with GlobalObject::copyMetadata (llvm/lib/IR/Metadata.cpp),
// AssignGUIDPass::assignGUIDForMergedGV, TargetLoweringObjectFile::getKindForGlobal's BSS cases and
// TargetMachine::shouldAssumeDSOLocal (tti_x86.goose). The new-PM pass takes its options from the pass parameters
// only (GlobalMergeOptions defaults: MaxOffset 0, MinSize 0); -global-merge-group-by-use and
// -global-merge-ignore-single-use are read directly, as in LLVM.

// arg bits: max-offset << 8 | group-by-use 1 (unused by LLVM's run) | merge-const 2 | merge-const-aggressive 4 |
// merge-external 8 (default on) | ignore-single-use 16 (unused)
var gm_max_offset: i64 = 0;
var gm_merge_const: bool = false;
var gm_merge_const_aggr: bool = false;
var gm_merge_external: bool = true;
var gm_is_macho: bool = false;
var gm_has_tm: bool = false;
var gm_keep: i32[>..<];

recursive fn gm_is_null_or_undef(c: i32) -> bool {
    if is_null_value(c) || vals[c].kind == VK_UNDEF || vals[c].kind == VK_POISON { return true; }
    let k = vals[c].kind;
    if k != VK_CARRAY && k != VK_CSTRUCT && k != VK_CVECTOR { return false; }
    for j in nops(c) { if !gm_is_null_or_undef(op(c, j)) { return false; } }
    return true;
}

// getKindForGlobal(GV, TM).isBSS() for a non-thread-local definition
fn gm_is_bss(gv: i32) -> bool {
    let g = globs[glob_of(gv)];
    if g.linkage as i64 == LK_COMMON { return false; }
    if !gm_is_null_or_undef(op(gv, 0)) { return false; }
    if g.is_const != 0 { return false; }
    if g.section >= 0 { return false; }
    return true;
}

fn gm_collect_used(m: i32, name: const u8[:]) {
    let gv = ig_module_gvar(m, name, false);
    if gv < 0 || nops(gv) == 0 { return; }
    let init = op(gv, 0);
    if vals[init].kind != VK_CARRAY { fatal("GlobalMerge: an llvm.used initializer that is not a ConstantArray (cast<ConstantArray>) is not supported"); }
    for j in nops(init) {
        let g = strip_ptr_casts(op(init, j));
        if vals[g].kind == VK_GVAR && !fcfg_contains(gm_keep, g) { gm_keep.push(g); }
    }
}

fn gm_set_must_keep(m: i32) {
    gm_keep.clear();
    gm_collect_used(m, "llvm.used");
    gm_collect_used(m, "llvm.compiler.used");
    var f = modules[m].first_func;
    while f >= 0 {
        var bb = func_first_block(f);
        while bb >= 0 {
            let pd = first_non_phi(bb);
            if pd >= 0 && (inst_is_eh_pad(pd) || sgr_callee_iid(pd) == IID_eh_typeid_for) {
                for j in nops(pd) {
                    let o = strip_ptr_casts(op(pd, j));
                    if vals[o].kind == VK_GVAR { if !fcfg_contains(gm_keep, o) { gm_keep.push(o); } }
                    else if vals[o].kind == VK_CARRAY {
                        for e in nops(o) {
                            let g = strip_ptr_casts(op(o, e));
                            if vals[g].kind == VK_GVAR && !fcfg_contains(gm_keep, g) { gm_keep.push(g); }
                        }
                    }
                }
            }
            bb = block_next(bb);
        }
        f = globs[glob_of(f)].next;
    }
}

fn gm_has_implicit_section(gv: i32) -> bool {
    let s = globs[glob_of(gv)].attrs;
    if s == 0 { return false; }
    return aset_find_str(s, "bss-section") >= 0 || aset_find_str(s, "data-section") >= 0 ||
           aset_find_str(s, "relro-section") >= 0 || aset_find_str(s, "rodata-section") >= 0;
}

// GlobalObject::copyMetadata(Other, Offset) onto the merged global
fn gm_copy_metadata(dst: i32, src: i32, offset: i64) {
    let g = globs[glob_of(src)];
    var kinds: i32[>..<] = [];
    var nodes: i32[>..<] = [];
    for k in g.nmd { kinds.push(md_att[g.md + 2 * k]); nodes.push(md_att[g.md + 2 * k + 1]); }
    for k in kinds.len {
        let kind = kinds[k];
        var node = nodes[k];
        if offset != 0 && kind == MDK_TYPE { fatal("GlobalMerge: !type metadata on a merged global is not ported"); }
        if offset != 0 && kind == MDK_DBG {
            var var_: i32 = -1;
            var e: i32 = -1;
            if mds[node].kind == MK_DI && mds[node].extra == DIK_GLOBALVAREXPR {
                var_ = md_op(node, 0);
                e = md_op(node, 1);
            } else {
                var_ = node;
            }
            var els: i32[>..<] = [];
            els.push(md_int(35));          // DW_OP_plus_uconst
            els.push(md_int(offset));
            if e >= 0 { for j in mds[e].nops { els.push(md_op(e, j as i64)); } }
            let ne = md_get(MK_DIEXPR, -1, els, false);
            node = md_get(MK_DI, DIK_GLOBALVAREXPR, [var_, ne], false);
        }
        glob_add_md(dst, kind, node);
    }
}

// doMerge(Globals, GlobalSet, M, isConst, AddrSpace)
fn gm_do_merge_set(m: i32, gl: const i32[:], set: const bool[:], is_const: bool, as_: i64) -> bool {
    var changed = false;
    var i: i64 = -1;
    for x in set.len { if set[x] { i = x as i64; break; } }
    while i != -1 {
        var j: i64 = i;
        var merged_size: i64 = 0;
        var tys: i32[>..<] = [];
        var inits: i32[>..<] = [];
        var sidx: i64[>..<] = [];
        var has_external = false;
        var first_ext: i32 = -1;
        var max_align: i64 = 1;
        var cur: i64 = 0;
        while j != -1 {
            let gv = gl[j];
            let ty = globs[glob_of(gv)].vty;
            let al = gv_preferred_align(gv);
            let pd = align_to(merged_size, al) - merged_size;
            merged_size += pd;
            merged_size += dl_alloc_size(ty);
            if merged_size > gm_max_offset { break; }
            if pd != 0 {
                let pt = ty_array(T_I8, pd);
                tys.push(pt);
                inits.push(c_simple(VK_AGGZERO, pt));
                cur++;
            }
            tys.push(ty);
            inits.push(op(gv, 0));
            sidx.push(cur);
            cur++;
            if al > max_align { max_align = al; }
            if globs[glob_of(gv)].linkage as i64 == LK_EXTERNAL && !has_external { has_external = true; first_ext = gv; }
            // GlobalSet.find_next(j)
            var nj: i64 = -1;
            for x in (j + 1)..set.len { if set[x] { nj = x as i64; break; } }
            j = nj;
        }
        if tys.len < 2 { i = j; continue; }
        let linkage = if has_external { LK_EXTERNAL } else { LK_INTERNAL };
        let at = ints.len as i32;
        for t in tys { ints.push(t); }
        let mty = ty_struct_run(at, tys.len, true);
        let minit = c_aggregate(mty, inits);
        var nm: u8[>..] = [];
        nm.append("_MergedGlobals");
        if gm_is_macho && has_external { nm.push('_'); nm.append(val_name(first_ext)); }
        let mlink = if gm_is_macho { linkage } else { LK_PRIVATE };
        let mgv = ig_new_gvar(m, mty, is_const, mlink, minit, 0, as_);
        module_append_global(mgv);
        set_name(mgv, nm);
        globs[glob_of(mgv)].align = let_log2_plus1(max_align);
        let first = gl[i];
        globs[glob_of(mgv)].section = globs[glob_of(first)].section;
        globs[glob_of(mgv)].comdat = globs[glob_of(first)].comdat;
        // the merged struct's element offsets (packed: running sum of alloc sizes)
        var offs: i64[>..<] = [];
        var o: i64 = 0;
        for t in tys { offs.push(o); o += dl_alloc_size(t); }
        var k = i;
        var idx: i64 = 0;
        while k != j {
            let gv = gl[k];
            let glk = globs[glob_of(gv)].linkage as i64;
            var name: u8[>..] = [];
            name.append(val_name(gv));
            let vis = globs[glob_of(gv)].vis;
            let dll = globs[glob_of(gv)].dll;
            gm_copy_metadata(mgv, gv, offs[sidx[idx]]);
            let gep = ce_gep(mty, mgv, [c_int(T_I32, 0), c_int(T_I32, sidx[idx])], GEP_INBOUNDS, -1);
            ig_rauw(gv, gep);
            ig_erase_global(gv, false);
            if !gm_is_macho || glk == LK_EXTERNAL {
                let ga = new_glob(VK_ALIAS, ty_ptr(as_), -1, 1);
                let ag = glob_of(ga);
                globs[ag].module = m;
                globs[ag].vty = tys[sidx[idx]];
                globs[ag].addrspace = as_ as i32;
                ig_set_linkage(ga, glk);
                set_op(ga, 0, gep);
                module_append_global(ga);
                set_name(ga, name);
                ig_set_visibility(ga, vis);
                globs[ag].dll = dll;
            }
            var nk: i64 = -1;
            for x in (k + 1)..set.len { if set[x] { nk = x as i64; break; } }
            k = nk;
            idx++;
        }
        // AssignGUIDPass::assignGUIDForMergedGV
        gm_erase_md(mgv, MDK_GUID);
        ig_assign_guid(mgv);
        changed = true;
        i = j;
    }
    return changed;
}

fn gm_erase_md(gv: i32, kind: i32) {
    let g = glob_of(gv);
    let at = globs[g].md;
    let n = globs[g].nmd;
    let nat = md_att.len as i32;
    var nn: i32 = 0;
    for k in n {
        if md_att[at + 2 * k] == kind { continue; }
        md_att.push(md_att[at + 2 * k]);
        md_att.push(md_att[at + 2 * k + 1]);
        nn++;
    }
    globs[g].md = nat;
    globs[g].nmd = nn;
}

fn gm_bitcount(b: const bool[:]) -> i64 { var n: i64 = 0; for x in b { if x { n++; } } return n; }

// doMerge(Globals, M, isConst, AddrSpace)
fn gm_do_merge(m: i32, gl0: const i32[:], is_const: bool, as_: i64) -> bool {
    // stable_sort by getGlobalSize
    var gl: i32[>..<] = [];
    for g in gl0 { gl.push(g); }
    var a: i64 = 1;
    while a < gl.len {
        var b = a;
        while b > 0 && dl_alloc_size(globs[glob_of(gl[b - 1])].vty) > dl_alloc_size(globs[glob_of(gl[b])].vty) {
            let t = gl[b]; gl[b] = gl[b - 1]; gl[b - 1] = t; b--;
        }
        a++;
    }
    let n = gl.len;
    if !flag_bool("global-merge-group-by-use", true) || (gm_merge_const_aggr && is_const) {
        var all: bool[>..<] = [];
        for x in n { all.push(true); }
        return gm_do_merge_set(m, gl, all, is_const, as_);
    }
    // UsedGlobalSets: flat bitsets (n bools each) + usage counts
    var ugs_bits: bool[>..<] = [];
    var ugs_count: i64[>..<] = [];
    for x in n { ugs_bits.push(false); }
    ugs_count.push(0);
    var fn_keys: i32[>..<] = [];
    var fn_vals: i64[>..<] = [];
    var enc: i64[>..<] = [];
    for gi in n {
        let gv = gl[gi];
        enc.clear();
        for x in ugs_count.len { enc.push(0); }
        var cur_only: i64 = 0;
        var u = vals[gv].first_use;
        while u >= 0 {
            let user = uses[u].user;
            var ui: i32 = -1;
            var single = false;
            if vals[user].kind == VK_CEXPR {
                ui = vals[user].first_use;
                if ui < 0 { u = uses[u].next; continue; }
            } else if vals[user].kind == VK_INST {
                ui = u;
                single = true;
            } else {
                u = uses[u].next;
                continue;
            }
            while ui >= 0 {
                let ii = uses[ui].user;
                if vals[ii].kind == VK_INST {
                    let pf = inst_func(ii);
                    var fidx: i64 = -1;
                    for x in fn_keys.len { if fn_keys[x] == pf { fidx = x as i64; } }
                    let ugs = if fidx >= 0 { fn_vals[fidx] } else { 0 };
                    if ugs == 0 {
                        if cur_only == 0 {
                            cur_only = ugs_count.len;
                            ugs_count.push(1);
                            for x in n { ugs_bits.push(x == gi); }
                        } else {
                            ugs_count[cur_only] += 1;
                        }
                        if fidx >= 0 { fn_vals[fidx] = cur_only; } else { fn_keys.push(pf); fn_vals.push(cur_only); }
                    } else if ugs_bits[ugs * n + gi] {
                        ugs_count[ugs] += 1;
                    } else {
                        ugs_count[ugs] -= 1;
                        let ex = if ugs < enc.len { enc[ugs] } else { 0 };
                        if ex != 0 {
                            ugs_count[ex] += 1;
                            fn_vals[fidx] = ex;
                        } else {
                            let ni = ugs_count.len;
                            fn_vals[fidx] = ni;
                            enc[ugs] = ni;
                            ugs_count.push(1);
                            for x in n { ugs_bits.push(x == gi || ugs_bits[ugs * n + x]); }
                        }
                    }
                }
                if single { break; }
                ui = uses[ui].next;
            }
            u = uses[u].next;
        }
    }
    let nsets = ugs_count.len;
    if flag_bool("global-merge-ignore-single-use", true) {
        var all: bool[>..<] = [];
        for x in n { all.push(false); }
        for s in nsets {
            if ugs_count[s] == 0 { continue; }
            if gm_bitcount(ugs_bits[s * n..(s + 1) * n]) > 1 {
                for x in n { if ugs_bits[s * n + x] { all[x] = true; } }
            }
        }
        return gm_do_merge_set(m, gl, all, is_const, as_);
    }
    // stable_sort by count * UsageCount, then from the largest down
    var order: i64[>..<] = [];
    for s in nsets { order.push(s); }
    var a2: i64 = 1;
    while a2 < order.len {
        var b = a2;
        while b > 0 {
            let x = order[b - 1];
            let y = order[b];
            if gm_bitcount(ugs_bits[x * n..(x + 1) * n]) * ugs_count[x] > gm_bitcount(ugs_bits[y * n..(y + 1) * n]) * ugs_count[y] {
                order[b] = x; order[b - 1] = y; b--;
            } else { break; }
        }
        a2++;
    }
    var picked: bool[>..<] = [];
    for x in n { picked.push(false); }
    var changed = false;
    var r = order.len;
    while r > 0 {
        r--;
        let s = order[r];
        if ugs_count[s] == 0 { continue; }
        var common = false;
        for x in n { if picked[x] && ugs_bits[s * n + x] { common = true; } }
        if common { continue; }
        for x in n { if ugs_bits[s * n + x] { picked[x] = true; } }
        if gm_bitcount(ugs_bits[s * n..(s + 1) * n]) < 2 { continue; }
        var bits: bool[>..<] = [];
        for x in n { bits.push(ugs_bits[s * n + x]); }
        if gm_do_merge_set(m, gl, bits, is_const, as_) { changed = true; }
    }
    return changed;
}

fn global_merge_run(m: i32, arg: i32) -> u32 {
    if !flag_bool("enable-global-merge", true) { return PA_ALL; }
    gm_max_offset = (arg >> 8) as i64;
    gm_merge_const = (arg & 2) != 0;
    gm_merge_const_aggr = (arg & 4) != 0;
    gm_merge_external = (arg & 8) != 0;
    // opt makes a TargetMachine only for a module with a target triple
    let tt = modules[m].triple;
    gm_has_tm = tt >= 0 && sbytes(tt).len > 0;
    if gm_has_tm {
        tti_init_function(-1, m);
        if tti_kind != TTI_X86 { fatal("global-merge: a non-X86 TargetMachine is not supported"); }
    }
    gm_is_macho = gm_has_tm && x86_os == 1;
    gm_set_must_keep(m);
    // MapVector<(AddrSpace, Section, Comdat), globals>
    var keys_as: i64[>..<] = [];
    var keys_sec: i32[>..<] = [];
    var keys_cd: i32[>..<] = [];
    var keys_kind: i64[>..<] = [];      // 0 Globals, 1 BSS, 2 Const
    var key_of: i64[>..<] = [];
    var members: i32[>..<] = [];
    var gv = modules[m].first_gvar;
    while gv >= 0 {
        let next = globs[glob_of(gv)].next;
        let g = globs[glob_of(gv)];
        if nops(gv) == 0 || g.tls != 0 || gm_has_implicit_section(gv) { gv = next; continue; }
        if gm_has_tm && !x86_dso_local(gv) { gv = next; continue; }
        let lk = g.linkage as i64;
        let local = lk == LK_INTERNAL || lk == LK_PRIVATE;
        if !(gm_merge_external && lk == LK_EXTERNAL) && !local { gv = next; continue; }
        let sec: const u8[:] = if g.section >= 0 { sbytes(g.section) } else { "" };
        if gm_is_macho && (starts_with(sec, "__DATA,__cfstring") || starts_with(sec, "__DATA,__objc_classrefs") || starts_with(sec, "__DATA,__objc_selrefs")) { gv = next; continue; }
        let nm = val_name(gv);
        if starts_with(nm, "llvm.") || starts_with(nm, ".llvm.") || sec == "llvm.metadata" { gv = next; continue; }
        if fcfg_contains(gm_keep, gv) { gv = next; continue; }
        if (g.sanitizer & 4) != 0 { gv = next; continue; }
        if ig_has_md_other_than_dbg_and_guid(gv) { gv = next; continue; }
        let size = dl_alloc_size(g.vty);
        if !(size < gm_max_offset && size >= 0) { gv = next; continue; }
        var kind: i64 = 0;
        if gm_has_tm && gm_is_bss(gv) { kind = 1; } else if g.is_const != 0 { kind = 2; }
        let as_ = g.addrspace as i64;
        var ki: i64 = -1;
        for x in keys_as.len {
            if keys_kind[x] == kind && keys_as[x] == as_ && keys_sec[x] == g.section && keys_cd[x] == g.comdat { ki = x as i64; }
        }
        if ki < 0 { ki = keys_as.len; keys_as.push(as_); keys_sec.push(g.section); keys_cd.push(g.comdat); keys_kind.push(kind); }
        key_of.push(ki);
        members.push(gv);
        gv = next;
    }
    var changed = false;
    for kind in [0, 1, 2] {
        if kind == 2 && !gm_merge_const { continue; }
        for ki in keys_as.len {
            if keys_kind[ki] != kind as i64 { continue; }
            var list: i32[>..<] = [];
            for x in members.len { if key_of[x] == ki as i64 { list.push(members[x]); } }
            if list.len > 1 { if gm_do_merge(m, list, kind == 2, keys_as[ki]) { changed = true; } }
        }
    }
    return if changed { PA_CFG } else { PA_ALL };
}

// ---------------------------------------------------------------------------------------------
// ProfileSummaryPrinterPass: port of llvm/lib/Analysis/ProfileSummaryInfo.cpp (ProfileSummaryPrinterPass::run; the
// ProfileSummaryInfo port is psi.goose)

fn profile_summary_print(m: i32) {
    psi_get(m);
    errs("Functions in ");
    let mid = modules[m].module_id;
    if mid >= 0 { errs(sbytes(mid)); }
    errs(" with hot/cold annotations: \n");
    var f = modules[m].first_func;
    while f >= 0 {
        errs(val_name(f));
        if psi_is_function_entry_hot(f) { errs(" :hot entry "); }
        else if psi_is_function_entry_cold(f) { errs(" :cold entry "); }
        errs("\n");
        f = globs[glob_of(f)].next;
    }
}

// ---------------------------------------------------------------------------------------------
// InlineCostAnnotationPrinterPass: port of llvm/lib/Analysis/InlineCost.cpp (InlineCostAnnotationPrinterPass::run,
// InlineCostCallAnalyzer::print, InlineCostAnnotationWriter::emitInstructionAnnot); the analyzer records the
// InstructionCostDetailMap when ic_print_comments is set (inline_cost.goose).

fn inline_cost_annotate(callee: i32) {
    var bb = func_first_block(callee);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            var line: u8[>..] = [];
            let k = ic_pc_find(i);
            if k < 0 {
                line.append("; No analysis for the instruction");
            } else {
                line.append(str("; cost before = ", ic_pc_cost_before[k], ", cost after = ", ic_pc_cost_after[k],
                                ", threshold before = ", ic_pc_thr_before[k], ", threshold after = ", ic_pc_thr_after[k], ", "));
                line.append(str("cost delta = ", ic_pc_cost_after[k] - ic_pc_cost_before[k]));
                if ic_pc_thr_after[k] != ic_pc_thr_before[k] {
                    line.append(str(", threshold delta = ", ic_pc_thr_after[k] - ic_pc_thr_before[k]));
                }
            }
            let v = ca_simpl(i);
            if v >= 0 {
                line.append(", simplified to ");
                if !is_constant(v) { fatal("print<inline-cost>: a simplified value that is not a constant is not ported"); }
                let mark = out.len;
                // Value::print(OS, true): a global variable prints its definition, other constants as an operand
                if vals[v].kind == VK_GVAR { print_global_var(v); }
                else if is_global(v) { fatal("print<inline-cost>: a simplified value that is a function or alias is not ported"); }
                else { put_operand(v, true); }
                line.append(out[mark..]);
                out.resize(mark);
            }
            line.push('\n');
            pr_annot_set(i, line);
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
}

fn inline_cost_print(fv: i32) {
    // FAM.getResult<TargetIRAnalysis>(F): the subtarget of F (its feature warnings)
    st_touch(fv);
    let p = get_inline_params();
    var calls: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if is_callbase(i) { calls.push(i); } i = inst_next(i); }
        bb = block_next(bb);
    }
    let m = globs[glob_of(fv)].module;
    for cb in calls {
        let callee = called_function(cb);
        if callee < 0 || func_is_decl(callee) { continue; }
        ic_print_comments = true;
        ic_pc_inst.clear(); ic_pc_cost_before.clear(); ic_pc_cost_after.clear(); ic_pc_thr_before.clear(); ic_pc_thr_after.clear();
        ca_push(callee, cb, p, false, psi_cached(), true, false);
        // the pass passes an OptimizationRemarkEmitter, which makes ComputeFullInlineCost true
        cas[ca_cur()].compute_full = true;
        ca_analyze();
        errs(str("      Analyzing call of ", val_name(callee), "... (caller:", val_name(fv), ")\n"));
        // F.print(OS, &Writer): a SlotTracker for the module, the function incorporated by printFunction
        out.clear();
        printer_reset_slots();
        process_module(m);
        type_finder(m);
        pr_annot_reset();
        inline_cost_annotate(callee);
        pr_annot_on = true;
        print_function(callee);
        pr_annot_on = false;
        pr_annot_reset();
        errs(out);
        out.clear();
        let c = ca_cur();
        let x = cas[c];
        errs(str("      NumConstantArgs: ", x.n_const_args, "\n"));
        errs(str("      NumConstantOffsetPtrArgs: ", x.n_cop_args, "\n"));
        errs(str("      NumAllocaArgs: ", x.n_alloca_args, "\n"));
        errs(str("      NumConstantPtrCmps: ", x.n_ptr_cmps, "\n"));
        errs(str("      NumConstantPtrDiffs: ", x.n_ptr_diffs, "\n"));
        errs(str("      NumInstructionsSimplified: ", x.n_simplified, "\n"));
        errs(str("      NumInstructions: ", x.num_instructions, "\n"));
        errs(str("      NumInlineAsmInstructions: ", x.n_asm, "\n"));
        errs(str("      SROACostSavings: ", x.sroa_savings, "\n"));
        errs(str("      SROACostSavingsLost: ", x.sroa_lost, "\n"));
        errs(str("      LoadEliminationCost: ", x.load_elim_cost, "\n"));
        errs(str("      ContainsNoDuplicateCall: ", if x.contains_noduplicate { 1 } else { 0 }, "\n"));
        errs(str("      Cost: ", x.cost, "\n"));
        errs(str("      Threshold: ", x.threshold, "\n"));
        errs("\n");
        ca_pop();
        ic_print_comments = false;
    }
}

// ---------------------------------------------------------------------------------------------
// AssumptionPrinterPass: port of llvm/lib/Analysis/AssumptionCache.cpp (AssumptionPrinterPass::run)

// Value::print(OS) into errs: an instruction as printInstruction (a fresh slot tracker, initializing all metadata
// when it refers to an MDNode), anything else as its typed operand
fn ut_errs_value(v: i32, fv: i32) {
    let m = globs[glob_of(fv)].module;
    out.clear();
    printer_reset_slots();
    if is_inst(v) {
        var refs_md = false;
        for k in nops(v) { let o = op(v, k); if o >= 0 && vals[o].kind == VK_MDVAL && md_is_node(vals[o].sub) { refs_md = true; } }
        pr_init_all_md = refs_md;
        process_module(m);
        pr_init_all_md = false;
        type_finder(m);
        process_function(inst_func(v));
        print_inst(v);
        purge_function();
        while out.len > 0 && out[out.len - 1] == '\n' { out.resize(out.len - 1); }
    } else {
        process_module(m);
        type_finder(m);
        if vals[v].kind == VK_ARG { process_function(fv); }
        put_operand(v, true);
        if vals[v].kind == VK_ARG { purge_function(); }
    }
    errs(out);
    out.clear();
}

fn assumptions_print(fv: i32) {
    var all: i32[>..<] = [];
    ac_assumptions(fv, all);
    errs(str("Cached assumptions for function: ", val_name(fv), "\n"));
    for a in all {
        if cb_nbundles(a) == 0 {
            errs("  ");
            ut_errs_value(cb_arg(a, 0), fv);
            errs("\n");
            continue;
        }
        errs("  [ ");
        for k in cb_nbundles(a) {
            if k > 0 { errs(", "); }
            errs(str("\"", sbytes(cb_bundle_tag(a, k)), "\"("));
            let b = cb_bundle_begin(a, k);
            for j in cb_bundle_count(a, k) {
                if j > 0 { errs(", "); }
                // printAsOperand(OS): a module-level slot tracker
                let m = globs[glob_of(fv)].module;
                out.clear();
                printer_reset_slots();
                process_module(m);
                type_finder(m);
                put_operand(op(a, b + j), true);
                errs(out);
                out.clear();
            }
            errs(")");
        }
        errs(" ]\n");
    }
}
