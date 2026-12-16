// The X86 memory folding table lookups. Ported from llvm/lib/Target/X86/X86InstrFoldTables.cpp (lookupFoldTableImpl,
// lookupTwoAddrFoldTable, lookupFoldTable, lookupBroadcastFoldTable, lookupUnfoldTable with X86MemUnfoldTable).
// The tables are generated: cgt_x86_fold_tables.jai (gen/gen_x86_fold_tables.py).

// lower_bound on key_op, then the TB_NO_FORWARD check (lookupFoldTableImpl). Returns null when not found.
x86_fold_table_find :: (table: [] X86_Fold_Entry, key: u32, check_forward := true) -> *X86_Fold_Entry {
    lo := 0; hi := table.count;
    while lo < hi {
        mid := (lo + hi) / 2;
        if table[mid].key_op < key lo = mid + 1; else hi = mid;
    }
    if lo < table.count && table[lo].key_op == key && (!check_forward || !(table[lo].flags & TB_NO_FORWARD)) return *table[lo];
    return null;
}

// lookupTwoAddrFoldTable(RegOp)
x86_lookup_two_addr_fold_table :: (reg_op: u32) -> *X86_Fold_Entry { return x86_fold_table_find(X86_FOLD_TABLE2_ADDR, reg_op); }

// lookupFoldTable(RegOp, OpNum): the memory form of reg_op with operand op_num folded (dst_op), or null
x86_lookup_fold_table :: (reg_op: u32, op_num: u32) -> *X86_Fold_Entry {
    if op_num == {
        case 0; return x86_fold_table_find(X86_FOLD_TABLE0, reg_op);
        case 1; return x86_fold_table_find(X86_FOLD_TABLE1, reg_op);
        case 2; return x86_fold_table_find(X86_FOLD_TABLE2, reg_op);
        case 3; return x86_fold_table_find(X86_FOLD_TABLE3, reg_op);
        case 4; return x86_fold_table_find(X86_FOLD_TABLE4, reg_op);
    }
    return null;
}

// lookupBroadcastFoldTable(RegOp, OpNum)
x86_lookup_broadcast_fold_table :: (reg_op: u32, op_num: u32) -> *X86_Fold_Entry {
    if op_num == {
        case 1; return x86_fold_table_find(X86_FOLD_BROADCAST_TABLE1, reg_op);
        case 2; return x86_fold_table_find(X86_FOLD_BROADCAST_TABLE2, reg_op);
        case 3; return x86_fold_table_find(X86_FOLD_BROADCAST_TABLE3, reg_op);
        case 4; return x86_fold_table_find(X86_FOLD_BROADCAST_TABLE4, reg_op);
    }
    return null;
}

// X86MemUnfoldTable: memory opcode -> register opcode (key_op = the memory opcode, dst_op = the register opcode),
// flags | TB_INDEX_n (the folded operand) | TB_FOLDED_LOAD / TB_FOLDED_STORE; entries with TB_NO_REVERSE are left out.
x86_mem_unfold_table: [..] X86_Fold_Entry;

x86_build_mem_unfold_table :: () {
    add :: (t: [] X86_Fold_Entry, extra: u16) {
        for t if !(it.flags & TB_NO_REVERSE) array_add(*x86_mem_unfold_table, .{it.dst_op, it.key_op, it.flags | extra});
    }
    // Index 0, folded load and store, no alignment requirement.
    add(X86_FOLD_TABLE2_ADDR, TB_INDEX_0 | TB_FOLDED_LOAD | TB_FOLDED_STORE);
    add(X86_FOLD_TABLE0, TB_INDEX_0);   // Index 0, mix of loads and stores.
    add(X86_FOLD_TABLE1, TB_INDEX_1 | TB_FOLDED_LOAD);
    add(X86_FOLD_TABLE2, TB_INDEX_2 | TB_FOLDED_LOAD);
    add(X86_FOLD_TABLE3, TB_INDEX_3 | TB_FOLDED_LOAD);
    add(X86_FOLD_TABLE4, TB_INDEX_4 | TB_FOLDED_LOAD);
    add(X86_FOLD_BROADCAST_TABLE1, TB_INDEX_1 | TB_FOLDED_LOAD);
    add(X86_FOLD_BROADCAST_TABLE2, TB_INDEX_2 | TB_FOLDED_LOAD);
    add(X86_FOLD_BROADCAST_TABLE3, TB_INDEX_3 | TB_FOLDED_LOAD);
    add(X86_FOLD_BROADCAST_TABLE4, TB_INDEX_4 | TB_FOLDED_LOAD);
    // array_pod_sort by the memory opcode (unique)
    quick_sort(x86_mem_unfold_table, (a: X86_Fold_Entry, b: X86_Fold_Entry) -> s64 {
        if a.key_op < b.key_op return -1;
        if a.key_op > b.key_op return 1;
        return 0;
    });
}

// lookupUnfoldTable(MemOp): dst_op is the register form, flags & TB_INDEX_MASK the folded operand index
x86_lookup_unfold_table :: (mem_op: u32) -> *X86_Fold_Entry {
    if x86_mem_unfold_table.count == 0 x86_build_mem_unfold_table();
    return x86_fold_table_find(x86_mem_unfold_table, mem_op, check_forward = false);
}

// llc -jai-fold-table-selftest: a few lookups in both directions
x86_fold_table_selftest :: () {
    show :: (what: string, e: *X86_Fold_Entry) {
        if !e { print("% -> none\n", what); return; }
        print("% -> % (flags 0x%)\n", what, x86_opcode_name(e.dst_op), formatInt(e.flags, base = 16));
    }
    show("fold CMP32rr op1", x86_lookup_fold_table(X86.CMP32rr, 1));
    show("fold ADD32rr op2", x86_lookup_fold_table(X86.ADD32rr, 2));
    show("fold MOV32rr op0", x86_lookup_fold_table(X86.MOV32rr, 0));
    show("fold2addr ADD32ri", x86_lookup_two_addr_fold_table(X86.ADD32ri));
    show("unfold CMP32rm", x86_lookup_unfold_table(X86.CMP32rm));
    show("unfold ADD64rm", x86_lookup_unfold_table(X86.ADD64rm));
    show("unfold CMP8mi", x86_lookup_unfold_table(X86.CMP8mi));
    show("unfold ADD32mi", x86_lookup_unfold_table(X86.ADD32mi));
    show("unfold MULSDrm", x86_lookup_unfold_table(X86.MULSDrm));
}
