; An alloca in addrspace(6), whose index width is 128 bits: with the debug records debugify adds, SROA migrates them
; through Value::getPointerOffsetFrom (stripAndAccumulateConstantOffsets with a 128-bit APInt offset). Index widths
; above 64 bits failed loudly there; found with `debugify,lto<O2>` on
; ArgumentPromotion/load-alignment-value-overflows-addrspace-size.ll (the module below, without its CHECK lines).
; @opt: -passes='debugify,argpromotion,sroa'
; @opt: -passes='debugify,lto<O2>'
target datalayout = "e-p:64:64-p5:32:32-p6:128:128:128:128"

; Maximum alignment value of the load in a 64-bit address space
; exceeds the bitwidth of the definition address space.
define void @entry0() {
bb:
  call void @call_load_maxalign_alloca_16()
  ret void
}

define internal void @call_load_maxalign_alloca_16() {
bb:
  %alloca = alloca [13 x i16], align 16, addrspace(5)
  %addrspacecast = addrspacecast ptr addrspace(5) %alloca to ptr
  call void @load_maxalign0(ptr %addrspacecast)
  ret void
}

define internal void @load_maxalign0(ptr %arg) {
bb:
  br label %bb1

bb1:                                              ; preds = %bb
  %load = load i32, ptr %arg, align 4294967296
  ret void
}

; Make sure the early exit alignment check isn't hiding the offset
; overflow.
define void @entry1() {
bb:
  call void @call_load_maxalign_alloca_maxalign()
  ret void
}

define internal void @call_load_maxalign_alloca_maxalign() {
bb:
  %alloca = alloca [13 x i16], align 4294967296, addrspace(5)
  %addrspacecast = addrspacecast ptr addrspace(5) %alloca to ptr
  call void @load_maxalign1(ptr %addrspacecast)
  ret void
}

define internal void @load_maxalign1(ptr %arg) {
bb:
  br label %bb1

bb1:                                              ; preds = %bb
  %load = load i32, ptr %arg, align 4294967296
  ret void
}

; Alignment value exceeds pointer size, more than 1 past the end
define void @entry2() {
bb:
  call void @call_load_maxalign_alloca_ptr128()
  ret void
}

define internal void @call_load_maxalign_alloca_ptr128() {
bb:
  %alloca = alloca [13 x i16], align 4294967296, addrspace(6)
  %addrspacecast = addrspacecast ptr addrspace(6) %alloca to ptr
  call void @load_maxalign2(ptr %addrspacecast)
  ret void
}

define internal void @load_maxalign2(ptr %arg) {
bb:
  br label %bb1

bb1:                                              ; preds = %bb
  %load = load i32, ptr %arg, align 4294967296
  ret void
}
