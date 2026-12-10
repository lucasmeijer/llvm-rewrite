# Parallel backend layers: isel could only be tested in a private merged tree, and the OOM killer ate compiles

- **Date / implementation / unit:** 2026-12-10 / jai / L3 backend, instruction-selection layer (jai_cg_isel)
- **What happened:** six agents started the backend at once, each owning one layer. Instruction selection sits on
  top of three of them (the DAG, the MachineInstr tables, the TableGen'd matcher table), none of which existed at
  the start, and "code must compile on main" means isel cannot be published before all three are on main. I
  agreed interfaces by message, wrote against the announced names, and tested in a private tree under /tmp that
  overlaid the other agents' *uncommitted worktrees* (cp of their src files) — the only way to run anything. Full
  x64 compiles (~3.5 GB with the 627 KB matcher table literal) were OOM-killed 4-6 times in a row while the
  others compiled and ran publish checks; one 10-minute tool call was lost entirely to retries.
- **Time or effort lost:** ~25 min of failed/killed compiles; publishing waited on the other layers' slow
  publish checks (perf CPU-time timeouts under load).
- **What would have helped:** starting the layers in dependency order (tables + DAG + MIR data first, a short
  head start), or a shared integration branch that every layer pushes to early (compiling but unpublished) so
  dependents test against real code instead of copies of worktrees; a compile semaphore (one Jai compile at a
  time per machine) instead of the OOM killer.
- **What you did instead:** private merged tree + retry loop with pauses; an `isel_*` adaptor file so DAG layout
  changes only touch one file; the layer is exercised by a hand-built-DAG self test (`jai-isel-selftest`) that
  does not need the builder/legalizer layers.
