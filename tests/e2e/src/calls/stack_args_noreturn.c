// Calls with stack-passed arguments (PUSH sequences at -O2, x86-cf-opt) in a block that ends in a noreturn
// call: the stack pointer must be restored after every call (gcc-torture 991216-2 shape).
#include <stdio.h>
#include <stdlib.h>

__attribute__((noinline)) void show(int n, long a, long b, long c, long d, long e, long f, long g, long h) {
    long v[8] = {a, b, c, d, e, f, g, h};
    unsigned long s = 0;
    for (int i = 0; i < n && i < 8; i++) s = s * 31u + (unsigned long) v[i];
    printf("%d %lu\n", n, s);
}

volatile long seed = 0x123456789ABCDEFL;

int main(void) {
    long k = seed;
    show(6, 1, 2, 3, 4, 5, 6, 0, 0);
    show(7, 1, 2, 3, 4, 5, 6, k, 0);
    show(8, 1, 2, 3, 4, 5, 6, 7, k);
    show(8, k, k, k, k, k, k, k, k);
    long local = seed + 42;
    show(8, local, 2, 3, 4, 5, 6, local + 1, local + 2);
    fflush(stdout);
    exit(0);
}
