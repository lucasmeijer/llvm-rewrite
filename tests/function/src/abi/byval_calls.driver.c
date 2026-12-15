#include <stdio.h>
struct big { long a, b, c; int d; };
struct mid { int v[5]; };
struct pair { long x, y; };
long take_big(struct big s) { long r = s.a * 3 + s.b * 5 + s.c * 7 + s.d; s.a = -1; return r; }
long take_mid(int k, struct mid m, long z) { return m.v[k] * 10 + z; }
long take_pair(struct pair p, struct pair q) { return p.x * 2 + p.y + q.x * q.y; }
long take_many(long a, long b, long c, long d, long e, long f, struct pair p, struct big g) {
  return a + b + c + d + e + f + p.x * 100 + p.y * 1000 + g.a + g.b * 10 + g.c * 100 + g.d * 1000;
}
long call_big(long x); long call_mid(int x); long call_pair(long x); long call_many(long x);
long recv_big(struct big s);
long recv_after_regs(long a, long b, long c, long d, long e, long f, struct pair p, struct big g);
int main(void) {
  printf("%ld %ld\n", call_big(5), call_big(-7));
  printf("%ld %ld\n", call_mid(3), call_mid(-2));
  printf("%ld %ld\n", call_pair(4), call_pair(-9));
  printf("%ld\n", call_many(6));
  struct big s = {1, 2, 3, 4};
  printf("%ld %ld\n", recv_big(s), s.b);
  struct pair p = {10, 20};
  printf("%ld\n", recv_after_regs(1, 2, 3, 4, 5, 6, p, s));
  return 0;
}
