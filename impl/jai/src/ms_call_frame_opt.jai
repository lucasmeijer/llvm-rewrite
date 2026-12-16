// X86CallFrameOptimization ("x86-cf-opt"): passes outgoing stack arguments with PUSH instead of MOVs to the
// reserved call frame when that is smaller. Ported from llvm/lib/Target/X86/X86CallFrameOptimization.cpp
// (x86-64 SysV: no Darwin/Win64 restrictions, no stack probes).

MS_SLOT_SIZE :: 8;
MS_LOG2_SLOT_SIZE :: 3;

Ms_Call_Context :: struct {
    frame_setup: Mi = MI_NONE;
    call: Mi = MI_NONE;
    sp_copy: Mi = MI_NONE;
    expected_dist: s64;
    arg_stores: [..] Mi;
    no_stack_params: bool;
    use_push: bool;
}

ms_cfo_is_legal :: () -> bool {
    b := mfn.first_block;
    while b != MI_NONE {
        inside := false;
        i := mfn.blocks[b].first;
        while i != MI_NONE {
            o := mi_opc(i);
            if o == X86.ADJCALLSTACKDOWN64 {
                if inside return false;
                inside = true;
            } else if o == X86.ADJCALLSTACKUP64 {
                if !inside return false;
                inside = false;
            }
            i = mfn.instrs[i].next;
        }
        if inside return false;
        b = mfn.blocks[b].next;
    }
    return true;
}

ms_cfo_is_profitable :: (ctxs: [] Ms_Call_Context) -> bool {
    if ra_mfi_has_var_sized_objects() return true;
    advantage: s64 = 0;
    for cc: ctxs {
        if cc.no_stack_params continue;
        if !cc.use_push { advantage -= 6; continue; }
        advantage -= 3;
        if cc.expected_dist % 16 != 0 advantage -= 3;
        advantage += (cc.expected_dist >> MS_LOG2_SLOT_SIZE) * 3;
    }
    return advantage >= 0;
}

Ms_Cfo_Class :: enum u8 { CONVERT; SKIP; EXIT; }

ms_cfo_classify :: (i: Mi, used: [] Mreg) -> Ms_Cfo_Class {
    if i == MI_NONE return .EXIT;
    o := mi_opc(i);
    if o == X86.AND16mi || o == X86.AND32mi || o == X86.AND64mi32 return ifx mi_op(i, X86_ADDR_NUM_OPERANDS).imm == 0 then .CONVERT else .EXIT;
    if o == X86.OR16mi || o == X86.OR32mi || o == X86.OR64mi32 return ifx mi_op(i, X86_ADDR_NUM_OPERANDS).imm == -1 then .CONVERT else .EXIT;
    if o == X86.MOV32mi || o == X86.MOV32mr || o == X86.MOV64mi32 || o == X86.MOV64mr return .CONVERT;
    if mi_is_call(i) || mi_may_store(i) return .EXIT;
    for k: 0..mi_num_operands(i)-1 {
        op := mi_op(i, k);
        if op.kind != .REGISTER || !mreg_is_physical(op.reg) continue;
        if x86_regs_overlap(op.reg, X86.RSP) return .EXIT;
        if op.flags & MO_DEF for u: used if x86_regs_overlap(op.reg, u) return .EXIT;
    }
    return .SKIP;
}

ms_cfo_collect_call_info :: (b: Mbb, setup: Mi, cc: *Ms_Call_Context) {
    cc.frame_setup = setup;
    cc.arg_stores.allocator = temp;
    array_resize(*cc.arg_stores, 4);
    for * cc.arg_stores it.* = MI_NONE;
    max_adjust := mi_op(setup, 0).imm >> MS_LOG2_SLOT_SIZE;
    if !max_adjust { cc.no_stack_params = true; return; }
    i := mfn.instrs[setup].next;
    while i != MI_NONE && (mi_opc(i) == X86.LEA32r || mi_is_debug_instr(i)) i = mfn.instrs[i].next;
    stack_ptr: Mreg = X86.RSP;
    sp_copy_inst := MI_NONE;
    j := i;
    while j != MI_NONE && !mi_is_call(j) {
        if mi_is_copy(j) && mi_op(j, 0).kind == .REGISTER && mi_op(j, 1).kind == .REGISTER && mi_op(j, 1).reg == stack_ptr {
            sp_copy_inst = j;
            cc.sp_copy = j;
            stack_ptr = mi_op(j, 0).reg;
            break;
        }
        j = mfn.instrs[j].next;
    }
    if max_adjust > 4 { old := cc.arg_stores.count; array_resize(*cc.arg_stores, max_adjust); for k: old..max_adjust-1 cc.arg_stores[k] = MI_NONE; }
    used: [..] Mreg; used.allocator = temp;
    class := Ms_Cfo_Class.SKIP;
    ended_at_end := false;
    while class != .EXIT {
        defer if i != MI_NONE i = mfn.instrs[i].next;
        if i == MI_NONE { ended_at_end = true; break; }
        if i == sp_copy_inst continue;
        class = ms_cfo_classify(i, used);
        if class != .CONVERT continue;
        base := mi_op(i, 0); scale := mi_op(i, 1); index := mi_op(i, 2); disp := mi_op(i, 3); seg := mi_op(i, 4);
        if base.kind != .REGISTER || base.reg != stack_ptr || scale.kind != .IMMEDIATE || scale.imm != 1 ||
           index.reg != 0 || seg.reg != 0 || disp.kind != .IMMEDIATE return;
        d := disp.imm;
        if d & (MS_SLOT_SIZE - 1) return;
        d >>= MS_LOG2_SLOT_SIZE;
        if d >= cc.arg_stores.count return;
        if cc.arg_stores[d] != MI_NONE return;
        cc.arg_stores[d] = i;
        for k: 0..mi_num_operands(i)-1 {
            op := mi_op(i, k);
            if op.kind == .REGISTER && !(op.flags & MO_DEF) && mreg_is_physical(op.reg) array_add_if_unique(*used, op.reg);
        }
    }
    // --I: the instruction that ended the scan
    if ended_at_end return;
    last := ifx i == MI_NONE then mfn.blocks[b].last else mfn.instrs[i].prev;
    if last == MI_NONE || !mi_is_call(last) return;
    cc.call = last;
    nx := mfn.instrs[last].next;
    if nx == MI_NONE || mi_opc(nx) != X86.ADJCALLSTACKUP64 return;
    k := 0;
    while k < cc.arg_stores.count && cc.arg_stores[k] != MI_NONE { k += 1; cc.expected_dist += MS_SLOT_SIZE; }
    if k == 0 return;
    while k < cc.arg_stores.count { if cc.arg_stores[k] != MI_NONE return; k += 1; }
    cc.use_push = true;
}

ms_cfo_can_fold_into_reg_push :: (setup: Mi, r: Mreg) -> Mi {
    if !mreg_is_virtual(r) return MI_NONE;
    if !mri_has_one_non_dbg_use(r) return MI_NONE;
    d := mri_vreg_def(r);
    if (mi_opc(d) != X86.MOV32rm && mi_opc(d) != X86.MOV64rm) || mfn.instrs[d].parent != mfn.instrs[setup].parent return MI_NONE;
    x := d;
    while x != setup && x != MI_NONE { if mi_is_load_fold_barrier(x) return MI_NONE; x = mfn.instrs[x].next; }
    return d;
}

ms_cfo_adjust_call_sequence :: (cc: *Ms_Call_Context) {
    setup := cc.frame_setup;
    b := mfn.instrs[setup].parent;
    mi_op(setup, 2).imm = cc.expected_dist;   // setFrameAdjustment (operand 2 of a frame setup)
    dl := mfn.instrs[setup].debug_loc;
    has_fp := ra_tfl_has_fp();
    idx := (cc.expected_dist >> MS_LOG2_SLOT_SIZE) - 1;
    while idx >= 0 {
        defer idx -= 1;
        store := cc.arg_stores[idx];
        push_op := mfn.operands[mi_op_id(store, X86_ADDR_NUM_OPERANDS)];
        push := MI_NONE;
        so := mi_opc(store);
        if so == X86.MOV32mr || so == X86.MOV64mr {
            r := push_op.reg;
            if so == X86.MOV32mr {
                undef_r := mri_create_vreg(X86.GR64RegClassID);
                r = mri_create_vreg(X86.GR64RegClassID);
                u := ms_build(b, cc.call, X86.IMPLICIT_DEF, dl);
                mi_add_reg(u, undef_r, MO_DEF);
                ins := ms_build(b, cc.call, X86.INSERT_SUBREG, dl);
                mi_add_reg(ins, r, MO_DEF);
                mi_add_reg(ins, undef_r);
                po := push_op; po.tied_to = 0; po.flags &= ~MO_DEF;
                mi_add_operand(ins, po);
                mi_add_imm(ins, X86.sub_32bit);
            }
            def_mov := ms_cfo_can_fold_into_reg_push(setup, r);
            if def_mov != MI_NONE {
                push = ms_build(b, cc.call, X86.PUSH64rmm, dl);
                n := cast(s64) mcid_num_operands(mi_opc(def_mov));
                for k: n - X86_ADDR_NUM_OPERANDS..n-1 { o := mfn.operands[mi_op_id(def_mov, k)]; o.tied_to = 0; mi_add_operand(push, o); }
                // cloneMergedMemRefs({DefMov, Store})
                for mfn.instrs[def_mov].mem_ops array_add(*mfn.instrs[push].mem_ops, it);
                for mfn.instrs[store].mem_ops array_add(*mfn.instrs[push].mem_ops, it);
                mi_erase(def_mov);
            } else {
                push = ms_build(b, cc.call, X86.PUSH64r, dl);
                mi_add_reg(push, r);
                for mfn.instrs[store].mem_ops array_add(*mfn.instrs[push].mem_ops, it);
            }
        } else {
            push = ms_build(b, cc.call, X86.PUSH64i32, dl);
            po := push_op; po.tied_to = 0;
            mi_add_operand(push, po);
            for mfn.instrs[store].mem_ops array_add(*mfn.instrs[push].mem_ops, it);
        }
        if !has_fp {
            c: Mc_Cfi; c.op = .ADJUST_CFA_OFFSET; c.offset = MS_SLOT_SIZE;
            cfi := ms_build(b, mfn.instrs[push].next, X86.CFI_INSTRUCTION, dl);
            mi_add_cfi_index(cfi, mf_add_frame_inst(c));
        }
        mi_erase(store);
    }
    if cc.sp_copy != MI_NONE && ms_reg_use_empty(mi_op(cc.sp_copy, 0).reg) mi_erase(cc.sp_copy);
    mfn.x86.has_push_sequences = true;
}

ms_call_frame_opt_run :: () -> bool {
    if !ms_cfo_is_legal() return false;
    ctxs: [..] Ms_Call_Context; ctxs.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE {
        i := mfn.blocks[b].first;
        while i != MI_NONE {
            if mi_opc(i) == X86.ADJCALLSTACKDOWN64 {
                cc: Ms_Call_Context;
                ms_cfo_collect_call_info(b, i, *cc);
                array_add(*ctxs, cc);
            }
            i = mfn.instrs[i].next;
        }
        b = mfn.blocks[b].next;
    }
    if !ms_cfo_is_profitable(ctxs) return false;
    changed := false;
    for * cc: ctxs if cc.use_push { ms_cfo_adjust_call_sequence(cc); changed = true; }
    return changed;
}
