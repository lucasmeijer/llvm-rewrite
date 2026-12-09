; structurizecfg<skip-uniform-regions> on a target without branch divergence: every region is uniform unless a
; sub-region's conditional branches lack the !structurizecfg.uniform marker (relaxed: more than one conditional
; direct child then structurizes); uniform regions only get the markers.
; @opt: -passes='structurizecfg<skip-uniform-regions>'
; @opt: -passes=structurizecfg -structurizecfg-skip-uniform-regions -structurizecfg-relaxed-uniform-regions=false
define void @f(i1 %a, i1 %b, i1 %c, ptr %p) {
entry:
  br i1 %a, label %x, label %y
x:
  br i1 %b, label %x1, label %x2
x1:
  store i32 1, ptr %p
  br label %xj
x2:
  store i32 2, ptr %p
  br label %xj
xj:
  br label %join
y:
  br i1 %c, label %y1, label %join
y1:
  store i32 3, ptr %p
  br label %join
join:
  ret void
}
