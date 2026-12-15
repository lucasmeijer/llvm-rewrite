/* our code calling clang-compiled functions with structs by value (byval copies), and receiving them */
struct big { long a, b, c; int d; };
struct mid { int v[5]; };
struct pair { long x, y; };
long take_big(struct big s);
long take_mid(int k, struct mid m, long z);
long take_pair(struct pair p, struct pair q);
long take_many(long a, long b, long c, long d, long e, long f, struct pair p, struct big g);
long call_big(long x) { struct big s = {x, x + 1, x + 2, 3}; long r = take_big(s); s.a = 100; return r + take_big(s); }
long call_mid(int x) { struct mid m; for (int i = 0; i < 5; i++) m.v[i] = x * i; return take_mid(2, m, 9) + take_mid(4, m, -1); }
long call_pair(long x) { struct pair p = {x, -x}, q = {7, 8}; return take_pair(p, q) * 10 + take_pair(q, p); }
long call_many(long x) { struct pair p = {x, 2}; struct big g = {1, 2, 3, 4}; return take_many(1, 2, 3, 4, 5, 6, p, g); }
/* byval parameters received by our code */
long recv_big(struct big s) { s.b += 1; return s.a * 1000 + s.b * 100 + s.c * 10 + s.d; }
long recv_after_regs(long a, long b, long c, long d, long e, long f, struct pair p, struct big g) {
  return a + b + c + d + e + f + p.x * 3 + p.y * 5 + g.a * 7 + g.d * 11;
}
