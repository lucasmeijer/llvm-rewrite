; AtomicExpand's libcalls on x86-64: unaligned atomics become the generic __atomic_* calls with entry-block allocas
; and lifetime markers, oversized ones the sized or generic calls; an RMW without a libcall becomes a cmpxchg loop
; around __atomic_compare_exchange. The functions are llvm/test/CodeGen/X86/atomic-unaligned.ll and atomic-oversize.ll
; (llvmorg-23.1.5), which are CodeGen tests and so not imported.
; @opt: -mtriple=x86_64-linux-gnu '-passes=require<libcall-lowering-info>,atomic-expand'

; Quick test to ensure that atomics which are not naturally-aligned
; emit unsized libcalls, and aren't emitted as native instructions or
; sized libcalls.
define void @test_i32(ptr %a) nounwind {
  %t0 = load atomic i32, ptr %a seq_cst, align 2
  store atomic i32 1, ptr %a seq_cst, align 2
  %t1 = atomicrmw xchg ptr %a, i32 1 seq_cst, align 2
  %t3 = atomicrmw add ptr %a, i32 2 seq_cst, align 2
  %t2 = cmpxchg ptr %a, i32 0, i32 1 seq_cst seq_cst, align 2
  ret void
}

define void @test_i128(ptr %a) nounwind {
  %t0 = load atomic i128, ptr %a seq_cst, align 8
  store atomic i128 1, ptr %a seq_cst, align 8
  %t1 = atomicrmw xchg ptr %a, i128 1 seq_cst, align 8
  %t2 = atomicrmw add ptr %a, i128 2 seq_cst, align 8
  %t3 = cmpxchg ptr %a, i128 0, i128 1 seq_cst seq_cst, align 8
  ret void
}

; Atomics larger than 128-bit are unsupported, and emit libcalls.
define void @test(ptr %a) nounwind {
  %1 = load atomic i256, ptr %a seq_cst, align 32
  store atomic i256 %1, ptr %a seq_cst, align 32
  ret void
}
