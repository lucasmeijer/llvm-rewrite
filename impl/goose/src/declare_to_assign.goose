// declare-to-assign (AssignmentTrackingPass, the function pass): port of llvm/lib/IR/DebugInfo.cpp
// (AssignmentTrackingPass::runOnFunction, at::trackAssignments, emitDbgAssign, at::getAssignmentInfo /
// getAssignmentInfoImpl, DbgVariableRecord::createLinkedDVRAssign with BasicBlock::insertDbgRecordAfter,
// setAssignmentTrackingModuleFlag).
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import dinfo;
import datalayout;
import vt;
import mem2reg;
import dbgutil;
import debugify;
import instsimplify;
import inline_function;
import sroa;

// the declare's address value (Declare.getAddress()), -1
fn dta_address(r: i32) -> i32 {
    let l = dbgrecs[r].loc;
    if l < 0 || mds[l].kind != MK_VALUE { return -1; }
    return mds[l].extra;
}

// getAssignmentInfoImpl(DL, StoreDest, SizeInBits): (found, alloca, offset in bits, size in bits)
fn dta_assignment_info(dest: i32, size_bits: i64, scalable: bool) -> bool, i32, i64 {
    if scalable { return false, -1, 0; }
    let base = strip_and_accumulate_offsets(dest, true, false, false);
    let off = vt_off;
    if off < 0 { return false, -1, 0; }
    if !is_inst_op(base, OP_ALLOCA) { return false, -1, 0; }
    if dl_ty_scalable(insts[inst_of(base)].ty2) { return false, -1, 0; }
    return true, base, off * 8;
}

// the VarRecords of each tracked alloca: (alloca, var, dl) triples in insertion order
var dta_va: i32[>..<];
var dta_vv: i32[>..<];
var dta_vdl: i32[>..<];

// insertDbgRecordAfter(DR, I): at the head of the next instruction's records
fn dta_insert_after(r: i32, i: i32) {
    let nx = inst_next(i);
    if nx < 0 { fatal("internal: declare-to-assign: a tracked instruction without a next instruction"); }
    let ni = inst_of(nx);
    while inst_dbg.len <= ni { inst_dbg.push(-1); }
    dbgrecs[r].owner = nx;
    dbgrecs[r].next = inst_dbg[ni];
    inst_dbg[ni] = r;
}

// emitDbgAssign(Info, Val, Dest, StoreLikeInst, VarRec, DIB)
fn dta_emit(i: i32, base: i32, off_bits: i64, size_bits: i64, val: i32, dest: i32, var_: i32, dl: i32) {
    let id = inst_get_md(i, MDK_DIASSIGNID);
    let start = off_bits;
    var frag_end = off_bits + size_bits;
    let alloc_bits = dl_size_bits(insts[inst_of(base)].ty2);
    var whole = off_bits == 0 && size_bits == alloc_bits;
    let vsz = divar_size_bits(var_);
    if vsz >= 0 {
        if vsz < frag_end { frag_end = vsz; }
        if start >= frag_end { return; }
        whole = start <= 0 && frag_end >= vsz;
    }
    let empty: i64[0] = [];
    var expr = du_expr(empty[..]);
    if !whole {
        let fr: i64[3] = [DW_OP_LLVM_fragment, start, frag_end - start];
        expr = du_expr(fr[..]);
    }
    let r = new_dbgrec(DR_ASSIGN);
    dbgrecs[r].loc = md_value(val);
    dbgrecs[r].dvar = var_;
    dbgrecs[r].expr = expr;
    dbgrecs[r].aid = id;
    dbgrecs[r].addr = md_value(dest);
    dbgrecs[r].aexpr = du_expr(empty[..]);
    dbgrecs[r].dl = dl;
    dbg_track_new(r);
    dta_insert_after(r, i);
}

fn dta_is_mem_transfer(i: i32) -> bool {
    let id = inst_iid(i);
    return id == IID_memcpy || id == IID_memmove || id == IID_memcpy_inline;
}
fn dta_is_memset(i: i32) -> bool {
    let id = inst_iid(i);
    return id == IID_memset || id == IID_memset_inline;
}

// at::trackAssignments(F.begin(), F.end(), Vars, DL)
fn dta_track_assignments(fv: i32) { dta_track_assignments_from(func_first_block(fv)); }
// at::trackAssignments(Start, end of the function, Vars, DL)
fn dta_track_assignments_from(start: i32) {
    if dta_va.len == 0 { return; }
    let poison = c_poison(T_I1);
    var bb = start;
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            var found = false;
            var base: i32 = -1;
            var off: i64 = 0;
            var size: i64 = 0;
            var val: i32 = -1;
            var dest: i32 = -1;
            let o = iop(i);
            if o == OP_ALLOCA {
                let t = insts[inst_of(i)].ty2;
                let f, b, of = dta_assignment_info(i, dl_size_bits(t), dl_ty_scalable(t));
                found = f; base = b; off = of; size = dl_size_bits(t);
                val = poison;
                dest = i;
            } else if o == OP_STORE {
                let t = vals[op(i, 0)].ty;
                let f, b, of = dta_assignment_info(op(i, 1), dl_size_bits(t), dl_ty_scalable(t));
                found = f; base = b; off = of; size = dl_size_bits(t);
                val = op(i, 0);
                dest = op(i, 1);
            } else if dta_is_mem_transfer(i) || dta_is_memset(i) {
                let len = cb_arg(i, 2);
                if is_cint(len) {
                    let sb = (cint_zext(len) as i64) * 8;
                    let f, b, of = dta_assignment_info(cb_arg(i, 0), sb, false);
                    found = f; base = b; off = of; size = sb;
                }
                val = poison;
                if dta_is_memset(i) {
                    let cv = cb_arg(i, 1);
                    if is_cint(cv) && cint_zext(cv) == 0 { val = cv; }
                }
                dest = cb_arg(i, 0);
            } else {
                i = inst_next(i);
                continue;
            }
            if !found { i = inst_next(i); continue; }
            var has_vars = false;
            for k in dta_va.len { if dta_va[k] == base { has_vars = true; break; } }
            if !has_vars { i = inst_next(i); continue; }
            if inst_get_md(i, MDK_DIASSIGNID) < 0 {
                var slots: i32[>..<] = [];
                for k in dik_count[DIK_ASSIGNID] as i64 { slots.push(-1); }
                inst_set_md(i, MDK_DIASSIGNID, md_get(MK_DI, DIK_ASSIGNID as i32, slots, true));
            }
            for k in dta_va.len {
                if dta_va[k] != base { continue; }
                dta_emit(i, base, off, size, val, dest, dta_vv[k], dta_vdl[k]);
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
}

// AssignmentTrackingPass::runOnFunction
fn dta_run_on_function(fv: i32) -> bool {
    if func_is_decl(fv) || func_has_fn_attr(fv, AK_OptimizeNone) { return false; }
    dta_va.clear(); dta_vv.clear(); dta_vdl.clear();
    var declares: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            var r = inst_first_dbg(i);
            while r >= 0 {
                if dbgrecs[r].kind as i64 == DR_DECLARE { dta_process_declare(r, declares); }
                r = dbgrecs[r].next;
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    dta_track_assignments(fv);
    for r in declares { dbg_delete_record(r); }
    return declares.len > 0;
}
fn dta_process_declare(r: i32, declares: i32[>..<]&) {
    if diexpr_nelems(dbgrecs[r].expr) != 0 { return; }
    let addr = dta_address(r);
    if addr < 0 { return; }
    let a = strip_ptr_casts(addr);
    if !is_inst_op(a, OP_ALLOCA) { return; }
    if !is_static_alloca(a) { return; }
    if dl_ty_scalable(insts[inst_of(a)].ty2) { return; }
    declares.push(r);
    // Vars[Alloca].insert(VarRecord(&Declare)): (variable, getDebugValueLoc) once per alloca; getDebugValueLoc is
    // an unknown location (line 0) with the declare location's scope and inlinedAt
    dta_add_var_record(a, r);
}
// Vars[Alloca].insert(VarRecord(DVR)): (variable, getDebugValueLoc) once per alloca; getDebugValueLoc is an unknown
// location (line 0) with the record location's scope and inlinedAt
fn dta_add_var_record(a: i32, r: i32) {
    let dl0 = dbgrecs[r].dl;
    let dl = if dl0 >= 0 { di_location_get(0, 0, dil_scope(dl0), di_slot(dl0, "inlinedAt"), false) } else { -1 };
    for k in dta_va.len { if dta_va[k] == a && dta_vv[k] == dbgrecs[r].dvar && dta_vdl[k] == dl { return; } }
    dta_va.push(a);
    dta_vv.push(dbgrecs[r].dvar);
    dta_vdl.push(dl);
}

// InlineFunction's trackInlinedStores(FirstNewBlock, Caller->end(), CB) with collectEscapedLocals(DL, CB)
fn dta_track_inlined_stores(first_new: i32, cb: i32) {
    dta_va.clear(); dta_vv.clear(); dta_vdl.clear();
    var seen: i32[>..<] = [];
    var ms: i32[>..<] = [];
    for k in cb_nargs(cb) {
        let arg = cb_arg(cb, k);
        if ty_kind(vals[arg].ty) != TK_PTR || !is_inst(arg) { continue; }
        let base = strip_and_accumulate_offsets(arg, true, false, false);
        if !is_inst_op(base, OP_ALLOCA) { continue; }
        if position(seen, base) >= 0 { continue; }
        seen.push(base);
        at_markers(base, ms);
        for r in ms {
            let dl = dbgrecs[r].dl;
            if dl >= 0 && di_slot(dl, "inlinedAt") >= 0 { continue; }
            dta_add_var_record(base, r);
        }
    }
    dta_track_assignments_from(first_new);
}

// InlineFunction's fixupAssignments(FirstNewBlock, Caller->end()): at::remapAssignID on every inlined instruction
fn dta_fixup_assignments(first_new: i32) {
    var from: i32[>..<] = [];
    var to: i32[>..<] = [];
    fn get_new_id(old: i32) -> i32 {
        let p = position(from, old);
        if p >= 0 { return to[p]; }
        let n = sr_new_assign_id();
        from.push(old);
        to.push(n);
        return n;
    }
    var bb = first_new;
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            var r = inst_first_dbg(i);
            while r >= 0 {
                if dbgrecs[r].kind as i64 == DR_ASSIGN { at_set_assign_id(r, get_new_id(dbgrecs[r].aid)); }
                r = dbgrecs[r].next;
            }
            let id = inst_get_md(i, MDK_DIASSIGNID);
            if id >= 0 { inst_set_md(i, MDK_DIASSIGNID, get_new_id(id)); }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
}

// setAssignmentTrackingModuleFlag(M): Module::setModuleFlag(Max, "debug-info-assignment-tracking", i1 true)
fn dta_set_module_flag(m: i32) {
    let k = dbgify_named_md_get_or_insert(m, "llvm.module.flags");
    let flag = md_get(MK_TUPLE, -1, [md_value(c_int(T_I32, 7)), md_string("debug-info-assignment-tracking"), md_value(c_true())], false);
    for j in named_mds[k].nops {
        let f = md_ops[named_mds[k].ops + j];
        if f < 0 || mds[f].kind != MK_TUPLE || mds[f].nops < 2 { continue; }
        let id = md_op(f, 1);
        if id >= 0 && mds[id].kind == MK_STRING && sbytes(mds[id].extra) == "debug-info-assignment-tracking" {
            md_ops[named_mds[k].ops + j] = flag;
            return;
        }
    }
    dbgify_named_md_add(k, flag);
}

// AssignmentTrackingPass::run(F, AM)
fn declare_to_assign_run(fv: i32) -> u32 {
    if !dta_run_on_function(fv) { return PA_ALL; }
    dta_set_module_flag(globs[glob_of(fv)].module);
    return PA_CFG;
}
