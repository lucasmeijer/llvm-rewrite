; Many parameterized constants per function (more than 48 ignored operands, so the DenseMaps grow past 64 buckets),
; shared hash sequences across locations (one parameter, several locations), identical locations that are trimmed,
; loads from varying globals, call arguments and callees, an invoke, and an unreachable block.
; @opt: -passes=global-merge-func
; @opt: -passes=global-merge-func -global-merging-skip-no-params=false -global-merging-max-params=40
; @opt: -passes=global-merge-func -global-merging-max-params=3
@g0 = global i32 0
@g1 = global i32 0
@g2 = global i32 0
@g3 = global i32 0
@g4 = global i32 0
@g5 = global i32 0
@g6 = global i32 0
@g7 = global i32 0
@g8 = global i32 0
@g9 = global i32 0
@g10 = global i32 0
@g11 = global i32 0
@g12 = global i32 0
@g13 = global i32 0
@g14 = global i32 0
@g15 = global i32 0
@g16 = global i32 0
@g17 = global i32 0
@g18 = global i32 0
@g19 = global i32 0
@g20 = global i32 0
@g21 = global i32 0
@g22 = global i32 0
@g23 = global i32 0
@g24 = global i32 0
@g25 = global i32 0
@g26 = global i32 0
@g27 = global i32 0
@g28 = global i32 0
@g29 = global i32 0
@g30 = global i32 0
@g31 = global i32 0
@g32 = global i32 0
@g33 = global i32 0
@g34 = global i32 0
@g35 = global i32 0
@g36 = global i32 0
@g37 = global i32 0
@g38 = global i32 0
@g39 = global i32 0
@g40 = global i32 0
@g41 = global i32 0
@g42 = global i32 0
@g43 = global i32 0
@g44 = global i32 0
@g45 = global i32 0
@g46 = global i32 0
@g47 = global i32 0
@g48 = global i32 0
@g49 = global i32 0
@g50 = global i32 0
@g51 = global i32 0
@g52 = global i32 0
@g53 = global i32 0
@g54 = global i32 0
@g55 = global i32 0
@g56 = global i32 0
@g57 = global i32 0
@g58 = global i32 0
@g59 = global i32 0
@g60 = global i32 0
@g61 = global i32 0
@g62 = global i32 0
@g63 = global i32 0
@g64 = global i32 0
@g65 = global i32 0
@g66 = global i32 0
@g67 = global i32 0
@g68 = global i32 0
@g69 = global i32 0
@h0 = global i64 0
@h1 = global i64 0
@h2 = global i64 0
@h3 = global i64 0
declare void @ext(i32, i64)
declare void @ext2(i32)
declare i32 @__gxx_personality_v0(...)
define i32 @f0(i32 %a) personality ptr @__gxx_personality_v0 {
entry:
  store i32 0, ptr @g0
  store i32 1, ptr @g1
  store i32 3, ptr @g2
  store i32 5, ptr @g3
  store i32 0, ptr @g4
  store i32 0, ptr @g5
  store i32 4, ptr @g6
  store i32 0, ptr @g7
  store i32 2, ptr @g8
  store i32 4, ptr @g9
  store i32 0, ptr @g10
  store i32 4, ptr @g11
  store i32 1, ptr @g12
  store i32 0, ptr @g13
  store i32 0, ptr @g14
  store i32 0, ptr @g15
  store i32 3, ptr @g16
  store i32 0, ptr @g17
  store i32 1, ptr @g18
  store i32 0, ptr @g19
  store i32 0, ptr @g20
  store i32 3, ptr @g21
  store i32 0, ptr @g22
  store i32 4, ptr @g23
  store i32 0, ptr @g24
  store i32 0, ptr @g25
  store i32 5, ptr @g26
  store i32 5, ptr @g27
  store i32 4, ptr @g28
  store i32 0, ptr @g29
  store i32 0, ptr @g30
  store i32 4, ptr @g31
  store i32 3, ptr @g32
  store i32 0, ptr @g33
  store i32 1, ptr @g34
  store i32 0, ptr @g35
  store i32 4, ptr @g36
  store i32 1, ptr @g37
  store i32 2, ptr @g38
  store i32 3, ptr @g39
  store i32 0, ptr @g40
  store i32 4, ptr @g41
  store i32 0, ptr @g42
  store i32 4, ptr @g43
  store i32 2, ptr @g44
  store i32 0, ptr @g45
  store i32 5, ptr @g46
  store i32 1, ptr @g47
  store i32 0, ptr @g48
  store i32 4, ptr @g49
  store i32 0, ptr @g50
  store i32 5, ptr @g51
  store i32 1, ptr @g52
  store i32 2, ptr @g53
  store i32 0, ptr @g54
  store i32 0, ptr @g55
  store i32 5, ptr @g56
  store i32 0, ptr @g57
  store i32 4, ptr @g58
  store i32 0, ptr @g59
  store i32 0, ptr @g60
  store i32 1, ptr @g61
  store i32 3, ptr @g62
  store i32 5, ptr @g63
  store i32 4, ptr @g64
  store i32 0, ptr @g65
  store i32 2, ptr @g66
  store i32 3, ptr @g67
  store i32 4, ptr @g68
  store i32 3, ptr @g69
  %l = load i64, ptr @h0
  call void @ext(i32 0, i64 %l)
  call void @ext2(i32 7)
  invoke void @ext2(i32 0) to label %cont unwind label %lp
cont:
  %r = add i32 %a, 1
  ret i32 %r
lp:
  %x = landingpad { ptr, i32 } cleanup
  ret i32 0
dead:
  store i32 100, ptr @g0
  ret i32 1
}
define i32 @f1(i32 %a) personality ptr @__gxx_personality_v0 {
entry:
  store i32 1, ptr @g0
  store i32 1, ptr @g1
  store i32 3, ptr @g2
  store i32 8, ptr @g3
  store i32 0, ptr @g4
  store i32 1, ptr @g5
  store i32 10, ptr @g6
  store i32 0, ptr @g7
  store i32 2, ptr @g8
  store i32 6, ptr @g9
  store i32 1, ptr @g10
  store i32 4, ptr @g11
  store i32 6, ptr @g12
  store i32 0, ptr @g13
  store i32 0, ptr @g14
  store i32 1, ptr @g15
  store i32 3, ptr @g16
  store i32 0, ptr @g17
  store i32 5, ptr @g18
  store i32 0, ptr @g19
  store i32 1, ptr @g20
  store i32 3, ptr @g21
  store i32 0, ptr @g22
  store i32 4, ptr @g23
  store i32 3, ptr @g24
  store i32 1, ptr @g25
  store i32 5, ptr @g26
  store i32 11, ptr @g27
  store i32 4, ptr @g28
  store i32 0, ptr @g29
  store i32 1, ptr @g30
  store i32 4, ptr @g31
  store i32 3, ptr @g32
  store i32 5, ptr @g33
  store i32 1, ptr @g34
  store i32 1, ptr @g35
  store i32 5, ptr @g36
  store i32 1, ptr @g37
  store i32 2, ptr @g38
  store i32 7, ptr @g39
  store i32 1, ptr @g40
  store i32 4, ptr @g41
  store i32 0, ptr @g42
  store i32 4, ptr @g43
  store i32 2, ptr @g44
  store i32 1, ptr @g45
  store i32 5, ptr @g46
  store i32 1, ptr @g47
  store i32 6, ptr @g48
  store i32 4, ptr @g49
  store i32 1, ptr @g50
  store i32 7, ptr @g51
  store i32 1, ptr @g52
  store i32 2, ptr @g53
  store i32 5, ptr @g54
  store i32 1, ptr @g55
  store i32 5, ptr @g56
  store i32 1, ptr @g57
  store i32 4, ptr @g58
  store i32 0, ptr @g59
  store i32 1, ptr @g60
  store i32 1, ptr @g61
  store i32 3, ptr @g62
  store i32 5, ptr @g63
  store i32 4, ptr @g64
  store i32 1, ptr @g65
  store i32 5, ptr @g66
  store i32 3, ptr @g67
  store i32 4, ptr @g68
  store i32 9, ptr @g69
  %l = load i64, ptr @h1
  call void @ext(i32 3, i64 %l)
  call void @ext2(i32 7)
  invoke void @ext2(i32 1) to label %cont unwind label %lp
cont:
  %r = add i32 %a, 1
  ret i32 %r
lp:
  %x = landingpad { ptr, i32 } cleanup
  ret i32 0
dead:
  store i32 101, ptr @g0
  ret i32 1
}
define i32 @f2(i32 %a) personality ptr @__gxx_personality_v0 {
entry:
  store i32 2, ptr @g0
  store i32 1, ptr @g1
  store i32 3, ptr @g2
  store i32 11, ptr @g3
  store i32 0, ptr @g4
  store i32 2, ptr @g5
  store i32 16, ptr @g6
  store i32 0, ptr @g7
  store i32 2, ptr @g8
  store i32 8, ptr @g9
  store i32 2, ptr @g10
  store i32 4, ptr @g11
  store i32 11, ptr @g12
  store i32 0, ptr @g13
  store i32 0, ptr @g14
  store i32 2, ptr @g15
  store i32 3, ptr @g16
  store i32 0, ptr @g17
  store i32 9, ptr @g18
  store i32 0, ptr @g19
  store i32 2, ptr @g20
  store i32 3, ptr @g21
  store i32 0, ptr @g22
  store i32 4, ptr @g23
  store i32 6, ptr @g24
  store i32 2, ptr @g25
  store i32 5, ptr @g26
  store i32 17, ptr @g27
  store i32 4, ptr @g28
  store i32 0, ptr @g29
  store i32 2, ptr @g30
  store i32 4, ptr @g31
  store i32 3, ptr @g32
  store i32 10, ptr @g33
  store i32 1, ptr @g34
  store i32 2, ptr @g35
  store i32 6, ptr @g36
  store i32 1, ptr @g37
  store i32 2, ptr @g38
  store i32 11, ptr @g39
  store i32 2, ptr @g40
  store i32 4, ptr @g41
  store i32 0, ptr @g42
  store i32 4, ptr @g43
  store i32 2, ptr @g44
  store i32 2, ptr @g45
  store i32 5, ptr @g46
  store i32 1, ptr @g47
  store i32 12, ptr @g48
  store i32 4, ptr @g49
  store i32 2, ptr @g50
  store i32 9, ptr @g51
  store i32 1, ptr @g52
  store i32 2, ptr @g53
  store i32 10, ptr @g54
  store i32 2, ptr @g55
  store i32 5, ptr @g56
  store i32 2, ptr @g57
  store i32 4, ptr @g58
  store i32 0, ptr @g59
  store i32 2, ptr @g60
  store i32 1, ptr @g61
  store i32 3, ptr @g62
  store i32 5, ptr @g63
  store i32 4, ptr @g64
  store i32 2, ptr @g65
  store i32 8, ptr @g66
  store i32 3, ptr @g67
  store i32 4, ptr @g68
  store i32 15, ptr @g69
  %l = load i64, ptr @h0
  call void @ext(i32 6, i64 %l)
  call void @ext2(i32 7)
  invoke void @ext2(i32 2) to label %cont unwind label %lp
cont:
  %r = add i32 %a, 1
  ret i32 %r
lp:
  %x = landingpad { ptr, i32 } cleanup
  ret i32 0
dead:
  store i32 102, ptr @g0
  ret i32 1
}
define i32 @f3(i32 %a) personality ptr @__gxx_personality_v0 {
entry:
  store i32 3, ptr @g0
  store i32 1, ptr @g1
  store i32 3, ptr @g2
  store i32 14, ptr @g3
  store i32 0, ptr @g4
  store i32 3, ptr @g5
  store i32 22, ptr @g6
  store i32 0, ptr @g7
  store i32 2, ptr @g8
  store i32 10, ptr @g9
  store i32 3, ptr @g10
  store i32 4, ptr @g11
  store i32 16, ptr @g12
  store i32 0, ptr @g13
  store i32 0, ptr @g14
  store i32 3, ptr @g15
  store i32 3, ptr @g16
  store i32 0, ptr @g17
  store i32 13, ptr @g18
  store i32 0, ptr @g19
  store i32 3, ptr @g20
  store i32 3, ptr @g21
  store i32 0, ptr @g22
  store i32 4, ptr @g23
  store i32 9, ptr @g24
  store i32 3, ptr @g25
  store i32 5, ptr @g26
  store i32 23, ptr @g27
  store i32 4, ptr @g28
  store i32 0, ptr @g29
  store i32 3, ptr @g30
  store i32 4, ptr @g31
  store i32 3, ptr @g32
  store i32 15, ptr @g33
  store i32 1, ptr @g34
  store i32 3, ptr @g35
  store i32 7, ptr @g36
  store i32 1, ptr @g37
  store i32 2, ptr @g38
  store i32 15, ptr @g39
  store i32 3, ptr @g40
  store i32 4, ptr @g41
  store i32 0, ptr @g42
  store i32 4, ptr @g43
  store i32 2, ptr @g44
  store i32 3, ptr @g45
  store i32 5, ptr @g46
  store i32 1, ptr @g47
  store i32 18, ptr @g48
  store i32 4, ptr @g49
  store i32 3, ptr @g50
  store i32 11, ptr @g51
  store i32 1, ptr @g52
  store i32 2, ptr @g53
  store i32 15, ptr @g54
  store i32 3, ptr @g55
  store i32 5, ptr @g56
  store i32 3, ptr @g57
  store i32 4, ptr @g58
  store i32 0, ptr @g59
  store i32 3, ptr @g60
  store i32 1, ptr @g61
  store i32 3, ptr @g62
  store i32 5, ptr @g63
  store i32 4, ptr @g64
  store i32 3, ptr @g65
  store i32 11, ptr @g66
  store i32 3, ptr @g67
  store i32 4, ptr @g68
  store i32 21, ptr @g69
  %l = load i64, ptr @h1
  call void @ext(i32 9, i64 %l)
  call void @ext2(i32 7)
  invoke void @ext2(i32 3) to label %cont unwind label %lp
cont:
  %r = add i32 %a, 1
  ret i32 %r
lp:
  %x = landingpad { ptr, i32 } cleanup
  ret i32 0
dead:
  store i32 103, ptr @g0
  ret i32 1
}
define void @other(i32 %x) {
  store i32 %x, ptr @g1
  ret void
}
