; LoopRotate clones the header's instructions into the preheader and remaps them with RF_IgnoreMissingLocals: a call
; operand `metadata i32 %x` (a LocalAsMetadata wrapped in MetadataAsValue) whose value is a header phi becomes
; `metadata i32 <incoming value>`; a constant or an unmapped local stays.
; @opt: -passes='loop(loop-rotate)'

declare void @llvm.foo.md(metadata, metadata)
declare void @use(i32)

define void @f(i32 %n, i32 %k) {
entry:
  br label %header
header:
  %i = phi i32 [ 0, %entry ], [ %inc, %body ]
  %j = phi i32 [ %k, %entry ], [ %i, %body ]
  call void @llvm.foo.md(metadata i32 %i, metadata i32 %n)
  call void @llvm.foo.md(metadata i32 %j, metadata !{})
  %c = icmp slt i32 %i, %n
  br i1 %c, label %body, label %exit
body:
  call void @use(i32 %i)
  %inc = add nsw i32 %i, 1
  br label %header
exit:
  ret void
}
