// The X86Subtarget queries that the generated CheckPatternPredicate (cgt_x86_isel.jai) needs and that have no
// st_* / X86FLD_* equivalent yet (lib/Target/X86/X86Subtarget.h, X86Subtarget.cpp).

x86pp_hasCLFLUSH :: (c: *X86_Pattern_Pred_Ctx) -> bool { return st_hasSSE2(c.st) || st_is64Bit(c.st); }
x86pp_hasMFence :: (c: *X86_Pattern_Pred_Ctx) -> bool { return st_hasSSE2(c.st) || st_is64Bit(c.st); }
x86pp_hasPrefetchW :: (c: *X86_Pattern_Pred_Ctx) -> bool { return xs_has(c.st, X86FLD_HasPRFCHW); }
x86pp_isTarget64BitLP64 :: (c: *X86_Pattern_Pred_Ctx) -> bool { return st_is64Bit(c.st) && !xs_has(c.st, X86F_IsX32); }
x86pp_preferLegacySetCC :: (c: *X86_Pattern_Pred_Ctx) -> bool { return xs_has(c.st, X86FLD_PreferLegacySetCC); }
x86pp_slowIncDec :: (c: *X86_Pattern_Pred_Ctx) -> bool { return xs_has(c.st, X86FLD_SlowIncDec); }
x86pp_slowIndirectCall :: (c: *X86_Pattern_Pred_Ctx) -> bool { return xs_has(c.st, X86FLD_SlowIndirectCall); }
x86pp_slowTwoMemOps :: (c: *X86_Pattern_Pred_Ctx) -> bool { return xs_has(c.st, X86FLD_SlowTwoMemOps); }
// useRetpolineIndirectCalls() || useLVIControlFlowIntegrity()
x86pp_useIndirectThunkCalls :: (c: *X86_Pattern_Pred_Ctx) -> bool {
    return xs_has(c.st, X86FLD_UseRetpolineIndirectCalls) || xs_has(c.st, X86FLD_UseLVIControlFlowIntegrity);
}
x86pp_isTargetUEFI64 :: (c: *X86_Pattern_Pred_Ctx) -> bool { return st_is64Bit(c.st) && begins_with(st_os(c.st), "uefi"); }
x86pp_isTargetWin32 :: (c: *X86_Pattern_Pred_Ctx) -> bool { return !st_is64Bit(c.st) && st_isOSWindows(c.st); }
// X86Subtarget::isLegalToCallImmediateAddr
x86pp_isLegalToCallImmediateAddr :: (c: *X86_Pattern_Pred_Ctx) -> bool {
    if st_is64Bit(c.st) || x86pp_isTargetWin32(c) || c.position_independent return false;
    return st_isTargetELF(c.st) || c.reloc_static;
}
// X86Subtarget::isCallingConvWin64
x86pp_isCallingConvWin64 :: (c: *X86_Pattern_Pred_Ctx, cc: u32) -> bool {
    if cc == {
      case CallingConv.C; #through;
      case CallingConv.Fast; #through;
      case CallingConv.Tail;
        return st_isTargetWin64(c.st) || x86pp_isTargetUEFI64(c);
      case CallingConv.Swift; #through;
      case CallingConv.SwiftTail; #through;
      case CallingConv.X86_FastCall; #through;
      case CallingConv.X86_StdCall; #through;
      case CallingConv.X86_ThisCall; #through;
      case CallingConv.X86_VectorCall; #through;
      case CallingConv.Intel_OCL_BI;
        return st_isTargetWin64(c.st);
      case CallingConv.Win64;
        return true;
    }
    return false;
}
