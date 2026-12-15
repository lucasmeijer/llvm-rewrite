#include <stdio.h>
/* Saturating add/sub (llvm.[su]{add,sub}.sat) on i8..i64 at the edges. */
static signed char s8[] = {0, 1, -1, 127, -128, 100, -100};
static unsigned char u8[] = {0, 1, 255, 128, 200, 55, 3};
static int s32[] = {0, 1, -1, 2147483647, -2147483647 - 1, 2000000000, -2000000000};
static unsigned long long u64[] = {0, 1, ~0ull, 1ull << 63, 12345678901234ull, 5, 3};
static short s16[] = {0, 1, -1, 32767, -32768, 30000, -30000};
int main(void) {
  for (int i = 0; i < 7; i++)
    for (int j = 0; j < 7; j++)
      printf("%d %d %u %u %d %d %llu %llu %d %d\n",
             __builtin_elementwise_add_sat(s8[i], s8[j]), __builtin_elementwise_sub_sat(s8[i], s8[j]),
             __builtin_elementwise_add_sat(u8[i], u8[j]), __builtin_elementwise_sub_sat(u8[i], u8[j]),
             __builtin_elementwise_add_sat(s32[i], s32[j]), __builtin_elementwise_sub_sat(s32[i], s32[j]),
             __builtin_elementwise_add_sat(u64[i], u64[j]), __builtin_elementwise_sub_sat(u64[i], u64[j]),
             __builtin_elementwise_add_sat(s16[i], s16[j]), __builtin_elementwise_sub_sat(s16[i], s16[j]));
  return 0;
}
