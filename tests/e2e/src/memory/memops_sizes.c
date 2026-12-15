#include <stdio.h>
#include <string.h>

/* llvm.memcpy / memmove / memset with constant sizes 1..200 and different alignments (inline loads/stores,
   overlapping tails, REP MOVS/STOS, libcalls), variable sizes, and struct copies. */
struct S3 { char c[3]; };
struct S7 { char c[7]; };
struct S12 { int a, b, c; };
struct S20 { int a[5]; };
struct S40 { long a[5]; };
struct S72 { long a[9]; };
struct S100 { char c[100]; };
struct S200 { long a[25]; };
struct S17 { char c[17]; } __attribute__((aligned(1)));

static unsigned sum(const void *p, int n) { const unsigned char *b = p; unsigned s = 0; for (int i = 0; i < n; i++) s = s * 31 + b[i]; return s; }

#define COPY(T) do { T a, b; memset(&a, 0, sizeof a); for (unsigned i = 0; i < sizeof a; i++) ((unsigned char *)&a)[i] = (unsigned char)(i * 7 + 3); b = a; printf("%s %u %u\n", #T, (unsigned)sizeof b, sum(&b, sizeof b)); } while (0)

int main(int argc, char **argv) {
  (void)argv;
  COPY(struct S3); COPY(struct S7); COPY(struct S12); COPY(struct S20); COPY(struct S40);
  COPY(struct S72); COPY(struct S100); COPY(struct S200); COPY(struct S17);

  char buf[256];
  for (int i = 0; i < 256; i++) buf[i] = (char)i;
  memmove(buf + 1, buf, 50);   printf("mm1 %u\n", sum(buf, 256));
  memmove(buf, buf + 3, 33);   printf("mm2 %u\n", sum(buf, 256));
  memmove(buf + 10, buf, 7);   printf("mm3 %u\n", sum(buf, 256));
  memmove(buf + 100, buf + 90, 120); printf("mm4 %u\n", sum(buf, 256));

  long al[32];
  memset(al, 0, sizeof al);           printf("ms0 %u\n", sum(al, sizeof al));
  memset(al, 0x5a, 72);               printf("ms1 %u\n", sum(al, sizeof al));
  memset((char *)al + 1, 0xa5, 13);   printf("ms2 %u\n", sum(al, sizeof al));
  memset(buf, argc + 0x40, 100);      printf("ms3 %u\n", sum(buf, 256));
  memset(buf + 3, argc, 5);           printf("ms4 %u\n", sum(buf, 256));
  int n = argc * 37;
  memset(buf, 1, n);                  printf("ms5 %u\n", sum(buf, 256));
  memcpy(buf + 128, buf, n);          printf("mc1 %u\n", sum(buf, 256));
  memmove(buf + 1, buf, n + 5);       printf("mc2 %u\n", sum(buf, 256));

  static const char msg[] = "The quick brown fox jumps over the lazy dog";
  char m[sizeof msg];
  memcpy(m, msg, sizeof msg);          printf("%s\n", m);
  char m2[11];
  memcpy(m2, "hello world", 11);       printf("%.11s\n", m2);
  static const int zeros[10];
  int z[10] = {1};
  memcpy(z, zeros, sizeof z);          printf("z %u\n", sum(z, sizeof z));
  return 0;
}
