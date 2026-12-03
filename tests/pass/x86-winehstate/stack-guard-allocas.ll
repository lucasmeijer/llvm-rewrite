; _except_handler4 (the security cookie and the EH guard node), dynamic allocas and stackrestore (SavedESP is
; refreshed after them), a musttail call before a return (the unlink goes in front of it), two returns, nested
; C++ try/catch with a cleanup inside a catch, and a module that already declares _setjmp3 and __security_cookie.
; @opt: -passes=x86-winehstate -mtriple=i686-pc-windows-msvc
; @opt: -passes=x86-winehstate -mtriple=x86_64-pc-windows-msvc
; @opt: -passes=debugify,x86-winehstate -mtriple=i686-pc-windows-msvc

@__security_cookie = external global i32
@str = private constant [3 x i8] c"hi\00"

declare i32 @_setjmp3(ptr, i32, ...)
declare void @may_throw(i32)
declare void @nothrow(i32) nounwind
declare i32 @readnone(i32) memory(none) nounwind
declare i32 @_except_handler4(...)
declare i32 @__CxxFrameHandler3(...)
declare ptr @llvm.stacksave.p0()
declare void @llvm.stackrestore.p0(ptr)
declare i32 @filt()

define i32 @seh4(i32 %n) personality ptr @_except_handler4 {
entry:
  %fixed = alloca i32
  %dyn = alloca i8, i32 %n
  %sp = call ptr @llvm.stacksave.p0()
  call void @nothrow(i32 0)
  %r = call i32 @readnone(i32 1)
  invoke void @may_throw(i32 1) to label %cont unwind label %cs
cont:
  call void @llvm.stackrestore.p0(ptr %sp)
  %c = icmp eq i32 %n, 0
  br i1 %c, label %ret1, label %ret2
ret1:
  call void @nothrow(i32 2)
  ret i32 %r
ret2:
  %t = musttail call i32 @seh4(i32 %r)
  ret i32 %t
cs:
  %sw = catchswitch within none [label %catch] unwind to caller
catch:
  %p = catchpad within %sw [ptr @filt]
  catchret from %p to label %after
after:
  call void @may_throw(i32 3)
  ret i32 0
}

define void @cxx(i32 %n) personality ptr @__CxxFrameHandler3 {
entry:
  invoke void @may_throw(i32 1) to label %done unwind label %cs1
done:
  call void @may_throw(i32 9)
  ret void
cs1:
  %sw1 = catchswitch within none [label %catch1] unwind to caller
catch1:
  %p1 = catchpad within %sw1 [ptr null, i32 64, ptr null]
  invoke void @may_throw(i32 2) [ "funclet"(token %p1) ] to label %c1ok unwind label %cs2
c1ok:
  catchret from %p1 to label %done
cs2:
  %sw2 = catchswitch within %p1 [label %catch2] unwind to caller
catch2:
  %p2 = catchpad within %sw2 [ptr null, i32 64, ptr null]
  invoke void @may_throw(i32 3) [ "funclet"(token %p2) ] to label %c2ok unwind label %cl
c2ok:
  catchret from %p2 to label %c1ok
cl:
  %cp = cleanuppad within %p2 []
  call void @nothrow(i32 4) [ "funclet"(token %cp) ]
  cleanupret from %cp unwind to caller
}
