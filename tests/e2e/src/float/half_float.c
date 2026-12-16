// _Float16 without hardware support: arithmetic is done in float, conversions go through the compiler-rt
// __extendhfsf2 / __truncsfhf2 helpers; half values are passed and returned in xmm registers.
#include <stdio.h>

static _Float16 mad(_Float16 a, _Float16 b, _Float16 c) { return a * b + c; }
static _Float16 neg(_Float16 a) { return -a; }
static int less(_Float16 a, _Float16 b) { return a < b; }

static volatile float fs[] = {0.0f, -0.0f, 1.0f, 0.333333f, -2.75f, 65504.0f, 70000.0f, 1e-5f, 6.1e-5f, 1e-8f};

int main(void) {
    int n = sizeof fs / sizeof fs[0];
    _Float16 acc = 0;
    for (int i = 0; i < n; i++) {
        _Float16 h = (_Float16)fs[i];
        acc = mad(h, (_Float16)0.5f, acc);
        printf("%d: %a %a %a %d %d\n", i, (double)h, (double)neg(h), (double)(h / (_Float16)3.0f), (h < (_Float16)30000.0f && h > (_Float16)-30000.0f) ? (int)h : 0,
               less(h, (_Float16)1.0f));
    }
    printf("acc %a\n", (double)acc);
    for (int i = -3; i <= 3; i++) {
        _Float16 h = (_Float16)(i * 1000);
        _Float16 d = (_Float16)(i * 0.1);
        printf("i %d %a %a %a\n", i, (double)h, (double)d, (double)(_Float16)(unsigned)(i + 3));
    }
    return 0;
}
