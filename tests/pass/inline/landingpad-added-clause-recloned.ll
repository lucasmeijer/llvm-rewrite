; @opt: -passes=inline
; A landing pad that got the outer pad's clause appended (lo_function inlined into hi_function through an
; invoke) is cloned again when hi_function is inlined into some_function: the clone must copy both clause kinds
; (jai printed 'filter ptr null' / read past the clause-kind run). From llvm-test-suite Shootout-C++/EH/except.
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

define { ptr, i32 } @_Z11lo_functionm(i64 %0) personality ptr null {
  invoke void null(i64 0)
          to label %.unreachable unwind label %2

2:                                                ; preds = %1
  %3 = landingpad { ptr, i32 }
          catch ptr null
  ret { ptr, i32 } %3

.unreachable:                                     ; preds = %1
  unreachable
}

define { ptr, i32 } @_Z11hi_functionm() personality ptr null {
  %1 = invoke { ptr, i32 } @_Z11lo_functionm(i64 0)
          to label %common.ret1 unwind label %2

common.ret1:                                      ; preds = %2, %0
  %common.ret1.op = phi { ptr, i32 } [ zeroinitializer, %2 ], [ zeroinitializer, %0 ]
  ret { ptr, i32 } %common.ret1.op

2:                                                ; preds = %0
  %3 = landingpad { ptr, i32 }
          catch ptr null
  br label %common.ret1
}

define { ptr, i32 } @_Z13some_functionm() {
  %1 = call { ptr, i32 } @_Z11hi_functionm()
  ret { ptr, i32 } %1
}
