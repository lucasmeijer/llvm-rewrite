# Porting a backend layer whose input (isel) and infrastructure (MIR tables) didn't exist yet

- **Date / implementation / unit:** 2026-12-10 / jai / L3 backend, -O0 machine passes (ra_*)
- **What happened:** six agents started the backend layers in parallel. My layer (PHI elimination .. X86ExpandPseudo)
  consumes MachineInstrs that only instruction selection produces and is written against MIR tables another agent
  was creating at the same time. Nothing could be run until both existed. What made it work: writing a MIR *parser*
  for llc's own `-stop-after=finalize-isel` output, so my passes ran on LLVM's isel result and every stage could be
  diffed against `llc -stop-after=<pass>`. With that, RegAllocFast/PEI/FP stackifier matched llc on the first or
  second try on 57/58 e2e files, and an end-to-end run through the other agent's AsmPrinter worked the same hour.
- **Time or effort lost:** ~30 min writing against guessed APIs before the MIR draft was readable; several
  multi-minute builds under the shared 12 GB cgroup (two jai builds + publish checks at once thrash memory); a
  rebase conflict because two agents both added a `## Backend` heading to DESIGN.md.
- **What would have helped:** (1) a shared MIR test driver (MIR in, `-stop-after` out) as part of the MIR-layer
  task from the start — every machine-level layer can then be tested independently of isel; (2) a convention that the
  first agent creates shared headings (DESIGN.md "## Backend") and others only append subsections; (3) llc 23 pass
  names (`prolog-epilog`, `x86-expand-pseudo`) listed in the task — they differ from the legacy names.
- **What you did instead:** wrote the MIR parser in my own files (ra_mir_parse.jai, `-jai-ra-mir=`) and scratch
  diff/e2e scripts in /tmp; recommend making that driver the standard way to test machine passes.
