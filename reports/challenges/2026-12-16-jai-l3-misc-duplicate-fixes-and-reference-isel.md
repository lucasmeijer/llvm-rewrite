# Six backend agents on shared layers: duplicated fixes, starved builds, and which llc is "the reference"

- **Date / implementation / unit:** 2026-12-15/16 / jai / L3.misc, L3.test-suite (then -O0/-O2 triage)
- **What happened:**
  - The same shared-layer bug was fixed three times in parallel: EmitLiveInCopies + TIED_TO operands (me and
    jai_l3_arith, ~1 h apart, then mem landed it), extractvalue/insertvalue (me and jai_l3_mem), llvm.ptrmask (me and
    someone else: my rebase hit a "Duplicate case" compile error after the publish had already queued). Nobody had a
    place to say "I am fixing X in shared file Y" except ad-hoc messages, which arrive after the work is done.
  - For ~1 h every x64 build was OOM-killed (6 concurrent 2–4 GB compiles in a 12 GB cgroup) and publishes thrashed
    (each push restarted every other 20-minute check). Both were fixed mid-session (flock on the compile, a publish
    queue), after which throughput was fine.
  - The roadmap says the reference is "llc -O0", and the triage advice is "diff against llc -O0 -fast-isel=false".
    These disagree on gcc-torture pr64242 (__builtin_longjmp through a frame-index buffer): LLVM's own SelectionDAG
    path miscompiles it (reloads RBP, then addresses the buffer off the new RBP) while the default FastISel path is
    correct. A faithful port of the DAG path therefore fails ::run.
- **Time or effort lost:** ~1.5 h on the duplicate fixes and rebase conflicts around them, ~1 h of blocked builds,
  ~15 min understanding pr64242.
- **What would have helped:** a tiny claims file (e.g. `reports/claims.txt`, or a harness command) where an agent
  writes "file:function – what – who" before touching a shared layer, checked by the others before starting; and a
  sentence in docs/testing.md that ::run compares against plain `llc` (FastISel at -O0), so a DAG-path port may need
  FastISel-equivalent deviations where LLVM's DAG path is itself wrong.
- **What you did instead:** messaged owners before each shared edit (worked once the habit set in), ran random-input
  fuzzers against llc for every lowering I added (shuffles, shifts, reductions), and for pr64242 deviated from the
  port with a commented FastISel-style LEA of the buffer address (NOTES.md records it).
