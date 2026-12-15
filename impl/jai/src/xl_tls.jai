// Thread-local storage addresses for x86-64 ELF, static relocation model.
// Ported from llvm/lib/Target/X86/X86ISelLowering.cpp (LowerGlobalTLSAddress, LowerToTLSExecModel) and
// llvm/lib/Target/TargetMachine.cpp (getTLSModel). The dynamic models (general/local dynamic: __tls_get_addr
// calls, only chosen for PIC shared libraries or an explicit `thread_local(localdynamic)`) and emulated TLS fail
// loudly.

TLS_GENERAL_DYNAMIC :: 0; TLS_LOCAL_DYNAMIC :: 1; TLS_INITIAL_EXEC :: 2; TLS_LOCAL_EXEC :: 3;

// TargetMachine::getTLSModel
xl_get_tls_model :: (gv: Value_Id) -> s64 {
    is_pie := module_flag_int("PIE Level", 0) != 0;
    is_shared_library := xl_reloc_model == .PIC_ && !is_pie;
    is_local := xl_should_assume_dso_local(gv);
    model: s64;
    if is_shared_library model = ifx is_local then TLS_LOCAL_DYNAMIC else TLS_GENERAL_DYNAMIC;
    else model = ifx is_local then TLS_LOCAL_EXEC else TLS_INITIAL_EXEC;
    // getSelectedTLSModel: thread_local(localdynamic|initialexec|localexec)
    selected := cast(s64) ir.globals[ir.v_aux[gv]].tls - 1;
    if selected > model return selected;
    return model;
}

// LowerGlobalTLSAddress (ELF) -> LowerToTLSExecModel (64-bit)
xl_lower_global_tls_address :: (dag: *Sel_Dag, st: *X86_Lowering, op: SDValue) -> SDValue {
    n := op.node;
    gv := sd_global(dag, n);
    ptr_vt := sd_node_vt(dag, n, 0);
    model := xl_get_tls_model(gv);
    if model != TLS_INITIAL_EXEC && model != TLS_LOCAL_EXEC
        xl_fatal(tprint("unsupported: % TLS model for %", ifx model == TLS_LOCAL_DYNAMIC then "local-dynamic" else "general-dynamic", vname(gv)));
    // The thread pointer is %fs:0: a load of address 0 in address space 257 (X86AS::FS)
    m: Sd_Mem_Operand;
    m.ptr = const_null(type_ptr(257));
    m.flags = SD_MMO_LOAD;
    m.size = 8; m.align = 8;
    thread_pointer := sd_get_load(dag, ptr_vt, dag.entry, sd_get_int_ptr_constant(dag, 0), sd_new_mmo(dag, m));
    flags: u8; wrapper: u32;
    if model == TLS_LOCAL_EXEC { flags = X86II_MO_TPOFF; wrapper = X86ISD.Wrapper; }
    else { flags = X86II_MO_GOTTPOFF; wrapper = X86ISD.WrapperRIP; }
    tga := sd_get_global_address(dag, gv, ptr_vt, sd_global_offset(dag, n), true, flags);
    offset := sd_get_node(dag, wrapper, ptr_vt, tga);
    if model == TLS_INITIAL_EXEC {
        g: Sd_Mem_Operand;   // MachinePointerInfo::getGOT
        g.flags = SD_MMO_LOAD; g.size = 8; g.align = 8;
        offset = sd_get_load(dag, ptr_vt, dag.entry, offset, sd_new_mmo(dag, g));
    }
    return sd_get_node(dag, ISD.ADD, ptr_vt, thread_pointer, offset);
}
