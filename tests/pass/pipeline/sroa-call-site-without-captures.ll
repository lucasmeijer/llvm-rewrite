; SROA: the call site has no `captures` attribute (CaptureInfo::all(), other and ret components) and the callee's
; parameter has captures(ret: address, provenance): the intersection keeps the ret components, which still capture
; full provenance through the return value, so the allocas escape and the loads stay.
; @opt: -passes=sroa
define i32 @f() {
entry:
  %A = alloca i32, align 4
  %call = call ptr @passthrough(ptr noundef %A)
  store i32 1, ptr %call, align 4
  %v = load i32, ptr %A, align 4
  ret i32 %v
}

define internal noundef ptr @passthrough(ptr readnone returned captures(ret: address, provenance) %P) {
  ret ptr %P
}
