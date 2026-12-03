; simplifyICmpInst moves a constant LHS to the RHS with `Pred = CmpInst::getSwappedPredicate(Pred)`, which returns
; a plain predicate: samesign is lost, so the dominating `icmp slt %x, 1` no longer implies the compare in @swapped
; (it does in @canonical, where no swap happens). Same for the inliner's post-clone simplification (@caller).
; Found by scripts/fuzz (gen c, -O1/-O2/-O3, reduced to the inline pass).
; @opt: -passes=instsimplify
; @opt: -passes=inline
define i1 @swapped(i32 %a) {
entry:
  %x = and i32 %a, 1
  %c0 = icmp slt i32 %x, 1
  br i1 %c0, label %t, label %e
t:
  %c = icmp samesign ugt i32 1, %x
  ret i1 %c
e:
  ret i1 false
}

define i1 @canonical(i32 %x) {
entry:
  %c0 = icmp slt i32 %x, 1
  br i1 %c0, label %t, label %e
t:
  %c = icmp samesign ult i32 %x, 1
  ret i1 %c
e:
  ret i1 false
}

define i32 @callee(ptr %p) {
entry:
  %v = load i32, ptr %p, align 4
  %x = and i32 %v, 1
  %c0 = icmp slt i32 %x, 1
  br i1 %c0, label %t, label %e
t:
  %dead = icmp samesign ugt i32 1, %x
  br label %e
e:
  ret i32 0
}

define i32 @caller(ptr %p) {
  %r = call i32 @callee(ptr %p)
  ret i32 %r
}
