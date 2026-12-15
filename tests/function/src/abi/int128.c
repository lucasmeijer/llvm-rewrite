typedef __int128 i128;
typedef unsigned __int128 u128;
i128 add3(i128 a, i128 b, i128 c) { return a + b + c; }
u128 mul_wide(unsigned long a, unsigned long b) { return (u128)a * b; }
i128 neg128(i128 a) { return -a; }
/* five GPRs used, so the i128 cannot be split between r9 and the stack: it goes to the stack */
long after5(long a, long b, long c, long d, long e, i128 f, long g) { return a + b + c + d + e + (long)f + (long)(f >> 64) + g; }
/* four GPRs used: the i128 takes r8:r9 */
long after4(long a, long b, long c, long d, i128 e, long f) { return a + b + c + d + (long)e - (long)(e >> 64) + f; }
i128 pick(int k, i128 a, i128 b, i128 c, i128 d) { return k == 0 ? a : k == 1 ? b : k == 2 ? c : d; }
i128 call_back(i128 (*f)(i128, long), i128 x) { return f(x, 3) + f(x + 1, -2); }
