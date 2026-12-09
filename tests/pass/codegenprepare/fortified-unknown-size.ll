; CodeGenPrepare lowers fortified library calls whose object size is unknown (-1) or equal to the size argument
; (FortifiedLibCallSimplifier with OnlyLowerUnknownSize = true); a known object size stays a __*_chk call.
; _FORTIFY_SOURCE code reaches this in llc -O2 when llvm.objectsize only folds to -1 late in the pipeline.
; @opt: -passes='require<profile-summary>,function(codegenprepare)'
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"
target triple = "x86_64-unknown-linux-gnu"

declare ptr @__memcpy_chk(ptr, ptr, i64, i64)
declare ptr @__memmove_chk(ptr, ptr, i64, i64)
declare ptr @__memset_chk(ptr, i32, i64, i64)
declare ptr @__mempcpy_chk(ptr, ptr, i64, i64)
declare ptr @__strcpy_chk(ptr, ptr, i64)
declare ptr @__stpcpy_chk(ptr, ptr, i64)
declare ptr @__strncpy_chk(ptr, ptr, i64, i64)
declare ptr @__strcat_chk(ptr, ptr, i64)
declare ptr @__strncat_chk(ptr, ptr, i64, i64)
declare i32 @__sprintf_chk(ptr, i32, i64, ptr, ...)
declare i32 @__snprintf_chk(ptr, i64, i32, i64, ptr, ...)
declare i32 @__vsprintf_chk(ptr, i32, i64, ptr, ptr)
declare i32 @__vsnprintf_chk(ptr, i64, i32, i64, ptr, ptr)
declare i64 @__strlen_chk(ptr, i64)

@fmt = private constant [6 x i8] c"%d %s\00"

define ptr @mem(ptr %d, ptr %s, i64 %n) {
  %a = call ptr @__memcpy_chk(ptr %d, ptr %s, i64 %n, i64 -1)
  %b = call ptr @__memmove_chk(ptr %a, ptr %s, i64 %n, i64 %n)
  %c = call ptr @__memset_chk(ptr %b, i32 7, i64 %n, i64 -1)
  %e = call ptr @__mempcpy_chk(ptr %c, ptr %s, i64 %n, i64 -1)
  %f = call ptr @__memcpy_chk(ptr %e, ptr %s, i64 16, i64 64)
  ret ptr %f
}

define ptr @str(ptr %d, ptr %s, i64 %n) {
  %a = call ptr @__strcpy_chk(ptr %d, ptr %s, i64 -1)
  %b = call ptr @__stpcpy_chk(ptr %a, ptr %s, i64 -1)
  %c = call ptr @__strncpy_chk(ptr %b, ptr %s, i64 %n, i64 -1)
  %e = call ptr @__strcat_chk(ptr %c, ptr %s, i64 -1)
  %f = call ptr @__strncat_chk(ptr %e, ptr %s, i64 %n, i64 -1)
  %g = call ptr @__strcpy_chk(ptr %f, ptr %s, i64 32)
  %l = call i64 @__strlen_chk(ptr %g, i64 -1)
  %h = getelementptr i8, ptr %g, i64 %l
  ret ptr %h
}

define i32 @printf_family(ptr %d, i64 %n, i32 %x, ptr %s, ptr %va) {
  %a = call i32 (ptr, i32, i64, ptr, ...) @__sprintf_chk(ptr %d, i32 0, i64 -1, ptr @fmt, i32 %x, ptr %s)
  %b = call i32 (ptr, i64, i32, i64, ptr, ...) @__snprintf_chk(ptr %d, i64 %n, i32 0, i64 -1, ptr @fmt, i32 %x, ptr %s)
  %c = call i32 @__vsprintf_chk(ptr %d, i32 0, i64 -1, ptr @fmt, ptr %va)
  %e = call i32 @__vsnprintf_chk(ptr %d, i64 %n, i32 0, i64 -1, ptr @fmt, ptr %va)
  %f = call i32 (ptr, i32, i64, ptr, ...) @__sprintf_chk(ptr %d, i32 1, i64 -1, ptr @fmt, i32 %x, ptr %s)
  %s1 = add i32 %a, %b
  %s2 = add i32 %s1, %c
  %s3 = add i32 %s2, %e
  %s4 = add i32 %s3, %f
  ret i32 %s4
}
