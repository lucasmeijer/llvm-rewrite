// jai-xl-check refs | dagtest | dagtest2: keeps the DAG lowering entry points type-checked, and two hand-built DAGs
// (arguments/arith/i128/select/return; a varargs call + brcond) printed before and after legalization.
xl_compile_refs :: () {
    dag: Sel_Dag;
    ins: [..] Isd_Input_Arg; outs: [..] Isd_Output_Arg; vals: [..] SDValue; cli: Call_Lowering_Info;
    xl_lower_formal_arguments(*dag, dag.entry, 0, false, ins, *vals);
    xl_lower_return(*dag, dag.entry, 0, false, outs, vals);
    xl_lower_call(*dag, *cli, *vals);
    xl_can_lower_return(*dag, 0, false, outs);
    xl_get_register_type_for_calling_conv(*dag, 0, .i32);
    xl_get_num_registers_for_calling_conv(*dag, 0, .i32);
    xl_lower_global_or_external(*dag, dag.entry, false);
    xl_legalize_and_combine(*dag, null);
}
xl_dag_smoke :: () {
    st: X86_Lowering;
    x86_subtarget_init(*st, "x86_64-unknown-linux-gnu", "", "", "", 0, 0xFFFF_FFFF);
    #if SD_USE_MIR mf_reset(NONE, "f", 0);
    dag: Sel_Dag;
    sd_init(*dag);
    dag.xl = *st;
    ins: [..] Isd_Input_Arg;
    f: Isd_Arg_Flags;
    array_add(*ins, .{flags = f, vt = .i32, arg_vt = .i32});
    f.bits = ARGF_SEXT;
    array_add(*ins, .{flags = f, vt = .i8, arg_vt = .i8});
    f.bits = 0;
    array_add(*ins, .{flags = f, vt = .i64, arg_vt = .i64}); array_add(*ins, .{flags = f, vt = .i64, arg_vt = .i64});
    array_add(*ins, .{flags = f, vt = .i64, arg_vt = .i64}); array_add(*ins, .{flags = f, vt = .i64, arg_vt = .i64});
    array_add(*ins, .{flags = f, vt = .i32, arg_vt = .i32});
    vals: [..] SDValue;
    chain := xl_lower_formal_arguments(*dag, dag.entry, 0, false, ins, *vals);
    a := vals[0];
    b := sd_get_node(*dag, ISD.SIGN_EXTEND, .i32, vals[1]);
    s := sd_get_node(*dag, ISD.ADD, .i32, a, b);
    s = sd_get_node(*dag, ISD.ADD, .i32, s, vals[6]);
    c := sd_get_setcc(*dag, .i1, s, sd_get_constant(*dag, 10, .i32), ISD.SETGT);
    z := sd_get_node(*dag, ISD.ZERO_EXTEND, .i32, c);
    // i128 = (zext i64 a) * (zext b) << 3 ; compare < 0
    w := sd_get_node(*dag, ISD.SIGN_EXTEND, .i128, vals[2]);
    w = sd_get_node(*dag, ISD.MUL, .i128, w, sd_get_node(*dag, ISD.ZERO_EXTEND, .i128, vals[3]));
    w = sd_get_node(*dag, ISD.SHL, .i128, w, sd_get_constant(*dag, 3, .i8));
    w = sd_get_node(*dag, ISD.SRA, .i128, w, sd_get_node(*dag, ISD.TRUNCATE, .i8, vals[4]));
    c2 := sd_get_setcc(*dag, .i1, w, sd_get_constant(*dag, 0, .i128), ISD.SETLT);
    sel := sd_get_node(*dag, ISD.SELECT, .i32, c2, z, sd_get_node(*dag, ISD.TRUNCATE, .i32, w));
    outs: [..] Isd_Output_Arg;
    array_add(*outs, .{flags = f, vt = .i32, arg_vt = .i32});
    ret := xl_lower_return(*dag, chain, 0, false, outs, .[sel]);
    sd_set_root(*dag, ret);
    sb: String_Builder;
    sd_dump(*sb, *dag);
    print("=== before\n%", builder_to_string(*sb));
    xl_legalize_and_combine(*dag, *st);
    sd_dump(*sb, *dag);
    print("=== after\n%", builder_to_string(*sb));
}
xl_dag_smoke2 :: () {
    st: X86_Lowering;
    x86_subtarget_init(*st, "x86_64-unknown-linux-gnu", "", "", "", 0, 0xFFFF_FFFF);
    #if SD_USE_MIR mf_reset(NONE, "g", 0);
    dag: Sel_Dag;
    sd_init(*dag);
    dag.xl = *st;
    f: Isd_Arg_Flags;
    cli: Call_Lowering_Info;
    cli.chain = dag.entry;
    cli.callee = sd_get_external_symbol(*dag, "printf", .i64);
    cli.is_var_arg = true;
    fp: Isd_Arg_Flags; fp.bits = ARGF_POINTER;
    array_add(*cli.outs, .{flags = fp, vt = .i64, arg_vt = .i64, is_fixed = true});
    array_add(*cli.outs, .{flags = f, vt = .i32, arg_vt = .i32});
    array_add(*cli.outs, .{flags = f, vt = .f64, arg_vt = .f64});
    for 0..6 array_add(*cli.outs, .{flags = f, vt = .i64, arg_vt = .i64});
    array_add(*cli.out_vals, sd_get_frame_index(*dag, 0, .i64));
    array_add(*cli.out_vals, sd_get_constant(*dag, 7, .i32));
    array_add(*cli.out_vals, sd_get_undef(*dag, .f64));
    for 0..6 array_add(*cli.out_vals, sd_get_constant(*dag, cast(u64) it, .i64));
    array_add(*cli.ins, .{flags = f, vt = .i32, arg_vt = .i32});
    vals: [..] SDValue;
    chain := xl_lower_call(*dag, *cli, *vals);
    c := sd_get_setcc(*dag, .i1, vals[0], sd_get_constant(*dag, 0, .i32), ISD.SETEQ);
    br := sd_get_node(*dag, ISD.BRCOND, .Other, chain, c, sd_get_basic_block(*dag, 1));
    br2 := sd_get_node(*dag, ISD.BR, .Other, br, sd_get_basic_block(*dag, 2));
    sd_set_root(*dag, br2);
    sb: String_Builder;
    sd_dump(*sb, *dag);
    print("=== before\n%", builder_to_string(*sb));
    xl_legalize_and_combine(*dag, *st);
    sd_dump(*sb, *dag);
    print("=== after\n%", builder_to_string(*sb));
}
