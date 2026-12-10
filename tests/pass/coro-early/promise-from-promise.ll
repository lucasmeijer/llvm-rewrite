; CoroEarly lowers llvm.coro.promise to a GEP; with From = true (promise -> frame, std::coroutine_handle::from_promise)
; the offset is negative. Every C++20 coroutine program has one.
; @opt: -passes=coro-early

declare ptr @llvm.coro.promise(ptr, i32, i1)

define ptr @to_promise(ptr %frame) {
  %p = call ptr @llvm.coro.promise(ptr %frame, i32 8, i1 false)
  ret ptr %p
}

define ptr @from_promise(ptr %promise) {
  %f = call ptr @llvm.coro.promise(ptr %promise, i32 16, i1 true)
  ret ptr %f
}
