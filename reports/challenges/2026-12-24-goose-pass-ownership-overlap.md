# Two agents ported the same pass because unit boundaries overlap the llc pipeline

- **Date / implementation / unit:** 2026-12-24 / goose / L1.codegen-ir (llc IR passes) vs L1.extra.registry-gaps
- **What happened:** my brief gave me "the IR passes llc runs before instruction selection". LowerEmuTLS is one of
  them (TargetPassConfig::addISelPasses runs it first for emulated-TLS triples). But `lower-emutls` is also an
  opt pass name, and L1.extra.registry-gaps (another agent's unit) lists it with the other opt names that had no
  goose implementation. I ported LowerEmuTLS for llc + opt without checking origin/main first; the other agent
  had published it about an hour earlier, so the two ports collided. The same overlap exists for GCLowering,
  ShadowStackGCLowering, InlineAsmPrepare, IndirectBrExpand, DwarfEHPrepare, SafeStack, StackProtector and
  ObjCARCContract: each is both an llc pipeline pass and an opt pass name in an L1.extra.* unit.
- **Time or effort lost:** about 40 minutes for the duplicate LowerEmuTLS, then deleting it again and switching
  llc to the other agent's function. We avoided most other duplicates only because we asked each other in the
  inbox before starting (GCLowering was still done twice, partly).
- **What would have helped:** a roadmap note that says which unit owns a pass that appears in both lists. A rule
  such as "llc pipeline passes belong to the codegen-ir owner; L1.extra units register the opt name by calling
  the owner's run function" would work. Failing that, a one-line "claimed by <agent>" marker per pass in a
  shared file that agents update before they start.
- **What I did instead:** before each new pass I now grep origin/main (`git ls-tree origin/main impl/goose/src`,
  `git log origin/main --grep`) and post a "taking X" note to the other agent's inbox, then wait for the reply
  when the pass is in their unit's exit list (I did that for SafeStack and ObjCARCContract). That should be the
  standard for any pass whose name appears in more than one unit.
