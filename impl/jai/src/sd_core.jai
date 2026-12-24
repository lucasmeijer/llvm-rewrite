// SelectionDAG core: SDNode / SDValue / SDUse in flat tables, the CSE map, getNode with its folds, the node
// constructors (getConstant, getRegister, getCopyToReg, getLoad, ...), RAUW, node deletion, topological order.
// Ports llvm/lib/CodeGen/SelectionDAG/SelectionDAG.cpp and llvm/include/llvm/CodeGen/SelectionDAG{,Nodes}.h.
// The dump format (SDNode::print, SelectionDAG::dump) is in sd_dump.jai.
//
// A node is a u32 index into the struct-of-arrays in `Sel_Dag` (n_*). Operands are contiguous use rows (u_*):
// operand i of node n is use row n_ops[n] + i. Every use row is also linked into the use list of the node it
// refers to (next/prev, head = n_first_use), new uses at the front as SDUse::addToList. AllNodes is the
// doubly linked list n_prev/n_next (dag.first/dag.last) in creation order. Opcodes are ISD_* (u32); a machine
// opcode is stored as ~opc (high bit set), as LLVM's NodeType = ~MachineOpcode. Value types are MVT_* (u32).
// Per-kind payloads (ConstantSDNode, RegisterSDNode, ...) are n_aux / n_aux2; memory nodes use n_mmo/n_mem_vt.
// Instead of DAGUpdateListener, every NodeDeleted(N, E) event is appended to dag.deleted_log (E = SD_NULL_NODE
// when there is no replacement); a client that cares records dag.deleted_log.count and scans the new entries.

SD_NULL_NODE :: 0xFFFF_FFFF;

SDValue :: struct {
    node: u32 = SD_NULL_NODE;
    res:  u32;
}
SD_NULL :: SDValue.{};

sd_is_null :: inline (v: SDValue) -> bool { return v.node == SD_NULL_NODE; }
operator == :: inline (a: SDValue, b: SDValue) -> bool { return a.node == b.node && a.res == b.res; }

// SDNodeFlags (SelectionDAGNodes.h) bit values
SDF_NUW :: 1 << 0; SDF_NSW :: 1 << 1; SDF_EXACT :: 1 << 2; SDF_DISJOINT :: 1 << 3; SDF_NONNEG :: 1 << 4;
SDF_NNAN :: 1 << 5; SDF_NINF :: 1 << 6; SDF_NSZ :: 1 << 7; SDF_ARCP :: 1 << 8; SDF_CONTRACT :: 1 << 9;
SDF_AFN :: 1 << 10; SDF_REASSOC :: 1 << 11; SDF_NOFPEXCEPT :: 1 << 12; SDF_UNPREDICTABLE :: 1 << 13;
SDF_SAMESIGN :: 1 << 14; SDF_INBOUNDS :: 1 << 15;
// SDNodeFlags::FastMathFlags
SDF_FAST_MATH :: SDF_NNAN | SDF_NINF | SDF_NSZ | SDF_ARCP | SDF_CONTRACT | SDF_AFN | SDF_REASSOC;
SD_FLAGS_FROM_INSERTER :: 0xFFFF_FFFF;   // (sd_get_node_vts: no flags given, use dag.inserter_flags)

// ISD::CondCode, ISD::LoadExtType, ISD::MemIndexedMode: ISD.SETEQ.., ISD.NON_EXTLOAD.., ISD.UNINDEXED.. (cgt_isd.jai)


// n_sub bits (LoadSDNodeBits / StoreSDNodeBits / ConstantSDNode opaque)
SUB_EXT_MASK   :: 0x3;     // load: ISD::LoadExtType
SUB_TRUNC      :: 0x4;     // store: isTruncatingStore
SUB_IDX_SHIFT  :: 4;       // bits 4..6: ISD::MemIndexedMode
SUB_OPAQUE     :: 0x80;    // constant: isOpaque

// MachineMemOperand flags (MachineMemOperand.h)
SD_MMO_LOAD :: 1; SD_MMO_STORE :: 2; SD_MMO_VOLATILE :: 4; SD_MMO_NONTEMPORAL :: 8; SD_MMO_DEREFERENCEABLE :: 16;
SD_MMO_INVARIANT :: 32;

// MachineMemOperand. STUB (jai_cg_sdag) until jai_cg_mir has its own table; the DAG keeps these rows.
Sd_Mem_Operand :: struct {
    ptr: Value_Id = NONE;      // MachinePointerInfo::V (IR value), NONE = none
    fi: s32 = -0x8000_0000;        // MachinePointerInfo for a fixed stack slot (FixedStack pseudo value), -2^31 = none
    offset: s64;
    flags: u32;
    size: u64;                 // bytes (LocationSize)
    align: u64;                // base alignment in bytes
    ordering: u8;              // AtomicOrdering (the success ordering of a cmpxchg)
    failure_ordering: u8;      // cmpxchg failure ordering
    sync_scope: u8 = 1;        // SyncScope::ID (SingleThread 0, System 1)
    aa_tbaa: Md_Id = NONE;
    ranges: Md_Id = NONE;
    psv: Mmo_Ptr_Kind;         // PseudoSourceValue kind when ptr/fi are none (CONSTANT_POOL, GOT, JUMP_TABLE, STACK)
}

// SDDbgValue and SDNodeExtraInfo are not ported yet.

Sd_Cse_Slot :: struct {
    gen: u32;                 // live in this DAG only when == Sel_Dag.cse_gen
    hash: u32;
    node: u32;                // SD_CSE_TOMB = removed
}
SD_CSE_TOMB :: 0xFFFF_FFFE;
Sd_Key :: struct {
    w: [..] u32;
    hash: u32;
    hashed: bool;
}

SD_VT2_CACHE :: 256;
Sd_Use :: struct {
    node: u32;
    res:  u32;
    user: u32;
    next: u32;
    prev: u32;
}

Sel_Dag :: struct {
    // MorphNodeTo's DeadNodeSet / DeadNodes (kept across calls so their memory is reused)
    morph_dead_candidates: [..] u32;
    morph_dead: [..] u32;
    // nodes (SoA)
    n_opc:   [..] u32;
    n_vts:   [..] u32;        // SDVTList id
    n_ops:   [..] u32;        // first operand use row
    n_nops:  [..] u32;
    n_first_use: [..] u32;    // head of the use list (SD_NULL_NODE = no uses)
    n_id:    [..] s32;        // NodeId
    n_order: [..] u32;        // IROrder
    n_flags: [..] u32;        // SDNodeFlags
    n_aux:   [..] u64;        // payload: constant (low word) / reg / FI / MBB / Value_Id / cc / vt / mask id / symbol id
    n_aux2:  [..] u64;        // payload: constant high word / offset / target flags
    n_sub:   [..] u8;         // SUB_* bits
    n_mmo:   [..] u32;        // memory nodes: Sd_Mem_Operand row; machine nodes: start in memref_pool
    n_nmmo:  [..] u32;        // machine nodes: number of memrefs
    n_mem_vt: [..] MVT;       // MemSDNode::MemoryVT
    n_prev:  [..] u32;        // AllNodes list
    n_next:  [..] u32;
    n_key_off: [..] u32;      // CSE map key: words key_pool[off .. off+len-1] (len 0 = not in the CSE map)
    n_key_len: [..] u32;
    n_key_hash: [..] u32;
    node_cap: s64;            // capacity reserved in every n_* array (sd_new_node_row writes rows without array_add)
    first: u32 = SD_NULL_NODE;
    last:  u32 = SD_NULL_NODE;
    num_nodes: u32;           // allnodes_size()

    // use rows: user's operand pointing at (node, res), linked into node's use list (one row = one SDUse; a use-list
    // walk reads node/res/user/next together, so they share a row)
    uses: [..] Sd_Use;

    // interned value type lists
    vt_pool: [..] MVT;
    vtl_start: [..] u32;
    vtl_count: [..] u32;
    vtl_map: Table(string, u32, given_hash_function = symtab_str_hash);
    vt2_cache: [SD_VT2_CACHE] struct { a: u32; b: u32; id: u32; };   // (a, b) -> id + 1 (sd_get_vt_list_arr)
    vt1_ids: [..] u32;        // single-VT lists by MVT: id + 1 (sd_get_vt_list_arr)   // (word-at-a-time hash: keys are u32 rows)

    // the CSE map (FoldingSet): open addressing over (hash, node); a slot is live only when its gen is cse_gen, so
    // sd_reset empties it by bumping cse_gen instead of clearing it. Keys are u32 words in key_pool.
    cse_slots: [] Sd_Cse_Slot;
    cse_gen: u32 = 1;
    cse_used: s64;            // slots of this generation that are live or tombstones
    ckey: Sd_Key;             // the key being built (sd_key_build)
    key_pool: [..] u32;
    key: Key;                 // VT list keys

    mmos: [..] Sd_Mem_Operand;
    memref_pool: [..] u32;
    reg_masks: [..] [] u32;   // RegisterMask payloads (n_aux = index)
    symbols: [..] string;     // ExternalSymbol names (n_aux = index)
    symbol_map: Table(string, u32);

    entry: SDValue;           // EntryNode
    root: SDValue;
    deleted_log: [..] struct { n: u32; e: u32; };
    // DAGUpdateListener events for a listening client (the type legalizer's NodeUpdateListener), recorded only while
    // listen_events is set: NodeDeleted(N, E) with E != SD_NULL_NODE from a CSE merge, NodeUpdated(N) with
    // e == SD_NULL_NODE, in the order LLVM's listeners would see them
    listen_events: bool;
    events: [..] struct { n: u32; e: u32; };
    // SelectionDAG::FlagInserter: the flags of nodes created by the getNode forms that take no flags (0 = none)
    inserter_flags: u32;
    shuffle_masks: [..] [] s32;   // VECTOR_SHUFFLE masks (n_aux = index; sd_vector.jai)   // DAGUpdateListener::NodeDeleted(N, E)
    isel_pos: u32 = SD_NULL_NODE;   // SelectionDAGISel's ISelUpdater: advanced past a node before it is unlinked
    new_nodes_must_have_legal_types: bool;
    cur_order: u32;           // SDLoc IROrder used for new nodes (SelectionDAGBuilder::getCurSDLoc)
    xl: *X86_Lowering;        // TargetLowering + subtarget
    mf: u32 = NONE;           // MachineFunction (jai_cg_mir's id)
    vtl_strings: Arena;       // vtl_map keys (kept across sd_reset, like the VT lists)
    strings: Arena;           // CSE keys, symbol names, shuffle masks: released by sd_reset / sd_free
}

// ---------------------------------------------------------------- accessors

sd_opc :: inline (dag: *Sel_Dag, n: u32) -> u32 { return dag.n_opc[n]; }
sd_vopc :: inline (dag: *Sel_Dag, v: SDValue) -> u32 { return dag.n_opc[v.node]; }
sd_nops :: inline (dag: *Sel_Dag, n: u32) -> u32 { return dag.n_nops[n]; }
sd_op :: inline (dag: *Sel_Dag, n: u32, i: u32) -> SDValue {
    u := dag.n_ops[n] + i;
    return .{ dag.uses[u].node, dag.uses[u].res };
}
sd_nvals :: inline (dag: *Sel_Dag, n: u32) -> u32 { return dag.vtl_count[dag.n_vts[n]]; }
sd_node_vt :: inline (dag: *Sel_Dag, n: u32, i: u32) -> MVT { return dag.vt_pool[dag.vtl_start[dag.n_vts[n]] + i]; }
sd_vt :: inline (dag: *Sel_Dag, v: SDValue) -> MVT { return sd_node_vt(dag, v.node, v.res); }
sd_vtlist_vts :: (dag: *Sel_Dag, l: u32) -> [] MVT {
    r: [] MVT; r.data = dag.vt_pool.data + dag.vtl_start[l]; r.count = dag.vtl_count[l]; return r;
}
sd_is_machine_opcode :: inline (opc: u32) -> bool { return (opc & 0x8000_0000) != 0; }
sd_machine_opcode :: inline (dag: *Sel_Dag, n: u32) -> u32 { return ~dag.n_opc[n]; }
sd_is_target_opcode :: (opc: u32) -> bool { return !sd_is_machine_opcode(opc) && opc >= ISD.BUILTIN_OP_END; }
sd_use_empty :: inline (dag: *Sel_Dag, n: u32) -> bool { return dag.n_first_use[n] == SD_NULL_NODE; }
sd_has_one_use :: (dag: *Sel_Dag, n: u32) -> bool {
    u := dag.n_first_use[n];
    return u != SD_NULL_NODE && dag.uses[u].next == SD_NULL_NODE;
}
sd_num_uses :: (dag: *Sel_Dag, n: u32) -> u32 {
    c: u32; u := dag.n_first_use[n];
    while u != SD_NULL_NODE { c += 1; u = dag.uses[u].next; }
    return c;
}
// SDNode::hasNUsesOfValue
sd_has_n_uses_of_value :: (dag: *Sel_Dag, n: u32, nuses: u32, value: u32) -> bool {
    c: u32; u := dag.n_first_use[n];
    while u != SD_NULL_NODE {
        if dag.uses[u].res == value { if c == nuses return false; c += 1; }
        u = dag.uses[u].next;
    }
    return c == nuses;
}
sd_value_has_one_use :: (dag: *Sel_Dag, v: SDValue) -> bool { return sd_has_n_uses_of_value(dag, v.node, 1, v.res); }
// SDNode::users(): the user of each use, in use-list order (a user appears once per operand)
sd_users :: (dag: *Sel_Dag, n: u32) -> [] u32 {
    c := 0;
    u := dag.n_first_use[n];
    while u != SD_NULL_NODE { c += 1; u = dag.uses[u].next; }
    out: [] u32;
    if c == 0 return out;
    out.data = cast(*u32) alloc(c * size_of(u32),, temp);   // (sized once: no growth)
    out.count = c;
    u = dag.n_first_use[n];
    i := 0;
    while u != SD_NULL_NODE { out.data[i] = dag.uses[u].user; i += 1; u = dag.uses[u].next; }
    return out;
}
// AllNodes in list order (a temp copy: safe against modification while iterating)
sd_all_nodes :: (dag: *Sel_Dag) -> [] u32 {
    out: [..] u32; out.allocator = temp;
    array_reserve(*out, dag.num_nodes);
    n := dag.first;
    while n != SD_NULL_NODE { array_add(*out, n); n = dag.n_next[n]; }
    return out;
}

sd_is_constant :: inline (dag: *Sel_Dag, v: SDValue) -> bool {
    o := dag.n_opc[v.node]; return o == ISD.Constant || o == ISD.TargetConstant;
}
sd_const_zext :: inline (dag: *Sel_Dag, n: u32) -> u64 { return dag.n_aux[n]; }
sd_const_sext :: (dag: *Sel_Dag, n: u32) -> s64 {
    bits := mvt_size_in_bits(sd_node_vt(dag, n, 0));
    x := dag.n_aux[n];
    if bits >= 64 || bits == 0 return cast,no_check(s64) x;
    sh := 64 - bits;
    return (cast,no_check(s64) (x << sh)) >> sh;
}
sd_is_opaque :: inline (dag: *Sel_Dag, n: u32) -> bool { return (dag.n_sub[n] & SUB_OPAQUE) != 0; }
sd_cond_code :: inline (dag: *Sel_Dag, v: SDValue) -> u32 { return cast(u32) dag.n_aux[v.node]; }
sd_reg :: inline (dag: *Sel_Dag, n: u32) -> u32 { return cast(u32) dag.n_aux[n]; }
sd_frame_index :: inline (dag: *Sel_Dag, n: u32) -> s32 { return cast,no_check(s32) dag.n_aux[n]; }
sd_load_ext_type :: inline (dag: *Sel_Dag, n: u32) -> u32 { return dag.n_sub[n] & SUB_EXT_MASK; }
sd_is_trunc_store :: inline (dag: *Sel_Dag, n: u32) -> bool { return (dag.n_sub[n] & SUB_TRUNC) != 0; }
sd_indexed_mode :: inline (dag: *Sel_Dag, n: u32) -> u32 { return (dag.n_sub[n] >> SUB_IDX_SHIFT) & 7; }
sd_mmo :: inline (dag: *Sel_Dag, n: u32) -> *Sd_Mem_Operand { return *dag.mmos[dag.n_mmo[n]]; }

sd_is_mem_opcode :: (opc: u32) -> bool {
    return opc == ISD.LOAD || opc == ISD.STORE || (opc >= ISD.ATOMIC_CMP_SWAP && opc <= ISD.ATOMIC_STORE && opc != ISD.ATOMIC_FENCE)
        || opc == ISD.ATOMIC_LOAD || opc == ISD.ATOMIC_STORE || opc == ISD.PREFETCH;
}

// ---------------------------------------------------------------- init

// A fresh, empty DAG for the next block that keeps the previous DAG's memory (SelectionDAG::clear): every
// resizable array keeps its capacity, the hash tables keep theirs unless they are much bigger than what was in
// them, the strings arena keeps its blocks. Scalar fields go back to their defaults. (A fresh `.{}` per block
// leaked every DAG: llc's RSS grew with the module, 14x LLVM's on SPASS.) With JAI_TEMP_POISON=1 the old
// contents are overwritten with 0xA5 first, so a stale use of a previous block's DAG shows up.
sd_reset :: (dag: *Sel_Dag) {
    if ptemp_poison < 0 ptemp_poison = ifx tp_c_getenv("JAI_TEMP_POISON") then 1 else 0;
    // Every member not in SD_RESET_KEEP: a resizable array is emptied (its memory kept), anything else gets its
    // default value. The code is generated at compile time from Sel_Dag's members (no per-reset reflection).
    #insert #run sd_reset_code();
    // the CSE map: a new generation empties it without touching its slots
    dag.cse_gen += 1;
    if dag.cse_gen == 0 { memset(dag.cse_slots.data, 0, dag.cse_slots.count * size_of(Sd_Cse_Slot)); dag.cse_gen = 1; }
    dag.ckey.w.count = 0;
    sd_table_clear(*dag.symbol_map);
    arena_reset_keep(*dag.strings);
}
// kept by sd_reset: the interned VT lists (a list's id only has to be stable inside one DAG), the CSE slots, the
// key builders and arenas, the target
SD_RESET_KEEP :: string.["vt_pool", "vtl_start", "vtl_count", "vt1_ids", "vtl_map", "vt2_cache", "vtl_strings", "node_cap",
                         "cse_slots", "cse_gen", "ckey", "symbol_map", "key", "strings", "xl", "mf"];
sd_reset_default: Sel_Dag;   // (never written: the default member values)
sd_reset_code :: () -> string {
    sb: String_Builder;
    ti := type_info(Sel_Dag);
    for m: ti.members {
        if m.flags & .CONSTANT continue;
        keep := false;
        for SD_RESET_KEEP if it == m.name keep = true;
        if keep continue;
        if m.type.type == .ARRAY && (cast(*Type_Info_Array) m.type).array_type == .RESIZABLE {
            print_to_builder(*sb, "if ptemp_poison > 0 && dag.%1.data memset(dag.%1.data, 0xA5, dag.%1.count * size_of(type_of(dag.%1.data.*)));\n", m.name);
            print_to_builder(*sb, "dag.%1.count = 0;\n", m.name);
        } else {
            print_to_builder(*sb, "dag.%1 = sd_reset_default.%1;\n", m.name);
        }
    }
    return builder_to_string(*sb);
}

// empties a table, keeping its memory unless it is much bigger than what was in it (clearing costs its capacity)
sd_table_clear :: (t: *$T) {
    if t.allocated > 1024 && t.count * 8 < t.allocated table_reset(t);
    else table_reset_keeping_memory(t);
}

// releases all of a DAG's memory (the DAG is empty and reusable afterwards)
sd_free :: (dag: *Sel_Dag) {
    ti := type_info(Sel_Dag);
    for m: ti.members {
        if m.type.type != .ARRAY || (cast(*Type_Info_Array) m.type).array_type != .RESIZABLE continue;
        array_free((cast(*[..] u8) ((cast(*u8) dag) + m.offset_in_bytes)).*);
    }
    table_reset(*dag.vtl_map); table_reset(*dag.symbol_map);
    array_free(dag.key.buf);
    array_free(dag.ckey.w);
    if dag.cse_slots.data free(dag.cse_slots.data);
    arena_release(*dag.strings);
    arena_release(*dag.vtl_strings);
    xl := dag.xl; mf := dag.mf;
    dag.* = .{};
    dag.xl = xl; dag.mf = mf;
}

sd_init :: (dag: *Sel_Dag) {
    // SelectionDAG::SelectionDAG: EntryNode(ISD::EntryToken, 0, DebugLoc(), getVTList(MVT::Other, MVT::Glue))
    vts := sd_get_vt_list(dag, MVT.Other, MVT.Glue);
    n := sd_new_node(dag, ISD.EntryToken, vts, .[]);
    dag.entry = .{ n, 0 };
    dag.root = dag.entry;
}

sd_get_entry_node :: inline (dag: *Sel_Dag) -> SDValue { return dag.entry; }
sd_get_root :: inline (dag: *Sel_Dag) -> SDValue { return dag.root; }
sd_set_root :: inline (dag: *Sel_Dag, v: SDValue) { dag.root = v; }

// ---------------------------------------------------------------- VT lists

sd_get_vt_list :: inline (dag: *Sel_Dag, vts: .. MVT) -> u32 {
    if vts.count == 1 {   // the single-VT cache, inline (most nodes)
        m := cast(s64) vts[0];
        if m < dag.vt1_ids.count { id := dag.vt1_ids[m]; if id return id - 1; }
    }
    return sd_get_vt_list_arr(dag, vts);
}
sd_get_vt_list_arr :: (dag: *Sel_Dag, vts: [] MVT) -> u32 {
    // single-VT lists (most nodes) are cached by MVT: id + 1, 0 = not interned yet
    if vts.count == 1 && cast(s64) vts[0] < cast(s64) MVT.VALUETYPE_SIZE {
        m := cast(s64) vts[0];
        if m < dag.vt1_ids.count && dag.vt1_ids[m] return dag.vt1_ids[m] - 1;
        id := sd_get_vt_list_arr_slow(dag, vts);
        if m >= dag.vt1_ids.count {
            old := dag.vt1_ids.count;
            array_resize(*dag.vt1_ids, cast(s64) MVT.VALUETYPE_SIZE, initialize = false);
            memset(dag.vt1_ids.data + old, 0, (dag.vt1_ids.count - old) * size_of(u32));
        }
        dag.vt1_ids[m] = id + 1;
        return id;
    }
    if vts.count == 2 {   // two-VT lists (value + chain, value + glue, ...): a small direct-mapped cache
        a := cast(u32) vts[0]; b := cast(u32) vts[1];
        e := *dag.vt2_cache[(a * 31 + b) & (SD_VT2_CACHE - 1)];
        if e.id && e.a == a && e.b == b return e.id - 1;
        id := sd_get_vt_list_arr_slow(dag, vts);
        e.a = a; e.b = b; e.id = id + 1;
        return id;
    }
    return sd_get_vt_list_arr_slow(dag, vts);
}
sd_key_copy :: inline (dag: *Sel_Dag, k: *Key) -> string { return copy_string(key_view(k),, allocator = arena_allocator(*dag.strings)); }
sd_get_vt_list_arr_slow :: (dag: *Sel_Dag, vts: [] MVT) -> u32 {
    k := *dag.key; key_reset(k);
    for vts key_u32(k, cast(u32) it);
    found, id := table_find(*dag.vtl_map, key_view(k));
    if found return id;
    id = cast(u32) dag.vtl_start.count;
    array_add(*dag.vtl_start, cast(u32) dag.vt_pool.count);
    array_add(*dag.vtl_count, cast(u32) vts.count);
    for vts array_add(*dag.vt_pool, it);
    table_set(*dag.vtl_map, copy_string(key_view(k),, allocator = arena_allocator(*dag.vtl_strings)), id);
    return id;
}

// ---------------------------------------------------------------- node creation and use lists

sd_use_add_to_list :: (dag: *Sel_Dag, u: u32) {
    n := dag.uses[u].node;
    h := dag.n_first_use[n];
    dag.uses[u].next = h;
    dag.uses[u].prev = SD_NULL_NODE;
    if h != SD_NULL_NODE dag.uses[h].prev = u;
    dag.n_first_use[n] = u;
}
sd_use_remove_from_list :: (dag: *Sel_Dag, u: u32) {
    n := dag.uses[u].node;
    if n == SD_NULL_NODE return;
    p := dag.uses[u].prev; x := dag.uses[u].next;
    if p != SD_NULL_NODE dag.uses[p].next = x; else dag.n_first_use[n] = x;
    if x != SD_NULL_NODE dag.uses[x].prev = p;
    dag.uses[u].next = SD_NULL_NODE; dag.uses[u].prev = SD_NULL_NODE;
}
// SDUse::set
sd_use_set :: (dag: *Sel_Dag, u: u32, v: SDValue) {
    sd_use_remove_from_list(dag, u);
    dag.uses[u].node = v.node; dag.uses[u].res = v.res;
    if v.node != SD_NULL_NODE sd_use_add_to_list(dag, u);
}

sd_alloc_uses :: (dag: *Sel_Dag, user: u32, ops: [] SDValue) -> u32 {
    start := dag.uses.count;
    end := start + ops.count;
    if end > dag.uses.allocated array_reserve(*dag.uses, max(end, dag.uses.allocated * 2, 256));
    dag.uses.count = end;
    us := dag.uses.data;
    fu := dag.n_first_use.data;
    for ops {
        u := start + it_index;
        r := *us[u];
        r.node = it.node; r.res = it.res; r.user = user; r.prev = SD_NULL_NODE;
        if it.node == SD_NULL_NODE { r.next = SD_NULL_NODE; continue; }
        // sd_use_add_to_list
        h := fu[it.node];
        r.next = h;
        if h != SD_NULL_NODE us[h].prev = cast(u32) u;
        fu[it.node] = cast(u32) u;
    }
    return cast(u32) start;
}

// every n_* array has capacity node_cap
sd_grow_node_arrays :: (dag: *Sel_Dag, need: s64) {
    cap := max(need, dag.node_cap * 2, 256);
    array_reserve(*dag.n_opc, cap); array_reserve(*dag.n_vts, cap); array_reserve(*dag.n_ops, cap);
    array_reserve(*dag.n_nops, cap); array_reserve(*dag.n_first_use, cap); array_reserve(*dag.n_id, cap);
    array_reserve(*dag.n_order, cap); array_reserve(*dag.n_flags, cap); array_reserve(*dag.n_aux, cap);
    array_reserve(*dag.n_aux2, cap); array_reserve(*dag.n_sub, cap); array_reserve(*dag.n_mmo, cap);
    array_reserve(*dag.n_nmmo, cap); array_reserve(*dag.n_mem_vt, cap); array_reserve(*dag.n_prev, cap);
    array_reserve(*dag.n_next, cap); array_reserve(*dag.n_key_off, cap); array_reserve(*dag.n_key_len, cap);
    array_reserve(*dag.n_key_hash, cap);
    dag.node_cap = cap;
}

// creates the node row (not in the CSE map, not yet in AllNodes: sd_insert_node does that)
sd_new_node_row :: (dag: *Sel_Dag, opc: u32, vts: u32, ops: [] SDValue) -> u32 {
    i := dag.n_opc.count;
    if i >= dag.node_cap sd_grow_node_arrays(dag, i + 1);
    c := i + 1;
    dag.n_opc.count = c; dag.n_opc.data[i] = opc;
    dag.n_vts.count = c; dag.n_vts.data[i] = vts;
    dag.n_ops.count = c; dag.n_ops.data[i] = 0;
    dag.n_nops.count = c; dag.n_nops.data[i] = cast(u32) ops.count;
    dag.n_first_use.count = c; dag.n_first_use.data[i] = SD_NULL_NODE;
    dag.n_id.count = c; dag.n_id.data[i] = -1;
    dag.n_order.count = c; dag.n_order.data[i] = dag.cur_order;
    dag.n_flags.count = c; dag.n_flags.data[i] = 0;
    dag.n_aux.count = c; dag.n_aux.data[i] = 0;
    dag.n_aux2.count = c; dag.n_aux2.data[i] = 0;
    dag.n_sub.count = c; dag.n_sub.data[i] = 0;
    dag.n_mmo.count = c; dag.n_mmo.data[i] = NONE;
    dag.n_nmmo.count = c; dag.n_nmmo.data[i] = 0;
    dag.n_mem_vt.count = c; dag.n_mem_vt.data[i] = .INVALID_SIMPLE_VALUE_TYPE;
    dag.n_prev.count = c; dag.n_prev.data[i] = SD_NULL_NODE;
    dag.n_next.count = c; dag.n_next.data[i] = SD_NULL_NODE;
    dag.n_key_off.count = c; dag.n_key_off.data[i] = 0;
    dag.n_key_len.count = c; dag.n_key_len.data[i] = 0;
    dag.n_key_hash.count = c; dag.n_key_hash.data[i] = 0;
    n := cast(u32) i;
    dag.n_ops.data[i] = sd_alloc_uses(dag, n, ops);
    return n;
}

// SelectionDAG::InsertNode: AllNodes.push_back
sd_insert_node :: (dag: *Sel_Dag, n: u32) {
    dag.n_prev[n] = dag.last;
    dag.n_next[n] = SD_NULL_NODE;
    if dag.last != SD_NULL_NODE dag.n_next[dag.last] = n; else dag.first = n;
    dag.last = n;
    dag.num_nodes += 1;
}
sd_allnodes_remove :: (dag: *Sel_Dag, n: u32) {
    if dag.isel_pos == n dag.isel_pos = dag.n_next[n];
    sd_allnodes_unlink(dag, n);
}
sd_allnodes_unlink :: (dag: *Sel_Dag, n: u32) {
    p := dag.n_prev[n]; x := dag.n_next[n];
    if p != SD_NULL_NODE dag.n_next[p] = x; else dag.first = x;
    if x != SD_NULL_NODE dag.n_prev[x] = p; else dag.last = p;
    dag.n_prev[n] = SD_NULL_NODE; dag.n_next[n] = SD_NULL_NODE;
    dag.num_nodes -= 1;
}
// AllNodes.insert(pos, n): before pos (SD_NULL_NODE = at the end)
sd_allnodes_insert_before :: (dag: *Sel_Dag, pos: u32, n: u32) {
    if pos == SD_NULL_NODE { sd_insert_node(dag, n); return; }
    p := dag.n_prev[pos];
    dag.n_prev[n] = p; dag.n_next[n] = pos;
    dag.n_prev[pos] = n;
    if p != SD_NULL_NODE dag.n_next[p] = n; else dag.first = n;
    dag.num_nodes += 1;
}

sd_new_node :: (dag: *Sel_Dag, opc: u32, vts: u32, ops: [] SDValue) -> u32 {
    n := sd_new_node_row(dag, opc, vts, ops);
    sd_insert_node(dag, n);
    return n;
}

// ---------------------------------------------------------------- the CSE map (FoldingSet)

// doNotCSE: nodes producing glue (or HANDLENODE) are never CSE'd
sd_do_not_cse :: (dag: *Sel_Dag, opc: u32, vts: u32) -> bool {
    if opc == ISD.HANDLENODE || opc == ISD.EH_LABEL return true;
    for sd_vtlist_vts(dag, vts) if it == MVT.Glue return true;
    return false;
}

// AddNodeIDNode (+ AddNodeIDCustom): the identity of a node as u32 words; payload fields are always part of the key.
// Layout: opc, vts, (node, res) per operand, aux lo/hi, aux2 lo/hi, sub | mem_vt << 8, mmo lo/hi, flags.
sd_key_begin :: inline (dag: *Sel_Dag, opc: u32, vts: u32, nops: s64) -> *u32 {
    k := *dag.ckey;
    need := 10 + 2 * nops;
    if k.w.allocated < need array_reserve(*k.w, max(need, 64));
    k.w.count = need;
    k.hashed = false;
    w := k.w.data;
    w[0] = opc; w[1] = vts;
    return w + 2;
}
sd_key_end :: inline (p: *u32, aux: u64, aux2: u64, sub: u8, mem_vt: MVT, mmo_key: u64, flags_key: u32) {
    p[0] = cast,no_check(u32) aux; p[1] = cast,no_check(u32) (aux >> 32);
    p[2] = cast,no_check(u32) aux2; p[3] = cast,no_check(u32) (aux2 >> 32);
    p[4] = (cast(u32) sub) | ((cast(u32) mem_vt) << 8);
    p[5] = cast,no_check(u32) mmo_key; p[6] = cast,no_check(u32) (mmo_key >> 32);
    p[7] = flags_key;
}
sd_key_build :: (dag: *Sel_Dag, opc: u32, vts: u32, ops: [] SDValue, aux: u64, aux2: u64, sub: u8, mem_vt: MVT, mmo_key: u64, flags_key: u32) -> *Sd_Key {
    p := sd_key_begin(dag, opc, vts, ops.count);
    for ops { p[0] = it.node; p[1] = it.res; p += 2; }
    sd_key_end(p, aux, aux2, sub, mem_vt, mmo_key, flags_key);
    return *dag.ckey;
}
// appends a word to the key being built (VECTOR_SHUFFLE masks)
sd_key_add :: (k: *Sd_Key, x: u32) { array_add(*k.w, x); k.hashed = false; }
sd_mmo_key :: (dag: *Sel_Dag, opc: u32, mmo: u32) -> u64 {
    // MemSDNode: AddNodeIDCustom adds the memory VT, the raw subclass data (volatile etc.) and the address space
    if mmo == NONE return 0;
    // A MachineSDNode is not a MemSDNode: its memory operands (setNodeMemRefs; n_mmo indexes dag.memref_pool, not
    // dag.mmos) are not part of its CSE key.
    if sd_is_machine_opcode(opc) return 0;
    m := *dag.mmos[mmo];
    return (cast(u64) m.flags) | (cast(u64) m.ordering << 32);
}
// the key of node n with its current operands (read from its use rows)
sd_node_key_current :: (dag: *Sel_Dag, n: u32) -> *Sd_Key {
    opc := dag.n_opc[n];
    nops := dag.n_nops[n];
    p := sd_key_begin(dag, opc, dag.n_vts[n], nops);
    u0 := dag.n_ops[n];
    for i: 0..cast(s64) nops - 1 { u := u0 + cast(u32) i; p[0] = dag.uses[u].node; p[1] = dag.uses[u].res; p += 2; }
    sd_key_end(p, dag.n_aux[n], dag.n_aux2[n], dag.n_sub[n], dag.n_mem_vt[n], sd_mmo_key(dag, opc, dag.n_mmo[n]), 0);
    return *dag.ckey;
}
sd_node_key :: (dag: *Sel_Dag, n: u32, ops: [] SDValue) -> *Sd_Key {
    opc := dag.n_opc[n];
    flags_key: u32 = 0;
    return sd_key_build(dag, opc, dag.n_vts[n], ops, dag.n_aux[n], dag.n_aux2[n], dag.n_sub[n], dag.n_mem_vt[n],
        sd_mmo_key(dag, opc, dag.n_mmo[n]), flags_key);
}
sd_node_ops :: (dag: *Sel_Dag, n: u32) -> [] SDValue {
    out: [..] SDValue; out.allocator = temp;
    array_reserve(*out, dag.n_nops[n]);
    for i: 0..cast(s64) dag.n_nops[n] - 1 array_add(*out, sd_op(dag, n, cast(u32) i));
    return out;
}

sd_hash_words :: (w: *u32, n: s64) -> u32 {
    h: u64 = 0x9E3779B97F4A7C15 ^ cast(u64) n;
    i := 0;
    while i + 2 <= n {
        h = (h ^ (cast(*u64) (w + i)).*) * 0xFF51AFD7ED558CCD;
        h ^= h >> 32;
        i += 2;
    }
    if i < n { h = (h ^ cast(u64) w[i]) * 0xFF51AFD7ED558CCD; h ^= h >> 32; }
    return cast,no_check(u32) h;
}
sd_key_hash :: inline (k: *Sd_Key) -> u32 {
    if !k.hashed { k.hash = sd_hash_words(k.w.data, k.w.count); k.hashed = true; }
    return k.hash;
}
sd_cse_key_eq :: inline (dag: *Sel_Dag, node: u32, w: *u32, n: s64) -> bool {
    if dag.n_key_len[node] != cast(u32) n return false;
    p := dag.key_pool.data + dag.n_key_off[node];
    for i: 0..n - 1 if p[i] != w[i] return false;
    return true;
}
// the slot holding key (w, n, h), or -1
sd_cse_find_slot :: (dag: *Sel_Dag, w: *u32, n: s64, h: u32) -> s64 {
    if dag.cse_slots.count == 0 return -1;
    mask := dag.cse_slots.count - 1;
    gen := dag.cse_gen;
    i := cast(s64) h & mask;
    slots := dag.cse_slots.data;
    while true {
        s := *slots[i];
        if s.gen != gen return -1;
        if s.node != SD_CSE_TOMB && s.hash == h && sd_cse_key_eq(dag, s.node, w, n) return i;
        i = (i + 1) & mask;
    }
    return -1;
}
sd_cse_find :: (dag: *Sel_Dag, k: *Sd_Key) -> u32 {
    i := sd_cse_find_slot(dag, k.w.data, k.w.count, sd_key_hash(k));
    if i < 0 return SD_NULL_NODE;
    return dag.cse_slots[i].node;
}
sd_cse_rehash :: (dag: *Sel_Dag, live: s64) {
    cap := 1024;
    while cap < live * 4 cap *= 2;
    old := dag.cse_slots;
    gen := dag.cse_gen;
    dag.cse_slots = NewArray(cap, Sd_Cse_Slot, initialized = false);
    memset(dag.cse_slots.data, 0, cap * size_of(Sd_Cse_Slot));
    mask := cap - 1;
    for old {
        if it.gen != gen || it.node == SD_CSE_TOMB continue;
        i := cast(s64) it.hash & mask;
        while dag.cse_slots[i].gen == gen i = (i + 1) & mask;
        dag.cse_slots[i] = it;
    }
    dag.cse_used = live;
    if old.data free(old.data);
}
// records n's key (the words of k) and maps it to n (FoldingSet::InsertNode; an existing entry for the key is replaced)
sd_cse_insert :: (dag: *Sel_Dag, n: u32, k: *Sd_Key) {
    h := sd_key_hash(k);
    sd_set_node_key(dag, n, k, h);
    if (dag.cse_used + 1) * 4 > dag.cse_slots.count * 3 {
        live := 0;
        for dag.cse_slots if it.gen == dag.cse_gen && it.node != SD_CSE_TOMB live += 1;
        sd_cse_rehash(dag, live + 1);
    }
    mask := dag.cse_slots.count - 1;
    gen := dag.cse_gen;
    i := cast(s64) h & mask;
    tomb := -1;
    slots := dag.cse_slots.data;
    while true {
        s := *slots[i];
        if s.gen != gen break;
        if s.node == SD_CSE_TOMB { if tomb < 0 tomb = i; }
        else if s.hash == h && sd_cse_key_eq(dag, s.node, k.w.data, k.w.count) { s.node = n; return; }
        i = (i + 1) & mask;
    }
    if tomb >= 0 i = tomb; else dag.cse_used += 1;
    slots[i] = .{ gen, h, n };
}
// sets n's recorded key to k (n_key = copy of the key) without touching the map
sd_set_node_key :: (dag: *Sel_Dag, n: u32, k: *Sd_Key, h: u32) {
    off := dag.key_pool.count;
    array_resize(*dag.key_pool, off + k.w.count, initialize = false);
    memcpy(dag.key_pool.data + off, k.w.data, k.w.count * size_of(u32));
    dag.n_key_off[n] = cast(u32) off; dag.n_key_len[n] = cast(u32) k.w.count; dag.n_key_hash[n] = h;
}
// RemoveNodeFromCSEMaps
sd_remove_from_cse :: (dag: *Sel_Dag, n: u32) -> bool {
    len := dag.n_key_len[n];
    if len == 0 return false;
    dag.n_key_len[n] = 0;
    // The slot holding n, found by n itself rather than by comparing keys: a key is in the map at most once, so the
    // probe from n's hash meets n's slot or none (n was replaced in the map by an equal node, or never inserted).
    if dag.cse_slots.count == 0 return false;
    mask := dag.cse_slots.count - 1;
    gen := dag.cse_gen;
    i := cast(s64) dag.n_key_hash[n] & mask;
    slots := dag.cse_slots.data;
    while slots[i].gen == gen {
        if slots[i].node == n { slots[i].node = SD_CSE_TOMB; return true; }
        i = (i + 1) & mask;
    }
    return false;
}

// SDNodeFlags intersection on CSE hit (SelectionDAG::getNode: E->intersectFlagsWith(Flags))
sd_intersect_flags :: (dag: *Sel_Dag, n: u32, flags: u32) { dag.n_flags[n] &= flags; }

// FindNodeOrInsertPos + create + CSEMap.InsertNode + InsertNode, for nodes without payload
sd_get_node_raw :: (dag: *Sel_Dag, opc: u32, vts: u32, ops: [] SDValue, flags: u32 = 0) -> u32 {
    if !sd_do_not_cse(dag, opc, vts) {
        k := sd_key_build(dag, opc, vts, ops, 0, 0, 0, .INVALID_SIMPLE_VALUE_TYPE, 0, 0);
        e := sd_cse_find(dag, k);
        if e != SD_NULL_NODE { sd_update_loc_on_merge(dag, e); sd_intersect_flags(dag, e, flags); return e; }
        n := sd_new_node(dag, opc, vts, ops);
        dag.n_flags[n] = flags;
        sd_cse_insert(dag, n, k);   // (dag.ckey still holds this node's key: sd_new_node builds no key)
        return n;
    }
    n := sd_new_node(dag, opc, vts, ops);
    dag.n_flags[n] = flags;
    return n;
}

// getNodeIfExists: the CSE'd node for (opc, vts, ops), or SD_NULL_NODE; a hit intersects the flags
sd_get_node_if_exists :: (dag: *Sel_Dag, opc: u32, vts: u32, ops: [] SDValue, flags: u32 = 0) -> u32 {
    if sd_do_not_cse(dag, opc, vts) return SD_NULL_NODE;
    k := sd_key_build(dag, opc, vts, ops, 0, 0, 0, .INVALID_SIMPLE_VALUE_TYPE, 0, 0);
    e := sd_cse_find(dag, k);
    if e != SD_NULL_NODE sd_intersect_flags(dag, e, flags);
    return e;
}

// UpdateSDLocOnMergeSDNode (via FindNodeOrInsertPos(ID, DL, IP)): a CSE hit keeps the smaller IROrder
sd_update_loc_on_merge :: inline (dag: *Sel_Dag, e: u32) {
    if dag.n_order[e] > dag.cur_order dag.n_order[e] = dag.cur_order;
}

// a node with payload: CSE'd on (opc, vts, ops, payload). with_loc: the constructor passes its SDLoc to
// FindNodeOrInsertPos (getConstant, getConstantFP, getGlobalAddress), so a hit takes the smaller IROrder.
sd_get_leaf :: (dag: *Sel_Dag, opc: u32, vt: MVT, aux: u64, aux2: u64 = 0, sub: u8 = 0, with_loc := false) -> u32 {
    vts := sd_get_vt_list(dag, vt);
    k := sd_key_build(dag, opc, vts, .[], aux, aux2, sub, .INVALID_SIMPLE_VALUE_TYPE, 0, 0);
    e := sd_cse_find(dag, k);
    if e != SD_NULL_NODE { if with_loc sd_update_loc_on_merge(dag, e); return e; }
    n := sd_new_node(dag, opc, vts, .[]);
    dag.n_aux[n] = aux; dag.n_aux2[n] = aux2; dag.n_sub[n] = sub;
    // Only GlobalAddressSDNode takes DL.getIROrder(); every other leaf (ConstantSDNode, ConstantFPSDNode,
    // Register, FrameIndex, ConstantPool, ExternalSymbol, ...) is constructed with IROrder 0
    // (SelectionDAGNodes.h), and a CSE merge keeps min(0, order) = 0. The source scheduler relies on it.
    is_global := opc == ISD.GlobalAddress || opc == ISD.TargetGlobalAddress || opc == ISD.GlobalTLSAddress || opc == ISD.TargetGlobalTLSAddress;
    if !is_global dag.n_order[n] = 0;
    sd_cse_insert(dag, n, k);   // (dag.key still holds this node's key: sd_new_node builds no key)
    return n;
}

// ---------------------------------------------------------------- leaf constructors

sd_trunc_to_bits :: (x: u64, bits: u32) -> u64 {
    if bits >= 64 || bits == 0 return x;
    return x & (((cast(u64) 1) << bits) - 1);
}

// getConstant(uint64_t Val, ...): the value is truncated to the scalar width (APInt(EltVT.getSizeInBits(), Val))
// hi = the upper 64 bits for i128 constants.
sd_get_constant :: (dag: *Sel_Dag, val: u64, vt: MVT, is_target := false, is_opaque := false, hi: u64 = 0) -> SDValue {
    if mvt_is_vector(vt) {
        // a splat BUILD_VECTOR of the element constant (getConstant with a vector VT)
        elt := sd_get_constant(dag, val, mvt_vector_element_type(vt), is_target, is_opaque, hi);
        return sd_get_splat_build_vector(dag, vt, elt);
    }
    bits := sd_scalar_bits(vt);
    if bits > 128 fatal("unsupported: integer constant wider than 128 bits in the SelectionDAG");
    v := sd_trunc_to_bits(val, bits);
    h: u64 = 0;
    if bits > 64 h = sd_trunc_to_bits(hi, bits - 64);
    opc: u32 = ISD.Constant; if is_target opc = ISD.TargetConstant;
    sub: u8 = 0; if is_opaque sub = SUB_OPAQUE;
    return .{ sd_get_leaf(dag, opc, vt, v, h, sub, with_loc = true), 0 };
}
sd_get_target_constant :: (dag: *Sel_Dag, val: s64, vt: MVT, is_opaque := false) -> SDValue {
    hi: u64 = 0; if val < 0 hi = 0xFFFF_FFFF_FFFF_FFFF;
    return sd_get_constant(dag, cast,no_check(u64) val, vt, true, is_opaque, hi);
}
sd_get_signed_constant :: (dag: *Sel_Dag, val: s64, vt: MVT, is_target := false) -> SDValue {
    hi: u64 = 0; if val < 0 hi = 0xFFFF_FFFF_FFFF_FFFF;
    return sd_get_constant(dag, cast,no_check(u64) val, vt, is_target, false, hi);
}
sd_get_all_ones_constant :: (dag: *Sel_Dag, vt: MVT, is_target := false) -> SDValue {
    return sd_get_constant(dag, 0xFFFF_FFFF_FFFF_FFFF, vt, is_target, false, 0xFFFF_FFFF_FFFF_FFFF);
}
// TargetLoweringBase::getPointerTy / getShiftAmountTy for x86-64
SD_PTR_VT :: MVT.i64;
sd_get_int_ptr_constant :: (dag: *Sel_Dag, val: u64, is_target := false) -> SDValue {
    return sd_get_constant(dag, val, SD_PTR_VT, is_target);
}
// getBoolConstant: X86 uses ZeroOrOneBooleanContent for scalars, ZeroOrNegativeOne for vectors
sd_get_bool_constant :: (dag: *Sel_Dag, v: bool, vt: MVT, op_vt: MVT) -> SDValue {
    if !v return sd_get_constant(dag, 0, vt);
    if mvt_is_vector(op_vt) return sd_get_all_ones_constant(dag, vt);
    return sd_get_constant(dag, 1, vt);
}

// getConstantFP(const ConstantFP &V, ...): payload = the IR ConstantFP (interned, so CSE on it is exact)
sd_get_constant_fp :: (dag: *Sel_Dag, cv_in: Value_Id, vt: MVT, is_target := false) -> SDValue {
    opc: u32 = ISD.ConstantFP; if is_target opc = ISD.TargetConstantFP;
    // a zeroinitializer FP constant (C_ZERO) has no words: use the C_FP +0.0, as the ConstantFP LLVM would have
    cv := cv_in;
    if vkind(cv) == .C_ZERO cv = const_null_value(vtype(cv));
    return .{ sd_get_leaf(dag, opc, vt, cv, with_loc = true), 0 };
}
sd_const_fp_value :: inline (dag: *Sel_Dag, n: u32) -> Value_Id { return cast(Value_Id) dag.n_aux[n]; }

// getConstantPool / getTargetConstantPool (ConstantPoolSDNode: the IR constant, offset, alignment, target flags).
// align_log2 = NONE_U8: the data layout's preferred alignment of the constant's type (the Align default).
// Payload: n_aux = Value_Id; n_aux2 = offset (low 56 bits, signed) | align_log2 << 56; n_sub = target flags.
sd_get_constant_pool :: (dag: *Sel_Dag, c: Value_Id, vt: MVT, align_log2: u8 = 0xFF, offset: s64 = 0, is_target := false, tflags: u8 = 0) -> SDValue {
    a := align_log2;
    if a == 0xFF { p := dl_pref_align(vtype(c)); a = 0; while (cast(u64) 1 << a) < p a += 1; }
    opc: u32 = ISD.ConstantPool; if is_target opc = ISD.TargetConstantPool;
    aux2 := ((cast,no_check(u64) offset) & 0x00FF_FFFF_FFFF_FFFF) | ((cast(u64) a) << 56);
    return .{ sd_get_leaf(dag, opc, vt, cast(u64) c, aux2, tflags), 0 };
}
sd_cp_value :: inline (dag: *Sel_Dag, n: u32) -> Value_Id { return cast(Value_Id) dag.n_aux[n]; }
sd_cp_offset :: (dag: *Sel_Dag, n: u32) -> s64 { return (cast,no_check(s64) (dag.n_aux2[n] << 8)) >> 8; }
sd_cp_align_log2 :: (dag: *Sel_Dag, n: u32) -> u8 { return cast(u8) (dag.n_aux2[n] >> 56); }

sd_get_register :: (dag: *Sel_Dag, reg: u32, vt: MVT) -> SDValue {
    return .{ sd_get_leaf(dag, ISD.Register, vt, reg), 0 };
}
// getRegisterMask: the mask is interned in dag.reg_masks by contents
sd_get_register_mask :: (dag: *Sel_Dag, mask: [] u32) -> SDValue {
    id: u32 = NONE;
    for dag.reg_masks if it.data == mask.data && it.count == mask.count { id = cast(u32) it_index; break; }
    if id == NONE { id = cast(u32) dag.reg_masks.count; array_add(*dag.reg_masks, mask); }
    return .{ sd_get_leaf(dag, ISD.RegisterMask, MVT.Untyped, id), 0 };
}
sd_reg_mask :: inline (dag: *Sel_Dag, n: u32) -> [] u32 { return dag.reg_masks[dag.n_aux[n]]; }
sd_get_frame_index :: (dag: *Sel_Dag, fi: s32, vt: MVT, is_target := false) -> SDValue {
    opc: u32 = ISD.FrameIndex; if is_target opc = ISD.TargetFrameIndex;
    return .{ sd_get_leaf(dag, opc, vt, cast,no_check(u64) cast(s64) fi), 0 };
}
sd_get_basic_block :: (dag: *Sel_Dag, mbb: u32) -> SDValue {
    return .{ sd_get_leaf(dag, ISD.BasicBlock, MVT.Other, mbb), 0 };
}
sd_get_cond_code :: (dag: *Sel_Dag, cc: u32) -> SDValue {
    return .{ sd_get_leaf(dag, ISD.CONDCODE, MVT.Other, cc), 0 };
}
sd_get_value_type :: (dag: *Sel_Dag, vt: MVT) -> SDValue {
    return .{ sd_get_leaf(dag, ISD.VALUETYPE, MVT.Other, cast(u64) vt), 0 };
}
sd_get_global_address :: (dag: *Sel_Dag, gv: Value_Id, vt: MVT, offset: s64 = 0, is_target := false, tflags: u8 = 0) -> SDValue {
    // getGlobalAddress: TLS globals get GlobalTLSAddress
    opc: u32;
    tls := ir.v_kind[gv] == .GLOBAL_VAR && sd_global_is_tls(gv);
    if tls { opc = ISD.GlobalTLSAddress; if is_target opc = ISD.TargetGlobalTLSAddress; }
    else { opc = ISD.GlobalAddress; if is_target opc = ISD.TargetGlobalAddress; }
    return .{ sd_get_leaf(dag, opc, vt, gv, cast,no_check(u64) offset, tflags, with_loc = true), 0 };
}
// getJumpTable / getTargetJumpTable: n_aux = the jump table index
sd_get_jump_table :: (dag: *Sel_Dag, jti: s32, vt: MVT, is_target := false, tflags: u8 = 0) -> SDValue {
    opc: u32 = ISD.JumpTable; if is_target opc = ISD.TargetJumpTable;
    return .{ sd_get_leaf(dag, opc, vt, cast(u64) jti, 0, tflags), 0 };
}
// getBlockAddress / getTargetBlockAddress: n_aux = the blockaddress constant, n_aux2 = offset
sd_get_block_address :: (dag: *Sel_Dag, ba: Value_Id, vt: MVT, offset: s64 = 0, is_target := false, tflags: u8 = 0) -> SDValue {
    opc: u32 = ISD.BlockAddress; if is_target opc = ISD.TargetBlockAddress;
    return .{ sd_get_leaf(dag, opc, vt, ba, cast,no_check(u64) offset, tflags), 0 };
}
sd_global_is_tls :: (gv: Value_Id) -> bool {
    return ir.globals[ir.v_aux[gv]].tls != 0;
}
// External symbol and label names outlive the block's DAG (the MachineInstrs refer to them): interned on the heap.
sd_symbol_names: Table(string, string);
sd_intern_symbol :: (name: string) -> string {
    found, s := table_find(*sd_symbol_names, name);
    if found return s;
    s = copy_string(name);
    table_add(*sd_symbol_names, s, s);
    return s;
}
sd_get_external_symbol :: (dag: *Sel_Dag, name: string, vt: MVT, is_target := false, tflags: u8 = 0) -> SDValue {
    found, id := table_find(*dag.symbol_map, name);
    if !found {
        id = cast(u32) dag.symbols.count;
        s := sd_intern_symbol(name);
        array_add(*dag.symbols, s);
        table_set(*dag.symbol_map, s, id);
    }
    opc: u32 = ISD.ExternalSymbol; if is_target opc = ISD.TargetExternalSymbol;
    return .{ sd_get_leaf(dag, opc, vt, id, 0, tflags), 0 };
}
// getSrcValue(V): the IR pointer a va_* node's memory accesses refer to
sd_get_src_value :: (dag: *Sel_Dag, v: Value_Id) -> SDValue { return .{ sd_get_leaf(dag, ISD.SRCVALUE, .Other, cast(u64) v), 0 }; }
sd_get_undef :: (dag: *Sel_Dag, vt: MVT) -> SDValue { return sd_get_node(dag, ISD.UNDEF, vt); }
sd_get_poison :: (dag: *Sel_Dag, vt: MVT) -> SDValue { return sd_get_node(dag, ISD.POISON, vt); }

// ---------------------------------------------------------------- getNode

sd_get_node :: (dag: *Sel_Dag, opc: u32, vt: MVT, ops: .. SDValue) -> SDValue {
    // getNode without flags: `if (Inserter) Flags = Inserter->getFlags()`
    return sd_get_node_flags(dag, opc, vt, ops, dag.inserter_flags);
}
sd_get_node_flags :: (dag: *Sel_Dag, opc: u32, vt: MVT, ops_in: [] SDValue, flags: u32) -> SDValue {
    ops := ops_in;
    // the getNode cases of the vector nodes (sd_vector.jai)
    if opc == {
      case ISD.BUILD_VECTOR;
        f := sd_fold_build_vector(dag, vt, ops);
        if !sd_is_null(f) return f;
      case ISD.CONCAT_VECTORS;
        f := sd_fold_concat_vectors(dag, vt, ops);
        if !sd_is_null(f) return f;
      case ISD.EXTRACT_VECTOR_ELT;
        f := sd_fold_extract_vector_elt(dag, vt, ops[0], ops[1]);
        if !sd_is_null(f) return f;
        return .{ sd_get_node_raw(dag, opc, sd_get_vt_list(dag, vt), ops, flags), 0 };
      case ISD.EXTRACT_SUBVECTOR;
        f := sd_fold_extract_subvector(dag, vt, ops[0], ops[1]);
        if !sd_is_null(f) return f;
        return .{ sd_get_node_raw(dag, opc, sd_get_vt_list(dag, vt), ops, flags), 0 };
      case ISD.INSERT_VECTOR_ELT;
        f := sd_fold_insert_vector_elt(dag, vt, ops[0], ops[1], ops[2]);
        if !sd_is_null(f) return f;
        return .{ sd_get_node_raw(dag, opc, sd_get_vt_list(dag, vt), ops, flags), 0 };
      case ISD.INSERT_SUBVECTOR;
        // If inserting poison, just use the input vector.
        if dag.n_opc[ops[1].node] == ISD.POISON return ops[0];
        // Inserting undef into undef/poison is still undef.
        if dag.n_opc[ops[1].node] == ISD.UNDEF && sd_is_undef(dag, ops[0]) return sd_get_undef(dag, vt);
        // Trivial insertion.
        if sd_vt(dag, ops[1]) == vt return ops[1];
        // (the extract-of-the-same-vector and undef-subvector folds need isGuaranteedNotToBePoison: not ported)
        return .{ sd_get_node_raw(dag, opc, sd_get_vt_list(dag, vt), ops, flags), 0 };
    }
    if ops.count == 2 {
        // getNode(Opc, DL, VT, N1, N2, Flags)
        n1 := ops[0]; n2 := ops[1];
        sd_canonicalize_commutative_binop(dag, opc, *n1, *n2);
        r := sd_fold_binary(dag, opc, vt, n1, n2, flags);
        if !sd_is_null(r) return r;
        tmp: [2] SDValue; tmp[0] = n1; tmp[1] = n2;
        return .{ sd_get_node_raw(dag, opc, sd_get_vt_list(dag, vt), tmp, flags), 0 };
    }
    if ops.count == 1 {
        r := sd_fold_unary(dag, opc, vt, ops[0], flags);
        if !sd_is_null(r) return r;
    }
    if ops.count == 3 {
        r := sd_fold_ternary(dag, opc, vt, ops[0], ops[1], ops[2], flags);
        if !sd_is_null(r) return r;
    }
    if ops.count > 3 && opc == ISD.TokenFactor {
        // getNode(..., ArrayRef<SDValue>): TokenFactor of > 3 operands is kept as is (no folding)
    }
    return .{ sd_get_node_raw(dag, opc, sd_get_vt_list(dag, vt), ops, flags), 0 };
}
// getNode(Opcode, DL, SDVTList, Ops): multiple results
sd_get_node_vts :: (dag: *Sel_Dag, opc: u32, vts: u32, ops: [] SDValue, flags_in: u32 = SD_FLAGS_FROM_INSERTER) -> SDValue {
    flags := ifx flags_in == SD_FLAGS_FROM_INSERTER then dag.inserter_flags else flags_in;
    if dag.vtl_count[vts] == 1 return sd_get_node_flags(dag, opc, dag.vt_pool[dag.vtl_start[vts]], ops, flags);
    return .{ sd_get_node_raw(dag, opc, vts, ops, flags), 0 };
}

// TargetLoweringBase::isCommutativeBinOp
sd_is_commutative_binop :: (opc: u32) -> bool {
    // (a switch: this runs for every combined node)
    if opc == {
      case ISD.ADD; #through;
      case ISD.SMIN; #through;
      case ISD.SMAX; #through;
      case ISD.UMIN; #through;
      case ISD.UMAX; #through;
      case ISD.MUL; #through;
      case ISD.MULHU; #through;
      case ISD.MULHS; #through;
      case ISD.SMUL_LOHI; #through;
      case ISD.UMUL_LOHI; #through;
      case ISD.FADD; #through;
      case ISD.FMUL; #through;
      case ISD.AND; #through;
      case ISD.OR; #through;
      case ISD.XOR; #through;
      case ISD.SADDO; #through;
      case ISD.UADDO; #through;
      case ISD.ADDC; #through;
      case ISD.ADDE; #through;
      case ISD.SADDSAT; #through;
      case ISD.UADDSAT; #through;
      case ISD.FMINNUM; #through;
      case ISD.FMAXNUM; #through;
      case ISD.FMINNUM_IEEE; #through;
      case ISD.FMAXNUM_IEEE; #through;
      case ISD.FMINIMUM; #through;
      case ISD.FMAXIMUM; #through;
      case ISD.FMINIMUMNUM; #through;
      case ISD.FMAXIMUMNUM; #through;
      case ISD.AVGFLOORS; #through;
      case ISD.AVGFLOORU; #through;
      case ISD.AVGCEILS; #through;
      case ISD.AVGCEILU; #through;
      case ISD.ABDS; #through;
      case ISD.ABDU;
        return true;
    }
    // X86TargetLowering::isCommutativeBinOp adds PCMPEQ, PMULDQ, PMULUDQ, FMAXC, FMINC, FAND, FOR, FXOR
    if opc == X86ISD.PCMPEQ || opc == X86ISD.PMULDQ || opc == X86ISD.PMULUDQ || opc == X86ISD.FMAXC
        || opc == X86ISD.FMINC || opc == X86ISD.FAND || opc == X86ISD.FOR || opc == X86ISD.FXOR return true;
    return false;
}

sd_canonicalize_commutative_binop :: (dag: *Sel_Dag, opc: u32, n1: *SDValue, n2: *SDValue) {
    if !sd_is_commutative_binop(opc) return;
    // isConstantIntBuildVectorOrConstantInt / isConstantFPBuildVectorOrConstantFP (scalar subset; opaque constants
    // do not count)
    is_ci :: (dag: *Sel_Dag, v: SDValue) -> bool {
        o := dag.n_opc[v.node];
        return ((o == ISD.Constant || o == ISD.TargetConstant) && !sd_is_opaque(dag, v.node)) || sd_is_foldable_global_address(dag, v);
    }
    is_cf :: (dag: *Sel_Dag, v: SDValue) -> bool {
        o := dag.n_opc[v.node];
        return o == ISD.ConstantFP || o == ISD.TargetConstantFP;
    }
    c1 := is_ci(dag, n1.*); c2 := is_ci(dag, n2.*);
    f1 := is_cf(dag, n1.*); f2 := is_cf(dag, n2.*);
    if (c1 && !c2) || (f1 && !f2) { t := n1.*; n1.* = n2.*; n2.* = t; }
}

sd_mask_all_ones :: (dag: *Sel_Dag, n: u32) -> bool {
    bits := sd_scalar_bits(sd_node_vt(dag, n, 0));
    if bits <= 64 return dag.n_aux[n] == sd_trunc_to_bits(0xFFFF_FFFF_FFFF_FFFF, bits);
    return dag.n_aux[n] == 0xFFFF_FFFF_FFFF_FFFF && dag.n_aux2[n] == sd_trunc_to_bits(0xFFFF_FFFF_FFFF_FFFF, bits - 64);
}
sd_const_is_zero :: (dag: *Sel_Dag, n: u32) -> bool { return dag.n_aux[n] == 0 && dag.n_aux2[n] == 0; }

// isConstOrConstSplat(N2, AllowUndefs=false, AllowTruncation=true), scalar subset
sd_const_or_splat :: (dag: *Sel_Dag, v: SDValue) -> u32 {
    if dag.n_opc[v.node] == ISD.Constant || dag.n_opc[v.node] == ISD.TargetConstant return v.node;
    return SD_NULL_NODE;
}

// the folds at the top of getNode(Opc, DL, VT, N1, N2, Flags) plus FoldConstantArithmetic for scalar integers
sd_fold_binary :: (dag: *Sel_Dag, opc: u32, vt: MVT, n1: SDValue, n2: SDValue, flags: u32) -> SDValue {
    n2cv := sd_const_or_splat(dag, n2);
    if opc == {
      case ISD.TokenFactor;
        if dag.n_opc[n1.node] == ISD.EntryToken return n2;
        if dag.n_opc[n2.node] == ISD.EntryToken return n1;
        if n1 == n2 return n1;
      case ISD.AND;
        if n2cv != SD_NULL_NODE && sd_const_is_zero(dag, n2cv) return n2;
        if n2cv != SD_NULL_NODE && sd_mask_all_ones(dag, n2cv) return n1;
      case ISD.OR; #through;
      case ISD.XOR; #through;
      case ISD.ADD; #through;
      case ISD.PTRADD; #through;
      case ISD.SUB;
        if n2cv != SD_NULL_NODE && sd_const_is_zero(dag, n2cv) return n1;
        if (opc == ISD.ADD || opc == ISD.SUB) && sd_scalar_vt(vt) == MVT.i1 return sd_get_node(dag, ISD.XOR, vt, n1, n2);
      case ISD.MUL;
        if sd_scalar_vt(vt) == MVT.i1 return sd_get_node(dag, ISD.AND, vt, n1, n2);
        if n2cv != SD_NULL_NODE && sd_const_is_zero(dag, n2cv) return n2;
      case ISD.SHL; #through;
      case ISD.SRA; #through;
      case ISD.SRL;
        // simplifyShift(N1, N2)
        o1 := dag.n_opc[n1.node]; o2 := dag.n_opc[n2.node];
        if o1 == ISD.UNDEF || o1 == ISD.POISON return sd_get_constant(dag, 0, vt);
        if o2 == ISD.UNDEF || o2 == ISD.POISON return sd_get_undef(dag, vt);
        if (sd_is_constant(dag, n1) && sd_const_is_zero(dag, n1.node)) || (sd_is_constant(dag, n2) && sd_const_is_zero(dag, n2.node)) return n1;
        if !sd_is_constant(dag, n2) || dag.n_aux2[n2.node] != 0 || dag.n_aux[n2.node] >= sd_scalar_bits(vt) {
            if sd_is_constant(dag, n2) return sd_get_undef(dag, vt);
        }
        if sd_scalar_vt(vt) == .i1 return n1;
        // (ROTL/ROTR/...): if (VT == MVT::i1) return N1; if (N2CV && N2CV->isZero()) return N1;
        if n2cv != SD_NULL_NODE && sd_const_is_zero(dag, n2cv) return n1;
      case ISD.SADDSAT; #through;
      case ISD.UADDSAT;
        if sd_scalar_vt(vt) == .i1 return sd_get_node(dag, ISD.OR, vt, n1, n2);
      case ISD.SSUBSAT; #through;
      case ISD.USUBSAT;
        if sd_scalar_vt(vt) == .i1 return sd_get_node(dag, ISD.AND, vt, n1, sd_get_not(dag, n2, vt));
      case ISD.ABDS; #through;
      case ISD.ABDU;
        if sd_scalar_vt(vt) == .i1 return sd_get_node(dag, ISD.XOR, vt, n1, n2);
      case ISD.SMIN; #through;
      case ISD.UMAX;
        if sd_scalar_vt(vt) == .i1 return sd_get_node(dag, ISD.OR, vt, n1, n2);
      case ISD.SMAX; #through;
      case ISD.UMIN;
        if sd_scalar_vt(vt) == .i1 return sd_get_node(dag, ISD.AND, vt, n1, n2);
      case ISD.SETCC;
        // handled by sd_get_setcc (FoldSetCC is called there)
    }
    // Canonicalize an UNDEF to the RHS, even over a constant; fold undef operands
    m1 := n1; m2 := n2;
    if dag.n_opc[m1.node] == ISD.UNDEF && dag.n_opc[m2.node] != ISD.UNDEF {
        if sd_is_commutative_binop(opc) { t := m1; m1 = m2; m2 = t; }
        else if opc == {
            case ISD.PTRADD; #through;
            case ISD.SUB; return m1;
            case ISD.SIGN_EXTEND_INREG; #through;
            case ISD.UDIV; #through; case ISD.SDIV; #through; case ISD.UREM; #through; case ISD.SREM; #through;
            case ISD.SSUBSAT; #through; case ISD.USUBSAT; return sd_get_constant(dag, 0, vt);
        }
    }
    if dag.n_opc[m2.node] == ISD.UNDEF {
        u1 := dag.n_opc[m1.node] == ISD.UNDEF;
        if opc == {
            case ISD.XOR; if u1 return sd_get_constant(dag, 0, vt); return m2;
            case ISD.ADD; #through; case ISD.PTRADD; #through; case ISD.SUB; return m2;
            case ISD.UDIV; #through; case ISD.SDIV; #through; case ISD.UREM; #through; case ISD.SREM; return sd_get_poison(dag, vt);
            case ISD.MUL; #through; case ISD.AND; #through; case ISD.SSUBSAT; #through; case ISD.USUBSAT; #through; case ISD.UMIN;
                if u1 return m2; return sd_get_constant(dag, 0, vt);
            case ISD.OR; #through; case ISD.SADDSAT; #through; case ISD.UADDSAT; #through; case ISD.UMAX;
                if u1 return m2; return sd_get_all_ones_constant(dag, vt);
        }
    }
    if m1 != n1 {
        // the swapped undef operand order is what gets CSE'd
        tmp: [2] SDValue; tmp[0] = m1; tmp[1] = m2;
        return .{ sd_get_node_raw(dag, opc, sd_get_vt_list(dag, vt), tmp, flags), 0 };
    }
    // FoldConstantArithmetic(Opcode, DL, VT, {N1, N2}, Flags): both scalar integer constants (not opaque)
    if sd_is_plain_const(dag, n1) && sd_is_plain_const(dag, n2) && !mvt_is_vector(vt) && mvt_is_integer(vt) && mvt_size_in_bits(vt) <= 64 {
        ok, r := sd_fold_int_binop(opc, dag.n_aux[n1.node], dag.n_aux[n2.node], mvt_size_in_bits(vt));
        if ok return sd_get_constant(dag, r, vt);
    }
    // fold (add Sym, c) -> Sym+c
    return sd_fold_symbol_offset_either(dag, opc, vt, n1, n2);
}
// The GlobalAddress branch of FoldConstantArithmetic (also used by the combiner's FoldConstantArithmetic calls)
sd_fold_symbol_offset_either :: (dag: *Sel_Dag, opc: u32, vt: MVT, n1: SDValue, n2: SDValue) -> SDValue {
    if dag.n_opc[n1.node] == ISD.GlobalAddress return sd_fold_symbol_offset(dag, opc, vt, n1.node, n2.node);
    if sd_is_commutative_binop(opc) && dag.n_opc[n2.node] == ISD.GlobalAddress return sd_fold_symbol_offset(dag, opc, vt, n2.node, n1.node);
    return SD_NULL;
}
// TargetLowering::isOffsetFoldingLegal (X86 keeps the default)
sd_is_offset_folding_legal :: (dag: *Sel_Dag, ga: u32) -> bool {
    return xl_should_assume_dso_local(cast(Value_Id) dag.n_aux[ga]) && xl_reloc_model != .PIC_;
}
// The GlobalAddress case of SelectionDAG::isConstantIntBuildVectorOrConstantInt: a GlobalAddress supporting
// constant offset folding counts as a constant integer.
sd_is_foldable_global_address :: (dag: *Sel_Dag, v: SDValue) -> bool {
    return dag.n_opc[v.node] == ISD.GlobalAddress && sd_is_offset_folding_legal(dag, v.node);
}
// SelectionDAG::FoldSymbolOffset with TargetLowering::isOffsetFoldingLegal (X86 keeps the default: the global
// is dso_local and the code is not position independent)
sd_fold_symbol_offset :: (dag: *Sel_Dag, opc: u32, vt: MVT, ga: u32, n2: u32) -> SDValue {
    gv := cast(Value_Id) dag.n_aux[ga];
    if !xl_should_assume_dso_local(gv) || xl_reloc_model != .Static return SD_NULL;
    if dag.n_opc[n2] != ISD.Constant return SD_NULL;
    off := sd_sext_bits(dag.n_aux[n2], cast(u32) mvt_size_in_bits(sd_node_vt(dag, n2, 0)));
    if opc == {
        case ISD.ADD; #through; case ISD.PTRADD;
        case ISD.SUB; off = cast,no_check(s64) (0 - cast,no_check(u64) off);
        case; return SD_NULL;
    }
    return sd_get_global_address(dag, gv, vt, cast,no_check(s64) (dag.n_aux2[ga] + cast,no_check(u64) off));
}
sd_is_plain_const :: (dag: *Sel_Dag, v: SDValue) -> bool {
    return dag.n_opc[v.node] == ISD.Constant && !sd_is_opaque(dag, v.node);
}

sd_sext_bits :: (x: u64, bits: u32) -> s64 {
    if bits >= 64 return cast,no_check(s64) x;
    sh := 64 - bits;
    return (cast,no_check(s64) (x << sh)) >> sh;
}

// FoldValue (SelectionDAG.cpp) for widths <= 64
sd_fold_int_binop :: (opc: u32, a: u64, b: u64, bits: u32) -> bool, u64 {
    sa := sd_sext_bits(a, bits); sb := sd_sext_bits(b, bits);
    r: u64;
    if opc == {
        case ISD.ADD; r = a + b;
        case ISD.SUB; r = a - b;
        case ISD.MUL; r = a * b;
        case ISD.AND; r = a & b;
        case ISD.OR;  r = a | b;
        case ISD.XOR; r = a ^ b;
        case ISD.SHL; if b >= bits return false, 0; r = a << b;
        case ISD.SRL; if b >= bits return false, 0; r = a >> b;
        case ISD.SRA; if b >= bits return false, 0; r = cast,no_check(u64) (sa >> cast(s64) b);
        case ISD.UDIV; if b == 0 return false, 0; r = a / b;
        case ISD.UREM; if b == 0 return false, 0; r = a % b;
        case ISD.SDIV;
            if b == 0 return false, 0;
            if bits == 64 && sa == -0x7FFF_FFFF_FFFF_FFFF - 1 && sb == -1 r = a;
            else r = cast,no_check(u64) (sa / sb);
        case ISD.SREM;
            if b == 0 return false, 0;
            if sb == -1 r = 0; else r = cast,no_check(u64) (sa % sb);
        case ISD.UMIN; r = ifx a < b then a else b;
        case ISD.UMAX; r = ifx a > b then a else b;
        case ISD.SMIN; r = ifx sa < sb then a else b;
        case ISD.SMAX; r = ifx sa > sb then a else b;
        case; return false, 0;
    }
    return true, sd_trunc_to_bits(r, bits);
}

// the IEEE bits of a scalar f16 / f32 / f64 ConstantFP: (ok, bits)
sd_const_fp_bits :: (dag: *Sel_Dag, v: SDValue) -> bool, u64 {
    vt := sd_vt(dag, v);
    if vt != .f16 && vt != .f32 && vt != .f64 return false, 0;
    cv := sd_const_fp_value(dag, v.node);
    if vkind(cv) == .C_ZERO return true, 0;
    if vkind(cv) != .C_FP return false, 0;
    w := const_fp_value(cv);
    if w.count != 1 return false, 0;
    return true, w[0];
}
// APFloat::convert(IEEEhalf -> IEEEsingle): exact; a signaling NaN is quieted
sd_half_to_f32_bits :: (h: u64) -> u64 {
    sign := (h >> 15) & 1; e := (h >> 10) & 0x1f; m := h & 0x3ff;
    if e == 0x1f return (sign << 31) | (cast(u64) 0xff << 23) | ((m | (ifx m != 0 then cast(u64) 0x200 else 0)) << 13);
    if e == 0 {
        if m == 0 return sign << 31;
        // subnormal: normalize
        ee: s64 = -14;
        while (m & 0x400) == 0 { m <<= 1; ee -= 1; }
        m &= 0x3ff;
        return (sign << 31) | (cast(u64) (ee + 127) << 23) | (m << 13);
    }
    return (sign << 31) | ((e - 15 + 127) << 23) | (m << 13);
}
// FoldConstantArithmetic's ConstantFP cases (FNEG, FABS, FCEIL / FTRUNC / FFLOOR, FP_EXTEND, FP_TO_SINT / UINT,
// BITCAST). FP_TO_FP16 / FP_TO_BF16 and the vector (BUILD_VECTOR) forms are left unfolded.
sd_fold_unary_fp_constant :: (dag: *Sel_Dag, opc: u32, vt: MVT, n1: SDValue) -> SDValue {
    opvt := sd_vt(dag, n1);
    ok, b := sd_const_fp_bits(dag, n1);
    if !ok return SD_NULL;
    sign: u64 = ifx opvt == .f16 then cast(u64) 0x8000 else ifx opvt == .f32 then cast(u64) 0x8000_0000 else 0x8000_0000_0000_0000;
    mk :: (dag: *Sel_Dag, t: MVT, bits: u64) -> SDValue { return sd_get_constant_fp(dag, const_fp_words(xl_type_for_mvt(t), .[bits]), t); }
    if opc == {
      case ISD.FNEG; if vt == opvt return mk(dag, vt, b ^ sign);
      case ISD.FABS; if vt == opvt return mk(dag, vt, b & ~sign);
      case ISD.FCEIL; #through; case ISD.FTRUNC; #through; case ISD.FFLOOR;
        if vt != opvt || (vt != .f32 && vt != .f64) return SD_NULL;
        rok, r := xl_fp_round_to_integral(b, vt, opc);   // (xl_visit_fp_integral.jai; sNaN: opInvalidOp, no fold)
        if rok return mk(dag, vt, r);
      case ISD.FP_EXTEND;
        if opvt == .f16 {
            f := sd_half_to_f32_bits(b);
            if vt == .f32 return mk(dag, vt, f);
            if vt == .f64 { x := xl_fp_from_bits(f, .f32); return mk(dag, vt, xl_fp_to_bits(x, .f64)); }
        } else if opvt == .f32 && vt == .f64 {
            u := cast(u32) b; x := cast(float64) (cast(*float32) *u).*;
            return mk(dag, vt, xl_fp_to_bits(x, .f64));
        }
      case ISD.FP_TO_SINT; #through; case ISD.FP_TO_UINT;
        r := xl_fold_fp_to_int_constant(dag, vt, n1, opc == ISD.FP_TO_SINT);   // (xl_visit_int_fp.jai; f32 / f64)
        if !sd_is_null(r) return r;
      case ISD.BITCAST;
        if (vt == .i16 && opvt == .f16) || (vt == .i32 && opvt == .f32) || (vt == .i64 && opvt == .f64) return sd_get_constant(dag, b, vt);
    }
    return SD_NULL;
}

// getNode(Opcode, DL, VT, N1, Flags): FoldConstantArithmetic on scalar integer constants, then the per-opcode
// simplifications. Not ported yet: the ComputeNumSignBits / MaskedValueIsZero cases of sext/zext(truncate x)
// (they only fire with known-bits facts; skipping them keeps the node, which is correct but not identical).
sd_fold_unary :: (dag: *Sel_Dag, opc: u32, vt: MVT, n1: SDValue, flags: u32) -> SDValue {
    opvt := sd_vt(dag, n1);
    // FoldConstantArithmetic: unary operations with a scalar floating point constant operand (f16 / f32 / f64)
    if dag.n_opc[n1.node] == ISD.ConstantFP && !mvt_is_vector(vt) {
        r := sd_fold_unary_fp_constant(dag, opc, vt, n1);
        if !sd_is_null(r) return r;
    }
    if sd_is_plain_const(dag, n1) && !mvt_is_vector(vt) && mvt_is_integer(vt) && mvt_is_integer(opvt) && mvt_size_in_bits(opvt) <= 64 {
        x := dag.n_aux[n1.node]; ob := mvt_size_in_bits(opvt);
        if opc == {
            case ISD.SIGN_EXTEND;
                s := sd_sext_bits(x, ob);
                hi: u64 = 0; if s < 0 hi = 0xFFFF_FFFF_FFFF_FFFF;
                return sd_get_constant(dag, cast,no_check(u64) s, vt, false, false, hi);
            case ISD.ZERO_EXTEND; #through;
            case ISD.ANY_EXTEND; #through;
            case ISD.TRUNCATE;
                return sd_get_constant(dag, x, vt);
        }
    }
    op_opc := dag.n_opc[n1.node];
    is_undef := op_opc == ISD.UNDEF || op_opc == ISD.POISON;
    op0 :: () -> SDValue #expand { return sd_op(`dag, `n1.node, 0); }
    if opc == {
      case ISD.TokenFactor; #through;
      case ISD.MERGE_VALUES; #through;
      case ISD.CONCAT_VECTORS;
        return n1;   // Factor, merge or concat of one node?  No need.
      case ISD.FP_EXTEND;
        if opvt == vt return n1;
        if is_undef return sd_get_undef(dag, vt);
      case ISD.FP_TO_SINT; #through;
      case ISD.FP_TO_UINT;
        if is_undef return sd_get_undef(dag, vt);
      case ISD.SIGN_EXTEND;
        if opvt == vt return n1;
        if op_opc == ISD.SIGN_EXTEND || op_opc == ISD.ZERO_EXTEND {
            f: u32 = 0;
            if op_opc == ISD.ZERO_EXTEND f = dag.n_flags[n1.node] & SDF_NONNEG;
            return sd_get_node_flags(dag, op_opc, vt, .[op0()], f);
        }
        if op_opc == ISD.POISON return sd_get_poison(dag, vt);
        if is_undef return sd_get_constant(dag, 0, vt);
      case ISD.ZERO_EXTEND;
        if opvt == vt return n1;
        if op_opc == ISD.ZERO_EXTEND return sd_get_node_flags(dag, ISD.ZERO_EXTEND, vt, .[op0()], dag.n_flags[n1.node] & SDF_NONNEG);
        if op_opc == ISD.POISON return sd_get_poison(dag, vt);
        if is_undef return sd_get_constant(dag, 0, vt);
      case ISD.ANY_EXTEND;
        if opvt == vt return n1;
        if op_opc == ISD.ZERO_EXTEND || op_opc == ISD.SIGN_EXTEND || op_opc == ISD.ANY_EXTEND {
            f: u32 = 0;
            if op_opc == ISD.ZERO_EXTEND f = dag.n_flags[n1.node] & SDF_NONNEG;
            return sd_get_node_flags(dag, op_opc, vt, .[op0()], f);
        }
        if is_undef return sd_get_undef(dag, vt);
        if op_opc == ISD.TRUNCATE && sd_vt(dag, op0()) == vt return op0();
      case ISD.TRUNCATE;
        if opvt == vt return n1;
        if op_opc == ISD.TRUNCATE return sd_get_node(dag, ISD.TRUNCATE, vt, op0());
        if op_opc == ISD.ZERO_EXTEND || op_opc == ISD.SIGN_EXTEND || op_opc == ISD.ANY_EXTEND {
            src := sd_vt(dag, op0());
            if sd_scalar_bits(src) < sd_scalar_bits(vt) {
                f: u32 = 0;
                if op_opc == ISD.ZERO_EXTEND f = dag.n_flags[n1.node] & SDF_NONNEG;
                return sd_get_node_flags(dag, op_opc, vt, .[op0()], f);
            }
            if mvt_size_in_bits(src) > mvt_size_in_bits(vt) return sd_get_node(dag, ISD.TRUNCATE, vt, op0());
            return op0();
        }
        if is_undef return sd_get_undef(dag, vt);
      case ISD.BSWAP;
        if is_undef return sd_get_undef(dag, vt);
        if op_opc == ISD.BSWAP return op0();
      case ISD.BITREVERSE;
        if is_undef return sd_get_undef(dag, vt);
      case ISD.BITCAST;
        if vt == opvt return n1;
        if op_opc == ISD.BITCAST return sd_get_node(dag, ISD.BITCAST, vt, op0());
        if is_undef return sd_get_undef(dag, vt);
      case ISD.FNEG;
        if is_undef return sd_get_undef(dag, vt);
        if op_opc == ISD.FNEG return op0();
      case ISD.FABS;
        if op_opc == ISD.FNEG return sd_get_node(dag, ISD.FABS, vt, op0());
      case ISD.CTPOP;
        if sd_scalar_vt(opvt) == .i1 return n1;
    }
    return SD_NULL;
}

sd_fold_ternary :: (dag: *Sel_Dag, opc: u32, vt: MVT, n1: SDValue, n2: SDValue, n3: SDValue, flags: u32) -> SDValue {
    if opc == ISD.SETCC return sd_get_setcc(dag, vt, n1, n2, sd_cond_code(dag, n3), flags);
    if opc == ISD.SELECT || opc == ISD.VSELECT {
        if n2 == n3 return n2;   // select ?, X, X -> X
        if sd_is_plain_const(dag, n1) return ifx dag.n_aux[n1.node] != 0 then n2 else n3;
    }
    return SD_NULL;
}

// ---------------------------------------------------------------- SETCC / FoldSetCC

// ISD::isSignedIntSetCC / isUnsignedIntSetCC
sd_cc_is_signed :: (cc: u32) -> bool { return cc == ISD.SETGT || cc == ISD.SETGE || cc == ISD.SETLT || cc == ISD.SETLE; }
// ISD::getSetCCSwappedOperands
sd_cc_swapped :: (cc: u32) -> u32 {
    l := (cc >> 2) & 1; g := (cc >> 1) & 1;
    return (cc & ~cast(u32) 6) | (l << 1) | (g << 2);
}

sd_get_setcc :: (dag: *Sel_Dag, vt: MVT, l: SDValue, r: SDValue, cc: u32, flags: u32 = 0) -> SDValue {
    // getNode(ISD::SETCC): FoldSetCC first
    f := sd_fold_setcc(dag, vt, l, r, cc);
    if !sd_is_null(f) return f;
    tmp: [3] SDValue; tmp[0] = l; tmp[1] = r; tmp[2] = sd_get_cond_code(dag, cc);
    return .{ sd_get_node_raw(dag, ISD.SETCC, sd_get_vt_list(dag, vt), tmp, flags), 0 };
}

// SelectionDAG::FoldSetCC: integer constants and the trivial predicates (scalar subset)
sd_fold_setcc :: (dag: *Sel_Dag, vt: MVT, n1: SDValue, n2: SDValue, cc: u32) -> SDValue {
    opvt := sd_vt(dag, n1);
    if cc == ISD.SETFALSE || cc == ISD.SETFALSE2 return sd_get_bool_constant(dag, false, vt, opvt);
    if cc == ISD.SETTRUE || cc == ISD.SETTRUE2 return sd_get_bool_constant(dag, true, vt, opvt);
    if !mvt_is_vector(opvt) && mvt_is_integer(opvt) && mvt_size_in_bits(opvt) <= 64 {
        c1 := sd_is_plain_const(dag, n1); c2 := sd_is_plain_const(dag, n2);
        if c1 && c2 {
            bits := mvt_size_in_bits(opvt);
            a := dag.n_aux[n1.node]; b := dag.n_aux[n2.node];
            sa := sd_sext_bits(a, bits); sb := sd_sext_bits(b, bits);
            res: bool;
            if cc == {
                case ISD.SETEQ; res = a == b;   case ISD.SETNE; res = a != b;
                case ISD.SETULT; res = a < b;   case ISD.SETUGT; res = a > b;
                case ISD.SETULE; res = a <= b;  case ISD.SETUGE; res = a >= b;
                case ISD.SETLT; res = sa < sb;  case ISD.SETGT; res = sa > sb;
                case ISD.SETLE; res = sa <= sb; case ISD.SETGE; res = sa >= sb;
                case; return SD_NULL;
            }
            return sd_get_bool_constant(dag, res, vt, opvt);
        }
        // Ensure that the constant occurs on the RHS: the swapped setcc must be legal (always for integers on X86)
        if c1 && !c2 {
            sw := sd_cc_swapped(cc);
            return sd_get_setcc(dag, vt, n2, n1, sw);
        }
    }
    return SD_NULL;
}

// ---------------------------------------------------------------- chains, registers, memory

sd_get_copy_to_reg :: (dag: *Sel_Dag, chain: SDValue, reg: u32, val: SDValue, glue := SD_NULL) -> SDValue {
    r := sd_get_register(dag, reg, sd_vt(dag, val));
    if sd_is_null(glue) {
        vts := sd_get_vt_list(dag, MVT.Other, MVT.Glue);
        tmp: [3] SDValue; tmp[0] = chain; tmp[1] = r; tmp[2] = val;
        // getCopyToReg(Chain, dl, Reg, N): getNode(ISD::CopyToReg, dl, MVT::Other, Ops) (single result)
        return .{ sd_get_node_raw(dag, ISD.CopyToReg, sd_get_vt_list(dag, MVT.Other), tmp), 0 };
    }
    vts := sd_get_vt_list(dag, MVT.Other, MVT.Glue);
    tmp: [4] SDValue; tmp[0] = chain; tmp[1] = r; tmp[2] = val; tmp[3] = glue;
    return .{ sd_get_node_raw(dag, ISD.CopyToReg, vts, tmp), 0 };
}
// getCopyToReg with a glue result even without an input glue (the "Glue" overload used by call lowering)
sd_get_copy_to_reg_glued :: (dag: *Sel_Dag, chain: SDValue, reg: u32, val: SDValue, glue: SDValue) -> SDValue {
    r := sd_get_register(dag, reg, sd_vt(dag, val));
    vts := sd_get_vt_list(dag, MVT.Other, MVT.Glue);
    if sd_is_null(glue) {
        tmp: [3] SDValue; tmp[0] = chain; tmp[1] = r; tmp[2] = val;
        return .{ sd_get_node_raw(dag, ISD.CopyToReg, vts, tmp), 0 };
    }
    tmp: [4] SDValue; tmp[0] = chain; tmp[1] = r; tmp[2] = val; tmp[3] = glue;
    return .{ sd_get_node_raw(dag, ISD.CopyToReg, vts, tmp), 0 };
}
sd_get_copy_from_reg :: (dag: *Sel_Dag, chain: SDValue, reg: u32, vt: MVT, glue := SD_NULL) -> SDValue {
    r := sd_get_register(dag, reg, vt);
    if sd_is_null(glue) {
        vts := sd_get_vt_list(dag, vt, MVT.Other);
        tmp: [2] SDValue; tmp[0] = chain; tmp[1] = r;
        return .{ sd_get_node_raw(dag, ISD.CopyFromReg, vts, tmp), 0 };
    }
    vts := sd_get_vt_list(dag, vt, MVT.Other, MVT.Glue);
    tmp: [3] SDValue; tmp[0] = chain; tmp[1] = r; tmp[2] = glue;
    return .{ sd_get_node_raw(dag, ISD.CopyFromReg, vts, tmp), 0 };
}

sd_get_token_factor :: (dag: *Sel_Dag, ops: [] SDValue) -> SDValue {
    if ops.count == 1 return ops[0];
    if ops.count == 2 return sd_get_node(dag, ISD.TokenFactor, MVT.Other, ops[0], ops[1]);
    // SelectionDAG::getTokenFactor splits at SDNode::getMaxNumOperands() (65535): never reached here
    return .{ sd_get_node_raw(dag, ISD.TokenFactor, sd_get_vt_list(dag, MVT.Other), ops), 0 };
}
sd_get_merge_values :: (dag: *Sel_Dag, ops: [] SDValue) -> SDValue {
    if ops.count == 1 return ops[0];
    vts: [..] MVT; vts.allocator = temp;
    for ops array_add(*vts, sd_vt(dag, it));
    return .{ sd_get_node_raw(dag, ISD.MERGE_VALUES, sd_get_vt_list_arr(dag, vts), ops), 0 };
}
sd_get_callseq_start :: (dag: *Sel_Dag, chain: SDValue, in_size: u64, out_size: u64) -> SDValue {
    vts := sd_get_vt_list(dag, MVT.Other, MVT.Glue);
    tmp: [3] SDValue; tmp[0] = chain;
    tmp[1] = sd_get_int_ptr_constant(dag, in_size, true); tmp[2] = sd_get_int_ptr_constant(dag, out_size, true);
    return .{ sd_get_node_raw(dag, ISD.CALLSEQ_START, vts, tmp), 0 };
}
sd_get_callseq_end :: (dag: *Sel_Dag, chain: SDValue, size1: u64, size2: u64, glue: SDValue) -> SDValue {
    vts := sd_get_vt_list(dag, MVT.Other, MVT.Glue);
    ops: [..] SDValue; ops.allocator = temp;
    array_add(*ops, chain, sd_get_int_ptr_constant(dag, size1, true), sd_get_int_ptr_constant(dag, size2, true));
    if !sd_is_null(glue) array_add(*ops, glue);
    return .{ sd_get_node_raw(dag, ISD.CALLSEQ_END, vts, ops), 0 };
}

sd_new_mmo :: (dag: *Sel_Dag, m: Sd_Mem_Operand) -> u32 {
    array_add(*dag.mmos, m);
    return cast(u32) (dag.mmos.count - 1);
}

// a MemSDNode: CSE'd on (opc, vts, ops, memory VT, subclass data, mmo flags, address space)
sd_get_mem_node :: (dag: *Sel_Dag, opc: u32, vts: u32, ops: [] SDValue, mem_vt: MVT, mmo: u32, sub: u8) -> u32 {
    k := sd_key_build(dag, opc, vts, ops, 0, 0, sub, mem_vt, sd_mmo_key(dag, opc, mmo), 0);
    e := sd_cse_find(dag, k);
    if e != SD_NULL_NODE {
        sd_update_loc_on_merge(dag, e);
        // cast<LoadSDNode>(E)->refineAlignment(MMO) etc.
        if dag.n_mmo[e] != NONE && dag.mmos[mmo].align > dag.mmos[dag.n_mmo[e]].align
            dag.mmos[dag.n_mmo[e]].align = dag.mmos[mmo].align;
        return e;
    }
    n := sd_new_node(dag, opc, vts, ops);
    dag.n_mem_vt[n] = mem_vt; dag.n_mmo[n] = mmo; dag.n_sub[n] = sub;
    sd_cse_insert(dag, n, k);   // (dag.ckey still holds this node's key)
    return n;
}

// getLoad(AM, ExtType, VT, dl, Chain, Ptr, Offset, MemVT, MMO)
sd_get_load_full :: (dag: *Sel_Dag, am: u32, ext: u32, vt: MVT, chain: SDValue, ptr: SDValue, offset: SDValue, mem_vt: MVT, mmo: u32) -> SDValue {
    ext2 := ext;
    if vt == mem_vt ext2 = ISD.NON_EXTLOAD;
    vts: u32;
    if am != ISD.UNINDEXED vts = sd_get_vt_list(dag, vt, sd_vt(dag, ptr), MVT.Other);
    else vts = sd_get_vt_list(dag, vt, MVT.Other);
    tmp: [3] SDValue; tmp[0] = chain; tmp[1] = ptr; tmp[2] = offset;
    sub := cast(u8) (ext2 | (am << SUB_IDX_SHIFT));
    return .{ sd_get_mem_node(dag, ISD.LOAD, vts, tmp, mem_vt, mmo, sub), 0 };
}
sd_get_load :: (dag: *Sel_Dag, vt: MVT, chain: SDValue, ptr: SDValue, mmo: u32) -> SDValue {
    undef := sd_get_undef(dag, sd_vt(dag, ptr));
    return sd_get_load_full(dag, ISD.UNINDEXED, ISD.NON_EXTLOAD, vt, chain, ptr, undef, vt, mmo);
}
sd_get_ext_load :: (dag: *Sel_Dag, ext: u32, vt: MVT, chain: SDValue, ptr: SDValue, mem_vt: MVT, mmo: u32) -> SDValue {
    undef := sd_get_undef(dag, sd_vt(dag, ptr));
    return sd_get_load_full(dag, ISD.UNINDEXED, ext, vt, chain, ptr, undef, mem_vt, mmo);
}
// getStore(Chain, dl, Val, Ptr, MMO) / getTruncStore
sd_get_store_full :: (dag: *Sel_Dag, chain: SDValue, val: SDValue, ptr: SDValue, mem_vt: MVT, mmo: u32, is_trunc: bool) -> SDValue {
    vts := sd_get_vt_list(dag, MVT.Other);
    undef := sd_get_undef(dag, sd_vt(dag, ptr));
    tmp: [4] SDValue; tmp[0] = chain; tmp[1] = val; tmp[2] = ptr; tmp[3] = undef;
    sub: u8 = 0; if is_trunc sub = SUB_TRUNC;
    return .{ sd_get_mem_node(dag, ISD.STORE, vts, tmp, mem_vt, mmo, sub), 0 };
}
sd_get_store :: (dag: *Sel_Dag, chain: SDValue, val: SDValue, ptr: SDValue, mmo: u32) -> SDValue {
    return sd_get_store_full(dag, chain, val, ptr, sd_vt(dag, val), mmo, false);
}
sd_get_trunc_store :: (dag: *Sel_Dag, chain: SDValue, val: SDValue, ptr: SDValue, svt: MVT, mmo: u32) -> SDValue {
    if sd_vt(dag, val) == svt return sd_get_store(dag, chain, val, ptr, mmo);
    return sd_get_store_full(dag, chain, val, ptr, svt, mmo, true);
}

// getZExtOrTrunc / getSExtOrTrunc / getAnyExtOrTrunc / getZeroExtendInReg
sd_get_zext_or_trunc :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> SDValue {
    b := mvt_size_in_bits(sd_vt(dag, v)); w := mvt_size_in_bits(vt);
    if w > b return sd_get_node(dag, ISD.ZERO_EXTEND, vt, v);
    if w < b return sd_get_node(dag, ISD.TRUNCATE, vt, v);
    return v;
}
sd_get_sext_or_trunc :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> SDValue {
    b := mvt_size_in_bits(sd_vt(dag, v)); w := mvt_size_in_bits(vt);
    if w > b return sd_get_node(dag, ISD.SIGN_EXTEND, vt, v);
    if w < b return sd_get_node(dag, ISD.TRUNCATE, vt, v);
    return v;
}
sd_get_any_ext_or_trunc :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> SDValue {
    b := mvt_size_in_bits(sd_vt(dag, v)); w := mvt_size_in_bits(vt);
    if w > b return sd_get_node(dag, ISD.ANY_EXTEND, vt, v);
    if w < b return sd_get_node(dag, ISD.TRUNCATE, vt, v);
    return v;
}
sd_get_not :: (dag: *Sel_Dag, v: SDValue, vt: MVT) -> SDValue {
    return sd_get_node(dag, ISD.XOR, vt, v, sd_get_all_ones_constant(dag, vt));
}

// ---------------------------------------------------------------- machine nodes

// getMachineNode(Opcode, dl, VTs, Ops): CSE'd unless it produces glue
sd_get_machine_node :: (dag: *Sel_Dag, mopc: u32, vts: u32, ops: [] SDValue) -> u32 {
    return sd_get_node_raw(dag, ~mopc, vts, ops);
}
// setNodeMemRefs(MachineSDNode*, ArrayRef<MachineMemOperand*>)
sd_set_node_mem_refs :: (dag: *Sel_Dag, n: u32, mmos: [] u32) {
    dag.n_mmo[n] = cast(u32) dag.memref_pool.count;
    dag.n_nmmo[n] = cast(u32) mmos.count;
    for mmos array_add(*dag.memref_pool, it);
}

// ---------------------------------------------------------------- deletion

sd_log_deleted :: (dag: *Sel_Dag, n: u32, e: u32) {
    array_add(*dag.deleted_log, .{ n, e });
}

// DeallocateNode: drop operands, unlink from AllNodes, mark DELETED_NODE
sd_deallocate_node :: (dag: *Sel_Dag, n: u32) {
    sd_drop_operands(dag, n);
    sd_allnodes_remove(dag, n);
    dag.n_opc[n] = ISD.DELETED_NODE;
}
sd_drop_operands :: (dag: *Sel_Dag, n: u32) {
    for i: 0..cast(s64) dag.n_nops[n] - 1 {
        u := dag.n_ops[n] + cast(u32) i;
        sd_use_remove_from_list(dag, u);
        dag.uses[u].node = SD_NULL_NODE;
    }
    dag.n_nops[n] = 0;
}

// SDNode::hasAnyUseOfValue
sd_has_any_use_of_value :: (dag: *Sel_Dag, v: SDValue) -> bool {
    u := dag.n_first_use[v.node];
    while u != SD_NULL_NODE {
        if dag.uses[u].res == v.res return true;
        u = dag.uses[u].next;
    }
    return false;
}

sd_remove_dead_nodes_list :: (dag: *Sel_Dag, dead: *[..] u32) {
    while dead.count {
        n := pop(dead);
        if dag.n_opc[n] == ISD.DELETED_NODE continue;
        sd_log_deleted(dag, n, SD_NULL_NODE);
        sd_remove_from_cse(dag, n);
        for i: 0..cast(s64) dag.n_nops[n] - 1 {
            u := dag.n_ops[n] + cast(u32) i;
            opn := dag.uses[u].node;
            sd_use_set(dag, u, SD_NULL);
            if opn != SD_NULL_NODE && sd_use_empty(dag, opn) array_add(dead, opn);
        }
        dag.n_nops[n] = 0;
        sd_allnodes_remove(dag, n);
        dag.n_opc[n] = ISD.DELETED_NODE;
    }
}

// The root is kept alive by a HandleSDNode in LLVM; here by a temporary use row owned by no node.
sd_handle_begin :: (dag: *Sel_Dag, v: SDValue) -> u32 {
    tmp: [1] SDValue; tmp[0] = v;
    return sd_alloc_uses(dag, SD_NULL_NODE, tmp);
}
sd_handle_end :: (dag: *Sel_Dag, h: u32) -> SDValue {
    v := SDValue.{ dag.uses[h].node, dag.uses[h].res };
    sd_use_remove_from_list(dag, h);
    dag.uses[h].node = SD_NULL_NODE;
    return v;
}

// HandleSDNode for clients (SelectionDAGISel::DoInstructionSelection)
sd_make_handle :: (dag: *Sel_Dag, v: SDValue) -> u32 { return sd_handle_begin(dag, v); }
sd_handle_value :: (dag: *Sel_Dag, h: u32) -> SDValue { return .{ dag.uses[h].node, dag.uses[h].res }; }
sd_remove_handle :: (dag: *Sel_Dag, h: u32) { sd_handle_end(dag, h); }

// RemoveDeadNodes()
sd_remove_dead_nodes :: (dag: *Sel_Dag) {
    h := sd_handle_begin(dag, dag.root);
    dead: [..] u32; dead.allocator = temp;
    for sd_all_nodes(dag) if sd_use_empty(dag, it) array_add(*dead, it);
    sd_remove_dead_nodes_list(dag, *dead);
    dag.root = sd_handle_end(dag, h);
}
// RemoveDeadNode(N)
sd_remove_dead_node :: (dag: *Sel_Dag, n: u32) {
    h := sd_handle_begin(dag, dag.root);
    dead: [..] u32; dead.allocator = temp;
    array_add(*dead, n);
    sd_remove_dead_nodes_list(dag, *dead);
    dag.root = sd_handle_end(dag, h);
}
// DeleteNode(N): N must be dead
sd_delete_node :: (dag: *Sel_Dag, n: u32) {
    sd_remove_from_cse(dag, n);
    assert(sd_use_empty(dag, n), "Cannot delete a node that is not dead!");
    sd_deallocate_node(dag, n);
}

// ---------------------------------------------------------------- RAUW

// AddModifiedNodeToCSEMaps: re-insert N after its operands changed; if an identical node exists, N is replaced
// by it (ReplaceAllUsesWith(N, Existing)) and deleted.
sd_add_modified_node_to_cse :: (dag: *Sel_Dag, n: u32) {
    if !sd_do_not_cse(dag, dag.n_opc[n], dag.n_vts[n]) && dag.n_opc[n] != ISD.EntryToken {
        k := sd_node_key_current(dag, n);
        e := sd_cse_find(dag, k);
        if e != SD_NULL_NODE && e != n {
            sd_rauw_node(dag, n, e);
            sd_log_deleted(dag, n, e);
            if dag.listen_events array_add(*dag.events, .{ n, e });   // NodeDeleted(N, Existing)
            sd_deallocate_node(dag, n);
            return;
        }
        if e == SD_NULL_NODE sd_cse_insert(dag, n, k);
        else sd_set_node_key(dag, n, k, sd_key_hash(k));
    }
    // If the node doesn't already exist, we updated it. Inform listeners.
    if dag.listen_events array_add(*dag.events, .{ n, SD_NULL_NODE });   // NodeUpdated(N)
}

// ReplaceAllUsesWith(SDValue From, SDValue To): every use of result From.res of From.node, one user at a time (all
// of that user's uses at once, as LLVM's use-list walk does), re-CSE'ing each modified user
sd_replace_all_uses_with :: (dag: *Sel_Dag, from: SDValue, to: SDValue) {
    if from == to return;
    n := from.node;
    while true {
        u := dag.n_first_use[n];
        while u != SD_NULL_NODE && dag.uses[u].res != from.res u = dag.uses[u].next;
        if u == SD_NULL_NODE break;
        user := dag.uses[u].user;
        if user == SD_NULL_NODE { sd_use_set(dag, u, to); continue; }   // a handle
        sd_remove_from_cse(dag, user);
        uu := dag.n_first_use[n];
        while uu != SD_NULL_NODE {
            nx := dag.uses[uu].next;
            if dag.uses[uu].user == user && dag.uses[uu].res == from.res sd_use_set(dag, uu, to);
            uu = nx;
        }
        sd_add_modified_node_to_cse(dag, user);
    }
    if dag.root == from dag.root = to;
}

// ReplaceAllUsesWith(SDNode *From, SDNode *To): every result i of From becomes result i of To
sd_rauw_node :: (dag: *Sel_Dag, from: u32, to: u32) {
    if from == to return;
    for i: 0..cast(s64) sd_nvals(dag, from) - 1 sd_replace_all_uses_with(dag, .{ from, cast(u32) i }, .{ to, cast(u32) i });
}
// ReplaceAllUsesOfValuesWith(From[], To[])
sd_rauw_values :: (dag: *Sel_Dag, from: [] SDValue, to: [] SDValue) {
    for from sd_replace_all_uses_with(dag, it, to[it_index]);
}
// ReplaceAllUsesWith(SDNode *From, const SDValue *To)
sd_rauw_node_values :: (dag: *Sel_Dag, from: u32, to: [] SDValue) {
    for i: 0..cast(s64) sd_nvals(dag, from) - 1 sd_replace_all_uses_with(dag, .{ from, cast(u32) i }, to[i]);
}

// UpdateNodeOperands(N, Ops): returns the (possibly existing, CSE'd) node
sd_update_node_operands :: (dag: *Sel_Dag, n: u32, ops: [] SDValue) -> u32 {
    assert(cast(u32) ops.count == dag.n_nops[n], "Update with wrong number of operands");
    same := true;
    for ops if sd_op(dag, n, cast(u32) it_index) != it { same = false; break; }
    if same return n;
    // FindModifiedNodeSlot (doNotCSE nodes have no slot: they are neither looked up nor removed and re-inserted)
    insert_pos := false;
    if !sd_do_not_cse(dag, dag.n_opc[n], dag.n_vts[n]) {
        k := sd_key_build(dag, dag.n_opc[n], dag.n_vts[n], ops, dag.n_aux[n], dag.n_aux2[n], dag.n_sub[n], dag.n_mem_vt[n], sd_mmo_key(dag, dag.n_opc[n], dag.n_mmo[n]), 0);
        e := sd_cse_find(dag, k);
        if e != SD_NULL_NODE return e;
        insert_pos = true;
    }
    // Nope it doesn't. Remove the node from its current place in the maps (if it was not in them, it is not put in).
    if insert_pos && !sd_remove_from_cse(dag, n) insert_pos = false;
    for ops {
        u := dag.n_ops[n] + cast(u32) it_index;
        if dag.uses[u].node != it.node || dag.uses[u].res != it.res sd_use_set(dag, u, it);
    }
    // If this gets put into a CSE map, add it.
    if insert_pos {
        k := sd_node_key(dag, n, ops);
        sd_cse_insert(dag, n, k);
    }
    return n;
}

// MorphNodeTo(N, Opc, VTs, Ops): reuse N for a new node; returns an existing identical node if there is one
sd_morph_node_to :: (dag: *Sel_Dag, n: u32, opc: u32, vts: u32, ops: [] SDValue) -> u32 {
    do_cse := !sd_do_not_cse(dag, opc, vts);
    if do_cse {
        k := sd_key_build(dag, opc, vts, ops, 0, 0, 0, .INVALID_SIMPLE_VALUE_TYPE, 0, 0);
        e := sd_cse_find(dag, k);
        if e != SD_NULL_NODE {
            // UpdateSDLocOnMergeSDNode(ON, SDLoc(N)): the merged node gets the smaller IROrder
            if dag.n_order[n] < dag.n_order[e] dag.n_order[e] = dag.n_order[n];
            return e;
        }
    }
    // if (!RemoveNodeFromCSEMaps(N)) IP = nullptr: a node that was not in the CSE map is not inserted after the morph
    if !sd_remove_from_cse(dag, n) do_cse = false;
    dag.n_opc[n] = opc;
    dag.n_vts[n] = vts;
    dag.n_aux[n] = 0; dag.n_aux2[n] = 0; dag.n_sub[n] = 0; dag.n_mem_vt[n] = .INVALID_SIMPLE_VALUE_TYPE; dag.n_mmo[n] = NONE; dag.n_nmmo[n] = 0;
    // Clear the operands list, updating used nodes to remove this from their use list. Keep track of any operands
    // that become dead as a result.
    dead_candidates := *dag.morph_dead_candidates;
    dead_candidates.count = 0;
    for i: 0..cast(s64) dag.n_nops[n] - 1 {
        u := dag.n_ops[n] + cast(u32) i;
        used := dag.uses[u].node;
        sd_use_set(dag, u, SD_NULL);
        if used != SD_NULL_NODE && sd_use_empty(dag, used) array_add(dead_candidates, used);
    }
    dag.n_ops[n] = sd_alloc_uses(dag, n, ops);
    dag.n_nops[n] = cast(u32) ops.count;
    if do_cse sd_cse_insert(dag, n, *dag.ckey);   // (dag.ckey still holds the key built above)
    // Delete any nodes that are still dead after adding the uses for the new operands.
    if dead_candidates.count {
        dead := *dag.morph_dead;
        dead.count = 0;
        for dead_candidates.* if sd_use_empty(dag, it) array_add(dead, it);
        sd_remove_dead_nodes_list(dag, dead);
    }
    return n;
}
// SelectNodeTo(N, MachineOpc, VTs, Ops)
sd_select_node_to :: (dag: *Sel_Dag, n: u32, mopc: u32, vts: u32, ops: [] SDValue) -> u32 {
    r := sd_morph_node_to(dag, n, ~mopc, vts, ops);
    dag.n_id[r] = -1;   // Reset the NodeID to -1.
    if r != n {
        // An equivalent node existed (MorphNodeTo returned it): ReplaceAllUsesWith(N, New); RemoveDeadNode(N)
        sd_rauw_node(dag, n, r);
        sd_remove_dead_node(dag, n);
    }
    return r;
}

// ---------------------------------------------------------------- topological order

// AssignTopologicalOrder: reorders AllNodes so that operands come before users, sets NodeIds, returns the size
sd_assign_topological_order :: (dag: *Sel_Dag) -> u32 {
    dag_size: u32 = 0;
    sorted_pos := dag.first;
    n := dag.first;
    while n != SD_NULL_NODE {
        next := dag.n_next[n];
        degree := dag.n_nops[n];
        if degree == 0 {
            dag.n_id[n] = cast(s32) dag_size; dag_size += 1;
            if n != sorted_pos {
                sd_allnodes_unlink(dag, n);
                sd_allnodes_insert_before(dag, sorted_pos, n);
            } else {
                sorted_pos = dag.n_next[sorted_pos];
            }
            if n != sorted_pos && dag.n_next[n] != sorted_pos {}
        } else {
            dag.n_id[n] = cast(s32) degree;
        }
        n = next;
    }
    // sorted_pos: after the moves above, the first node that has operands (the nodes moved were inserted before it)
    n = dag.first;
    while n != SD_NULL_NODE {
        u := dag.n_first_use[n];
        while u != SD_NULL_NODE {
            p := dag.uses[u].user;
            u = dag.uses[u].next;
            if p == SD_NULL_NODE continue;
            degree := dag.n_id[p] - 1;
            if degree == 0 {
                dag.n_id[p] = cast(s32) dag_size; dag_size += 1;
                if p != sorted_pos {
                    sd_allnodes_unlink(dag, p);
                    sd_allnodes_insert_before(dag, sorted_pos, p);
                } else {
                    sorted_pos = dag.n_next[sorted_pos];
                }
            } else {
                dag.n_id[p] = degree;
            }
        }
        if n == sorted_pos fatal("SelectionDAG: AssignTopologicalOrder overran the sorted position (cycle in the DAG)");
        n = dag.n_next[n];
    }
    assert(sorted_pos == SD_NULL_NODE, "Topological sort incomplete!");
    assert(dag_size == dag.num_nodes, "Node count mismatch!");
    return dag_size;
}

// ---------------------------------------------------------------- MVT helpers

// MVT::getScalarType
sd_scalar_vt :: (vt: MVT) -> MVT { return ifx mvt_is_vector(vt) then mvt_vector_element_type(vt) else vt; }
sd_scalar_bits :: (vt: MVT) -> u32 { return mvt_size_in_bits(sd_scalar_vt(vt)); }

// ---------------------------------------------------------------- thin helpers for lowering

// getBitcast
sd_get_bitcast :: (dag: *Sel_Dag, vt: MVT, v: SDValue) -> SDValue {
    if sd_vt(dag, v) == vt return v;
    return sd_get_node(dag, ISD.BITCAST, vt, v);
}
sd_get_target_external_symbol :: (dag: *Sel_Dag, name: string, vt: MVT, tflags: u8 = 0) -> SDValue {
    return sd_get_external_symbol(dag, name, vt, true, tflags);
}
sd_global :: inline (dag: *Sel_Dag, n: u32) -> Value_Id { return cast(Value_Id) dag.n_aux[n]; }
sd_global_offset :: inline (dag: *Sel_Dag, n: u32) -> s64 { return cast,no_check(s64) dag.n_aux2[n]; }
sd_target_flags :: inline (dag: *Sel_Dag, n: u32) -> u8 { return dag.n_sub[n]; }
sd_symbol :: inline (dag: *Sel_Dag, n: u32) -> string { return dag.symbols[dag.n_aux[n]]; }
// a MachineMemOperand with no pointer info (MachinePointerInfo())
sd_mmo_unknown :: (dag: *Sel_Dag, vt: MVT, flags: u32 = SD_MMO_LOAD) -> u32 {
    m: Sd_Mem_Operand;
    m.flags = flags;
    m.size = (mvt_size_in_bits(vt) + 7) / 8;
    m.align = m.size;
    return sd_new_mmo(dag, m);
}
