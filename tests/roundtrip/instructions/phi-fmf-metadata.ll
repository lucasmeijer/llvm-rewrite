; LLParser drops the fast-math flags of a phi that has a metadata attachment: parsePHI returns InstExtraComma,
; and the kw_phi case returns that before calling setFastMathFlags (LLParser.cpp, parseInstruction).
; clang -ffast-math -g emits exactly this (`phi nsz arcp half ..., !dbg !N`); found by scripts/fuzz cvec.
define half @f(i1 %c, half %a, half %b) {
entry:
  br i1 %c, label %t, label %e

t:
  br label %m

e:
  br label %m

m:
  %p = phi nsz arcp half [ %a, %t ], [ %b, %e ], !foo !0
  %q = phi nnan half [ %a, %t ], [ %b, %e ]
  %r = phi fast <2 x float> [ zeroinitializer, %t ], [ splat (float 1.0), %e ], !foo !0
  %s = fadd half %p, %q
  ret half %s
}

!0 = !{}
