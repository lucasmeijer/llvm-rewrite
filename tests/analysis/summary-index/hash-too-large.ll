; @error: -disable-upgrade-debug-info -passes=verify
; A module hash word that does not fit in 32 bits.
^0 = module: (path: "a.o", hash: (0, 4294967296, 0, 0, 0))
