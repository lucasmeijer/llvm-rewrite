; StackProtector: checks before noreturn calls that may throw, from
; llvm/test/CodeGen/X86/stack-protector-no-return.ll (llvmorg-23.1.5).
; @opt: -mtriple=x86_64-unknown-linux-gnu '-passes=require<libcall-lowering-info>,stack-protector'

; Function Attrs: sspreq
define void @_Z7catchesv() #0 personality ptr null {
entry:
  %call = invoke i64 null(i32 0, ptr null, i64 0)
          to label %invoke.cont unwind label %lpad1

invoke.cont:                                      ; preds = %entry
  invoke void null(i32 0) #1
          to label %invoke.cont2 unwind label %lpad1

invoke.cont2:                                     ; preds = %invoke.cont
  unreachable

lpad1:                                            ; preds = %invoke.cont, %entry
  %0 = landingpad { ptr, i32 }
          cleanup
  ret void
}

; uselistorder directives
uselistorder ptr null, { 5, 4, 3, 2, 1, 0 }

attributes #0 = { sspreq }
attributes #1 = { noreturn }
