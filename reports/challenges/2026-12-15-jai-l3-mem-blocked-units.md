# Unit exit tests mostly blocked on other agents' layers; units can't be finished by their owner

- **Date / implementation / unit:** 2026-12-15 / jai / L3.memory, L3.structs, L3.intrinsics
- **What happened:** the exit tests of my three units are whole C programs. After the memory/aggregate/intrinsic
  work landed, every remaining failure was in another agent's area: a `float` printed in `matrix.c`
  (ConstantFP/fmuladd), a GEP constant expression in `globals.c`, a byval argument in `struct_by_value.c`, and the
  v16i8 zero/constant splat that every `memset`/struct initialiser of >= 16 bytes produces (vector BUILD_VECTOR
  lowering, owned by the -O2/vectors agent). The units can only be COMPLETE when all five other backend agents have
  published, and nobody owns that integration point. Separately, the first two hours were lost to build thrash
  (five 3.5 GB compiles OOM-killing each other, 6 kills / 18 min per attempt) and two agents fixing the same
  TIED_TO/EmitLiveInCopies bugs in parallel; my first publish needed 4 attempts because every other push restarted
  the 20-minute check.
- **Time or effort lost:** ~2 h of build/publish waiting; ~30 min checking which failures were mine.
- **What would have helped:** exit selectors made of focused tests per area (hand-written IR or small C programs
  that only use the unit's features), with the whole-program tests as an integration unit; the build lock and the
  publish queue from the start; a shared "who fixes which shared-layer bug" board.
- **What you did instead:** wrote focused C tests for my area (bits_sizes, memops_sizes, vla_stack,
  bitfields_unions, funnel_shifts, saturating, frame_return_address, stack_realign) and checked the vector-free
  paths by adding `noimplicitfloat` to the IR attributes; cherry-picked the duplicate fixes locally to test.
