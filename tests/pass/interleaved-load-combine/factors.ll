; Interleaved loads of factor 2, 3 and 4 built from nested shufflevectors, with constant and variable (add/lshr
; polynomial) offsets, a bitcast, a store between the loads (MemorySSA rejects it), an extra user (rejected), and
; offsets that cannot be proven equal (lshr of an odd constant).
; @opt: -passes=interleaved-load-combine -mtriple=x86_64-unknown-unknown -mattr=+avx2
; @opt: -passes=interleaved-load-combine -mtriple=x86_64-unknown-unknown -mattr=+avx512f,+avx512bw
; @opt: -passes=interleaved-load-combine -mtriple=x86_64-unknown-unknown
define void @f2_const(ptr %p, ptr %q, i64 %i) {
  %pa = getelementptr inbounds <4 x float>, ptr %p, i64 0
  %pb = getelementptr inbounds <4 x float>, ptr %p, i64 1
  %va = load <4 x float>, ptr %pa, align 16
  %vb = load <4 x float>, ptr %pb, align 16
  %s0 = shufflevector <4 x float> %va, <4 x float> %vb, <4 x i32> < i32 0, i32 2, i32 4, i32 6>
  %s1 = shufflevector <4 x float> %va, <4 x float> %vb, <4 x i32> < i32 1, i32 3, i32 5, i32 7>
  %r = fadd <4 x float> %s0, %s1
  store <4 x float> %r, ptr %q
  ret void
}
define void @f2_lshr(ptr %p, ptr %q, i64 %i) {
  %a1 = add i64 %i, 2
  %a2 = lshr i64 %a1, 1
  %b1 = add i64 %i, 4
  %b2 = lshr i64 %b1, 1
  %pa = getelementptr inbounds <4 x float>, ptr %p, i64 %a2
  %pb = getelementptr inbounds <4 x float>, ptr %p, i64 %b2
  %va = load <4 x float>, ptr %pa, align 16
  %vb = load <4 x float>, ptr %pb, align 16
  %s0 = shufflevector <4 x float> %va, <4 x float> %vb, <4 x i32> < i32 0, i32 2, i32 4, i32 6>
  %s1 = shufflevector <4 x float> %va, <4 x float> %vb, <4 x i32> < i32 1, i32 3, i32 5, i32 7>
  %r = fadd <4 x float> %s0, %s1
  store <4 x float> %r, ptr %q
  ret void
}
define void @f2_odd(ptr %p, ptr %q, i64 %i) {
  %a1 = add i64 %i, 1
  %a2 = lshr i64 %a1, 1
  %b1 = add i64 %i, 3
  %b2 = lshr i64 %b1, 1
  %pa = getelementptr inbounds <4 x float>, ptr %p, i64 %a2
  %pb = getelementptr inbounds <4 x float>, ptr %p, i64 %b2
  %va = load <4 x float>, ptr %pa, align 16
  %vb = load <4 x float>, ptr %pb, align 16
  %s0 = shufflevector <4 x float> %va, <4 x float> %vb, <4 x i32> < i32 0, i32 2, i32 4, i32 6>
  %s1 = shufflevector <4 x float> %va, <4 x float> %vb, <4 x i32> < i32 1, i32 3, i32 5, i32 7>
  %r = fadd <4 x float> %s0, %s1
  store <4 x float> %r, ptr %q
  ret void
}
define void @f2_store(ptr %p, ptr %q, i64 %i) {
  %pa = getelementptr inbounds <4 x float>, ptr %p, i64 0
  %pb = getelementptr inbounds <4 x float>, ptr %p, i64 1
  %va = load <4 x float>, ptr %pa, align 16
  store i32 0, ptr %q
  %vb = load <4 x float>, ptr %pb, align 16
  %s0 = shufflevector <4 x float> %va, <4 x float> %vb, <4 x i32> < i32 0, i32 2, i32 4, i32 6>
  %s1 = shufflevector <4 x float> %va, <4 x float> %vb, <4 x i32> < i32 1, i32 3, i32 5, i32 7>
  %r = fadd <4 x float> %s0, %s1
  store <4 x float> %r, ptr %q
  ret void
}
define void @f2_user(ptr %p, ptr %q, i64 %i) {
  %pa = getelementptr inbounds <4 x float>, ptr %p, i64 0
  %pb = getelementptr inbounds <4 x float>, ptr %p, i64 1
  %va = load <4 x float>, ptr %pa, align 16
  %vb = load <4 x float>, ptr %pb, align 16
  %s0 = shufflevector <4 x float> %va, <4 x float> %vb, <4 x i32> < i32 0, i32 2, i32 4, i32 6>
  %s1 = shufflevector <4 x float> %va, <4 x float> %vb, <4 x i32> < i32 1, i32 3, i32 5, i32 7>
  %r = fadd <4 x float> %s0, %s1
  store <4 x float> %r, ptr %q
  store <4 x float> %va, ptr %q
  ret void
}
define void @f2_i16(ptr %p, ptr %q, i64 %i) {
  %pa = getelementptr inbounds <8 x i16>, ptr %p, i64 0
  %pb = getelementptr inbounds <8 x i16>, ptr %p, i64 1
  %va = load <8 x i16>, ptr %pa, align 16
  %vb = load <8 x i16>, ptr %pb, align 16
  %s0 = shufflevector <8 x i16> %va, <8 x i16> %vb, <8 x i32> < i32 0, i32 2, i32 4, i32 6, i32 8, i32 10, i32 12, i32 14>
  %s1 = shufflevector <8 x i16> %va, <8 x i16> %vb, <8 x i32> < i32 1, i32 3, i32 5, i32 7, i32 9, i32 11, i32 13, i32 15>
  %r = add <8 x i16> %s0, %s1
  store <8 x i16> %r, ptr %q
  ret void
}
define void @f2_double(ptr %p, ptr %q, i64 %i) {
  %pa = getelementptr inbounds <2 x double>, ptr %p, i64 0
  %pb = getelementptr inbounds <2 x double>, ptr %p, i64 1
  %va = load <2 x double>, ptr %pa, align 16
  %vb = load <2 x double>, ptr %pb, align 16
  %s0 = shufflevector <2 x double> %va, <2 x double> %vb, <2 x i32> < i32 0, i32 2>
  %s1 = shufflevector <2 x double> %va, <2 x double> %vb, <2 x i32> < i32 1, i32 3>
  %r = fadd <2 x double> %s0, %s1
  store <2 x double> %r, ptr %q
  ret void
}
define void @f3_i32(ptr %p, ptr %q) {
  %g0 = getelementptr inbounds <4 x i32>, ptr %p, i64 0
  %v0 = load <4 x i32>, ptr %g0, align 16
  %g1 = getelementptr inbounds <4 x i32>, ptr %p, i64 1
  %v1 = load <4 x i32>, ptr %g1, align 16
  %g2 = getelementptr inbounds <4 x i32>, ptr %p, i64 2
  %v2 = load <4 x i32>, ptr %g2, align 16
  %c0_0 = shufflevector <4 x i32> %v0, <4 x i32> %v1, <8 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>
  %c0_2 = shufflevector <4 x i32> %v2, <4 x i32> poison, <8 x i32> < i32 0, i32 1, i32 2, i32 3, i32 poison, i32 poison, i32 poison, i32 poison>
  %c1_0 = shufflevector <8 x i32> %c0_0, <8 x i32> %c0_2, <16 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>
  %s0 = shufflevector <16 x i32> %c1_0, <16 x i32> poison, <4 x i32> < i32 0, i32 3, i32 6, i32 9>
  %o0 = getelementptr inbounds <4 x i32>, ptr %q, i64 0
  store <4 x i32> %s0, ptr %o0
  %s1 = shufflevector <16 x i32> %c1_0, <16 x i32> poison, <4 x i32> < i32 1, i32 4, i32 7, i32 10>
  %o1 = getelementptr inbounds <4 x i32>, ptr %q, i64 1
  store <4 x i32> %s1, ptr %o1
  %s2 = shufflevector <16 x i32> %c1_0, <16 x i32> poison, <4 x i32> < i32 2, i32 5, i32 8, i32 11>
  %o2 = getelementptr inbounds <4 x i32>, ptr %q, i64 2
  store <4 x i32> %s2, ptr %o2
  ret void
}
define void @f4_i32(ptr %p, ptr %q) {
  %g0 = getelementptr inbounds <4 x i32>, ptr %p, i64 0
  %v0 = load <4 x i32>, ptr %g0, align 16
  %g1 = getelementptr inbounds <4 x i32>, ptr %p, i64 1
  %v1 = load <4 x i32>, ptr %g1, align 16
  %g2 = getelementptr inbounds <4 x i32>, ptr %p, i64 2
  %v2 = load <4 x i32>, ptr %g2, align 16
  %g3 = getelementptr inbounds <4 x i32>, ptr %p, i64 3
  %v3 = load <4 x i32>, ptr %g3, align 16
  %c0_0 = shufflevector <4 x i32> %v0, <4 x i32> %v1, <8 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>
  %c0_2 = shufflevector <4 x i32> %v2, <4 x i32> %v3, <8 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7>
  %c1_0 = shufflevector <8 x i32> %c0_0, <8 x i32> %c0_2, <16 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>
  %s0 = shufflevector <16 x i32> %c1_0, <16 x i32> poison, <4 x i32> < i32 0, i32 4, i32 8, i32 12>
  %o0 = getelementptr inbounds <4 x i32>, ptr %q, i64 0
  store <4 x i32> %s0, ptr %o0
  %s1 = shufflevector <16 x i32> %c1_0, <16 x i32> poison, <4 x i32> < i32 1, i32 5, i32 9, i32 13>
  %o1 = getelementptr inbounds <4 x i32>, ptr %q, i64 1
  store <4 x i32> %s1, ptr %o1
  %s2 = shufflevector <16 x i32> %c1_0, <16 x i32> poison, <4 x i32> < i32 2, i32 6, i32 10, i32 14>
  %o2 = getelementptr inbounds <4 x i32>, ptr %q, i64 2
  store <4 x i32> %s2, ptr %o2
  %s3 = shufflevector <16 x i32> %c1_0, <16 x i32> poison, <4 x i32> < i32 3, i32 7, i32 11, i32 15>
  %o3 = getelementptr inbounds <4 x i32>, ptr %q, i64 3
  store <4 x i32> %s3, ptr %o3
  ret void
}
define void @f4_i8(ptr %p, ptr %q) {
  %g0 = getelementptr inbounds <16 x i8>, ptr %p, i64 0
  %v0 = load <16 x i8>, ptr %g0, align 16
  %g1 = getelementptr inbounds <16 x i8>, ptr %p, i64 1
  %v1 = load <16 x i8>, ptr %g1, align 16
  %g2 = getelementptr inbounds <16 x i8>, ptr %p, i64 2
  %v2 = load <16 x i8>, ptr %g2, align 16
  %g3 = getelementptr inbounds <16 x i8>, ptr %p, i64 3
  %v3 = load <16 x i8>, ptr %g3, align 16
  %c0_0 = shufflevector <16 x i8> %v0, <16 x i8> %v1, <32 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15, i32 16, i32 17, i32 18, i32 19, i32 20, i32 21, i32 22, i32 23, i32 24, i32 25, i32 26, i32 27, i32 28, i32 29, i32 30, i32 31>
  %c0_2 = shufflevector <16 x i8> %v2, <16 x i8> %v3, <32 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15, i32 16, i32 17, i32 18, i32 19, i32 20, i32 21, i32 22, i32 23, i32 24, i32 25, i32 26, i32 27, i32 28, i32 29, i32 30, i32 31>
  %c1_0 = shufflevector <32 x i8> %c0_0, <32 x i8> %c0_2, <64 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15, i32 16, i32 17, i32 18, i32 19, i32 20, i32 21, i32 22, i32 23, i32 24, i32 25, i32 26, i32 27, i32 28, i32 29, i32 30, i32 31, i32 32, i32 33, i32 34, i32 35, i32 36, i32 37, i32 38, i32 39, i32 40, i32 41, i32 42, i32 43, i32 44, i32 45, i32 46, i32 47, i32 48, i32 49, i32 50, i32 51, i32 52, i32 53, i32 54, i32 55, i32 56, i32 57, i32 58, i32 59, i32 60, i32 61, i32 62, i32 63>
  %s0 = shufflevector <64 x i8> %c1_0, <64 x i8> poison, <16 x i32> < i32 0, i32 4, i32 8, i32 12, i32 16, i32 20, i32 24, i32 28, i32 32, i32 36, i32 40, i32 44, i32 48, i32 52, i32 56, i32 60>
  %o0 = getelementptr inbounds <16 x i8>, ptr %q, i64 0
  store <16 x i8> %s0, ptr %o0
  %s1 = shufflevector <64 x i8> %c1_0, <64 x i8> poison, <16 x i32> < i32 1, i32 5, i32 9, i32 13, i32 17, i32 21, i32 25, i32 29, i32 33, i32 37, i32 41, i32 45, i32 49, i32 53, i32 57, i32 61>
  %o1 = getelementptr inbounds <16 x i8>, ptr %q, i64 1
  store <16 x i8> %s1, ptr %o1
  %s2 = shufflevector <64 x i8> %c1_0, <64 x i8> poison, <16 x i32> < i32 2, i32 6, i32 10, i32 14, i32 18, i32 22, i32 26, i32 30, i32 34, i32 38, i32 42, i32 46, i32 50, i32 54, i32 58, i32 62>
  %o2 = getelementptr inbounds <16 x i8>, ptr %q, i64 2
  store <16 x i8> %s2, ptr %o2
  %s3 = shufflevector <64 x i8> %c1_0, <64 x i8> poison, <16 x i32> < i32 3, i32 7, i32 11, i32 15, i32 19, i32 23, i32 27, i32 31, i32 35, i32 39, i32 43, i32 47, i32 51, i32 55, i32 59, i32 63>
  %o3 = getelementptr inbounds <16 x i8>, ptr %q, i64 3
  store <16 x i8> %s3, ptr %o3
  ret void
}
define void @f3_float(ptr %p, ptr %q) {
  %g0 = getelementptr inbounds <8 x float>, ptr %p, i64 0
  %v0 = load <8 x float>, ptr %g0, align 16
  %g1 = getelementptr inbounds <8 x float>, ptr %p, i64 1
  %v1 = load <8 x float>, ptr %g1, align 16
  %g2 = getelementptr inbounds <8 x float>, ptr %p, i64 2
  %v2 = load <8 x float>, ptr %g2, align 16
  %c0_0 = shufflevector <8 x float> %v0, <8 x float> %v1, <16 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15>
  %c0_2 = shufflevector <8 x float> %v2, <8 x float> poison, <16 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison, i32 poison>
  %c1_0 = shufflevector <16 x float> %c0_0, <16 x float> %c0_2, <32 x i32> < i32 0, i32 1, i32 2, i32 3, i32 4, i32 5, i32 6, i32 7, i32 8, i32 9, i32 10, i32 11, i32 12, i32 13, i32 14, i32 15, i32 16, i32 17, i32 18, i32 19, i32 20, i32 21, i32 22, i32 23, i32 24, i32 25, i32 26, i32 27, i32 28, i32 29, i32 30, i32 31>
  %s0 = shufflevector <32 x float> %c1_0, <32 x float> poison, <8 x i32> < i32 0, i32 3, i32 6, i32 9, i32 12, i32 15, i32 18, i32 21>
  %o0 = getelementptr inbounds <8 x float>, ptr %q, i64 0
  store <8 x float> %s0, ptr %o0
  %s1 = shufflevector <32 x float> %c1_0, <32 x float> poison, <8 x i32> < i32 1, i32 4, i32 7, i32 10, i32 13, i32 16, i32 19, i32 22>
  %o1 = getelementptr inbounds <8 x float>, ptr %q, i64 1
  store <8 x float> %s1, ptr %o1
  %s2 = shufflevector <32 x float> %c1_0, <32 x float> poison, <8 x i32> < i32 2, i32 5, i32 8, i32 11, i32 14, i32 17, i32 20, i32 23>
  %o2 = getelementptr inbounds <8 x float>, ptr %q, i64 2
  store <8 x float> %s2, ptr %o2
  ret void
}
define void @bc(ptr %p, ptr %q) {
  %g1 = getelementptr inbounds <4 x i64>, ptr %p, i64 1
  %a = load <4 x i64>, ptr %p, align 32
  %b = load <4 x i64>, ptr %g1, align 32
  %ab = bitcast <4 x i64> %a to <8 x i32>
  %bb = bitcast <4 x i64> %b to <8 x i32>
  %s0 = shufflevector <8 x i32> %ab, <8 x i32> %bb, <8 x i32> <i32 0, i32 2, i32 4, i32 6, i32 8, i32 10, i32 12, i32 14>
  %s1 = shufflevector <8 x i32> %ab, <8 x i32> %bb, <8 x i32> <i32 1, i32 3, i32 5, i32 7, i32 9, i32 11, i32 13, i32 15>
  %r = add <8 x i32> %s0, %s1
  store <8 x i32> %r, ptr %q
  ret void
}
