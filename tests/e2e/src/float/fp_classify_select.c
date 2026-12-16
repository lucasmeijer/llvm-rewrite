// isnan/isinf/isfinite/isnormal/signbit/fpclassify, copysign, fabs, every comparison operator on NaN, +-0 and
// infinities, and FP selects (ternaries) built from those comparisons.
#include <math.h>
#include <stdio.h>

static volatile double vals[] = {0.0, -0.0, 1.0, -2.5, 1e-310, -1e-310, 1e308, INFINITY, -INFINITY, NAN};
static volatile float fvals[] = {0.0f, -0.0f, 1.0f, -2.5f, 1e-40f, 3e38f, INFINITY, -INFINITY, NAN};

static double pick(double a, double b) { return a < b ? a : b; }
static double pick2(double a, double b) { return a >= b ? a * 2.0 : b - 1.0; }
static float pickf(float a, float b) { return a != b ? a : -b; }

int main(void) {
    int n = sizeof vals / sizeof vals[0];
    for (int i = 0; i < n; i++) {
        double x = vals[i];
        printf("%d: nan %d inf %d fin %d norm %d sign %d class %d fabs %g cs %g %g\n", i, isnan(x) != 0, isinf(x) != 0,
               isfinite(x) != 0, isnormal(x) != 0, signbit(x) != 0, fpclassify(x), fabs(x), copysign(3.0, x),
               copysign(x, -1.0));
        for (int j = 0; j < n; j++) {
            double y = vals[j];
            printf(" %d%d%d%d%d%d", x < y, x <= y, x > y, x >= y, x == y, x != y);
            printf("%d", isunordered(x, y) != 0);
            printf("[%g %g]", pick(x, y), pick2(x, y));
        }
        printf("\n");
    }
    int m = sizeof fvals / sizeof fvals[0];
    for (int i = 0; i < m; i++) {
        float x = fvals[i];
        printf("f%d: nan %d inf %d fin %d norm %d sign %d fabs %g cs %g", i, isnan(x) != 0, isinf(x) != 0,
               isfinite(x) != 0, isnormal(x) != 0, signbit(x) != 0, (double)fabsf(x), (double)copysignf(2.0f, x));
        for (int j = 0; j < m; j++) printf(" %d%d%g", x < fvals[j], x == fvals[j], (double)pickf(x, fvals[j]));
        printf("\n");
    }
    return 0;
}
