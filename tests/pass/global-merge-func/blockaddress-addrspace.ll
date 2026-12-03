; The merged copy is created without a module, so it lives in address space 0 even when the original does not
; (datalayout P1; LLVM's output then re-assembles only without blockaddresses of such functions, so the address
; space and the blockaddress cases are separate functions); blockaddresses of the moved blocks follow them to the
; .Tgm copy, in a global initializer and as a thunk parameter.
; @opt: -passes=global-merge-func -global-merging-skip-no-params=false
; @opt: -passes=global-merge-func
target datalayout = "P1"

@g0 = global i32 0
@g1 = global i32 0
@g2 = global i32 0
@g3 = global i32 0
@ba0 = global ptr blockaddress(@b0, %next)

declare void @use(ptr, i32)

define void @f0(ptr %p) addrspace(1) {
entry:
  store i32 1, ptr @g0
  call addrspace(1) void @use(ptr %p, i32 10)
  %x0 = load volatile i32, ptr %p
  %y0 = add i32 %x0, %x0
  store volatile i32 %y0, ptr %p
  %x1 = load volatile i32, ptr %p
  %y1 = add i32 %x1, %x1
  store volatile i32 %y1, ptr %p
  %x2 = load volatile i32, ptr %p
  %y2 = add i32 %x2, %x2
  store volatile i32 %y2, ptr %p
  %x3 = load volatile i32, ptr %p
  %y3 = add i32 %x3, %x3
  store volatile i32 %y3, ptr %p
  %x4 = load volatile i32, ptr %p
  %y4 = add i32 %x4, %x4
  store volatile i32 %y4, ptr %p
  %x5 = load volatile i32, ptr %p
  %y5 = add i32 %x5, %x5
  store volatile i32 %y5, ptr %p
  br label %next
next:
  ret void
}

define void @f1(ptr %p) addrspace(1) {
entry:
  store i32 2, ptr @g1
  call addrspace(1) void @use(ptr %p, i32 20)
  %x0 = load volatile i32, ptr %p
  %y0 = add i32 %x0, %x0
  store volatile i32 %y0, ptr %p
  %x1 = load volatile i32, ptr %p
  %y1 = add i32 %x1, %x1
  store volatile i32 %y1, ptr %p
  %x2 = load volatile i32, ptr %p
  %y2 = add i32 %x2, %x2
  store volatile i32 %y2, ptr %p
  %x3 = load volatile i32, ptr %p
  %y3 = add i32 %x3, %x3
  store volatile i32 %y3, ptr %p
  %x4 = load volatile i32, ptr %p
  %y4 = add i32 %x4, %x4
  store volatile i32 %y4, ptr %p
  %x5 = load volatile i32, ptr %p
  %y5 = add i32 %x5, %x5
  store volatile i32 %y5, ptr %p
  br label %next
next:
  ret void
}

define void @b0(ptr %p) addrspace(0) {
entry:
  store i32 3, ptr @g2
  call addrspace(1) void @use(ptr %p, i32 30)
  %x0 = load volatile i32, ptr %p
  %y0 = add i32 %x0, %x0
  store volatile i32 %y0, ptr %p
  %x1 = load volatile i32, ptr %p
  %y1 = add i32 %x1, %x1
  store volatile i32 %y1, ptr %p
  %x2 = load volatile i32, ptr %p
  %y2 = add i32 %x2, %x2
  store volatile i32 %y2, ptr %p
  %x3 = load volatile i32, ptr %p
  %y3 = add i32 %x3, %x3
  store volatile i32 %y3, ptr %p
  %x4 = load volatile i32, ptr %p
  %y4 = add i32 %x4, %x4
  store volatile i32 %y4, ptr %p
  %x5 = load volatile i32, ptr %p
  %y5 = add i32 %x5, %x5
  store volatile i32 %y5, ptr %p
  br label %next
next:
  store ptr blockaddress(@b0, %next), ptr %p
  ret void
}

define void @b1(ptr %p) addrspace(0) {
entry:
  store i32 4, ptr @g3
  call addrspace(1) void @use(ptr %p, i32 40)
  %x0 = load volatile i32, ptr %p
  %y0 = add i32 %x0, %x0
  store volatile i32 %y0, ptr %p
  %x1 = load volatile i32, ptr %p
  %y1 = add i32 %x1, %x1
  store volatile i32 %y1, ptr %p
  %x2 = load volatile i32, ptr %p
  %y2 = add i32 %x2, %x2
  store volatile i32 %y2, ptr %p
  %x3 = load volatile i32, ptr %p
  %y3 = add i32 %x3, %x3
  store volatile i32 %y3, ptr %p
  %x4 = load volatile i32, ptr %p
  %y4 = add i32 %x4, %x4
  store volatile i32 %y4, ptr %p
  %x5 = load volatile i32, ptr %p
  %y5 = add i32 %x5, %x5
  store volatile i32 %y5, ptr %p
  br label %next
next:
  store ptr blockaddress(@b1, %next), ptr %p
  ret void
}
