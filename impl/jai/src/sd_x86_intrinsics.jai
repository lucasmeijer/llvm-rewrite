// X86 target intrinsics on SSE vectors: the INTR_TYPE_1OP / INTR_TYPE_2OP / VSHIFT entries of
// llvm/lib/Target/X86/X86IntrinsicsInfo.h for SSE/SSE2, lowered as X86TargetLowering::LowerINTRINSIC_WO_CHAIN does
// (the target node is built directly instead of going through an INTRINSIC_WO_CHAIN node: same DAG after
// legalization). Other x86 intrinsics fail loudly.

Sd_X86_Intrin_Kind :: enum u8 { OP1; OP2; VSHIFT; }
SD_X86_INTRINSICS :: struct { name: string; kind: Sd_X86_Intrin_Kind; opc: u32; }.[
    .{ "llvm.x86.sse.max.ps", .OP2, ISD.PSEUDO_FMAX }, .{ "llvm.x86.sse.min.ps", .OP2, ISD.PSEUDO_FMIN },
    .{ "llvm.x86.sse2.max.pd", .OP2, ISD.PSEUDO_FMAX }, .{ "llvm.x86.sse2.min.pd", .OP2, ISD.PSEUDO_FMIN },
    .{ "llvm.x86.sse.movmsk.ps", .OP1, X86ISD.MOVMSK }, .{ "llvm.x86.sse2.movmsk.pd", .OP1, X86ISD.MOVMSK },
    .{ "llvm.x86.sse2.pmovmskb.128", .OP1, X86ISD.MOVMSK },
    .{ "llvm.x86.sse.rcp.ps", .OP1, X86ISD.FRCP }, .{ "llvm.x86.sse.rsqrt.ps", .OP1, X86ISD.FRSQRT },
    .{ "llvm.x86.sse2.packssdw.128", .OP2, X86ISD.PACKSS }, .{ "llvm.x86.sse2.packsswb.128", .OP2, X86ISD.PACKSS },
    .{ "llvm.x86.sse2.packuswb.128", .OP2, X86ISD.PACKUS },
    .{ "llvm.x86.sse2.pavg.b", .OP2, ISD.AVGCEILU }, .{ "llvm.x86.sse2.pavg.w", .OP2, ISD.AVGCEILU },
    .{ "llvm.x86.sse2.pmadd.wd", .OP2, X86ISD.VPMADDWD },
    .{ "llvm.x86.sse2.pmulh.w", .OP2, ISD.MULHS }, .{ "llvm.x86.sse2.pmulhu.w", .OP2, ISD.MULHU },
    .{ "llvm.x86.sse2.psad.bw", .OP2, X86ISD.PSADBW },
    .{ "llvm.x86.sse2.psll.d", .OP2, X86ISD.VSHL }, .{ "llvm.x86.sse2.psll.q", .OP2, X86ISD.VSHL },
    .{ "llvm.x86.sse2.psll.w", .OP2, X86ISD.VSHL },
    .{ "llvm.x86.sse2.psra.d", .OP2, X86ISD.VSRA }, .{ "llvm.x86.sse2.psra.w", .OP2, X86ISD.VSRA },
    .{ "llvm.x86.sse2.psrl.d", .OP2, X86ISD.VSRL }, .{ "llvm.x86.sse2.psrl.q", .OP2, X86ISD.VSRL },
    .{ "llvm.x86.sse2.psrl.w", .OP2, X86ISD.VSRL },
    .{ "llvm.x86.sse2.pslli.d", .VSHIFT, X86ISD.VSHLI }, .{ "llvm.x86.sse2.pslli.q", .VSHIFT, X86ISD.VSHLI },
    .{ "llvm.x86.sse2.pslli.w", .VSHIFT, X86ISD.VSHLI },
    .{ "llvm.x86.sse2.psrai.d", .VSHIFT, X86ISD.VSRAI }, .{ "llvm.x86.sse2.psrai.w", .VSHIFT, X86ISD.VSRAI },
    .{ "llvm.x86.sse2.psrli.d", .VSHIFT, X86ISD.VSRLI }, .{ "llvm.x86.sse2.psrli.q", .VSHIFT, X86ISD.VSRLI },
    .{ "llvm.x86.sse2.psrli.w", .VSHIFT, X86ISD.VSRLI },
];

// returns false when the intrinsic is not one of the table's
sdb_visit_x86_intrinsic :: (b: *Sd_Builder, i: Value_Id) -> bool {
    name := vname(called_function(i));
    if !begins_with(name, "llvm.x86.") return false;
    for e: SD_X86_INTRINSICS {
        if e.name != name continue;
        dag := *b.dag;
        vt := sd_value_type(vtype(i));
        a := sdb_get_value(b, call_arg(i, 0));
        if e.kind == {
          case .OP1;
            sdb_cur_loc(b);
            sdb_set_value(b, i, sd_get_node(dag, e.opc, vt, a));
          case .OP2;
            c := sdb_get_value(b, call_arg(i, 1));
            sdb_cur_loc(b);
            sdb_set_value(b, i, sd_get_node(dag, e.opc, vt, a, c));
          case .VSHIFT;
            amt := sdb_get_value(b, call_arg(i, 1));
            sdb_cur_loc(b);
            if sd_is_constant(dag, amt) {
                // getTargetVShiftByConstNode: amount 0 is the source, out-of-range logical shifts give 0,
                // arithmetic ones shift by bits-1
                c := dag.n_aux[amt.node];
                bits := cast(u64) mvt_size_in_bits(mvt_vector_element_type(vt));
                r: SDValue;
                if c == 0 r = a;
                else if c >= bits && e.opc != X86ISD.VSRAI r = sd_get_constant(dag, 0, vt);
                else r = sd_get_node(dag, e.opc, vt, a, xl_imm8(dag, ifx c >= bits then bits - 1 else c));
                sdb_set_value(b, i, r);
            } else {
                // getTargetVShiftNode: the amount in the low 64 bits of an XMM register
                vopc: u32 = ifx e.opc == X86ISD.VSHLI then cast(u32) X86ISD.VSHL else ifx e.opc == X86ISD.VSRLI then cast(u32) X86ISD.VSRL else X86ISD.VSRA;
                sv := sd_get_node(dag, X86ISD.VZEXT_MOVL, .v4i32, sd_get_node(dag, ISD.SCALAR_TO_VECTOR, .v4i32, sd_get_zext_or_trunc(dag, amt, .i32)));
                sdb_set_value(b, i, sd_get_node(dag, vopc, vt, a, xl_bitcast(dag, vt, sv)));
            }
        }
        return true;
    }
    return false;
}
