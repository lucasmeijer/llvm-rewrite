; @error: -disable-upgrade-debug-info -passes=verify
; An unknown call edge hotness.
^0 = module: (path: "a.o", hash: (0, 0, 0, 0, 0))
^1 = gv: (guid: 1, summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0), insts: 1, calls: ((callee: ^2, hotness: lukewarm)))))
^2 = gv: (guid: 2)
