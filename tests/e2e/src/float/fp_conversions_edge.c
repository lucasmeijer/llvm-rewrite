// int <-> float/double conversions at the edges: unsigned 64-bit (sign bit set, rounding), 32-bit unsigned,
// narrow types, and float <-> double rounding.
#include <stdio.h>

static volatile unsigned long long u64s[] = {0ull, 1ull, 0x7fffffffffffffffull, 0x8000000000000000ull,
    0x8000000000000001ull, 0x8000000000000801ull, 0xfffffffffffff800ull, 0xffffffffffffffffull, 12345678901234567ull};
static volatile long long s64s[] = {0, -1, 1, -9007199254740993ll, 9007199254740993ll, -0x7fffffffffffffffll - 1};
static volatile unsigned u32s[] = {0u, 1u, 0x7fffffffu, 0x80000000u, 0x80000001u, 0xffffffffu, 16777217u};
static volatile double ds[] = {0.0, 0.5, 1.5, -1.5, 2.5, 1e9, 4294967295.0, 9.2233720368547748e18,
    9.223372036854775808e18, 1.8446744073709550e19, 1e-300, 3.999999999};

int main(void) {
    for (unsigned i = 0; i < sizeof u64s / sizeof u64s[0]; i++)
        printf("u64 %llu -> %a %a\n", u64s[i], (double)u64s[i], (double)(float)u64s[i]);
    for (unsigned i = 0; i < sizeof s64s / sizeof s64s[0]; i++)
        printf("s64 %lld -> %a %a\n", s64s[i], (double)s64s[i], (double)(float)s64s[i]);
    for (unsigned i = 0; i < sizeof u32s / sizeof u32s[0]; i++)
        printf("u32 %u -> %a %a\n", u32s[i], (double)u32s[i], (double)(float)u32s[i]);
    for (unsigned i = 0; i < sizeof ds / sizeof ds[0]; i++) {
        double d = ds[i];
        float f = (float)d;
        printf("d %a f %a", d, (double)f);
        if (d >= 0 && d < 18446744073709551616.0) printf(" u64 %llu", (unsigned long long)d);
        if (d > -9223372036854775808.0 && d < 9223372036854775808.0) printf(" s64 %lld", (long long)d);
        if (d >= 0 && d < 4294967296.0) printf(" u32 %u", (unsigned)d);
        if (d > -2147483649.0 && d < 2147483648.0) printf(" s32 %d", (int)d);
        if (d >= 0 && d < 256.0) printf(" u8 %u", (unsigned)(unsigned char)d);
        if (d > -32769.0 && d < 32768.0) printf(" s16 %d", (int)(short)d);
        if (f >= 0 && f < 18446744073709551616.0f) printf(" fu64 %llu", (unsigned long long)f);
        printf("\n");
    }
    for (int i = -3; i <= 3; i++) {
        signed char c = (signed char)(i * 40);
        unsigned char uc = (unsigned char)(i * 70);
        short s = (short)(i * 10000);
        unsigned short us = (unsigned short)(i * 20000);
        printf("narrow %a %a %a %a\n", (double)c, (double)(float)uc, (double)s, (double)(float)us);
    }
    return 0;
}
