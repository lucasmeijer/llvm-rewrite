#include <stdio.h>
#include <stdint.h>

/* Bit and overflow builtins on every integer width (llvm.ctlz/cttz/ctpop/bswap/bitreverse/fshl/fshr,
   [su]{add,sub,mul}.with.overflow, abs, min/max), with zero and edge inputs. */
static unsigned char  c8[]  = {0, 1, 0x80, 0x7f, 0xff, 0x5a};
static unsigned short c16[] = {0, 1, 0x8000, 0x7fff, 0xffff, 0x1234};
static unsigned       c32[] = {0, 1, 0x80000000u, 0x7fffffffu, 0xffffffffu, 0x12345678u};
static unsigned long long c64[] = {0, 1, 0x8000000000000000ull, 0x7fffffffffffffffull, ~0ull, 0x0123456789abcdefull};

int main(void) {
  for (int i = 0; i < 6; i++) {
    unsigned char a = c8[i]; unsigned short b = c16[i]; unsigned c = c32[i]; unsigned long long d = c64[i];
    printf("%d %d %d %d | ", __builtin_popcount(a), __builtin_popcount(b), __builtin_popcount(c), __builtin_popcountll(d));
    if (a) printf("%d %d ", __builtin_ctz(a), __builtin_clz(a));
    if (b) printf("%d %d ", __builtin_ctzs(b), __builtin_clzs(b));
    if (c) printf("%d %d ", __builtin_ctz(c), __builtin_clz(c));
    if (d) printf("%d %d ", __builtin_ctzll(d), __builtin_clzll(d));
    printf("| %04x %08x %016llx ", __builtin_bswap16(b), __builtin_bswap32(c), (unsigned long long)__builtin_bswap64(d));
    printf("| %02x %04x %08x %016llx ", __builtin_bitreverse8(a), __builtin_bitreverse16(b), __builtin_bitreverse32(c), (unsigned long long)__builtin_bitreverse64(d));
    printf("| %08x %08x %016llx\n", __builtin_rotateleft32(c, i * 5), __builtin_rotateright32(c, i * 7), (unsigned long long)__builtin_rotateleft64(d, i * 11));
  }
  for (int i = 0; i < 6; i++) {
    for (int j = 0; j < 6; j++) {
      signed char sa = (signed char)c8[i], sb = (signed char)c8[j], sr;
      short ha = (short)c16[i], hb = (short)c16[j], hr;
      int ia = (int)c32[i], ib = (int)c32[j], ir;
      long long la = (long long)c64[i], lb = (long long)c64[j], lr;
      unsigned char ur8; unsigned short ur16; unsigned ur32; unsigned long long ur64;
      int o = 0;
      o = o * 2 + __builtin_add_overflow(sa, sb, &sr); o = o * 2 + __builtin_sub_overflow(sa, sb, &sr); o = o * 2 + __builtin_mul_overflow(sa, sb, &sr);
      o = o * 2 + __builtin_add_overflow(ha, hb, &hr); o = o * 2 + __builtin_sub_overflow(ha, hb, &hr); o = o * 2 + __builtin_mul_overflow(ha, hb, &hr);
      o = o * 2 + __builtin_add_overflow(ia, ib, &ir); o = o * 2 + __builtin_sub_overflow(ia, ib, &ir); o = o * 2 + __builtin_mul_overflow(ia, ib, &ir);
      o = o * 2 + __builtin_add_overflow(la, lb, &lr); o = o * 2 + __builtin_sub_overflow(la, lb, &lr); o = o * 2 + __builtin_mul_overflow(la, lb, &lr);
      o = o * 2 + __builtin_add_overflow(c8[i], c8[j], &ur8); o = o * 2 + __builtin_sub_overflow(c8[i], c8[j], &ur8); o = o * 2 + __builtin_mul_overflow(c8[i], c8[j], &ur8);
      o = o * 2 + __builtin_add_overflow(c16[i], c16[j], &ur16); o = o * 2 + __builtin_sub_overflow(c16[i], c16[j], &ur16); o = o * 2 + __builtin_mul_overflow(c16[i], c16[j], &ur16);
      o = o * 2 + __builtin_add_overflow(c32[i], c32[j], &ur32); o = o * 2 + __builtin_sub_overflow(c32[i], c32[j], &ur32); o = o * 2 + __builtin_mul_overflow(c32[i], c32[j], &ur32);
      o = o * 2 + __builtin_add_overflow(c64[i], c64[j], &ur64); o = o * 2 + __builtin_sub_overflow(c64[i], c64[j], &ur64); o = o * 2 + __builtin_mul_overflow(c64[i], c64[j], &ur64);
      printf("%x %d %d %lld %u %llu\n", o, sr + hr, ir, lr, ur8 + ur16 + ur32, ur64);
    }
  }
  int vals[] = {0, 1, -1, 2147483647, -2147483647, 42};
  for (int i = 0; i < 6; i++) printf("%d %ld %lld ", __builtin_abs(vals[i]), __builtin_labs((long)vals[i] * 3), __builtin_llabs((long long)vals[i] * -5));
  printf("\n");
  return 0;
}
