#include <stdio.h>
typedef __int128 i128;
typedef unsigned __int128 u128;
i128 add3(i128 a, i128 b, i128 c);
u128 mul_wide(unsigned long a, unsigned long b);
i128 neg128(i128 a);
long after5(long a, long b, long c, long d, long e, i128 f, long g);
long after4(long a, long b, long c, long d, i128 e, long f);
i128 pick(int k, i128 a, i128 b, i128 c, i128 d);
i128 call_back(i128 (*f)(i128, long), i128 x);
static void p128(const char *tag, i128 v) { printf("%s %016lx%016lx\n", tag, (unsigned long)((u128)v >> 64), (unsigned long)v); }
static i128 scale(i128 v, long k) { return v * k; }
int main(void) {
  p128("add3", add3(-1, (i128)1 << 64, 7));
  p128("add3b", add3(((i128)0x7ffffffffffffff0L << 64) | 0xffffffffffffffffUL, 1, -2));
  p128("mul", (i128)mul_wide(0xffffffffffffffffUL, 0xfffffffffffffff1UL));
  p128("neg", neg128(((i128)5 << 64) | 3));
  printf("after5 %ld\n", after5(1, 2, 3, 4, 5, ((i128)9 << 64) | 8, 10));
  printf("after4 %ld\n", after4(1, 2, 3, 4, ((i128)100 << 64) | 1000, 7));
  for (int k = 0; k < 4; k++) p128("pick", pick(k, 11, (i128)22 << 70, -33, ((i128)44 << 64) | 55));
  p128("cb", call_back(scale, ((i128)1 << 80) + 5));
  return 0;
}
