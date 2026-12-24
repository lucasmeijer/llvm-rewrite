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
