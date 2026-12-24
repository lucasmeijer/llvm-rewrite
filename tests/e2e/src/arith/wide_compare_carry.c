// Wide integer compares (all predicates on _BitInt(72) and __int128: the type legalizer's
// IntegerExpandSetCCOperands / SETCCCARRY paths, including compares against constants whose low or high half decides
// the result) and add / subtract-with-carry chains built from __builtin_*_overflow (UADDO_CARRY / USUBO_CARRY and
// the carry-merging combines).
#include <stdio.h>

typedef unsigned _BitInt(72) u72;
typedef signed _BitInt(72) s72;
typedef unsigned __int128 u128;
typedef __int128 s128;

// (the results are combined with a multiply-add chain, not an OR reduction, so SLP doesn't vectorize the compares)
#define CMPS(T, ST, NAME)                                                                     \
  __attribute__((noinline)) static unsigned NAME(T a, T b) {                                  \
    ST sa = (ST)a, sb = (ST)b;                                                                \
    unsigned r = (a == b);                                                                    \
    r = r * 3 + (a != b); r = r * 3 + (a < b); r = r * 3 + (a <= b); r = r * 3 + (a > b);     \
    r = r * 3 + (a >= b); r = r * 3 + (sa < sb); r = r * 3 + (sa <= sb); r = r * 3 + (sa > sb); \
    return r * 3 + (sa >= sb);                                                                \
  }
CMPS(u72, s72, cmp72)
CMPS(u128, s128, cmp128)

// compares against constants: one half of the constant decides some of them
__attribute__((noinline)) static unsigned kcmp128(u128 a) {
  const u128 k = (u128)1 << 64;
  unsigned r = (a < k);
  r = r * 3 + (a <= k); r = r * 3 + (a > k); r = r * 3 + (a >= k); r = r * 3 + ((s128)a < 0);
  r = r * 3 + ((s128)a > -1); r = r * 3 + (a == ~(u128)0); r = r * 3 + ((s128)a > 100); r = r * 3 + (a < 5);
  return r * 3 + (a >= 5);
}

// 64-bit add with carry in and out, the way multi-word arithmetic is written
__attribute__((noinline)) static unsigned long long addc(unsigned long long a, unsigned long long b, int cin,
                                                        int *cout) {
  unsigned long long s, t;
  int c1 = __builtin_add_overflow(a, b, &s);
  int c2 = __builtin_add_overflow(s, (unsigned long long)cin, &t);
  *cout = c1 | c2;
  return t;
}
__attribute__((noinline)) static unsigned long long subb(unsigned long long a, unsigned long long b, int bin,
                                                        int *bout) {
  unsigned long long s, t;
  int c1 = __builtin_sub_overflow(a, b, &s);
  int c2 = __builtin_sub_overflow(s, (unsigned long long)bin, &t);
  *bout = c1 | c2;
  return t;
}
// a 4-word add and subtract through those
__attribute__((noinline)) static void add4(unsigned long long *r, const unsigned long long *a,
                                           const unsigned long long *b) {
  int c = 0;
  for (int i = 0; i < 4; i++) r[i] = addc(a[i], b[i], c, &c);
}
__attribute__((noinline)) static void sub4(unsigned long long *r, const unsigned long long *a,
                                           const unsigned long long *b) {
  int c = 0;
  for (int i = 0; i < 4; i++) r[i] = subb(a[i], b[i], c, &c);
}

int main(void) {
  const unsigned long long w[] = {0, 1, 2, 0x7fffffffffffffffull, 0x8000000000000000ull, 0xffffffffffffffffull,
                                  0x0123456789abcdefull};
  const int nw = sizeof w / sizeof w[0];
  unsigned long long h = 0;
  for (int i = 0; i < nw; i++)
    for (int j = 0; j < nw; j++)
      for (int k = 0; k < nw; k++) {
        u128 a = (u128)w[i] << 64 | w[j], b = (u128)w[j] << 64 | w[k];
        u72 a72 = (u72)a, b72 = (u72)b;
        h = h * 31 + cmp72(a72, b72);
        h = h * 31 + cmp72(a72, a72);
        h = h * 31 + cmp128(a, b);
        h = h * 31 + cmp128(b, b);
        h = h * 31 + kcmp128(a);
        int c;
        h = h * 31 + addc(w[i], w[j], k & 1, &c);
        h = h * 31 + c;
        h = h * 31 + subb(w[i], w[j], k & 1, &c);
        h = h * 31 + c;
      }
  printf("compares and carries: %llx\n", h);
  unsigned long long a[4] = {~0ull, ~0ull, 5, 0}, b[4] = {1, 0, ~0ull, 7}, r[4];
  add4(r, a, b);
  printf("add4: %llx %llx %llx %llx\n", r[3], r[2], r[1], r[0]);
  sub4(r, b, a);
  printf("sub4: %llx %llx %llx %llx\n", r[3], r[2], r[1], r[0]);
  return 0;
}
