#include <stdio.h>
double many_doubles(double, double, double, double, double, double, double, double, double, double, float, double);
long double ld_mix(int, long double, double, long double, float, long double);
long double ld_ret(long double);
double ld_to_d(long double);
_Float16 h_add(_Float16, _Float16);
float h_widen(_Float16, int);
double callback(double (*)(double, long double), double);
long double ld_varargs(int, ...);
static double cb(double x, long double y) { return x * (double)y + 1.0; }
int main(void) {
  for (int i = -2; i <= 2; i++) {
    double x = i * 1.25;
    printf("%a\n", many_doubles(x, 1, 2, 3, 4, 5, 6, 7, 8, 9, (float)x, -x));
    printf("%.21Lg %.21Lg %a\n", ld_mix(i, x, 0.5, 1.0L / 3, 2.5f, -x), ld_ret((long double)x + 0.1L), ld_to_d(x * 1e300L));
    printf("%a %a %a\n", (double)h_add((_Float16)x, (_Float16)0.1f), (double)h_widen((_Float16)x, i), callback(cb, x));
    printf("%.21Lg\n", ld_varargs(5, x, (long double)i / 7, 2.0, -1.5L, 0.25));
  }
  return 0;
}
