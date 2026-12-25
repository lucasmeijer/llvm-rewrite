// StackProtector: the IR part of llvm/lib/CodeGen/StackProtector.cpp (SSPLayoutAnalysis::requiresStackProtector,
// ContainsProtectableArray, HasAddressTaken, InsertStackProtectors, CreatePrologue, getStackGuard, CreateFailBB)
// with X86TargetLowering::getIRStackGuard / insertSSPDeclarations (X86ISelLoweringCall.cpp),
// TargetLoweringBase::insertSSPDeclarations, llvm::isInTailCallPosition / returnTypeIsEligibleForTailCall
// (llvm/lib/CodeGen/Analysis.cpp, scalar return values) and SplitBlockAndInsertIfThen with a given ThenBlock.
//
// The SSP layout map only matters to MachineFrameInfo and is not kept. Not ported (fail loudly): Windows security
// cookies, funclet personalities, aggregate return values in the tail-call check, optimization remarks.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import flags;
import datalayout;
import constfold;
import memloc;
import speculate;
import vt;
import tti_x86;
import gen_iids;
import gen_attrs;
import build_libcalls;
import mem2reg;
import loop_unroll;
import cgp;
import cgp_tl;
import sroa;
import triple;
import gen_triple;
import tli;
import profdata;
import ipo_globals;
import ic;
import ic_combining;

fn sp_np(what: const u8[:]) { fatal(str("stack-protector: ", what, " is not ported yet")); }

// Function::getFnAttributeAsParsedInteger(Name, Default)
fn sp_fn_attr_int(fv: i32, key: const u8[:], dflt: i64) -> i64 {
    let a = aset_find_str(alist_fn(func_attrs(fv)), key);
    if a < 0 { return dflt; }
    let v, ok = parse_int(sbytes(attrs[a].sval));
    if !ok { fatal(str("cannot parse integer attribute ", key)); }
    return v;
}

// Module::getModuleFlag(Key) as an MDString ("" when absent)
fn sp_module_flag_str(m: i32, key: const u8[:]) -> const u8[:] {
    for &nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.module.flags" { continue; }
        for i in nm.nops {
            let e = md_ops[nm.ops + i];
            if e < 0 || mds[e].kind != MK_TUPLE || mds[e].nops < 3 { continue; }
            let kk = md_op(e, 1);
            if kk < 0 || mds[kk].kind != MK_STRING || sbytes(mds[kk].extra) != key { continue; }
            let v = md_op(e, 2);
            if v >= 0 && mds[v].kind == MK_STRING { return sbytes(mds[v].extra); }
            return "";
        }
    }
    return "";
}

// ContainsProtectableArray(Ty, M, SSPBufferSize, IsLarge, Strong, InStruct): (needs, is_large)
recursive fn sp_contains_protectable_array(t: i32, bufsz: i64, large0: bool, strong: bool, in_struct: bool) -> bool, bool {
    var large = large0;
    if types[t].kind == TK_ARRAY {
        let et = types[t].a as i32;
        if !(ty_is_int(et) && ty_bits(et) == 8) {
            if !strong && (in_struct || !x86_is_darwin()) { return false, large; }
        }
        if bufsz <= dl_alloc_size(t) { return true, true; }
        if strong { return true, large; }
    }
    if types[t].kind != TK_STRUCT { return false, large; }
    var needs = false;
    for k in types[t].cnt {
        let r, l = sp_contains_protectable_array(ty_field(t, k), bufsz, large, strong, true);
        large = l;
        if r {
            if large { return true, true; }
            needs = true;
        }
    }
    return needs, large;
}

// PhiMap: phi -> (AllocSize, NumDecreased)
var sp_phis: i32[>..<];
var sp_phi_size: i64[>..<];
var sp_phi_dec: i64[>..<];

// HasAddressTaken(AI, AllocSize, M, VisitedPHIs)
recursive fn sp_has_address_taken(ai: i32, alloc_size: i64) -> bool {
    var u = vals[ai].first_use;
    while u >= 0 {
        let i = uses[u].user;
        u = uses[u].next;
        let ml = ml_get_or_none(i);
        if ml.ptr != ML_NONE && ls_has_value(ml.size) {
            if ls_is_scalable(ml.size) { sp_np("a scalable memory access to an alloca"); }
            if (ls_value(ml.size) as i64) > alloc_size { return true; }
        }
        let o = iop(i);
        if o == OP_STORE { if op(i, 0) == ai { return true; } }
        else if o == OP_CMPXCHG { if op(i, 2) == ai { return true; } }
        else if o == OP_ATOMICRMW { if op(i, 1) == ai { return true; } }
        else if o == OP_PTRTOINT { if op(i, 0) == ai { return true; } }
        else if o == OP_CALL {
            // isDebugOrPseudoInst / isLifetimeStartOrEnd
            let id = inst_iid(i);
            if !(id == IID_pseudoprobe || id == IID_lifetime_start || id == IID_lifetime_end) { return true; }
        }
        else if o == OP_INVOKE { return true; }
        else if o == OP_GEP {
            let ok, off = gep_accumulate_constant_offset(i);
            if !ok { return true; }
            // Offset.getLimitedValue() of the index-width offset (unsigned)
            let ib = dl_ptr(ptr_as(vals[i].ty)).idx;
            let uoff: u64 = if ib >= 64 { off as! u64 } else { (off as! u64) & (((1 as u64) << (ib as u64)) - 1) };
            if !((alloc_size as u64) > uoff) { return true; }
            if sp_has_address_taken(i, ((alloc_size as u64) - uoff) as i64) { return true; }
        }
        else if o == OP_BITCAST || o == OP_SELECT || o == OP_ADDRSPACECAST {
            if sp_has_address_taken(i, alloc_size) { return true; }
        }
        else if o == OP_PHI {
            let k = position(sp_phis, i);
            if k >= 0 {
                if alloc_size >= sp_phi_size[k] { continue; }
                if sp_phi_dec[k] == 3 { return true; }
                sp_phi_size[k] = alloc_size;
                sp_phi_dec[k] += 1;
            } else {
                sp_phis.push(i);
                sp_phi_size.push(alloc_size);
                sp_phi_dec.push(0);
            }
            if sp_has_address_taken(i, alloc_size) { return true; }
        }
        else if o == OP_LOAD || o == OP_RET { }
        else { return true; }
    }
    return false;
}

// AllocaInst::getAllocationSize(DL): -1 = std::nullopt
fn sp_alloca_size(ai: i32) -> i64 {
    let t = insts[inst_of(ai)].ty2;
    if dl_ty_scalable(t) { sp_np("a scalable alloca"); }
    let sz = dl_alloc_size(t);
    let n = op(ai, 0);
    if is_cint(n) && ap_is_one(ci_ap(n)) { return sz; }
    if !is_cint(n) { return -1; }
    let c = cint_lo(n);
    if ty_bits(vals[n].ty) > 64 { return -1; }
    if c != 0 && (sz as u64) > (0xFFFFFFFFFFFFFFFF / c) { return -1; }
    return ((sz as u64) * c) as i64;
}

// SSPLayoutAnalysis::requiresStackProtector(F, Layout)
fn sp_requires_stack_protector(fv: i32) -> bool {
    var strong = false;
    var needs = false;
    sp_phis.clear(); sp_phi_size.clear(); sp_phi_dec.clear();
    let bufsz = sp_fn_attr_int(fv, "stack-protector-buffer-size", 8);
    if func_has_fn_attr(fv, AK_SafeStack) { return false; }
    if func_has_fn_attr(fv, AK_StackProtectReq) { needs = true; strong = true; }
    else if func_has_fn_attr(fv, AK_StackProtectStrong) { strong = true; }
    else if !func_has_fn_attr(fv, AK_StackProtect) { return false; }
    let spk = md_kind_id("stack-protector");
    var b = func_first_block(fv);
    while b >= 0 {
        var i = block_first(b);
        while i >= 0 {
            if iop(i) == OP_ALLOCA {
                let ai = i;
                var skip = false;
                let md = inst_get_md(ai, spk);
                if md >= 0 {
                    let c = md_op(md, 0);
                    if c >= 0 && mds[c].kind == MK_VALUE && vals[mds[c].extra].kind == VK_CINT && cint_lo(mds[c].extra) == 0 { skip = true; }
                }
                if !skip {
                    let n = op(ai, 0);
                    if !(is_cint(n) && ap_is_one(ci_ap(n))) {
                        // isArrayAllocation
                        if is_cint(n) {
                            let lim: u64 = if ap_active_bits(ci_ap(n)) > 64 { bufsz as u64 } else { let v = cint_lo(n); if v > bufsz as u64 { bufsz as u64 } else { v } };
                            if lim >= bufsz as u64 { needs = true; }
                            else if strong { needs = true; }
                        } else {
                            needs = true;
                        }
                    } else {
                        let r, large = sp_contains_protectable_array(insts[inst_of(ai)].ty2, bufsz, false, strong, false);
                        if r {
                            needs = true;
                        } else {
                            if strong {
                                let sz = sp_alloca_size(ai);
                                if sz < 0 || sp_has_address_taken(ai, sz) { needs = true; }
                            }
                            sp_phis.clear(); sp_phi_size.clear(); sp_phi_dec.clear();
                        }
                    }
                }
            }
            i = inst_next(i);
        }
        b = block_next(b);
    }
    return needs;
}

var sp_tt: Triple;
// Triple::isOSGlibc
fn sp_is_glibc() -> bool {
    let os = sp_tt.os;
    return (os == TOS_Linux || os == TOS_KFreeBSD || os == TOS_Hurd) && !tt_is_android(sp_tt) && !tt_is_musl(sp_tt) &&
           sp_tt.env != TENV_PAuthTest;
}
// hasStackGuardSlotTLS(TargetTriple)
fn sp_has_tls_slot() -> bool { sp_is_glibc() || tt_is_musl(sp_tt) || sp_tt.os == TOS_Fuchsia || tt_is_android(sp_tt) }

// getStackGuard(TLI, Libcalls, M, B, SupportsSelectionDAGSP): (value, supports_sdag_sp)
fn sp_get_stack_guard(m: i32) -> i32, bool {
    let gv_guard = sp_ir_stack_guard(m);
    let mode = sp_module_flag_str(m, "stack-protector-guard");
    if (mode == "tls" || mode.len == 0) && gv_guard >= 0 {
        let l = irb_load(T_PTR, gv_guard, dl_align(T_PTR, true), true, "StackGuard", true);
        return l, false;
    }
    sp_insert_ssp_declarations(m);
    let none: i32[0] = [];
    return irb_intrinsic_call(IID_stackguard, none[..], none[..], none[..]), true;
}

// X86TargetLowering::getIRStackGuard (TargetLoweringBase's for OpenBSD): the guard's address, -1 = none
fn sp_ir_stack_guard(m: i32) -> i32 {
    var gv_guard: i32 = -1;
    if sp_has_tls_slot() {
        // X86TargetLowering::getIRStackGuard
        var as_: i64 = if x86_code_model == CM_KERNEL { 256 } else { 257 };   // getAddressSpace(): %gs / %fs
        var off: i64 = 0x28;
        if sp_tt.os == TOS_Fuchsia { off = 0x10; }
        else {
            let fo = module_flag_int(m, "stack-protector-guard-offset");
            if fo != -1 { off = fo; }
            let reg = sp_module_flag_str(m, "stack-protector-guard-reg");
            if reg == "fs" { as_ = 257; } else if reg == "gs" { as_ = 256; }
            let sym = sp_module_flag_str(m, "stack-protector-guard-symbol");
            if sym.len > 0 {
                // M->getGlobalVariable(GuardSymb) (non-local only), else a new external i64 in the guard's address space
                let ex = symtab_lookup(modules[m].symtab, intern(sym));
                if ex >= 0 {
                    let lk = globs[glob_of(ex)].linkage as i64;
                    if vals[ex].kind != VK_GVAR || lk == LK_INTERNAL || lk == LK_PRIVATE { sp_np("a -stack-protector-guard-symbol whose name is taken"); }
                    gv_guard = ex;
                } else {
                    gv_guard = ig_new_gvar(m, T_I64, false, LK_EXTERNAL, -1, 0, as_);
                    globs[glob_of(gv_guard)].is_decl = 1;
                    module_append_global(gv_guard);
                    set_name(gv_guard, sym);
                    // setDSOLocal(M->getDirectAccessExternalData())
                    let dae = module_flag_int(m, "direct-access-external-data");
                    let pic = module_flag_int(m, "PIC Level");
                    let direct = if dae != -1 { dae > 0 } else { pic <= 0 };
                    globs[glob_of(gv_guard)].dso_local = if direct { 1 } else { 0 };
                }
            }
        }
        // SegmentOffset: inttoptr (i32 Offset to ptr addrspace(AS))
        if gv_guard < 0 { gv_guard = ce_cast(OP_INTTOPTR, c_int(T_I32, off), ty_ptr(as_)); }
    } else if sp_tt.os == TOS_OpenBSD {
        // TargetLoweringBase::getIRStackGuard: STACK_CHECK_GUARD is __guard_local; getOrInsertGlobal, hidden
        let ex = symtab_lookup(modules[m].symtab, intern("__guard_local"));
        if ex >= 0 && vals[ex].kind != VK_GVAR { sp_np("a non-variable named __guard_local"); }
        if ex >= 0 { gv_guard = ex; } else {
            gv_guard = ig_new_gvar_sp(m);
            module_append_global(gv_guard);
            set_name(gv_guard, "__guard_local");
        }
        globs[glob_of(gv_guard)].vis = 1;
        if globs[glob_of(gv_guard)].linkage as i64 != LK_EXTERN_WEAK { globs[glob_of(gv_guard)].dso_local = 1; }
    }
    return gv_guard;
}

// X86TargetLowering::insertSSPDeclarations: __stack_chk_guard
fn sp_insert_ssp_declarations(m: i32) {
    let mode = sp_module_flag_str(m, "stack-protector-guard");
    if x86_is_windows() { sp_np("Windows security cookies"); }
    if sp_tt.os == TOS_OpenBSD { sp_np("OpenBSD's __guard_local with a non-TLS stack-protector-guard"); }
    if !((mode == "tls" || mode.len == 0) && sp_has_tls_slot()) {
        let ex = symtab_lookup(modules[m].symtab, intern("__stack_chk_guard"));
        if ex < 0 {
            let gv = ig_new_gvar_sp(m);
            module_append_global(gv);
            set_name(gv, "__stack_chk_guard");
            // getDirectAccessExternalData (the "direct-access-external-data" module flag, default: not PIC)
            let dae = module_flag_int(m, "direct-access-external-data");
            let pic = module_flag_int(m, "PIC Level");
            let direct = if dae != -1 { dae != 0 } else { pic <= 0 };
            if direct && !x86_is_windows() && (!x86_is_darwin() || x86_reloc_static) { globs[glob_of(gv)].dso_local = 1; }
        }
    }
}
// new GlobalVariable(M, ptr, false, ExternalLinkage, nullptr, "__stack_chk_guard")
fn ig_new_gvar_sp(m: i32) -> i32 {
    let gv = new_glob(VK_GVAR, ty_ptr(0), -1, 1);
    vals[gv].nops = 0;
    let g = glob_of(gv);
    globs[g].module = m;
    globs[g].vty = T_PTR;
    globs[g].is_decl = 1;
    return gv;
}

// CreatePrologue(F, M, CheckLoc, TLI, Libcalls, AI): (supports_sdag_sp, the guard slot)
fn sp_create_prologue(fv: i32, m: i32) -> bool, i32 {
    irb_set_prefix("");
    irb_set_before(block_first(func_entry(fv)));
    let ai = create_inst(OP_ALLOCA, ty_ptr(dl_alloca_addr_space), [c_int(T_I32, 1)]);
    insts[inst_of(ai)].ty2 = T_PTR;
    sr_set_inst_align(ai, dl_align(T_PTR, false));
    irb_insert(ai, "StackGuardSlot", true);
    let slot, sup = sp_get_stack_guard(m);
    let none: i32[0] = [];
    irb_intrinsic_call(IID_stackprotector, none[..], [slot, ai], none[..]);
    return sup, ai;
}

// CreateFailBB(F, Libcalls)
fn sp_create_fail_bb(fv: i32) -> i32 {
    let fb = create_block_after(fv, -1, "CallStackCheckFailBlk");
    irb_set_prefix("");
    irb_set_end(fb);
    irb_dl = -1;
    let sp = func_subprogram(fv);
    if sp >= 0 { irb_dl = di_location_get(0, 0, sp, -1, false); }
    // STACKPROTECTOR_CHECK_FAIL: __stack_chk_fail; on OpenBSD STACK_SMASH_HANDLER: __stack_smash_handler(name)
    let m = globs[glob_of(fv)].module;
    let ssh = sp_tt.os == TOS_OpenBSD;
    let fname = if ssh { "__stack_smash_handler" } else { "__stack_chk_fail" };
    let fty = if ssh { ty_func_of(T_VOID, [T_PTR], false) } else { ty_func_of(T_VOID, [], false) };
    // Module::getOrInsertFunction: an existing global of that name (a function of another type, an alias) is
    // the callee as it is
    let ex = symtab_lookup(modules[m].symtab, intern(fname));
    let f = if ex >= 0 { ex } else { module_get_or_insert_function(fname, fty, 0) };
    var call: i32 = -1;
    if ssh {
        let str_gv = sp_create_global_string(m, val_name(fv), "SSH");
        call = create_inst(OP_CALL, T_VOID, [str_gv, f]);
    } else {
        call = create_inst(OP_CALL, T_VOID, [f]);
    }
    insts[inst_of(call)].ty2 = fty;
    irb_insert(call, "", false);
    // Call->addFnAttr(Attribute::NoReturn)
    let nr: i32[1] = [attr_enum(AK_NoReturn)];
    let sets: i32[1] = [aset_get(nr[..])];
    insts[inst_of(call)].attrs = alist_get(sets[..]);
    irb_insert(create_inst(OP_UNREACHABLE, T_VOID, []), "", false);
    return fb;
}

// IRBuilder::CreateGlobalString(Str, Name): private unnamed_addr constant [N+1 x i8] aligned to the preferred i8 alignment, at the module's end
fn sp_create_global_string(m: i32, bytes: const u8[:], name: const u8[:]) -> i32 {
    var els: i32[>..<] = [];
    for b in bytes { els.push(c_int(T_I8, b as i64)); }
    els.push(c_int(T_I8, 0));
    let init = c_aggregate(ty_array(T_I8, els.len), els);
    let gv = new_glob(VK_GVAR, ty_ptr(0), -1, 1);
    let g = glob_of(gv);
    globs[g].module = m;
    globs[g].vty = vals[init].ty;
    globs[g].is_const = 1;
    globs[g].is_decl = 0;
    globs[g].linkage = LK_PRIVATE as u8;
    globs[g].dso_local = 1;
    globs[g].unnamed = 2;
    globs[g].align = (log2_exact(dl_align(T_I8, false)) + 1) as u8;   // DL.getPrefTypeAlign(i8)
    set_op(gv, 0, init);
    symtab_set_name(modules[m].symtab, gv, name, true);
    module_append_global(gv);
    return gv;
}

// isNoopBitcast(T1, T2, TLI)
fn sp_is_noop_bitcast(t1: i32, t2: i32) -> bool {
    if t1 == t2 || (ty_kind(t1) == TK_PTR && ty_kind(t2) == TK_PTR) { return true; }
    return ty_is_vector(t1) && ty_is_vector(t2) && x86_is_type_legal(t1) && x86_is_type_legal(t2);
}
// getNoopInput(V, ValLoc, DataBits, TLI, DL): ValLoc is the reversed index path (in / out)
fn sp_get_noop_input(v0: i32, loc: i64[>..<]&, bits0: i64) -> i32, i64 {
    var v = v0;
    var bits = bits0;
    while true {
        if !is_inst(v) || nops(v) == 0 { return v, bits; }
        let o = iop(v);
        let a = op(v, 0);
        var nin: i32 = -1;
        if o == OP_BITCAST { if sp_is_noop_bitcast(vals[a].ty as i32, vals[v].ty as i32) { nin = a; } }
        else if o == OP_GEP { if cgp_gep_has_all_zero_indices(v) { nin = a; } }
        else if o == OP_INTTOPTR {
            if !ty_is_vector(vals[v].ty) && dl_ptr(0).bits == ty_bits(vals[a].ty) { nin = a; }
        } else if o == OP_PTRTOINT {
            if !ty_is_vector(vals[v].ty) && dl_ptr(0).bits == ty_bits(vals[v].ty) { nin = a; }
        } else if o == OP_TRUNC {
            // X86TargetLowering::allowTruncateForTailCall: a legal integer source (i8 .. i64)
            let st = vals[a].ty as i32;
            let tt = vals[v].ty as i32;
            if ty_is_int(st) && ty_is_int(tt) {
                let sb = ty_bits(st);
                if sb == 8 || sb == 16 || sb == 32 || sb == 64 {
                    let tb = ty_bits(tt);
                    if tb < bits { bits = tb; }
                    nin = a;
                }
            }
        } else if o == OP_CALL || o == OP_INVOKE || o == OP_CALLBR {
            let r = returned_arg_operand(v);
            if r >= 0 && sp_is_noop_bitcast(vals[r].ty as i32, vals[v].ty as i32) { nin = r; }
        } else if o == OP_INSERTVALUE {
            let n = insts[inst_of(v)].naux as i64;
            let at = insts[inst_of(v)].aux;
            var same = loc.len >= n;
            if same { for k in n { if ints[at + k] as i64 != loc[loc.len - 1 - k] { same = false; break; } } }
            if same {
                loc.resize(loc.len - n);
                nin = op(v, 1);
            } else {
                nin = a;
            }
        } else if o == OP_EXTRACTVALUE {
            let n = insts[inst_of(v)].naux as i64;
            let at = insts[inst_of(v)].aux;
            var k = n - 1;
            while k >= 0 { loc.push(ints[at + k] as i64); k--; }
            nin = a;
        }
        if nin < 0 { return v, bits; }
        v = nin;
    }
    return v, bits;
}

// ExtractValueInst::getIndexedType(T, Idx): -1 for none
fn sp_indexed_type(t: i32, idx: i64) -> i32 {
    let k = types[t].kind;
    if k == TK_ARRAY { return if idx < types[t].cnt as i64 { types[t].a as i32 } else { -1 }; }
    if k == TK_STRUCT { return if idx < types[t].cnt as i64 { ty_field(t, idx) } else { -1 }; }
    return -1;
}
fn sp_is_aggregate(t: i32) -> bool { types[t].kind == TK_ARRAY || types[t].kind == TK_STRUCT }
// advanceToNextLeafType(SubTypes, Path)
fn sp_advance_leaf(sub: i32[>..<]&, path: i64[>..<]&) -> bool {
    while path.len > 0 && sp_indexed_type(sub[sub.len - 1], path[path.len - 1] + 1) < 0 {
        path.pop();
        sub.pop();
    }
    if path.len == 0 { return false; }
    path[path.len - 1] += 1;
    var deeper = sp_indexed_type(sub[sub.len - 1], path[path.len - 1]);
    while sp_is_aggregate(deeper) {
        if sp_indexed_type(deeper, 0) < 0 { return true; }
        sub.push(deeper);
        path.push(0);
        deeper = sp_indexed_type(deeper, 0);
    }
    return true;
}
// firstRealType(Next, SubTypes, Path)
fn sp_first_real_type(t0: i32, sub: i32[>..<]&, path: i64[>..<]&) -> bool {
    var t = t0;
    while true {
        let fi = sp_indexed_type(t, 0);
        if fi < 0 { break; }
        sub.push(t);
        path.push(0);
        t = fi;
    }
    if path.len == 0 { return true; }
    while sp_is_aggregate(sp_indexed_type(sub[sub.len - 1], path[path.len - 1])) {
        if !sp_advance_leaf(sub, path) { return false; }
    }
    return true;
}
// nextRealType(SubTypes, Path)
fn sp_next_real_type(sub: i32[>..<]&, path: i64[>..<]&) -> bool {
    while true {
        if !sp_advance_leaf(sub, path) { return false; }
        if !sp_is_aggregate(sp_indexed_type(sub[sub.len - 1], path[path.len - 1])) { return true; }
    }
    return true;
}
// slotOnlyDiscardsData(RetVal, CallVal, RetIndices, CallIndices, AllowDifferingSizes, TLI, DL)
fn sp_slot_only_discards_data(rv0: i32, cv0: i32, ri: i64[>..<]&, ci: i64[>..<]&, ads: bool) -> bool {
    let rv, req = sp_get_noop_input(rv0, ri, 0xFFFFFFFF);
    if vals[rv].kind == VK_UNDEF || vals[rv].kind == VK_POISON { return true; }
    let cv, prov = sp_get_noop_input(cv0, ci, 0xFFFFFFFF);
    if cv != rv || ci.len != ri.len { return false; }
    for k in ci.len { if ci[k] != ri[k] { return false; } }
    if prov < req || (!ads && prov != req) { return false; }
    return true;
}

// isInTailCallPosition(Call, TM)
fn sp_in_tail_call_position(ci: i32) -> bool {
    let bb = inst_parent(ci);
    let term = block_terminator(bb);
    let is_ret = iop(term) == OP_RET;
    if !is_ret {
        // TM.Options.GuaranteedTailCallOpt (-tailcallopt); CallingConv::Tail = 18, SwiftTail = 20
        let cc = insts[inst_of(ci)].cc as i64;
        let gtco = flag_bool("tailcallopt", false);
        if (!gtco && cc != 18 && cc != 20) || iop(term) != OP_UNREACHABLE { return false; }
    }
    var x = inst_prev(term);
    while x != ci {
        let id = inst_iid(x);
        let skip = id == IID_dbg_declare || id == IID_dbg_value || id == IID_dbg_label || id == IID_dbg_assign ||
                   id == IID_pseudoprobe || id == IID_lifetime_end || id == IID_assume ||
                   id == IID_experimental_noalias_scope_decl || id == IID_fake_use;
        if !skip {
            if inst_may_have_side_effects(x) || inst_may_read_memory(x) || !spec_safe(x, -1, false) { return false; }
        }
        x = inst_prev(x);
    }
    // returnTypeIsEligibleForTailCall(F, &Call, Ret, TLI, ReturnsFirstArg = false)
    if !is_ret || nops(term) == 0 { return true; }
    let rv = op(term, 0);
    if vals[rv].kind == VK_UNDEF || vals[rv].kind == VK_POISON { return true; }
    let fv = block_func(bb);
    if !cgp_attributes_permit_tail_call(fv, ci) { return false; }
    // AllowDifferingSizes: false when the caller's return has zeroext / signext
    let rs = alist_ret(func_attrs(fv));
    let ads = !(aset_has(rs, AK_ZExt) || aset_has(rs, AK_SExt));
    var rsub: i32[>..<] = [];
    var rpath: i64[>..<] = [];
    var csub: i32[>..<] = [];
    var cpath: i64[>..<] = [];
    let ret_empty = !sp_first_real_type(vals[rv].ty as i32, rsub, rpath);
    var call_empty = !sp_first_real_type(vals[ci].ty as i32, csub, cpath);
    if ret_empty { return true; }
    while true {
        var cv = ci;
        if call_empty {
            // UndefValue of the slot type
            cv = c_undef(sp_indexed_type(rsub[rsub.len - 1], rpath[rpath.len - 1]));
        }
        var tr: i64[>..<] = [];
        var tc: i64[>..<] = [];
        var k = rpath.len - 1;
        while k >= 0 { tr.push(rpath[k]); k--; }
        k = cpath.len - 1;
        while k >= 0 { tc.push(cpath[k]); k--; }
        if !sp_slot_only_discards_data(rv, cv, tr, tc, ads) { return false; }
        call_empty = !sp_next_real_type(csub, cpath);
        if !sp_next_real_type(rsub, rpath) { break; }
    }
    return true;
}

// InsertStackProtectors(TLI, Libcalls, F, DTU, HasPrologue, HasIRCheck); fast_isel = TM.Options.EnableFastISel
fn sp_insert_stack_protectors(fv: i32, fast_isel: bool) -> bool {
    let m = globs[glob_of(fv)].module;
    // useStackGuardMixFP() is false on X86; -enable-selectiondag-sp
    var sup = flag_bool("enable-selectiondag-sp", true) && !fast_isel;
    var ai: i32 = -1;
    var fail_bb: i32 = -1;
    var has_prologue = false;
    let ddisable = flag_bool("disable-check-noreturn-call", false);
    var b = func_first_block(fv);
    while b >= 0 {
        let nb = block_next(b);
        if b == fail_bb { b = nb; continue; }
        var check: i32 = -1;
        let t = block_terminator(b);
        if t >= 0 && iop(t) == OP_RET { check = t; }
        if check < 0 && !ddisable {
            var i = block_first(b);
            while i >= 0 {
                if inst_iid(i) == IID_eh_sjlj_callsite { check = i; break; }
                let o = iop(i);
                if (o == OP_CALL || o == OP_INVOKE || o == OP_CALLBR) && call_has_fn_attr(i, AK_NoReturn) && !call_has_fn_attr(i, AK_NoUnwind) {
                    check = i;
                    break;
                }
                i = inst_next(i);
            }
        }
        if check < 0 { b = nb; continue; }
        if !has_prologue {
            has_prologue = true;
            let s, slot = sp_create_prologue(fv, m);
            sup = sup && s;
            ai = slot;
        }
        if sup { break; }
        let prev = inst_prev(check);
        if prev >= 0 && iop(prev) == OP_CALL {
            let tk = insts[inst_of(prev)].pred;
            if (tk == 1 || tk == 2) && sp_in_tail_call_position(prev) { check = prev; }
        }
        // getSSPStackGuardCheck: none outside the MSVC CRT
        if x86_is_windows_msvc() || x86_is_windows_itanium() { sp_np("__security_check_cookie"); }
        if fail_bb < 0 { fail_bb = sp_create_fail_bb(fv); }
        // IRBuilder<> B(CheckLoc)
        irb_set_prefix("");
        irb_set_before(check);
        let g, x = sp_get_stack_guard(m);
        let l2 = irb_load(T_PTR, ai, dl_align(T_PTR, true), true, "", false);
        let cmp = create_inst(OP_ICMP, T_I1, [g, l2]);
        insts[inst_of(cmp)].pred = P_NE as u8;
        irb_insert(cmp, "", false);
        // createBranchWeights(FailureProb, SuccessProb) of getBranchProbStackProtector: (2^20 - 1) / 2^20
        // normalized to 2^31
        let ws: u64[2] = [2048, 2147481600];
        let w = pd_create(ws[..], false);
        // SplitBlockAndInsertIfThen(Cmp, CheckLoc, false, Weights, DTU, nullptr, ThenBlock = FailBB)
        let tail = split_block(b, check, "");
        let hbr = block_terminator(b);
        let br = create_inst(OP_CONDBR, T_VOID, [cmp, fail_bb, tail]);
        inst_set_md(br, MDK_PROF, w);
        let odl = inst_get_md(hbr, MDK_DBG);
        inst_insert_before(br, hbr);
        if odl >= 0 { inst_set_md(br, MDK_DBG, odl); }
        inst_erase_from_parent(hbr);
        set_name(tail, "SP_return");
        // NewBB->moveAfter(&BB): splitBasicBlock already put it there
        insts[inst_of(cmp)].pred = P_EQ as u8;
        // BI->swapSuccessors(): the successors and the branch weights
        set_op(br, 1, tail);
        set_op(br, 2, fail_bb);
        let sw: u64[2] = [2147481600, 2048];
        inst_set_md(br, MDK_PROF, pd_create(sw[..], false));
        b = nb;
    }
    return has_prologue;
}

// StackProtector::runOnFunction / StackProtectorPass::run: changed?
fn stack_protector_run(fv: i32, fast_isel: bool) -> bool {
    if !sp_requires_stack_protector(fv) { return false; }
    // isFuncletEHPersonality(classifyEHPersonality(F.getPersonalityFn()))
    let ep = ic::classify_eh_personality(fv);
    if ep == ic::EHP_MSVC_X86SEH || ep == ic::EHP_MSVC_TABLESEH || ep == ic::EHP_MSVC_CXX || ep == ic::EHP_CORECLR ||
       ep == ic::EHP_WASM_CXX {
        return false;
    }
    sp_tt = triple_parse(tli_triple_str(globs[glob_of(fv)].module));
    return sp_insert_stack_protectors(fv, fast_isel);
}
