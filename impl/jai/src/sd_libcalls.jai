// SelectionDAGBuilder::visitCall's lowering of well-known libc/libm calls to DAG nodes.
// Ported from llvm/lib/CodeGen/SelectionDAG/SelectionDAGBuilder.cpp (the LibFunc switch in visitCall,
// visitUnaryFloatCall, visitBinaryFloatCall, the size-0 case of visitMemCmpBCmpCall) and
// llvm/include/llvm/Analysis/TargetLibraryInfo.h (hasOptimizedCodeGen).
// Called first in sdb_visit_call for direct calls that are not intrinsics. Not ported: the rest of
// visitMemCmpBCmpCall (X86 has no EmitTargetCodeForMemcmp; the 2/4/8/16/32-byte zero-equality load form is
// not done here, ExpandMemCmp in llc's IR pipeline covers most of it), visitMemCCpyCall/visitMemPCpyCall,
// and the string calls (strcpy/stpcpy/strcmp/strlen/strnlen/strstr/memchr: X86SelectionDAGInfo implements none
// of their EmitTargetCodeFor* hooks, so LLVM lowers them as calls too).

// visitUnaryFloatCall / visitBinaryFloatCall: verify the call doesn't modify errno and isn't strictfp
sdb_lib_float_call :: (b: *Sd_Builder, i: Value_Id, opc: u32, nargs: s64) -> bool {
    if !call_only_reads_memory(i) || call_is_strict_fp(i) return false;
    sdb_intrinsic_fp(b, i, opc, nargs);   // (one node with the call's fast-math flags)
    return true;
}

// the LibFunc part of visitCall: true when the call was lowered
sdb_lower_lib_call :: (b: *Sd_Builder, i: Value_Id) -> bool {
    f := call_called_function(i);
    if f == NONE || vkind(f) != .FUNCTION return false;
    // !I.isNoBuiltin() && !F->hasLocalLinkage() && F->hasName() && LibInfo->getLibFunc(*F, Func) &&
    // LibInfo->hasOptimizedCodeGen(Func)
    if call_is_no_builtin(i) || gv_has_local_linkage(f) return false;
    name := vname(f);
    if name.count == 0 return false;
    ok, lf := tli_lookup_name(name);
    if !ok || !tli_valid_proto_for(glob(f).value_type, lf) return false;
    if !tli_func_has(tli_for(value_function(i)), lf) return false;
    if lf == {
      case .bcmp; #through; case .memcmp;
        // memcmp/bcmp of 0 bytes is 0 (the rest of visitMemCmpBCmpCall: see the file header)
        size := sdb_get_value(b, call_arg(i, 2));
        if sd_vopc(*b.dag, size) == ISD.Constant && b.dag.n_aux[size.node] == 0 {
            sdb_cur_loc(b);
            vts: [..] MVT; vts.allocator = temp;
            sd_compute_value_vts(vtype(i), *vts);
            sdb_set_value(b, i, sd_get_constant(*b.dag, 0, vts[0]));
            return true;
        }
      case .copysign; #through; case .copysignf; #through; case .copysignl;
        // We already checked this call's prototype; verify it doesn't modify errno.
        if call_only_reads_memory(i) {
            lhs := sdb_get_value(b, call_arg(i, 0));
            rhs := sdb_get_value(b, call_arg(i, 1));
            sdb_cur_loc(b);
            sdb_set_value(b, i, sd_get_node(*b.dag, ISD.FCOPYSIGN, sd_vt(*b.dag, lhs), lhs, rhs));
            return true;
        }
      case .sin; #through; case .sinf; #through; case .sinl;     return sdb_lib_float_call(b, i, ISD.FSIN, 1);
      case .cos; #through; case .cosf; #through; case .cosl;     return sdb_lib_float_call(b, i, ISD.FCOS, 1);
      case .tan; #through; case .tanf; #through; case .tanl;     return sdb_lib_float_call(b, i, ISD.FTAN, 1);
      case .asin; #through; case .asinf; #through; case .asinl;  return sdb_lib_float_call(b, i, ISD.FASIN, 1);
      case .acos; #through; case .acosf; #through; case .acosl;  return sdb_lib_float_call(b, i, ISD.FACOS, 1);
      case .atan; #through; case .atanf; #through; case .atanl;  return sdb_lib_float_call(b, i, ISD.FATAN, 1);
      case .atan2; #through; case .atan2f; #through; case .atan2l; return sdb_lib_float_call(b, i, ISD.FATAN2, 2);
      case .sinh; #through; case .sinhf; #through; case .sinhl;  return sdb_lib_float_call(b, i, ISD.FSINH, 1);
      case .cosh; #through; case .coshf; #through; case .coshl;  return sdb_lib_float_call(b, i, ISD.FCOSH, 1);
      case .tanh; #through; case .tanhf; #through; case .tanhl;  return sdb_lib_float_call(b, i, ISD.FTANH, 1);
      case .sqrt; #through; case .sqrtf; #through; case .sqrtl; #through;
      case .sqrt_finite; #through; case .sqrtf_finite; #through; case .sqrtl_finite;
        return sdb_lib_float_call(b, i, ISD.FSQRT, 1);
      case .log2; #through; case .log2f; #through; case .log2l;  return sdb_lib_float_call(b, i, ISD.FLOG2, 1);
      case .exp2; #through; case .exp2f; #through; case .exp2l;  return sdb_lib_float_call(b, i, ISD.FEXP2, 1);
      case .exp10; #through; case .exp10f; #through; case .exp10l; return sdb_lib_float_call(b, i, ISD.FEXP10, 1);
      case .ldexp; #through; case .ldexpf; #through; case .ldexpl; return sdb_lib_float_call(b, i, ISD.FLDEXP, 2);
    }
    return false;
}
