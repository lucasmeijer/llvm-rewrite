#include <stdarg.h>
/* integer and pointer varargs: the register save area (gp_offset), then the overflow area */
long vsum_l(int n, ...) { va_list ap; va_start(ap, n); long s = 0; for (int i = 0; i < n; i++) s = s * 3 + va_arg(ap, long); va_end(ap); return s; }
long vmix(const char *fmt, ...) {
  va_list ap; va_start(ap, fmt); long s = 0;
  for (const char *p = fmt; *p; p++) {
    if (*p == 'i') s = s * 5 + va_arg(ap, int);
    else if (*p == 'u') s = s * 5 + va_arg(ap, unsigned);
    else if (*p == 'l') s = s * 5 + va_arg(ap, long);
    else if (*p == 'p') s = s * 5 + *va_arg(ap, int *);
    else if (*p == 's') { const char *q = va_arg(ap, const char *); while (*q) s = s * 5 + *q++; }
  }
  va_end(ap); return s;
}
/* va_copy walks the same arguments twice */
long vtwice(int n, ...) {
  va_list ap, aq; va_start(ap, n); va_copy(aq, ap);
  long a = 0, b = 0;
  for (int i = 0; i < n; i++) a += va_arg(ap, long);
  for (int i = 0; i < n; i++) b = b * 2 + va_arg(aq, long);
  va_end(aq); va_end(ap); return a * 1000 + b;
}
/* a va_list passed down to a helper */
static long vinner(int n, va_list ap) { long s = 0; for (int i = 0; i < n; i++) s ^= va_arg(ap, long) << i; return s; }
long vforward(int n, ...) { va_list ap; va_start(ap, n); long r = vinner(n, ap); va_end(ap); return r; }
/* our code as a varargs caller (al = 0, stack arguments) */
long call_driver(long (*f)(int, ...)) { return f(3, 1L, 2L, 3L) + f(9, 1L, 2L, 3L, 4L, 5L, 6L, 7L, 8L, 9L); }
