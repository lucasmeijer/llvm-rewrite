# Six agents on one backend: duplicated fundamental fixes, a stale publish, and no way to see LLVM's scheduler

- **Date / implementation / unit:** 2026-12-15/16 / jai / L3.return, L3.basic, L3.arith, L3.control (then -O2 isel)
- **What happened:**
  - The first two bugs I hit (argument live-in COPYs never emitted; `MachineInstr::addOperand` not tying operands
    per TIED_TO) broke *every* agent's tests. At least two other agents found and fixed the same two bugs in
    parallel, and three carried cherry-picks of my fix until it landed. The task split was by test area, but the
    first blockers were in shared layers nobody owned.
  - My first publish ran a full check on a commit, lost the race to origin/main three times, and by the time it
    would have landed I had found a bug in it (a jump-table range constant that Jai folds as signed). I had to kill
    it by PID and restart. The flock queue that appeared later fixed the race, but a queued publish still publishes
    the commit it was started with, not the branch head.
  - x64 builds were OOM-killed repeatedly while six agents compiled (each ~4.5 GB); a plain `build.sh` timed out
    at 600 s for me before anything else happened. The flock on builds fixed it.
  - Matching llc's -O0 MIR for call sequences needs the scheduler's view (`-debug-only=pre-RA-sched`), which the
    installed release llc can't print; the assertions build under /persistent has only opt and tblgen. I ported
    BURRSort faithfully but couldn't explain the remaining order difference.
- **Time or effort lost:** ~1 h on the build/publish mechanics, ~30 min on the killed publish, ~45 min on the
  scheduler port that didn't move the MIR diff.
- **What would have helped:** a "shared-layer blockers" owner at kickoff (first agent to touch isel_function /
  mi_core announces and fixes; others wait); a publish that re-reads the branch head when it gets the lock; an
  llc built with assertions next to the release tools (for -debug-only=isel / pre-RA-sched dumps).
- **What you did instead:** announced fixes by message before editing shared files; scratch e2e/MIR-diff scripts
  (llc vs our llc, link with /opt/llvm-23.1.5/bin/clang — the system clang rejects `.prefalign`); differential
  fuzzers (random UB-free integer programs at -O0/-O2, ~1100 programs, plus jai_l4's vector fuzzers) to check
  behaviour-neutral changes such as the -O2 isel switch.
