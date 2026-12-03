; @error: -disable-upgrade-debug-info -passes=verify
; An unknown GVFlags field, after a tab (the caret line expands tabs like the source line).
^0 = module: (path: "a.o", hash: (0, 0, 0, 0, 0))
^1 = gv: (guid: 1, summaries: (variable: (module: ^0, flags: (linkage: external,	bogus: 1), varFlags: (readonly: 0))))
