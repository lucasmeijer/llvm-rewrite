; @opt: -passes=inline
; Inlining through an invoke a callee with more than 16 landing pads: HandleInlinedLandingPad keeps them in a
; SmallPtrSet<LandingPadInst *, 16>, which iterates in pointer-hash order above 16 entries, but each pad only gets
; the outer pad's clauses appended, independently of the others, so the order doesn't matter (jai failed loudly).
; From llvm-test-suite 7zip and UnitTests/Vectorizer/early-exit under default<O2> (scripts/fuzz/testsuite.py).
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@tid = external constant ptr
declare void @may_throw(i32)
declare i32 @__gxx_personality_v0(...)

define internal void @callee() personality ptr @__gxx_personality_v0 {
entry:
  br label %b0
b0:
  invoke void @may_throw(i32 0)
          to label %b1 unwind label %lp0
b1:
  invoke void @may_throw(i32 1)
          to label %b2 unwind label %lp1
b2:
  invoke void @may_throw(i32 2)
          to label %b3 unwind label %lp2
b3:
  invoke void @may_throw(i32 3)
          to label %b4 unwind label %lp3
b4:
  invoke void @may_throw(i32 4)
          to label %b5 unwind label %lp4
b5:
  invoke void @may_throw(i32 5)
          to label %b6 unwind label %lp5
b6:
  invoke void @may_throw(i32 6)
          to label %b7 unwind label %lp6
b7:
  invoke void @may_throw(i32 7)
          to label %b8 unwind label %lp7
b8:
  invoke void @may_throw(i32 8)
          to label %b9 unwind label %lp8
b9:
  invoke void @may_throw(i32 9)
          to label %b10 unwind label %lp9
b10:
  invoke void @may_throw(i32 10)
          to label %b11 unwind label %lp10
b11:
  invoke void @may_throw(i32 11)
          to label %b12 unwind label %lp11
b12:
  invoke void @may_throw(i32 12)
          to label %b13 unwind label %lp12
b13:
  invoke void @may_throw(i32 13)
          to label %b14 unwind label %lp13
b14:
  invoke void @may_throw(i32 14)
          to label %b15 unwind label %lp14
b15:
  invoke void @may_throw(i32 15)
          to label %b16 unwind label %lp15
b16:
  invoke void @may_throw(i32 16)
          to label %b17 unwind label %lp16
b17:
  invoke void @may_throw(i32 17)
          to label %b18 unwind label %lp17
b18:
  ret void
lp0:
  %l0 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 100)
  resume { ptr, i32 } %l0
lp1:
  %l1 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 101)
  resume { ptr, i32 } %l1
lp2:
  %l2 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 102)
  resume { ptr, i32 } %l2
lp3:
  %l3 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 103)
  resume { ptr, i32 } %l3
lp4:
  %l4 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 104)
  resume { ptr, i32 } %l4
lp5:
  %l5 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 105)
  resume { ptr, i32 } %l5
lp6:
  %l6 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 106)
  resume { ptr, i32 } %l6
lp7:
  %l7 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 107)
  resume { ptr, i32 } %l7
lp8:
  %l8 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 108)
  resume { ptr, i32 } %l8
lp9:
  %l9 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 109)
  resume { ptr, i32 } %l9
lp10:
  %l10 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 110)
  resume { ptr, i32 } %l10
lp11:
  %l11 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 111)
  resume { ptr, i32 } %l11
lp12:
  %l12 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 112)
  resume { ptr, i32 } %l12
lp13:
  %l13 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 113)
  resume { ptr, i32 } %l13
lp14:
  %l14 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 114)
  resume { ptr, i32 } %l14
lp15:
  %l15 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 115)
  resume { ptr, i32 } %l15
lp16:
  %l16 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 116)
  resume { ptr, i32 } %l16
lp17:
  %l17 = landingpad { ptr, i32 }
          cleanup
  call void @may_throw(i32 117)
  resume { ptr, i32 } %l17
}

define i32 @caller() personality ptr @__gxx_personality_v0 {
entry:
  invoke void @callee()
          to label %ok unwind label %lpad
ok:
  ret i32 0
lpad:
  %e = landingpad { ptr, i32 }
          catch ptr @tid
  ret i32 1
}
