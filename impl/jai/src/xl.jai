// The X86 lowering layer of the backend (DESIGN.md "Backend: X86 lowering and legalization"): TargetLowering
// queries in LLVM numbering (xl_actions.jai, xl_gen_bridge.jai). More files are loaded as their dependencies land.
#load "xl_gen_bridge.jai";
#load "xl_actions.jai";

// A test driver, not an LLVM tool (run bin/opt under the name jai-xl-check):
//   jai-xl-check actions         prints a few operation / type actions
xl_check_main :: (args: [] string) {
    tool_name = "jai-xl-check";
    st: X86_Lowering;
    x86_subtarget_init(*st, "x86_64-unknown-linux-gnu", "", "", "", 0, 0xFFFF_FFFF);
    what := ifx args.count > 1 then args[1] else "";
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
    print("usage: jai-xl-check actions\n");
    exit(1);
}

