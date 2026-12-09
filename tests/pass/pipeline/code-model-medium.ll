; -code-model: BasicTTIImpl::shouldBuildRelLookupTables is false for the medium and large code models, so the
; switch table SimplifyCFG builds stays absolute in a PIC module (rel-lookup-table-converter at the end of the
; pipeline); the small and kernel models convert it.
; @opt: -passes='default<O2>' -relocation-model=pic -code-model=medium
; @opt: -passes='default<O2>' -relocation-model=pic -code-model=large
; @opt: -passes='default<O2>' -relocation-model=pic -code-model=small
; @opt: -passes='default<O2>' -relocation-model=pic -code-model=kernel
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

@.str0 = private unnamed_addr constant [4 x i8] c"zer\00"
@.str1 = private unnamed_addr constant [4 x i8] c"one\00"
@.str2 = private unnamed_addr constant [4 x i8] c"two\00"
@.str3 = private unnamed_addr constant [6 x i8] c"three\00"
@.str4 = private unnamed_addr constant [5 x i8] c"four\00"

define ptr @name(i32 %x) {
entry:
  switch i32 %x, label %def [
    i32 0, label %b0
    i32 1, label %b1
    i32 2, label %b2
    i32 3, label %b3
    i32 4, label %b4
  ]
b0: br label %ret
b1: br label %ret
b2: br label %ret
b3: br label %ret
b4: br label %ret
def: br label %ret
ret:
  %r = phi ptr [ @.str0, %b0 ], [ @.str1, %b1 ], [ @.str2, %b2 ], [ @.str3, %b3 ], [ @.str4, %b4 ], [ null, %def ]
  ret ptr %r
}
