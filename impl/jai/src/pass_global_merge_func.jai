// global-merge-func: a port of llvm/lib/CodeGen/GlobalMergeFunctions.cpp (GlobalMergeFuncPass::run,
// GlobalMergeFunc::run / analyze / merge, isEligibleFunction, ignoreOp, canParameterizeCallOperand,
// createMergedFunction, createThunk, checkConstHashCompatible, checkConstLocationCompatible, computeParamInfo) and
// the parts of llvm/lib/CGData/StableFunctionMap.cpp it uses (insert, finalize, removeIdenticalIndexPair,
// isProfitable). The structural hash with ignored operands is StructuralHashWithDifferences
// (llvm/lib/IR/StructuralHash.cpp; analysis_printers_extras_b.jai's Sh with ignore_gm).
//
// opt registers the pass without a module summary and without codegen data (-codegen-data-generate /
// -codegen-data-use-path are not supported options here), so it always runs the local merger: functions of this
// module with the same hash are each turned into a thunk calling a parameterized copy `<name>.Tgm` (the linker's
// identical code folding merges the copies).
//
// The IndexOperandHashMaps are DenseMap<std::pair<unsigned, unsigned>, stable_hash>: computeParamInfo orders the
// parameters by the first location of each in the root function's map, so the maps are emulated with LLVM's
// bucket layout (linear probing, combineHashValue of the two `x * 37` hashes, growth at 3/4, Knuth's algorithm R
// on erase).

gmf_cl: struct {
    min_merges: u64 = 2;            // -global-merging-min-merges
    min_instrs: u64 = 1;            // -global-merging-min-instrs
    max_params: u64 = 0xFFFF_FFFF;  // -global-merging-max-params
    skip_no_params := true;         // -global-merging-skip-no-params
    inst_overhead: float64 = 1.2;   // -global-merging-inst-overhead
    param_overhead: float64 = 2.0;  // -global-merging-param-overhead
    call_overhead: float64 = 1.0;   // -global-merging-call-overhead
    extra_threshold: float64 = 0.0; // -global-merging-extra-threshold
    disable_cgdata := false;        // -disable-cgdata-for-merging (the local merger runs either way)
};
gmf_parse_cl_opt :: (name: string, value: string, has_value: bool) -> bool {
    uint_opt :: (p: *u64) #expand {
        if !has_value fatal("option -% needs a value", name);
        v, ok, rest := string_to_int(value);
        if !ok || rest.count || v < 0 || v > 0xFFFF_FFFF fatal("invalid unsigned value '%' for option -%", value, name);
        p.* = cast(u64) v;
    }
    double_opt :: (p: *float64) #expand {
        if !has_value fatal("option -% needs a value", name);
        v, ok, rest := string_to_float64(value);
        if !ok || rest.count fatal("invalid floating-point value '%' for option -%", value, name);
        p.* = v;
    }
    bool_opt :: (p: *bool) #expand {
        if !has_value || value == "true" || value == "1" || value == "TRUE" || value == "True" p.* = true;
        else if value == "false" || value == "0" || value == "FALSE" || value == "False" p.* = false;
        else fatal("invalid boolean value '%' for option -%", value, name);
    }
    if name == {
        case "global-merging-min-merges"; uint_opt(*gmf_cl.min_merges);
        case "global-merging-min-instrs"; uint_opt(*gmf_cl.min_instrs);
        case "global-merging-max-params"; uint_opt(*gmf_cl.max_params);
        case "global-merging-skip-no-params"; bool_opt(*gmf_cl.skip_no_params);
        case "global-merging-inst-overhead"; double_opt(*gmf_cl.inst_overhead);
        case "global-merging-param-overhead"; double_opt(*gmf_cl.param_overhead);
        case "global-merging-call-overhead"; double_opt(*gmf_cl.call_overhead);
        case "global-merging-extra-threshold"; double_opt(*gmf_cl.extra_threshold);
        case "disable-cgdata-for-merging"; bool_opt(*gmf_cl.disable_cgdata);
        case; return false;
    }
    return true;
}

// ---------------------------------------------------------------- DenseMap<IndexPair, stable_hash>

Gmf_Entry :: struct { inst: u32; opnd: u32; hash: u64; }
Gmf_Pair_Map :: struct {
    entries: [..] Gmf_Entry;   // storage; a bucket holds an index
    buckets: [..] s32;        // -1 = empty
    count: s64;
}
gmf_pair_hash :: (inst: u32, opnd: u32) -> u32 { return dm_combine_hash(inst * 37, opnd * 37); }
gmf_map_find :: (m: *Gmf_Pair_Map, inst: u32, opnd: u32) -> s64 {   // bucket index or -1
    n := m.buckets.count;
    if n == 0 return -1;
    mask := cast(u32) (n - 1);
    k := gmf_pair_hash(inst, opnd) & mask;
    while true {
        e := m.buckets[k];
        if e < 0 return -1;
        if m.entries[e].inst == inst && m.entries[e].opnd == opnd return k;
        k = (k + 1) & mask;
    }
    return -1;
}
gmf_map_place :: (m: *Gmf_Pair_Map, e: s32) {
    mask := cast(u32) (m.buckets.count - 1);
    k := gmf_pair_hash(m.entries[e].inst, m.entries[e].opnd) & mask;
    while m.buckets[k] >= 0 k = (k + 1) & mask;
    m.buckets[k] = e;
}
// try_emplace / operator[] (an existing key keeps its bucket; operator[] then assigns)
gmf_map_set :: (m: *Gmf_Pair_Map, inst: u32, opnd: u32, hash: u64) {
    b := gmf_map_find(m, inst, opnd);
    if b >= 0 { m.entries[m.buckets[b]].hash = hash; return; }
    n := m.buckets.count;
    if (m.count + 1) * 4 >= n * 3 {
        nn := max(64, n * 2);
        old: [..] s32; old.allocator = temp;
        for m.buckets array_add(*old, it);
        m.buckets.count = 0;
        for 0..nn - 1 array_add(*m.buckets, -1);
        for old if it >= 0 gmf_map_place(m, it);
    }
    array_add(*m.entries, .{inst, opnd, hash});
    gmf_map_place(m, cast(s32) (m.entries.count - 1));
    m.count += 1;
}
gmf_map_get :: (m: *Gmf_Pair_Map, inst: u32, opnd: u32) -> (bool, u64) {
    b := gmf_map_find(m, inst, opnd);
    if b < 0 return false, 0;
    return true, m.entries[m.buckets[b]].hash;
}
// erase: eraseFromFilledBucket (Knuth TAOCP 6.4 Algorithm R)
gmf_map_erase :: (m: *Gmf_Pair_Map, inst: u32, opnd: u32) {
    b := gmf_map_find(m, inst, opnd);
    if b < 0 return;
    m.count -= 1;
    mask := cast(u32) (m.buckets.count - 1);
    i := cast(u32) b;
    j := i;
    while true {
        j = (j + 1) & mask;
        if m.buckets[j] < 0 break;
        e := m.entries[m.buckets[j]];
        ideal := gmf_pair_hash(e.inst, e.opnd);
        if ((i - ideal) & mask) < ((j - ideal) & mask) {
            m.buckets[i] = m.buckets[j];
            i = j;
        }
    }
    m.buckets[i] = -1;
}
// the entries in iteration (bucket) order
gmf_map_order :: (m: *Gmf_Pair_Map) -> [..] Gmf_Entry {
    out: [..] Gmf_Entry; out.allocator = temp;
    for m.buckets if it >= 0 array_add(*out, m.entries[it]);
    return out;
}
gmf_map_new :: () -> Gmf_Pair_Map {
    m: Gmf_Pair_Map;
    m.entries.allocator = temp; m.buckets.allocator = temp;
    return m;
}

// ---------------------------------------------------------------- eligibility and hashing

// canParameterizeCallOperand
gmf_can_parameterize_call_operand :: (ci: Value_Id, k: u32) -> bool {
    if call_is_inline_asm(ci) return false;
    callee := strip_pointer_casts(call_callee(ci));
    if vkind(callee) == .FUNCTION {
        if glob(callee).intrinsic return false;
        n := vname(callee);
        if begins_with(n, "objc_msgSend$") return false;
        if begins_with(n, "__dtrace") return false;
    }
    if k == nops(ci) - 1 {
        if call_has_bundle(ci, "ptrauth") return false;
    } else {
        // isOperandBundleOfType(OB_clang_arc_attachedcall, OpIdx)
        nb := call_num_bundles(ci);
        for b: 0..cast(s64) nb - 1 {
            lo, hi := call_bundle_range(ci, cast(u32) b);
            if k >= lo && k < hi && call_bundle_tag(ci, cast(u32) b) == "clang.arc.attachedcall" return false;
        }
    }
    return true;
}
// ignoreOp
gmf_ignore_op :: (i: Value_Id, k: u32) -> bool {
    if k >= nops(i) return false;
    o := inst_op(i);
    if o != .LOAD && o != .STORE && o != .CALL && o != .INVOKE return false;
    if !is_constant_kind(vkind(op(i, k))) return false;
    if o == .CALL || o == .INVOKE return gmf_can_parameterize_call_operand(i, k);
    return true;
}
// isEligibleFunction
gmf_is_eligible :: (f: Value_Id) -> bool {
    if is_declaration(f) return false;
    if fn_has_fn_attr(f, .NoMerge) || fn_has_fn_attr(f, .AlwaysInline) return false;
    if glob(f).linkage == .AVAILABLE_EXTERNALLY return false;
    if func_vararg(glob(f).value_type) return false;
    if glob(f).cc == 20 return false;   // CallingConv::SwiftTail
    if vname(f).count == 0 return false;
    for b: fn_blocks(f) for i: block_insts(b) {
        o := inst_op(i);
        if o == .CALL && call_tail_kind(i) == 2 return false;   // isMustTailCall
    }
    return true;
}

Gmf_Hash_Info :: struct {
    hash: u64;
    insts: [..] Value_Id;   // IndexInstruction
    map: Gmf_Pair_Map;       // IndexOperandHashMap
}
// StructuralHashWithDifferences(F, ignoreOp)
gmf_hash :: (f: Value_Id) -> Gmf_Hash_Info {
    s := sh_new(true);
    s.ignore_gm = true;
    sh_update_function(*s, f);
    r: Gmf_Hash_Info;
    r.hash = s.hash;
    r.insts = s.index_insts;
    r.map = gmf_map_new();
    for s.ignored gmf_map_set(*r.map, cast(u32) it.inst, cast(u32) it.opnd, it.hash);
    return r;
}

// StableFunctionMap::StableFunctionEntry
Gmf_Sf :: struct {
    hash: u64;
    inst_count: u64;
    map: Gmf_Pair_Map;
}
Gmf_Group :: struct {
    hash: u64;
    sfs: [..] Gmf_Sf;
    deleted: bool;
}

// ---------------------------------------------------------------- the pass

// GlobalMergeFunc::run (local merger)
global_merge_func_run :: () -> Preserved {
    // analyze: LocalFunctionMap->insert(StableFunction) for every eligible function
    groups: [..] Gmf_Group; groups.allocator = temp;
    group_of: Table(u64, s64); group_of.allocator = temp;
    for f: ir.m_functions {
        if !gmf_is_eligible(f) continue;
        fi := gmf_hash(f);
        sf: Gmf_Sf;
        sf.hash = fi.hash;
        sf.inst_count = cast(u64) fi.insts.count;
        // StableFunctionMap::insert: the IndexOperandHashes vector (FI's map in iteration order) into a new map
        sf.map = gmf_map_new();
        for gmf_map_order(*fi.map) gmf_map_set(*sf.map, it.inst, it.opnd, it.hash);
        found, gi := table_find(*group_of, fi.hash);
        if !found {
            g: Gmf_Group; g.hash = fi.hash; g.sfs.allocator = temp;
            array_add(*groups, g);
            gi = groups.count - 1;
            table_set(*group_of, fi.hash, gi);
        }
        array_add(*groups[gi].sfs, sf);
    }
    // finalize (the stable sort by module name keeps the order: one module)
    for * g: groups {
        rsf := *g.sfs[0];
        invalid := false;
        for k: 1..g.sfs.count - 1 {
            sf := *g.sfs[k];
            if rsf.inst_count != sf.inst_count { invalid = true; break; }
            if rsf.map.count != sf.map.count { invalid = true; break; }
            for gmf_map_order(*rsf.map) {
                ok := gmf_map_get(*sf.map, it.inst, it.opnd);
                if !ok { invalid = true; break; }
            }
        }
        if invalid { g.deleted = true; continue; }
        // removeIdenticalIndexPair
        to_delete: [..] Gmf_Entry; to_delete.allocator = temp;
        for e: gmf_map_order(*rsf.map) {
            identical := true;
            for k: 1..g.sfs.count - 1 {
                _, h := gmf_map_get(*g.sfs[k].map, e.inst, e.opnd);
                if h != e.hash { identical = false; break; }
            }
            if identical array_add(*to_delete, e);
        }
        for e: to_delete for * sf: g.sfs gmf_map_erase(*sf.map, e.inst, e.opnd);
        if !gmf_is_profitable(g) g.deleted = true;
    }

    // merge
    changed := false;
    Gmf_Cand :: struct { f: Value_Id; fi: Gmf_Hash_Info; }
    by_hash: [..] [..] Gmf_Cand; by_hash.allocator = temp;
    hash_of: [..] s64; hash_of.allocator = temp;
    slot_of: Table(u64, s64); slot_of.allocator = temp;
    fns: [..] Value_Id; fns.allocator = temp;
    for ir.m_functions array_add(*fns, it);
    for f: fns {
        if !gmf_is_eligible(f) continue;
        fi := gmf_hash(f);
        found, gi := table_find(*group_of, fi.hash);
        if !found || groups[gi].deleted continue;
        fs, slot := table_find(*slot_of, fi.hash);
        if !fs {
            c: [..] Gmf_Cand; c.allocator = temp;
            array_add(*by_hash, c);
            array_add(*hash_of, gi);
            slot = by_hash.count - 1;
            table_set(*slot_of, fi.hash, slot);
        }
        array_add(*by_hash[slot], .{f, fi});
    }
    for cands, slot: by_hash {
        g := *groups[hash_of[slot]];
        rsf := *g.sfs[0];
        have_params := false;
        params_locs: [..] [..] Gmf_Entry;
        Gmf_Fmi :: struct { f: Value_Id; insts: [..] Value_Id; }
        fmis: [..] Gmf_Fmi; fmis.allocator = temp;
        for * c: cands {
            if rsf.inst_count != cast(u64) c.fi.insts.count continue;
            // hasValidSharedConst
            valid := true;
            for gmf_map_order(*rsf.map) if !gmf_ignore_op(c.fi.insts[it.inst], it.opnd) { valid = false; break; }
            if !valid continue;
            for * sf: g.sfs {
                if !gmf_check_const_hash_compatible(*sf.map, *c.fi.map) continue;
                if !have_params { params_locs = gmf_compute_param_info(g); have_params = true; }
                if !gmf_check_const_location_compatible(sf, c.fi.insts, params_locs) continue;
                array_add(*fmis, .{c.f, c.fi.insts});
                break;
            }
        }
        for fmi: fmis {
            changed = true;
            params: [..] Value_Id; params.allocator = temp;
            ptys: [..] Type_Id; ptys.allocator = temp;
            for locs: params_locs {
                c := op(fmi.insts[locs[0].inst], locs[0].opnd);
                array_add(*params, c);
                array_add(*ptys, vtype(c));
            }
            merged := gmf_create_merged_function(fmi.f, fmi.insts, ptys, params_locs);
            gmf_create_thunk(fmi.f, params, merged);
        }
    }
    if !changed return PRESERVE_ALL;
    return PRESERVE_NONE;
}

// isProfitable
gmf_is_profitable :: (g: *Gmf_Group) -> bool {
    n := cast(u64) g.sfs.count;
    if n < gmf_cl.min_merges return false;
    inst_count := g.sfs[0].inst_count;
    if inst_count < gmf_cl.min_instrs return false;
    cost: float64 = 0.0;
    for * sf: g.sfs {
        uniq: Table(u64, bool); uniq.allocator = temp;
        for gmf_map_order(*sf.map) table_set(*uniq, it.hash, true);
        pc := cast(u64) uniq.count;
        if pc > gmf_cl.max_params return false;
        if gmf_cl.skip_no_params && pc == 0 return false;
        cost += cast(float64) pc * gmf_cl.param_overhead + gmf_cl.call_overhead;
    }
    cost += gmf_cl.extra_threshold;
    // InstCount * (StableFunctionCount - 1) is unsigned arithmetic
    benefit := cast(float64) cast(u32) (inst_count * (n - 1)) * gmf_cl.inst_overhead;
    return benefit > cost;
}

// checkConstHashCompatible(Old = the stable function's map, Curr = the function's)
gmf_check_const_hash_compatible :: (old: *Gmf_Pair_Map, curr: *Gmf_Pair_Map) -> bool {
    old_to_curr: Table(u64, u64); old_to_curr.allocator = temp;
    for gmf_map_order(old) {
        ok, ch := gmf_map_get(curr, it.inst, it.opnd);
        if !ok return false;
        found, mapped := table_find(*old_to_curr, it.hash);
        if !found table_set(*old_to_curr, it.hash, ch);
        else if mapped != ch return false;
    }
    return true;
}

// checkConstLocationCompatible
gmf_check_const_location_compatible :: (sf: *Gmf_Sf, insts: [] Value_Id, params_locs: [..] [..] Gmf_Entry) -> bool {
    for locs: params_locs {
        have := false; old_hash: u64; old_const: Value_Id;
        for loc: locs {
            _, ch := gmf_map_get(*sf.map, loc.inst, loc.opnd);
            cc := op(insts[loc.inst], loc.opnd);
            if !have { have = true; old_hash = ch; old_const = cc; }
            else if cc != old_const || ch != old_hash return false;
        }
    }
    return true;
}

// computeParamInfo: one parameter per distinct sequence of the location's hashes across the stable functions,
// ordered by the parameter's first location (in the root map's iteration order)
gmf_compute_param_info :: (g: *Gmf_Group) -> [..] [..] Gmf_Entry {
    rsf := *g.sfs[0];
    Seq :: struct { hashes: [..] u64; locs: [..] Gmf_Entry; }
    seqs: [..] Seq; seqs.allocator = temp;
    for e: gmf_map_order(*rsf.map) {
        hs: [..] u64; hs.allocator = temp;
        array_add(*hs, e.hash);
        identical := true;
        for k: 1..g.sfs.count - 1 {
            _, h := gmf_map_get(*g.sfs[k].map, e.inst, e.opnd);
            if h != e.hash identical = false;
            array_add(*hs, h);
        }
        if identical continue;
        found := -1;
        for s, si: seqs {
            if s.hashes.count != hs.count continue;
            same := true;
            for x, xi: hs if s.hashes[xi] != x { same = false; break; }
            if same { found = si; break; }
        }
        if found < 0 {
            s: Seq; s.hashes = hs; s.locs.allocator = temp;
            array_add(*seqs, s);
            found = seqs.count - 1;
        }
        array_add(*seqs[found].locs, e);
    }
    out: [..] [..] Gmf_Entry; out.allocator = temp;
    for seqs array_add(*out, it.locs);
    // llvm::sort by L[0] (an IndexPair: instruction index, then operand index); the first locations differ
    lt :: (a: [..] Gmf_Entry, b: [..] Gmf_Entry) -> bool {
        if a[0].inst != b[0].inst return a[0].inst < b[0].inst;
        return a[0].opnd < b[0].opnd;
    }
    for i: 1..out.count - 1 {
        x := out[i];
        j := i - 1;
        while j >= 0 && lt(x, out[j]) { out[j + 1] = out[j]; j -= 1; }
        out[j + 1] = x;
    }
    return out;
}

// blockaddress constants replaced while moving blocks (old -> new), for the thunk's parameters
gmf_ba_moved: Table(Value_Id, Value_Id);

// createMergedFunction
gmf_create_merged_function :: (f: Value_Id, insts: [] Value_Id, const_ptys: [] Type_Id, params_locs: [..] [..] Gmf_Entry) -> Value_Id {
    name := tconcat(vname(f), ".Tgm");
    for ir.m_functions if vname(it) == name fatal("global-merge-func: a function named '%' already exists", name);
    oty := glob(f).value_type;
    ptys: [..] Type_Id; ptys.allocator = temp;
    for k: 0..cast(s64) func_nparams(oty) - 1 array_add(*ptys, func_param(oty, cast(u32) k));
    for const_ptys array_add(*ptys, it);
    fty := type_func(func_ret(oty), ptys, false);
    nf := ipo_fn_create(fty, glob(f).linkage, 0);   // Function::Create without a module: address space 0
    sp := get_metadata(f, MDK_DBG);
    if sp != NONE set_metadata(nf, MDK_DBG, sp);
    ipo_fn_copy_attributes_from(nf, f);
    has_ec, ec := function_entry_count(f);
    if has_ec fn_set_entry_count(nf, ec);
    glob(nf).dll = 0;   // setDLLStorageClass(DefaultStorageClass)
    gv_set_linkage(nf, .INTERNAL);
    fn_add_fn_attr_kind(nf, .NoInline);
    ipo_fn_insert_before(nf, f);
    set_name(nf, name);
    ipo_fn_splice_body(nf, f);
    {   // the blockaddresses of the moved blocks follow them (BlockAddress::getFunction is the block's parent)
        ba: [..] Value_Id; ba.allocator = temp;
        u := ir.v_first_use[f];
        while u != NONE { if vkind(ir.u_user[u]) == .C_BLOCKADDR array_add(*ba, ir.u_user[u]); u = ir.u_next[u]; }
        for ba {
            // the same constant in LLVM (its type stays); here a constant keyed by the new function, with the old type
            k := const_key_begin(.C_BLOCKADDR, ir.t_ptr);
            key_u32(k, nf); key_u32(k, op(it, 1));
            n := const_lookup_or_create(k, .C_BLOCKADDR, vtype(it), .[nf, op(it, 1)], 0);
            replace_all_uses_with(it, n);
            table_set(*gmf_ba_moved, it, n);
        }
    }
    for k: 0..cast(s64) glob(f).nargs - 1 rauw_with_metadata(fn_arg(f, cast(u32) k), fn_arg(nf, cast(u32) k));
    norig := glob(f).nargs;
    for locs, pi: params_locs {
        na := fn_arg(nf, norig + cast(u32) pi);
        for loc: locs {
            i := insts[loc.inst];
            if vtype(op(i, loc.opnd)) != vtype(na) fatal("global-merge-func: a parameter of another type than its constant is not supported yet");
            set_op(i, loc.opnd, na);
        }
    }
    return nf;
}

// createThunk
gmf_create_thunk :: (thunk: Value_Id, params: [] Value_Id, to: Value_Id) {
    has_ec, ec := function_entry_count(thunk);
    fn_drop_all_references(thunk);
    {   // Function::dropAllReferences: clearMetadata
        mds: [..] Kind_Md; mds.allocator = temp;
        get_all_metadata(thunk, *mds);
        for mds set_metadata(thunk, it.kind, NONE);
    }
    bb := new_block(thunk);
    fn_append_block(thunk, bb);
    note_block_created(thunk, bb);
    b: Irb;
    irb_set_end(*b, bb);
    args: [..] Value_Id; args.allocator = temp;
    tty := glob(to).value_type;
    pi: u32 = 0;
    for k: 0..cast(s64) glob(thunk).nargs - 1 { array_add(*args, mf_aggregate_cast(*b, fn_arg(thunk, cast(u32) k), func_param(tty, pi))); pi += 1; }
    for params {
        p := it;
        found, moved := table_find(*gmf_ba_moved, p);
        if found p = moved;
        array_add(*args, mf_aggregate_cast(*b, p, func_param(tty, pi)));
        pi += 1;
    }
    ci := irb_call(*b, to, args);
    swift_tail := glob(to).cc == 20 && glob(thunk).cc == 20;
    inst(ci).flags = (inst(ci).flags & ~(cast(u32) 3 << TAIL_SHIFT)) | ((ifx swift_tail then cast(u32) 2 else 1) << TAIL_SHIFT);
    inst(ci).cc = glob(to).cc;
    inst(ci).attrs = glob(to).attrs;
    hret := func_ret(glob(thunk).value_type);
    ret: Value_Id;
    if type_kind(hret) == .VOID ret = new_inst(.RET, ir.t_void, 0);
    else { rv := mf_aggregate_cast(*b, ci, hret); ret = new_inst(.RET, ir.t_void, 1); set_op(ret, 0, rv); }
    irb_insert(*b, ret);
    if has_ec fn_set_entry_count(thunk, ec);
}
