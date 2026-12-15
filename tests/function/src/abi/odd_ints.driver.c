#include <stdio.h>
struct c3 { char a, b, c; };
struct c5 { char v[5]; };
struct s6 { short a, b, c; };
struct c7 { char v[7]; };
int sum_c3(struct c3 s); int sum_c5(struct c5 s); int sum_s6(struct s6 s); int sum_c7(struct c7 s);
struct c3 mk_c3(int x); struct s6 mk_s6(int x); struct c7 mk_c7(int x);
int pass_c3(int (*f)(struct c3), int x);
long bf_read(void); void bf_write(long x);
static int dc3(struct c3 s) { return s.a * 100 + s.b * 10 + s.c; }
int main(void) {
  struct c3 a = {1, -2, 3}; struct c5 b = {{1, 2, -3, 4, 5}}; struct s6 c = {300, -400, 500}; struct c7 d = {{1, 2, 3, 4, 5, 6, -7}};
  printf("%d %d %d %d\n", sum_c3(a), sum_c5(b), sum_s6(c), sum_c7(d));
  struct c3 x = mk_c3(10); struct s6 y = mk_s6(-1234); struct c7 z = mk_c7(60);
  printf("%d %d %d | %d %d %d | %d %d\n", x.a, x.b, x.c, y.a, y.b, y.c, z.v[0], z.v[6]);
  printf("%d %d\n", pass_c3(dc3, 4), pass_c3(sum_c3, -5));
  printf("%ld\n", bf_read());
  bf_write(-12345);
  printf("%ld\n", bf_read());
  bf_write(1L << 28);
  printf("%ld\n", bf_read());
  return 0;
}
