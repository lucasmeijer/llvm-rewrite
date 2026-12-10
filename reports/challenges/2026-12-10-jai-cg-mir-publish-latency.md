# Six parallel backend agents: a full-ratchet publish takes 40+ minutes, which serialises the layers

- **Date / implementation / unit:** 2026-12-10 / jai / backend layer "mi" (MachineFunction, MIR printer, AsmPrinter, llc driver)
- **What happened:** six agents started the jai backend at once, each owning one layer, with a 2.5-hour deadline.
  Every publish runs the full jai ratchet (~26k checks). With six agents' builds and checks competing for the CPU,
  one check took 40+ minutes, a perf-scaling test (`tests/perf/scaling/calls/n8000.ll::opt`) hit the CPU limit and
  failed the first publish as a "regression", and x64 builds of the shared binary were OOM-killed (exit 137) or took
  minutes. Layers depend on each other's *types* (my instruction lowering needs the tables' `Mc_Inst`), so a layer
  can't land its next piece until the other layer's 40-minute publish finishes, and then needs its own.
- **Time or effort lost:** ~1 hour of wall time waiting on publishes; one publish thrown away by the CPU-limit flake.
- **What would have helped:** a fast publish path for changes that are unreachable from every existing check (new
  files only reachable behind a new llc flag), e.g. building + `--ratchet-only` on the affected checks; or
  serialising publishes through one queue so concurrent ones don't keep invalidating each other's rebase; and a
  note up front that `LRH_CPU_LIMIT=600` is the sanctioned setting under load.
- **What you did instead:** kept new code reachable only through new llc flags, compiled against the other agent's
  unpublished branch in a scratch worktree to test early, and published with `LRH_CPU_LIMIT=600` once told to.
