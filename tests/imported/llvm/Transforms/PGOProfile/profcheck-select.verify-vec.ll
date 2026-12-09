; @origin: llvm/test/Transforms/PGOProfile/profcheck-select.ll (split-file part verify-vec.ll) (llvmorg-23.1.5)
; @opt: -passes=prof-verify
define <2 x i32> @vec(<2 x i1> %c, <2 x i32> %v1, <2 x i32> %v2) !prof !{!"function_entry_count", i32 10} {
  %r = select <2 x i1> %c, <2 x i32> %v1, <2 x i32> %v2
  ret <2 x i32> %r
}
