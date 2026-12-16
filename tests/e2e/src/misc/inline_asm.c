#include <stdio.h>
/* GCC inline asm at -O0: optimization barriers ("+r", "memory" clobbers, "g"/"imr" inputs, "=m" outputs) and small
   AT&T instruction templates with register, immediate and memory operands. */
static int opaque(int x) { __asm__ volatile("" : "+r"(x)); return x; }
static long add_asm(long a, long b) { __asm__("addq %1, %0" : "+r"(a) : "r"(b)); return a; }
static int sub_imm(int a) { __asm__("subl $7, %0" : "+r"(a)); return a; }
static int mul_mem(int a, int m) { __asm__("imull %1, %0" : "+r"(a) : "m"(m)); return a; }
static void store_asm(int *p, int v) { __asm__("movl %1, %0" : "=m"(*p) : "r"(v)); }
static int shl_n(int a) { __asm__("shll %1, %0" : "+r"(a) : "i"(3)); return a; }
static unsigned char low(unsigned v) { unsigned char r; __asm__("movb %b1, %0" : "=q"(r) : "q"(v)); return r; }
int main(void) {
  int s = 0, t;
  for (int i = 0; i < 10; i++) {
    s += opaque(i * 3);
    __asm__ volatile("" ::: "memory");
    __asm__ volatile("" : : "g"(s), "imr"(i));
  }
  store_asm(&t, s);
  printf("%d %d %ld %d %d %d\n", s, t, add_asm(40000000000L, 2), sub_imm(10), mul_mem(6, 7), shl_n(5));
  return 0;
}
