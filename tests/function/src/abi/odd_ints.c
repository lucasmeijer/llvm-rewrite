/* struct coercion to non-power-of-two integers (i24, i40, i48, i56) and packed bitfields stored as i72 */
struct c3 { char a, b, c; };
struct c5 { char v[5]; };
struct s6 { short a, b, c; };
struct c7 { char v[7]; };
int sum_c3(struct c3 s) { return s.a + s.b * 3 + s.c * 5; }
int sum_c5(struct c5 s) { int t = 0; for (int i = 0; i < 5; i++) t = t * 3 + s.v[i]; return t; }
int sum_s6(struct s6 s) { return s.a - s.b * 2 + s.c * 4; }
int sum_c7(struct c7 s) { int t = 0; for (int i = 0; i < 7; i++) t = t * 2 + s.v[i]; return t; }
struct c3 mk_c3(int x) { struct c3 s = {(char)x, (char)(x + 1), (char)(x + 2)}; return s; }
struct s6 mk_s6(int x) { struct s6 s = {(short)x, (short)-x, (short)(x * 3)}; return s; }
struct c7 mk_c7(int x) { struct c7 s; for (int i = 0; i < 7; i++) s.v[i] = (char)(x + i); return s; }
int pass_c3(int (*f)(struct c3), int x) { return f(mk_c3(x)); }
struct bf { long a : 30; long b : 33; long c : 9; } __attribute__((packed));
struct bf g_bf = {5, -7, 100};
long bf_read(void) { return g_bf.a + g_bf.b * 3 + g_bf.c * 7; }
void bf_write(long x) { g_bf.a = x; g_bf.b = -x * 3; g_bf.c = x; }
