// Floating-point calling convention: more FP arguments than xmm registers, long double (memory arguments,
// st(0) returns), _Float16 in xmm, mixed int/FP argument order, FP callbacks into the driver, long double varargs.
#include <stdarg.h>

double many_doubles(double a, double b, double c, double d, double e, double f, double g, double h, double i,
                    double j, float k, double l) {
    return a - b + c * 2 - d + e * 3 - f + g * 4 - h + i * 5 - j + k * 6 - l;
}
long double ld_mix(int n, long double a, double b, long double c, float d, long double e) {
    return n * a + b - c * d + e;
}
long double ld_ret(long double a) { return a * a - 1.0L; }
double ld_to_d(long double a) { return (double)a / 3.0; }
_Float16 h_add(_Float16 a, _Float16 b) { return a + b; }
float h_widen(_Float16 a, int k) { return (float)a * k; }
double callback(double (*f)(double, long double), double x) { return f(x, 0.5L) + f(-x, 2.0L); }
long double ld_varargs(int n, ...) {
    va_list ap;
    va_start(ap, n);
    long double s = 0;
    for (int i = 0; i < n; i++) {
        if (i % 2) s += va_arg(ap, long double);
        else s -= va_arg(ap, double);
    }
    va_end(ap);
    return s;
}
