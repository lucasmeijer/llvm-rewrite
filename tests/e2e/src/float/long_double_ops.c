// x86_fp80 (long double): arithmetic, comparisons, conversions to and from every integer width, mixed with
// float/double, passed to and returned from functions and printed through varargs, plus libm long double calls.
#include <math.h>
#include <stdio.h>

static long double scale(long double x, int k, double d) { return x * k + d; }
static long double pick(long double a, long double b) { return a > b ? a : b; }
static long double sum(int n, const long double *v) { long double s = 0; for (int i = 0; i < n; i++) s += v[i]; return s; }

static volatile long double vals[] = {0.0L, -0.0L, 1.0L, -1.5L, 3.141592653589793238L, 1e20L, -9.2233720368547758e18L,
    1.8446744073709551615e19L, 0.333333333333333333333L, 1e-4000L};

int main(void) {
    int n = sizeof vals / sizeof vals[0];
    long double v[10];
    for (int i = 0; i < n; i++) v[i] = vals[i];
    printf("sum %.21Lg\n", sum(n, v));
    for (int i = 0; i < n; i++) {
        long double x = vals[i];
        printf("%d: %.21Lg %.21Lg %.21Lg %.21Lg\n", i, x * 3, x / 7, x - 0.1L, scale(x, -3, 0.25));
        printf("   d %.17g f %.9g", (double)x, (double)(float)x);
        if (x > -9.3e18L && x < 9.3e18L && x != vals[6]) printf(" s64 %lld", (long long)x);
        if (x >= 0 && x < 1.8e19L) printf(" u64 %llu", (unsigned long long)x);
        if (x > -2147483649.0L && x < 2147483648.0L) printf(" s32 %d u8 %u", (int)x, (unsigned)(unsigned char)(int)x);
        if (x >= 0 && x < 4294967296.0L) printf(" u32 %u", (unsigned)x);
        printf(" fabs %.21Lg floor %.21Lg sqrt %.21Lg\n", fabsl(x), floorl(x), x >= 0 ? sqrtl(x) : -1.0L);
        for (int j = 0; j < n; j++) printf("%d%d%d ", x < vals[j], x == vals[j], pick(x, vals[j]) == x);
        printf("\n");
    }
    unsigned long long us[] = {0ull, 1ull, 0x8000000000000000ull, 0xffffffffffffffffull};
    for (int i = 0; i < 4; i++) printf("u64->ld %.21Lg\n", (long double)us[i]);
    long long ss[] = {0, -1, -0x7fffffffffffffffll - 1, 123456789012345ll};
    for (int i = 0; i < 4; i++) printf("s64->ld %.21Lg\n", (long double)ss[i]);
    for (int i = -2; i <= 2; i++) printf("i->ld %.21Lg %.21Lg\n", (long double)(short)(i * 1000), (long double)(unsigned)(i * 7));
    printf("ldexp %.21Lg pow %.21Lg\n", ldexpl(1.25L, 40), powl(2.0L, 0.5L));
    return 0;
}
