; @error: -disable-upgrade-debug-info -passes=verify
; A typeTests reference to a type id entry that does not exist.
^0 = module: (path: "a.o", hash: (0, 0, 0, 0, 0))
^1 = gv: (guid: 1, summaries: (function: (module: ^0, flags: (linkage: external, visibility: default, notEligibleToImport: 0, live: 0, dsoLocal: 0), insts: 1, typeIdInfo: (typeTests: (^7)))))
