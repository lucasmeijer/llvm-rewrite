# L5.post-ra: no per-pass oracle in the harness, a silent isel stub, and a shared build lock

- **Date / implementation / unit:** 2026-12-16 / jai / L5.post-ra (machine-cp, branch folding, tail dup, block
  placement, shrink-wrap, late cleanup, post-RA sink/LICM, break-false-deps, execution-domain fix, x86 fixups)
- **What happened:**
  1. L5 units are judged only by `perf --runtime`, which can't tell whether a post-RA pass is a faithful port:
     with regallocfast still allocating, almost nothing a post-RA pass does shows up in runtime, and the inputs our
     earlier passes produce differ from llc's anyway. The useful oracle was "llc -stop-before=P → our pass on
     llc's MIR → diff with llc -stop-after=P" through the jai MIR test driver (`-jai-ra-mir`, `-jai-run-pass`).
     That needed a per-pass script, and the MIR parser's gaps (memory operands, CFI operands, block alignment,
     savePoint, `ir-block-address-taken`, vector constants, `lr-split`) each cost a detour; some facts can't
     round-trip at all (X86MachineFunctionInfo's hasPushSequences is not serialized by LLVM either).
  2. InstrEmitter's `isel_copy_mem_refs` was an empty stub with a FIXME ("nothing at -O0 reads them"): no
     MachineInstr had memory operands after isel. Every -O2 machine pass degraded silently to its conservative path
     (no invariant-load hoisting, no avoid-sfb, shrink-wrap treating every load as a stack access). Nothing failed
     loudly; I found it only because x86-avoid-sfb never fired on a test case built for it.
  3. `build.sh` serializes compiles machine-wide; while other agents ran optimized builds (3-5 min, ~7 GB) my x64
     builds waited up to 10+ minutes, and two of my tool calls timed out mid-wait.
  4. `-jai-run-pass` splits its argument on commas, which collides with llc's instance names ("machine-cp,1",
     "dead-mi-elimination,1").
- **Time or effort lost:** ~1 h on MIR-driver gaps and script plumbing, ~30 min waiting for the build lock, the
  memory-operand gap cost an unknown amount of everyone's L5 measurements before it was found.
- **What would have helped:** a harness mode for machine passes ("run pass P of impl on llc's MIR before P and diff
  with llc after P"), so each L5 port has an exit test like L1 has; a rule that stubs on the -O2 path must fail
  loudly or at least warn when first reached at -O1+; a separate (or larger) build queue for optimized builds.
- **What you did instead:** /tmp scripts `passcmp.sh <pass>` and `chain.sh` (whole post-RA chain from llc's greedy
  output to cfi-instr-inserter: 178/195 identical, the rest are MIR-driver gaps), documented in impl/jai/NOTES.md
  "Backend post-RA passes"; implemented the memory-operand copy in isel_emit.jai.
