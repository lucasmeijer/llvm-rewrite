#include <stdio.h>
#include <string.h>
/* Over-aligned locals (stack realignment) with and without VLAs (base pointer), calls, and callee-saved use. */
static int check(void *p, unsigned long a) { return ((unsigned long)p % a) == 0; }
__attribute__((noinline)) static int f32(int k) {
  _Alignas(32) char buf[40];
  int x = k;
  for (unsigned i = 0; i < sizeof buf; i++) buf[i] = (char)k;
  return check(buf, 32) * 1000 + buf[39] + x;
}
__attribute__((noinline)) static int f64v(int n) {
  _Alignas(64) int a[3];
  int v[n];
  for (int i = 0; i < n; i++) v[i] = i;
  a[0] = n; a[1] = v[n - 1]; a[2] = check(a, 64);
  int w[n * 2];
  w[n * 2 - 1] = 7;
  return a[0] * 100 + a[1] * 10 + a[2] + w[n * 2 - 1] * 1000 + check(v, 4) * 10000;
}
__attribute__((noinline)) static long many(long a, long b, long c, long d, long e, long f, long g, long h) {
  _Alignas(128) long t[4] = {a + e, b + f, c + g, d + h};
  return t[0] * t[1] + t[2] * t[3] + check(t, 128);
}
int main(void) {
  long s = 0;
  for (int i = 1; i < 10; i++) s += f32(i) + f64v(i) + many(i, 2, 3, 4, 5, 6, 7, i * 3);
  printf("%ld\n", s);
  return 0;
}
