; CodeGenPrepare's optimizePhiType: a web of phis fed by loads / extractelements / bitcasts and used by stores / bitcasts
; changes to the bitcast's type. The functions are llvm/test/CodeGen/X86/convertphitype.ll (llvmorg-23.1.5).
; @opt: -passes='require<profile-summary>,function(codegenprepare)' -cgp-optimize-phi-types=true

target datalayout = "e-m:e-p:32:32-f64:32:64-f80:32-n8:16:32-S128"
target triple = "i386-unknown-linux-gnu"

define float @convphi1(ptr%s, ptr%d, i32 %n) {
entry:
  %cmp15 = icmp sgt i32 %n, 0
  br i1 %cmp15, label %then, label %else

then:
  %ls = load i32, ptr %s, align 4
  br label %end

else:
  %ld = load i32, ptr %d, align 4
  br label %end

end:
  %phi = phi i32 [ %ls, %then ], [ %ld, %else ]
  %b = bitcast i32 %phi to float
  ret float %b
}
