// Loops the -O2 vectorizer turns into SSE2 vector FP code: conversions without a native vector instruction
// (unsigned <-> float, 64-bit <-> double), libm calls on vectors (floor, sqrt, fabs, copysign), fmuladd,
// FP compares feeding selects.
#include <math.h>
#include <stdio.h>

#define N 64
static unsigned u32[N];
static unsigned long long u64[N];
static long long s64[N];
static float f[N], g[N];
static double d[N], e[N];

int main(void) {
    for (int i = 0; i < N; i++) {
        u32[i] = (unsigned)i * 0x9e3779b9u;
        u64[i] = (unsigned long long)i * 0x9e3779b97f4a7c15ull;
        s64[i] = (long long)(i - 32) * 1234567890123ll;
        d[i] = (i - 31.5) * 1.37;
        f[i] = (float)(i - 20) * 0.61f;
    }
    for (int i = 0; i < N; i++) f[i] += (float)u32[i];
    for (int i = 0; i < N; i++) e[i] = (double)u64[i] + (double)s64[i];
    for (int i = 0; i < N; i++) s64[i] = (long long)d[i] * 3;
    for (int i = 0; i < N; i++) u32[i] = (unsigned)(fabs(d[i]) * 1000.0);
    for (int i = 0; i < N; i++) g[i] = floorf(f[i] * 0.001f) + sqrtf(fabsf(f[i]));
    for (int i = 0; i < N; i++) d[i] = copysign(floor(d[i] * 2.5), -d[i]) + d[i] * e[i] * 1e-20;
    for (int i = 0; i < N; i++) e[i] = d[i] > 1.0 ? d[i] : (d[i] < -3.0 ? -d[i] : 0.5);
    double sd = 0, se = 0, sf = 0;
    unsigned long long su = 0;
    long long ss = 0;
    for (int i = 0; i < N; i++) { sd += d[i]; se += e[i]; sf += g[i]; su += u32[i]; ss += s64[i]; }
    printf("%.17g %.17g %.9g %llu %lld\n", sd, se, sf, su, ss);
    for (int i = 0; i < N; i += 7) printf("%d %a %a %a %u %lld\n", i, d[i], e[i], (double)g[i], u32[i], s64[i]);
    return 0;
}
