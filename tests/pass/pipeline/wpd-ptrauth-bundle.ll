; WholeProgramDevirt devirtualizes calls with a ptrauth bundle: CallBase::removeOperandBundle creates a new call
; (CallInst::Create(CB, Bundles): the name, uniqued while the old call still has it; tail kind, calling convention,
; fast-math flags, attributes and the debug location, but no other metadata), RAUWs and erases the old call at the
; end of the pass. Variant of WholeProgramDevirt/devirt-single-impl-check-ptrauth.ll with a named result, metadata
; and an invoke.
; @opt: -passes=wholeprogramdevirt -whole-program-visibility
; @opt: -passes='lto<O2>' -whole-program-visibility
target datalayout = "e-p:64:64"
target triple = "x86_64-unknown-linux-gnu"

@vt1 = constant [1 x ptr] [ptr @vf], !type !0
@vt2 = constant [1 x ptr] [ptr @vf], !type !0

define i32 @vf(ptr %this) {
  ret i32 7
}

define i32 @call(ptr %obj) personality ptr @pers {
  %vtable = load ptr, ptr %obj
  %pair = call {ptr, i1} @llvm.type.checked.load(ptr %vtable, i32 0, metadata !"typeid")
  %fptr = extractvalue {ptr, i1} %pair, 0
  %p = extractvalue {ptr, i1} %pair, 1
  br i1 %p, label %cont, label %trap

cont:
  %r = tail call fastcc i32 %fptr(ptr nonnull %obj) [ "ptrauth"(i32 5, i64 120), "deopt"(i32 1) ], !prof !1, !annotation !2
  %r2 = invoke i32 %fptr(ptr %obj) [ "ptrauth"(i32 5, i64 121) ] to label %ok unwind label %lp
ok:
  %s = add i32 %r, %r2
  ret i32 %s

lp:
  %l = landingpad { ptr, i32 } cleanup
  ret i32 0

trap:
  call void @llvm.trap()
  unreachable
}

declare i32 @pers(...)
declare {ptr, i1} @llvm.type.checked.load(ptr, i32, metadata)
declare void @llvm.trap()

!0 = !{i32 0, !"typeid"}
!1 = !{!"VP", i32 0, i64 10, i64 123, i64 10}
!2 = !{!"note"}
