#include <stdio.h>
/* __builtin_return_address / __builtin_frame_address (depth 0 and 1) and __builtin_prefetch. */
__attribute__((noinline)) static void *ret0(void) { return __builtin_return_address(0); }
__attribute__((noinline)) static void *frame0(void) { return __builtin_frame_address(0); }
__attribute__((noinline)) static void *frame1(void) { return __builtin_frame_address(1); }
__attribute__((noinline)) static int inner(void **fp) { *fp = __builtin_frame_address(0); return 1; }
__attribute__((noinline)) static long callee(void) {
  void *f0 = frame0();
  void *mine = __builtin_frame_address(0);
  void *f1 = frame1();
  void *r = ret0();
  /* frame0's frame lies below ours; frame1 (frame0's caller = us) is our frame. */
  return (f0 < mine) * 1 + (f1 == mine) * 2 + (r != 0) * 4;
}
int main(void) {
  int a[64];
  for (int i = 0; i < 64; i++) { __builtin_prefetch(&a[i + 8 < 64 ? i + 8 : i], 0, 3); __builtin_prefetch(&a[i], 1, 1); a[i] = i * i; }
  long s = 0;
  for (int i = 0; i < 64; i++) s += a[i];
  void *fp;
  inner(&fp);
  printf("%ld %ld %d\n", s, callee(), fp < (void *)&s);
  return 0;
}
