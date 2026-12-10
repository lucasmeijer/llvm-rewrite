# Parallel backend layers: the lowering layer could only land its leaf files before the deadline

- **Date / implementation / unit:** 2026-12-10 / jai / L3 backend (X86 lowering + legalizers, jai_cg_lower)
- **What happened:** six agents started the SelectionDAG backend at once, one layer each. My layer (calling
  conventions, LowerFormalArguments/LowerCall/LowerReturn, LowerOperation, LegalizeTypes/LegalizeDAG) sits between
  the DAG (jai_cg_sdag), MachineFunction (jai_cg_mir) and the TableGen'd tables (jai_cg_tables). Everything but the
  CCState/action-query leaf files references `Sel_Dag`/`SDValue` and `mfn`/`mfi_*`, which were not on origin/main
  until late. I wrote and tested the code against the other agents' *uncommitted worktree files* in a scratch
  tree (/tmp/<task>/mk.sh overlaying their files on mine), which worked well, but could only publish the leaf files;
  the rest went to wip/jai_cg_lower until the DAG layer landed. Name clashes between peers (MMO_* in sd_core and
  mi_core, X86II_MO_* in mi_target and mine) only showed up when combining trees.
- **Time or effort lost:** ~1 h of waiting/polling origin/main; each publish took 15-25 min under 4-6 concurrent
  full ratchet runs, one compile was OOM-killed, and two publishes hit DESIGN.md rebase conflicts because every
  layer appended its section at the end of the same file at the same time.
- **What would have helped:** (1) a shared "interfaces first" step: each layer pushes its type/struct/proc
  declarations (stubs) in the first 20 minutes, so peers compile against main instead of each other's worktrees;
  (2) one designated integrator branch that the layers push to, with a single ratchet run, instead of six serial
  publishes racing each other; (3) per-layer DESIGN files (DESIGN-backend-<layer>.md) to avoid append conflicts.
- **What you did instead:** scratch overlay tree for compile checks, hand-built DAG smoke tests (jai-xl-check
  dagtest/dagtest2) to exercise the legalizers without the builder, and a wip branch as a safety net.
