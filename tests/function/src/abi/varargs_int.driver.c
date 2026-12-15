#include <stdio.h>
#include <stdarg.h>
long vsum_l(int n, ...);
long vmix(const char *fmt, ...);
long vtwice(int n, ...);
long vforward(int n, ...);
long call_driver(long (*f)(int, ...));
static long dsum(int n, ...) { va_list ap; va_start(ap, n); long s = 0; for (int i = 0; i < n; i++) s = s * 7 + va_arg(ap, long); va_end(ap); return s; }
int main(void) {
  int k = 42;
  printf("%ld\n", vsum_l(0));
  printf("%ld\n", vsum_l(3, 1L, 2L, 3L));
  printf("%ld\n", vsum_l(5, 1L, -2L, 3L, -4L, 5L));
  printf("%ld\n", vsum_l(12, 1L, 2L, 3L, 4L, 5L, 6L, 7L, 8L, 9L, 10L, 11L, 12L));
  printf("%ld\n", vmix("iulps", -3, 4000000000u, -5L, &k, "abc"));
  printf("%ld\n", vmix("iiiiiiiiii", 1, 2, 3, 4, 5, 6, 7, 8, 9, 10));
  printf("%ld\n", vtwice(4, 1L, 2L, 3L, 4L));
  printf("%ld\n", vtwice(8, 1L, 2L, 3L, 4L, 5L, 6L, 7L, 8L));
  printf("%ld\n", vforward(7, 1L, 2L, 3L, 4L, 5L, 6L, 7L));
  printf("%ld\n", call_driver(dsum));
  return 0;
}
