# Read the unit's knowledge file only after writing the port; a rebuild under a running sweep

- **Date / implementation / unit:** 2026-12-25 / goose / L1.extra.ir-outliner
- **What happened:** A context compaction dropped my reading list, so I wrote ir_similarity.goose and
  ir_outliner.goose from the LLVM sources alone. Only afterwards did I open knowledge/llvm/ir-outliner.md, which the
  Jai port had written for the same unit. Two of its facts were bugs in my port: IRInstructionDataList self-links
  a function's tail row when the function ends on an illegal instruction, and an unknown `llvm.*` call is classified
  by visitCallInst. Separately, I rebuilt `bin/opt` while a 12k-file sweep was using it, so that sweep mixed two
  binaries and I had to run it again.
- **Time or effort lost:** about 30 minutes rereading and fixing the two bugs, and one wasted corpus sweep
  (~15 minutes).
- **What would have helped:** a line in the unit's roadmap entry naming the knowledge file(s) other
  implementations wrote for it (`knowledge: knowledge/llvm/ir-outliner.md`). The resume note I keep could also list
  "read knowledge/<topic>.md" as a step that survives compaction. For sweeps, the harness could copy the binary it
  sweeps (or warn when the binary's mtime changes mid-run).
- **What you did instead:** fixed both bugs, then checked the rest of the knowledge file against my port, which
  matched. From now on my resume note names the knowledge file before I start a unit, and I don't build while a
  sweep runs.
