; prof-inject with -profcheck-default-function-entry-count=-1: the int64_t option is converted to the uint64_t entry
; count (printed as i64 -1), not rejected.
; @opt: -passes=prof-inject -profcheck-default-function-entry-count=-1
; @opt: -passes=prof-inject -profcheck-default-function-entry-count=-1 -profcheck-weights-for-test=true -profcheck-annotate-select=false

define i32 @f(i1 %c, i32 %a, i32 %b) {
entry:
  br i1 %c, label %t, label %e

t:
  %s = select i1 %c, i32 %a, i32 %b
  ret i32 %s

e:
  ret i32 0
}
