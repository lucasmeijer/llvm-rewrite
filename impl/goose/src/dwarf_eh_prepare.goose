// DwarfEHPrepare: lowers `resume` to calls of the unwinder's rewind function (_Unwind_Resume).
// Port of llvm/lib/CodeGen/DwarfEHPrepare.cpp (GetExceptionObject, pruneUnreachableResumes,
// InsertUnwindResumeCalls) with isPotentiallyReachable from aautil.goose (CFG.cpp) and llvm::simplifyCFG on a
// single block (simplifycfg.goose, default SimplifyCFGOptions, no loop headers, a lazy DomTreeUpdater).
// x86 is never EHABI-compatible, so the rewind function is always UNWIND_RESUME taking the exception object.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import domtree;
import dtu;
import cfgutil;
import aautil;
import tti;
import gen_attrs;
import build_libcalls;
import mem2reg;
import loop_unroll;
import ic;
import ic_combining;
import simplifycfg;

// TM.Options.ExceptionModel == ExceptionHandling::SjLj (llc -exception-model=sjlj)
var deh_sjlj = false;

// isScopedEHPersonality
fn deh_is_scoped_personality(p: i64) -> bool {
    p == ic::EHP_MSVC_CXX || p == ic::EHP_MSVC_X86SEH || p == ic::EHP_MSVC_TABLESEH || p == ic::EHP_CORECLR ||
    p == ic::EHP_WASM_CXX
}

fn deh_insert_value_index(i: i32, k: i64) -> i64 { ints[insts[inst_of(i)].aux as i64 + k] as i64 }
fn deh_n_indices(i: i32) -> i64 { insts[inst_of(i)].naux as i64 }

// GetExceptionObject(RI): erases RI
fn deh_get_exception_object(ri: i32) -> i32 {
    let v = op(ri, 0);
    var exn: i32 = -1;
    var sel_ivi: i32 = -1;
    var sel_load: i32 = -1;
    var exc_ivi: i32 = -1;
    var erase_ivis = false;
    if is_inst(v) && iop(v) == OP_INSERTVALUE {
        sel_ivi = v;
        if deh_n_indices(sel_ivi) == 1 && deh_insert_value_index(sel_ivi, 0) == 1 {
            let e = op(sel_ivi, 0);
            if is_inst(e) && iop(e) == OP_INSERTVALUE {
                exc_ivi = e;
                let k0 = vals[op(exc_ivi, 0)].kind;
                if (k0 == VK_UNDEF || k0 == VK_POISON) && deh_n_indices(exc_ivi) == 1 && deh_insert_value_index(exc_ivi, 0) == 0 {
                    exn = op(exc_ivi, 1);
                    let sl = op(sel_ivi, 1);
                    if is_inst(sl) && iop(sl) == OP_LOAD { sel_load = sl; }
                    erase_ivis = true;
                }
            }
        }
    }
    if exn < 0 {
        // ExtractValueInst::Create(RI->getOperand(0), 0, "exn.obj", RI)
        let at = vals[v].ty as i32;
        let ev = create_inst(OP_EXTRACTVALUE, ty_field(at, 0), [v]);
        let pos = ints.len as i32;
        ints.push(0);
        insts[inst_of(ev)].aux = pos;
        insts[inst_of(ev)].naux = 1;
        inst_insert_before(ev, ri);
        set_name(ev, "exn.obj");
        exn = ev;
    }
    inst_erase_from_parent(ri);
    if erase_ivis {
        if vals[sel_ivi].first_use < 0 { inst_erase_from_parent(sel_ivi); }
        if vals[exc_ivi].first_use < 0 { inst_erase_from_parent(exc_ivi); }
        if sel_load >= 0 && vals[sel_load].first_use < 0 { inst_erase_from_parent(sel_load); }
    }
    return exn;
}

// llvm::simplifyCFG(BB, TTI, DTU): SimplifyCFGOpt with the default options and no loop headers
fn deh_simplify_cfg(fv: i32, bb: i32) {
    so = scf_default_opts();
    scf_read_flags();
    scf_fn = fv;
    m2r_collect_records(fv);
    let save_tli = local_have_tli;
    local_have_tli = false;
    scf_loop_headers.clear();
    vt_invalidate_assumes();
    simplify_cfg_block(bb);
    vt_invalidate_assumes();
    local_have_tli = save_tli;
    scf_fn = -1;
}

// the rewind call + unreachable at the end of bb
fn deh_emit_rewind(fv: i32, bb: i32, rewind: i32, fty: i32, exn: i32) {
    let call = create_inst(OP_CALL, T_VOID, [exn, rewind]);
    insts[inst_of(call)].ty2 = fty;
    block_append_inst(bb, call);
    // a DILocation(0, 0, SP) only when the rewind function itself has a subprogram
    if vals[rewind].kind == VK_FUNC && func_subprogram(rewind) >= 0 {
        let sp = func_subprogram(fv);
        if sp >= 0 { inst_set_md(call, 0, di_location_get(0, 0, sp, -1, false)); }
    }
    // getLibcallCallingConv(UNWIND_RESUME): C; setDoesNotReturn
    let nr: i32[1] = [attr_enum(AK_NoReturn)];
    let sets: i32[1] = [aset_get(nr[..])];
    insts[inst_of(call)].attrs = alist_get(sets[..]);
    block_append_inst(bb, create_inst(OP_UNREACHABLE, T_VOID, []));
}

// DwarfEHPrepare::InsertUnwindResumeCalls (opt_none: CodeGenOptLevel::None, no pruning and no DominatorTree)
fn dwarf_eh_prepare_run(fv: i32, opt_none: bool) -> bool {
    var resumes: i32[>..<] = [];
    var lpads: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 {
        let t = block_terminator(b);
        if t >= 0 && iop(t) == OP_RESUME { resumes.push(t); }
        let f = first_non_phi(b);
        if f >= 0 && iop(f) == OP_LANDINGPAD && (insts[inst_of(f)].bits & 1) != 0 { lpads.push(f); }
        b = block_next(b);
    }
    if resumes.len == 0 { return false; }
    let pers = ic::classify_eh_personality(fv);
    if deh_is_scoped_personality(pers) { return false; }
    var left = resumes.len;
    if !opt_none {
        // pruneUnreachableResumes, with the (lazy) DomTreeUpdater of the pass
        dt_get(fv, DT_DOM);
        var reach: bool[>..<] = [];
        var all = true;
        for ri in resumes {
            var r = false;
            for lp in lpads { if cfr_inst_reachable(lp, ri, true, false, false) { r = true; break; } }
            reach.push(r);
            if !r { all = false; }
        }
        if !all {
            cu_dtu = true;
            dtu_begin(fv, true, false, true);
            var kept: i32[>..<] = [];
            for k in resumes.len {
                let ri = resumes[k];
                if reach[k] { kept.push(ri); continue; }
                let bb = inst_parent(ri);
                let u = create_inst(OP_UNREACHABLE, T_VOID, []);
                inst_insert_before(u, ri);
                inst_erase_from_parent(ri);
                deh_simplify_cfg(fv, bb);
            }
            dtu_end();
            cu_dtu = false;
            resumes.clear();
            for x in kept { resumes.push(x); }
            left = resumes.len;
        }
    }
    if left == 0 { return true; }
    // UNWIND_RESUME: void _Unwind_Resume(ptr), _Unwind_SjLj_Resume under the SjLj exception model
    let fty = ty_func_of(T_VOID, [T_PTR], false);
    let m = globs[glob_of(fv)].module;
    let rname = if deh_sjlj { "_Unwind_SjLj_Resume" } else { "_Unwind_Resume" };
    let ex = symtab_lookup(modules[m].symtab, intern(rname));
    let rewind = if ex >= 0 { ex } else { module_get_or_insert_function(rname, fty, 0) };
    if left == 1 {
        let ri = resumes[0];
        let bb = inst_parent(ri);
        let exn = deh_get_exception_object(ri);
        deh_emit_rewind(fv, bb, rewind, fty, exn);
        return true;
    }
    let ub = create_block_after(fv, -1, "unwind_resume");
    let pn = new_inst(OP_PHI, T_PTR, left);
    vals[pn].nops = 0;
    block_append_inst(ub, pn);
    set_name(pn, "exn.obj");
    for ri in resumes {
        let parent = inst_parent(ri);
        block_append_inst(parent, create_inst(OP_BR, T_VOID, [ub]));
        let exn = deh_get_exception_object(ri);
        phi_add_incoming(pn, exn, parent);
    }
    deh_emit_rewind(fv, ub, rewind, fty, pn);
    return true;
}
