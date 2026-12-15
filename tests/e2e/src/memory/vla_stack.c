#include <stdio.h>
#include <alloca.h>

/* Variable-length arrays and alloca: sizes from arguments, 16-byte aligned VLAs, VLAs inside loops (stacksave /
   stackrestore every iteration), alloca in a loop, and calls made while a VLA is live. */
static long fill(long *p, int n, int seed) { long s = 0; for (int i = 0; i < n; i++) { p[i] = (long)i * seed; s += p[i]; } return s; }

static long sum_vla(int n) {
  long v[n];
  return fill(v, n, 3);
}

static int aligned_vla(int n) {
  _Alignas(16) char buf[n];
  int ok = ((unsigned long)buf % 16) == 0;
  for (int i = 0; i < n; i++) buf[i] = (char)(i ^ 0x55);
  int s = 0;
  for (int i = 0; i < n; i++) s += buf[i];
  return ok * 100000 + s;
}

static long loop_vla(int iters) {
  long total = 0;
  for (int k = 1; k <= iters; k++) {
    int m[k * 3];
    for (int i = 0; i < k * 3; i++) m[i] = i * k;
    short d[k];
    for (int i = 0; i < k; i++) d[i] = (short)(i * 5);
    total += m[k * 3 - 1] + d[k - 1];
  }
  return total;
}

static long loop_alloca(int n) {
  long t = 0;
  for (int i = 1; i <= n; i++) {
    int *p = alloca(sizeof(int) * i);
    for (int j = 0; j < i; j++) p[j] = j + i;
    t += p[i - 1];
  }
  return t;
}

static int matrix(int r, int c) {
  int m[r][c];
  for (int i = 0; i < r; i++) for (int j = 0; j < c; j++) m[i][j] = i * c + j;
  int s = 0;
  for (int i = 0; i < r; i++) s += m[i][c - 1 - i % c];
  return s;
}

int main(void) {
  for (int n = 1; n < 40; n += 7) printf("%ld %d %ld %ld %d\n", sum_vla(n), aligned_vla(n), loop_vla(n), loop_alloca(n), matrix(n, n + 2));
  return 0;
}
