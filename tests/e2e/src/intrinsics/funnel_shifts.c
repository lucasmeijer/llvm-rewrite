/* llvm.fshl / llvm.fshr on i8, i16, i32, i64 with variable and constant amounts (including amounts >= the width). */
#include <stdio.h>
static unsigned char f8(unsigned char a, unsigned char b, unsigned char c) { return __builtin_elementwise_fshl(a, b, c); }
static unsigned char r8(unsigned char a, unsigned char b, unsigned char c) { return __builtin_elementwise_fshr(a, b, c); }
static unsigned short f16(unsigned short a, unsigned short b, unsigned short c) { return __builtin_elementwise_fshl(a, b, c); }
static unsigned short r16(unsigned short a, unsigned short b, unsigned short c) { return __builtin_elementwise_fshr(a, b, c); }
static unsigned f32(unsigned a, unsigned b, unsigned c) { return __builtin_elementwise_fshl(a, b, c); }
static unsigned long long r64(unsigned long long a, unsigned long long b, unsigned long long c) { return __builtin_elementwise_fshr(a, b, c); }
int main(void) {
  for (int i = 0; i < 70; i += 3)
    printf("%02x %02x %04x %04x %08x %016llx %02x %04x\n", f8(0xa5, 0x3c, i), r8(0xa5, 0x3c, i), f16(0x1234, 0xfedc, i), r16(0x1234, 0xfedc, i),
           f32(0x12345678, 0x9abcdef0, i), r64(0x0123456789abcdefull, 0xfedcba9876543210ull, i), f8(0x81, 0x7e, 3), r16(0x8001, 0x7ffe, 5));
  return 0;
}
