; @opt: -passes=argpromotion
; ArgumentPromotion raises the min-legal-vector-width of the new function and its callers to the widest promoted
; vector parameter, measured with getPrimitiveSizeInBits: 0 for a vector of pointers, so <2 x ptr> leaves "0"
; (jai used the DataLayout size, 128). Reduced from llvm-test-suite Misc-C++/stepanov_container under lto<O2>.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define <2 x ptr> @_ZSt16__introsort_loopISt15_Deque_iteratorIdRdPdElN9__gnu_cxx5__ops15_Iter_less_iterEEvT_S7_T0_T1_() #0 {
  %1 = call <2 x ptr> @_ZSt14__partial_sortISt15_Deque_iteratorIdRdPdEN9__gnu_cxx5__ops15_Iter_less_iterEEvT_S7_S7_T0_(ptr null)
  ret <2 x ptr> %1
}

define internal <2 x ptr> @_ZSt14__partial_sortISt15_Deque_iteratorIdRdPdEN9__gnu_cxx5__ops15_Iter_less_iterEEvT_S7_S7_T0_(ptr %0) {
  %2 = load <2 x ptr>, ptr %0, align 8
  ret <2 x ptr> %2
}

attributes #0 = { "min-legal-vector-width"="0" }
