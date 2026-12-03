; A profiled optnone function (entry count): loops with a variable bound get explicitly unknown branch weights,
; constant bounds fitted weights; the tile ops sit inside an existing loop; a tilezero feeds a tile store.
; @opt: -passes=x86-lower-amx-intrinsics -mtriple=x86_64 -enable-x86-scalar-amx=true --codegen-opt-level=2
; @opt: -passes=x86-lower-amx-intrinsics -mtriple=x86_64 -enable-x86-scalar-amx=true

define void @f(i16 %row, i16 %col, ptr %p, ptr %q, i64 %stride, i32 %n) noinline optnone !prof !0 {
entry:
  br label %loop
loop:
  %i = phi i32 [ 0, %entry ], [ %i1, %loop ]
  %t = call x86_amx @llvm.x86.tileloadd64.internal(i16 %row, i16 %col, ptr %p, i64 %stride)
  %v = bitcast x86_amx %t to <256 x i32>
  %t2 = bitcast <256 x i32> %v to x86_amx
  call void @llvm.x86.tilestored64.internal(i16 8, i16 32, ptr %q, i64 64, x86_amx %t2)
  %z = call x86_amx @llvm.x86.tilezero.internal(i16 4, i16 16)
  %zv = bitcast x86_amx %z to <256 x i32>
  store <256 x i32> %zv, ptr %q
  %i1 = add i32 %i, 1
  %c = icmp slt i32 %i1, %n
  br i1 %c, label %loop, label %exit
exit:
  ret void
}

declare x86_amx @llvm.x86.tileloadd64.internal(i16, i16, ptr, i64)
declare void @llvm.x86.tilestored64.internal(i16, i16, ptr, i64, x86_amx)
declare x86_amx @llvm.x86.tilezero.internal(i16, i16)

!0 = !{!"function_entry_count", i64 100}
