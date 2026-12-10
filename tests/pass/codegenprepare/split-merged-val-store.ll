; CodeGenPrepare's splitMergedValStore: an i64 store of (zext lo) | (zext hi << 32) where one half is a bitcast float
; (X86 isMultiStoresCheaperThanBitsMerge: a float/int mix) becomes two i32 stores. A {float, int} struct returned in
; one integer register and stored by the caller looks like this after SROA. The bitcast in another block is recreated
; next to the store; an int/int pair is left alone.
; @opt: -passes='require<profile-summary>,function(codegenprepare)' -mtriple=x86_64-unknown-linux-gnu

define void @float_int(float %f, i32 %i, ptr %p) {
  %fb = bitcast float %f to i32
  %lo = zext i32 %fb to i64
  %hz = zext i32 %i to i64
  %hi = shl i64 %hz, 32
  %v = or i64 %lo, %hi
  store i64 %v, ptr %p, align 8
  ret void
}

define void @int_float_commuted(i32 %i, float %f, ptr %p, i1 %c) {
entry:
  %fb = bitcast float %f to i32
  br i1 %c, label %st, label %done
st:
  %lo = zext i32 %i to i64
  %hz = zext i32 %fb to i64
  %hi = shl i64 %hz, 32
  %v = or i64 %hi, %lo
  store i64 %v, ptr %p, align 16
  br label %done
done:
  ret void
}

define void @small_halves(i16 %i, half %h, ptr %p) {
  %hb = bitcast half %h to i16
  %lo = zext i16 %i to i64
  %hz = zext i16 %hb to i64
  %hi = shl i64 %hz, 32
  %v = or i64 %lo, %hi
  store i64 %v, ptr %p, align 4
  ret void
}

define void @int_int(i32 %a, i32 %b, ptr %p) {
  %lo = zext i32 %a to i64
  %hz = zext i32 %b to i64
  %hi = shl i64 %hz, 32
  %v = or i64 %lo, %hi
  store i64 %v, ptr %p, align 8
  ret void
}

define void @volatile_store(float %f, i32 %i, ptr %p) {
  %fb = bitcast float %f to i32
  %lo = zext i32 %fb to i64
  %hz = zext i32 %i to i64
  %hi = shl i64 %hz, 32
  %v = or i64 %lo, %hi
  store volatile i64 %v, ptr %p, align 8
  ret void
}
