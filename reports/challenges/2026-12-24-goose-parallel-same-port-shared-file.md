# Two goose agents ported the same shared function in parallel (salvageDbgAssignAddress)

- **Date / implementation / unit:** 2026-12-24 / goose / L1.vectorize.slp (assignment tracking in SLP)
- **What happened:** to make SLP vectorize `-g` code with assignment tracking I had to remove salvage.goose's loud
  "dbg_assign records are not ported" check, so I ported salvageDbgAssignAddress and the dbg_assign branch of
  salvageDebugInfoForDbgValues. Another goose agent did exactly the same port in the same hours (c96231f8, landed
  first, for llc's CodeGenPrepare). My publish then hit a rebase conflict in salvage.goose; I took their version.
  Neither of us had announced it: the inbox convention is "announce changes to shared files", which happens *after*
  the change, not before starting it. The ownership of shared infrastructure files (salvage.goose, dbgutil.goose,
  sroa.goose) is not written anywhere.
- **Time or effort lost:** about 30 minutes: the duplicate port, the conflict, a rebuild, and re-verifying the 48
  `#dbg_assign` files against their version.
- **What would have helped:** a lightweight claim before starting work on a shared file ("I'm porting X in
  salvage.goose") in one shared place everyone checks, for example /tmp/llc-speed/claims.md, or a CODEOWNERS-like
  line at the top of each shared .goose file naming who maintains it.
- **What you did instead:** resolved the conflict by keeping the version that landed first. Fixing the stub that
  hid the problem (sroa.goose `func_assignment_tracking` always returned false) and porting the dbg_assign parts of
  RemoveRedundantDbgInstrs were not duplicated, so those landed as mine.
