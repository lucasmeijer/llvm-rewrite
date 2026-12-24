// The X86 lowering layer of the backend (DESIGN.md "X86 lowering and legalization"): calling conventions
// (xl_cc.jai), TargetLowering queries in LLVM numbering (xl_actions.jai, xl_gen_bridge.jai), argument/return/call
// lowering (xl_lower.jai), LowerOperation (xl_lower_ops.jai), the legalizers (xl_legalize_types.jai,
// xl_legalize_dag.jai) and the DAGCombiner skeleton (xl_combine.jai).
#load "xl_gen_bridge.jai";
#load "xl_cc.jai";
#load "xl_actions.jai";
#load "xl_lower.jai";
#load "xl_lower_ops.jai";
#load "xl_lower_fp.jai";
#load "xl_custom_inserter.jai";
#load "xl_tls.jai";
#load "xl_vector.jai";
#load "xl_vector_i8i16.jai";
#load "xl_vecreduce.jai";
#load "xl_sjlj.jai";
#load "xl_legalize_types.jai";
#load "xl_legalize_vec_types.jai";
#load "xl_legalize_dag.jai";
#load "xl_lower_mem.jai";
#load "xl_lower_bits.jai";
#load "xl_lower_truncate.jai";
#load "xl_combine.jai";
#load "xl_combine_div.jai";
#load "xl_combine_store.jai";
#load "xl_shuffle_combine.jai";
#load "xl_demanded_elts.jai";
#load "xl_demanded_bits.jai";
#load "xl_visit_shifts.jai";
#load "xl_visit_select.jai";
#load "xl_visit_ext.jai";
#load "xl_lower_uint_to_fp.jai";
#load "xl_lower_bt.jai";
#load "xl_simplify_setcc.jai";
#load "xl_visit_add.jai";
#load "xl_visit_misc.jai";
#load "xl_promote_ops.jai";
#load "xl_visit_build_vector.jai";
#load "xl_visit_vector_shuffle.jai";
#load "xl_visit_store.jai";
#load "xl_combine_x86_store.jai";
#load "xl_visit_bitcast.jai";
#load "xl_visit_int_fp.jai";
#load "xl_visit_concat_vectors.jai";
#load "xl_combine_x86_cmp.jai";
#load "sd_poison.jai";
#load "xl_visit_freeze.jai";
#load "xl_visit_bits.jai";
#load "xl_visit_sat.jai";
#load "xl_visit_rotate.jai";
#load "xl_visit_funnel.jai";
#load "xl_visit_fp_integral.jai";
#load "xl_visit_carry.jai";
#load "xl_visit_lifetime.jai";
#load "xl_visit_token_factor.jai";
#load "xl_combine_x86_carry.jai";
#load "xl_combine_x86_extract.jai";
#load "xl_shuffle_insert.jai";
#load "xl_visit_subvector.jai";
#load "xl_visit_and.jai";
#load "xl_visit_logic.jai";
#load "xl_demanded_multi.jai";
#load "xl_combine_x86.jai";
#load "xl_check_dag.jai";

// A test driver, not an LLVM tool (run bin/opt under the name jai-xl-check):
//   jai-xl-check cc <types...>   prints CC_X86 locations for formal arguments of the given types
//                                 (i8s = signext i8, i8z = zeroext i8, ptr, i32, i64, i128, float, double, ...)
//   jai-xl-check ret <types...>  prints RetCC_X86 locations
//   jai-xl-check actions         prints a few operation / type actions
//   jai-xl-check dagtest|dagtest2  hand-built DAGs before / after legalization (xl_check_dag.jai)
xl_check_main :: (args: [] string) {
    tool_name = "jai-xl-check";
    st: X86_Lowering;
    x86_subtarget_init(*st, "x86_64-unknown-linux-gnu", "", "", "", 0, 0xFFFF_FFFF);
    what := ifx args.count > 1 then args[1] else "";
    if what == "cc" || what == "ret" {
        locs: [..] CC_Val_Assign;
        s: Cc_State;
        cc_state_init(*s, CallingConv.C, false, *st, *locs);
        ins: [..] Isd_Input_Arg;
        outs: [..] Isd_Output_Arg;
        for a: args {
            if it_index < 2 continue;
            f: Isd_Arg_Flags;
            vt: MVT;
            parts := 1;
            if a == {
                case "i1"; vt = .i1; case "i8"; vt = .i8; case "i8s"; vt = .i8; f.bits |= ARGF_SEXT;
                case "i8z"; vt = .i8; f.bits |= ARGF_ZEXT; case "i16"; vt = .i16; case "i32"; vt = .i32;
                case "i64"; vt = .i64; case "ptr"; vt = .i64; f.bits |= ARGF_POINTER;
                case "i128"; vt = .i64; parts = 2;
                case "float"; vt = .f32; case "double"; vt = .f64; case "fp128"; vt = .f128; case "x86_fp80"; vt = .f80;
                case "v4i32"; vt = .v4i32;
                case; print("unknown type %\n", a); exit(1);
            }
            for p: 0..parts - 1 {
                g := f;
                if parts > 1 { g.bits |= ARGF_IN_CONSECUTIVE_REGS; if p == parts - 1 g.bits |= ARGF_IN_CONSECUTIVE_REGS_LAST; }
                array_add(*ins, .{flags = g, vt = vt, arg_vt = vt, orig_arg_index = cast(u32) (it_index - 2)});
                array_add(*outs, .{flags = g, vt = vt, arg_vt = vt, orig_arg_index = cast(u32) (it_index - 2)});
            }
        }
        if what == "cc" cc_analyze_formal_arguments(*s, ins, .CC_X86);
        else cc_analyze_return(*s, outs, .RetCC_X86);
        for locs {
            print("#% % -> ", it.val_no, mvt_name(it.val_vt));
            if it.kind == .REG print("%", x86_reg_name(it.reg));
            else print("stack+%", it.offset);
            print(" as % (%)\n", mvt_name(it.loc_vt), it.loc_info);
        }
        print("stack size %\n", cc_get_stack_size(*s));
        return;
    }
    if what == "refs" { xl_compile_refs(); return; }
    if what == "dagtest" { xl_dag_smoke(); return; }
    if what == "dagtest2" { xl_dag_smoke2(); return; }
    if what == "actions" {
        OPS :: string.["ADD", "SDIV", "SDIVREM", "SETCC", "BRCOND", "BR_CC", "SELECT", "GlobalAddress", "SHL", "CTPOP", "MUL", "UMUL_LOHI", "MULHU", "SHL_PARTS", "UADDO", "UADDO_CARRY", "ConstantFP", "SIGN_EXTEND_INREG", "MERGE_VALUES"];
        OPC :: u32.[ISD.ADD, ISD.SDIV, ISD.SDIVREM, ISD.SETCC, ISD.BRCOND, ISD.BR_CC, ISD.SELECT, ISD.GlobalAddress, ISD.SHL, ISD.CTPOP, ISD.MUL, ISD.UMUL_LOHI, ISD.MULHU, ISD.SHL_PARTS, ISD.UADDO, ISD.UADDO_CARRY, ISD.ConstantFP, ISD.SIGN_EXTEND_INREG, ISD.MERGE_VALUES];
        VTS :: MVT.[.Other, .i1, .i8, .i16, .i32, .i64, .i128, .f32, .f64, .f80];
        for v: VTS {
            if v == .Other continue;
            print("% type-action % -> % regs % x %\n", mvt_name(v), xl_type_action_mvt(*st, v), mvt_name(xl_type_to_transform_to_mvt(*st, v)), xl_num_registers(*st, v), mvt_name(xl_register_type(*st, v)));
        }
        for o: OPC {
            print("%:", OPS[it_index]);
            for v: VTS print(" %=%", mvt_name(v), xl_operation_action(*st, o, v));
            print("\n");
        }
        return;
    }
    print("usage: jai-xl-check cc|ret <types...> | actions\n");
    exit(1);
}

