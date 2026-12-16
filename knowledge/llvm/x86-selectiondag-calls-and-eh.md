# x86-64 SelectionDAG: calls, ABI and DWARF EH (LLVM 23.1.5)

Facts verified while porting LowerCall / LowerFormalArguments / EH for the jai backend. Sources are the files in
`/opt/llvm-project-23.1.5/llvm/lib/{CodeGen,Target/X86}`; "checked" means compared with `llc` output or a run.

## Arguments and returns

- An `i128` argument carries ISD::ArgFlags InConsecutiveRegs (X86TargetLowering::functionArgumentNeedsConsecutiveRegisters,
  X86ISelLoweringCall.cpp); CC_X86_64_C only reaches CC_X86_64_I128 through `CCIfConsecutiveRegs`, so without the
  flag the two i64 halves are assigned independently and an i128 after five GPRs gets split between R9 and the
  stack, while clang puts it entirely on the stack (checked: a C driver passing i128 as the 6th/7th argument).
- RetCC_X86_64_C returns up to four i64 in RAX, RDX, RCX, R8 (a `{i64, i64, i64}` return is not sret-demoted);
  CanLowerReturn fails only beyond that (e.g. five i64), then SelectionDAGISel adds a hidden sret argument
  (FunctionLoweringInfo::CanLowerReturn, LowerArguments, visitRet storing through DemoteRegister; LowerCallTo
  creating the slot and loading the results).
- byval arguments: memory alignment is paramstackalign, else `align`, else X86 getByValTypeAlignment =
  max(ABI align, 8) on x86-64; the caller copies with an always-inline getMemcpy (CreateCopyOfByValArgument).
- Struct coercion produces non-power-of-2 integer types (`i24` for a 3-byte struct, `i40/i48/i56`) and packed
  bitfields `i72`; they are extended EVTs: getTypeAction PromoteInteger to the round type (i24 -> i32, i72 -> i128
  -> expanded), loads/stores of a non-power-of-2 width are split by LegalizeLoadOps/StoreOps (i24 = i16 + i8 at +2).
- Non-power-of-2 vectors (`<3 x double>`) break down into scalars for register copies (getVectorTypeBreakdown:
  "we don't support non-power-of-2-sized vectors"): 3 x f64 parts.
- Argument copy elision (tryToElideArgumentCopy): a stack argument stored whole into a static alloca in the entry
  block uses the incoming fixed stack object as the alloca (the object becomes mutable and aliased); with copy
  elision such arguments are no longer "immutable", which makes MatchingStackOffset reject them for sibcalls.

## Varargs

- The register save area is only created when the function calls `llvm.va_start` (MFI hasVAStart, set by
  FunctionLoweringInfo::set): GPR stores for the unallocated argument registers and one VASTART_SAVE_XMM_REGS
  (guarded by `%al`) for the XMM ones. clang lowers `va_arg` itself (gp_offset / fp_offset / overflow_arg_area
  in IR), so VAARG nodes never appear from C.
- `va_copy` is a 24-byte memcpy (LowerVACOPY), `va_end` expands to nothing.

## Tail calls

- At -O0 the IR from clang has no `tail` markers, so llc -O0 output never contains tail calls; at -O2 every call in
  tail position with a C/fastcc callee whose arguments are in registers (or already in the caller's incoming stack
  slots, MatchingStackOffset) becomes TCRETURNdi64/ri64 -> `jmp f # TAILCALL`. A sibcall has no CALLSEQ_START/END
  and no outgoing stack stores; the ret after it is not lowered (HasTailCall).
- isInTailCallPosition treats `ret` of the call's value (through no-op casts) and `unreachable` with tailcc only.

## DWARF EH

- `.cfi_personality`/`.cfi_lsda` and the LSDA are emitted only when the function has landing pads:
  isNoOpWithoutInvoke() is true for every known personality (EHPersonalities.h), so a C++ function that only throws
  gets no personality. Encodings with the static relocation model: personality, LSDA and TType udata4 (3), call
  sites uleb128 (1).
- The call-site table covers every potentially throwing call: invokes get their landing pad, other calls (not to
  nounwind functions) get "no landing pad" gaps; consecutive invokes with the same pad and action merge.
- Landing pads start with EH_LABEL then `COPY $rdx`, `COPY $rax` (MachineBasicBlock::addLiveIn inserts each copy
  right after the labels); PHI copies for a landing-pad successor go before the invoke's call
  (findPHICopyInsertPoint).
- X86 runs CFIInstrInserter (addPreEmitPass2): a block laid out after an epilogue (e.g. a landing pad after a `ret`
  block) gets `.cfi_def_cfa_offset N` / `.cfi_def_cfa` restoring its real CFA. Without it `_Unwind_Resume` from
  the landing pad unwinds with a wrong CFA and the program aborts (checked with a throw/catch/cleanup program at
  -O0 and -O2).
