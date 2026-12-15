#include <stdio.h>
#include <string.h>

/* Bitfields of every width and signedness (read-modify-write of storage units), unions for type punning, nested
   aggregates copied by assignment, arrays of structs indexed dynamically. */
struct BF {
  unsigned a : 1;
  signed b : 3;
  unsigned c : 7;
  int d : 13;
  unsigned long long e : 37;
  long long f : 27;
  unsigned char g : 2;
  unsigned short h : 9;
};

union U { unsigned u; int i; unsigned char b[4]; unsigned short h[2]; };
union L { unsigned long long q; unsigned u[2]; signed char c[8]; };

struct Inner { short s; char t[3]; };
struct Outer { int x; struct Inner in[3]; long long y; union U u; };

static struct Outer make(int k) {
  struct Outer o;
  memset(&o, 0, sizeof o);
  o.x = k * 3; o.y = (long long)k << 33;
  for (int i = 0; i < 3; i++) { o.in[i].s = (short)(k * 100 + i); o.in[i].t[0] = 'a' + i; o.in[i].t[1] = 'A' + k; o.in[i].t[2] = 0; }
  o.u.u = 0x01020304u * (unsigned)k;
  return o;
}

int main(void) {
  struct BF bf;
  memset(&bf, 0, sizeof bf);
  for (int i = 0; i < 20; i++) {
    bf.a += 1; bf.b -= 3; bf.c += 11; bf.d = bf.d * 3 + 7; bf.e = bf.e * 5 + 12345; bf.f -= 777777; bf.g += 3; bf.h ^= (unsigned short)(i * 37);
    printf("%u %d %u %d %llu %lld %u %u\n", bf.a, bf.b, bf.c, bf.d, (unsigned long long)bf.e, (long long)bf.f, bf.g, bf.h);
  }
  printf("sizeof %u\n", (unsigned)sizeof bf);

  union U u; u.u = 0xdeadbeefu;
  printf("%d %02x %02x %04x %04x\n", u.i, u.b[0], u.b[3], u.h[0], u.h[1]);
  u.b[1] = 0x11; u.h[1] = 0x2233;
  printf("%08x\n", u.u);
  union L l; l.q = 0x8000000180000002ull;
  printf("%u %u %d %d\n", l.u[0], l.u[1], l.c[0], l.c[7]);

  struct Outer arr[4];
  for (int k = 0; k < 4; k++) arr[k] = make(k + 1);
  struct Outer t = arr[1]; arr[1] = arr[3]; arr[3] = t;
  for (int k = 0; k < 4; k++) {
    struct Inner in = arr[k].in[k % 3];
    printf("%d %lld %08x %d %s\n", arr[k].x, arr[k].y, arr[k].u.u, in.s, in.t);
  }
  return 0;
}
