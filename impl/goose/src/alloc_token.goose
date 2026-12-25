// alloc-token: port of llvm/lib/Transforms/Instrumentation/AllocToken.cpp (resolveOptions, the Increment / Random /
// TypeHash / TypeHashPointerSplit modes, AllocToken::instrumentFunction / shouldInstrumentCall /
// isInstrumentableLibFunc / replaceAllocationCall / getTokenAllocFunction / replaceIntrinsicInst,
// AllocTokenPass::run), llvm/lib/Support/AllocToken.cpp (getAllocTokenModeFromString, getAllocToken),
// llvm/lib/Support/SipHash.cpp (getStableSipHash: SipHash-2-4 with LLVM's fixed key) and parseAllocTokenPassOptions
// (llvm/lib/Passes/PassBuilder.cpp). The random mode uses Module::createRNG("alloc-token"): lower_allow_check.goose's
// mt19937_64 / seed_seq.
// Not ported (fail loudly): the NoAllocToken remark into a remark file.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_iids;
import gen_attrs;
import gen_tli;
import tli;
import datalayout;
import globalopt;
import build_libcalls;
import remarks;
import passmgr;
import lower_allow_check;
import ic;

let ATM_INCREMENT = 0;
let ATM_RANDOM = 1;
let ATM_TYPEHASH = 2;
let ATM_TYPEHASH_PTR_SPLIT = 3;

// getAllocTokenModeFromString: -1 if unknown
fn atk_mode_from_string(s: const u8[:]) -> i64 {
    if s == "increment" { return ATM_INCREMENT; }
    if s == "random" { return ATM_RANDOM; }
    if s == "typehash" { return ATM_TYPEHASH; }
    if s == "typehashpointersplit" { return ATM_TYPEHASH_PTR_SPLIT; }
    if s == "default" { return ATM_TYPEHASH_PTR_SPLIT; }   // DefaultAllocTokenMode
    return -1;
}
// parseAllocTokenPassOptions: the mode (-1 = the default)
fn alloc_token_parse(params: const u8[:]) -> i32 {
    var mode: i64 = ATM_TYPEHASH_PTR_SPLIT;
    var rest = params;
    while rest.len > 0 {
        var semi: i64 = -1;
        for k in rest.len { if rest[k] == ';' { semi = k; break; } }
        let pn = if semi < 0 { rest } else { rest[..semi] };
        rest = if semi < 0 { "" } else { rest[semi + 1..] };
        if pn.len >= 5 && pn[..5] == "mode=" {
            let m = atk_mode_from_string(pn[5..]);
            if m < 0 { perr_pipeline(str("invalid argument to AllocToken pass mode parameter: '", pn[5..], "'")); }
            mode = m;
        } else {
            perr_pipeline(str("invalid AllocToken pass parameter '", pn, "'"));
        }
    }
    return mode as i32;
}

// ---------------------------------------------------------------------------------------------
// SipHash-2-4 (getStableSipHash)

let ATK_SIP_KEY: u8[16] = [0xb5, 0xd4, 0xc9, 0xeb, 0x79, 0x10, 0x4a, 0x79, 0x6f, 0xec, 0x8b, 0x1b, 0x42, 0x87, 0x81, 0xd4];
var atk_v: u64[4];
fn atk_rotl(x: u64, b: u64) -> u64 { (x << b) | (x >> (64 - b)) }
fn atk_sipround() {
    atk_v[0] = atk_v[0] + atk_v[1]; atk_v[1] = atk_rotl(atk_v[1], 13); atk_v[1] = atk_v[1] ^ atk_v[0]; atk_v[0] = atk_rotl(atk_v[0], 32);
    atk_v[2] = atk_v[2] + atk_v[3]; atk_v[3] = atk_rotl(atk_v[3], 16); atk_v[3] = atk_v[3] ^ atk_v[2];
    atk_v[0] = atk_v[0] + atk_v[3]; atk_v[3] = atk_rotl(atk_v[3], 21); atk_v[3] = atk_v[3] ^ atk_v[0];
    atk_v[2] = atk_v[2] + atk_v[1]; atk_v[1] = atk_rotl(atk_v[1], 17); atk_v[1] = atk_v[1] ^ atk_v[2]; atk_v[2] = atk_rotl(atk_v[2], 32);
}
fn atk_le64(b: const u8[:], at: i64, n: i64) -> u64 {
    var v: u64 = 0;
    for i in n { v |= (b[at + i] as u64) << ((8 * i) as u64); }
    return v;
}
fn atk_siphash(s: const u8[:]) -> u64 {
    let k0 = atk_le64(ATK_SIP_KEY[..], 0, 8);
    let k1 = atk_le64(ATK_SIP_KEY[..], 8, 8);
    atk_v[0] = 0x736f6d6570736575 ^ k0;
    atk_v[1] = 0x646f72616e646f6d ^ k1;
    atk_v[2] = 0x6c7967656e657261 ^ k0;
    atk_v[3] = 0x7465646279746573 ^ k1;
    let full = s.len / 8;
    for k in full {
        let m = atk_le64(s, k * 8, 8);
        atk_v[3] = atk_v[3] ^ m;
        atk_sipround(); atk_sipround();
        atk_v[0] = atk_v[0] ^ m;
    }
    let left = s.len - full * 8;
    let b = ((s.len as u64) << 56) | atk_le64(s, full * 8, left);
    atk_v[3] = atk_v[3] ^ b;
    atk_sipround(); atk_sipround();
    atk_v[0] = atk_v[0] ^ b;
    atk_v[2] = atk_v[2] ^ 0xff;
    atk_sipround(); atk_sipround(); atk_sipround(); atk_sipround();
    return atk_v[0] ^ atk_v[1] ^ atk_v[2] ^ atk_v[3];
}

// ---------------------------------------------------------------------------------------------
// The pass

var atk_mode: i64 = 0;
var atk_max: u64 = 0;
var atk_fast_abi: bool = false;
var atk_extended: bool = false;
var atk_counter: u64 = 0;
var atk_intptr: i32 = -1;
// TokenAllocFunctions: (LibFunc, token) -> function
var atk_cache_lf: i32[>..<];
var atk_cache_tok: u64[>..<];
var atk_cache_fn: i32[>..<];

// getModuleFlag(Key) as a ConstantInt / MDString (-1 if absent or another kind)
fn atk_module_flag(m: i32, key: const u8[:]) -> i32 {
    for &nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.module.flags" { continue; }
        for j in nm.nops {
            let f = md_ops[nm.ops + j];
            if f < 0 || mds[f].kind != MK_TUPLE || mds[f].nops < 3 { continue; }
            let k = md_op(f, 1);
            if k < 0 || mds[k].kind != MK_STRING || sbytes(mds[k].extra) != key { continue; }
            return md_op(f, 2);
        }
    }
    return -1;
}
fn atk_flag_cint(m: i32, key: const u8[:]) -> i32 {
    let v = atk_module_flag(m, key);
    if v >= 0 && mds[v].kind == MK_VALUE && vals[mds[v].extra].kind == VK_CINT { return mds[v].extra; }
    return -1;
}
// resolveOptions(Opts, M)
fn atk_resolve_options(m: i32, mode: i64) {
    atk_mode = mode;
    atk_max = 0;
    atk_fast_abi = false;
    atk_extended = false;
    let ms = atk_module_flag(m, "alloc-token-mode");
    if ms >= 0 && mds[ms].kind == MK_STRING {
        let x = atk_mode_from_string(sbytes(mds[ms].extra));
        if x >= 0 { atk_mode = x; }
    }
    let mx = atk_flag_cint(m, "alloc-token-max");
    if mx >= 0 { atk_max = cint_lo(mx); }
    let fa = atk_flag_cint(m, "alloc-token-fast-abi");
    if fa >= 0 && cint_lo(fa) == 1 { atk_fast_abi = true; }
    let ex = atk_flag_cint(m, "alloc-token-extended");
    if ex >= 0 && cint_lo(ex) == 1 { atk_extended = true; }
    if flag_given("alloc-token-max") { atk_max = flag_u64("alloc-token-max", 0); }
    if flag_given("alloc-token-fast-abi") { atk_fast_abi = flag_bool("alloc-token-fast-abi", false); }
    if flag_given("alloc-token-extended") { atk_extended = flag_bool("alloc-token-extended", false); }
}

// getAllocTokenMetadata(CB): the !alloc_token node (or the intrinsic's), -1 if none
fn atk_metadata(cb: i32) -> i32 {
    if iop(cb) == OP_CALL && inst_iid(cb) == IID_alloc_token_id {
        let a = cb_arg(cb, 0);
        if vals[a].kind != VK_MDVAL { fatal("internal: alloc-token: llvm.alloc.token.id without a metadata argument"); }
        let n = vals[a].sub;
        if mds[n].nops == 0 { return -1; }
        return n;
    }
    return inst_get_md(cb, md_kind_id("alloc_token"));
}
fn atk_contains_pointer(n: i32) -> bool {
    let c = md_op(n, 1);
    return !cint_is_zero(mds[c].extra);
}
// boundedToken
fn atk_bounded(v: u64) -> u64 { v % atk_max }
// getToken(CB, ORE)
fn atk_get_token(cb: i32) -> u64 {
    if atk_mode == ATM_INCREMENT { let t = atk_bounded(atk_counter); atk_counter++; return t; }
    if atk_mode == ATM_RANDOM { return atk_bounded(lac_next()); }
    let n = atk_metadata(cb);
    if n >= 0 {
        let name = sbytes(mds[md_op(n, 0)].extra);
        if atk_mode == ATM_TYPEHASH { return atk_siphash(name) % atk_max; }
        // TypeHashPointerSplit
        if atk_max == 1 { return 0; }
        let half = atk_max / 2;
        var h = atk_siphash(name) % half;
        if atk_contains_pointer(n) { h += half; }
        return h;
    }
    // remarkNoMetadata: OptimizationRemark("alloc-token", "NoAllocToken", &CB)
    if rm_yaml { fatal("alloc-token: the NoAllocToken remark into a remark file is not ported yet"); }
    return flag_u64("alloc-token-fallback", 0);
}

// isInstrumentableLibFunc(Func, CB, TLI)
fn atk_is_instrumentable(lf: i32, cb: i32) -> bool {
    if lf == LF_strdup || lf == LF_dunder_strdup || lf == LF_strndup || lf == LF_dunder_strndup { return false; }
    if go_is_allocation_fn(cb) { return true; }
    if lf == LF_posix_memalign || lf == LF_size_returning_new || lf == LF_size_returning_new_hot_cold ||
       lf == LF_size_returning_new_aligned || lf == LF_size_returning_new_aligned_hot_cold { return true; }
    let nm = tli_name(lf as i64);
    if nm.len >= 4 && (nm[..4] == "_Znw" || nm[..4] == "_Zna") { return flag_bool("alloc-token-cover-replaceable-new", true); }
    return false;
}
// shouldInstrumentCall: the LibFunc, -2 = NotLibFunc, -1 = no
fn atk_should_instrument(cb: i32) -> i32 {
    let callee = called_function(cb);
    if callee < 0 { return -1; }
    let lf = tli_get_libfunc(callee);
    if lf >= 0 { return if atk_is_instrumentable(lf, cb) { lf } else { -1 }; }
    if atk_extended && inst_get_md(cb, md_kind_id("alloc_token")) >= 0 { return -2; }
    return -1;
}

// getTokenAllocFunction(CB, TokenID, OriginalFunc): -1 = none
fn atk_token_alloc_function(cb: i32, tok: u64, lf: i32) -> i32 {
    let key_tok: u64 = if atk_fast_abi { tok } else { 0 };
    if lf != -2 {
        for k in atk_cache_lf.len { if atk_cache_lf[k] == lf && atk_cache_tok[k] == key_tok { return atk_cache_fn[k]; } }
    }
    let callee = called_function(cb);
    if callee < 0 { return -1; }
    let oft = globs[glob_of(callee)].vty;
    if ty_fn_vararg(oft) { return -1; }
    var ps: i32[>..<] = [];
    for k in ty_fn_nparams(oft) { ps.push(ty_fn_param(oft, k)); }
    var name: u8[>..] = [];
    name.append(if flag_given("alloc-token-prefix") { flag_str("alloc-token-prefix") } else { "__alloc_token_" });
    if atk_fast_abi { name.append(str(tok)); name.push('_'); } else { ps.push(atk_intptr); }
    name.append(val_name(callee));
    let nft = ty_func_of(ty_fn_ret(oft), ps[..], false);
    let f = module_get_or_insert_function(name[..], nft, globs[glob_of(callee)].attrs);
    if lf != -2 { atk_cache_lf.push(lf); atk_cache_tok.push(key_tok); atk_cache_fn.push(f); }
    return f;
}

// replaceAllocationCall(CB, Func, ORE, TLI)
fn atk_replace_call(cb: i32, lf: i32) -> bool {
    let tok = atk_get_token(cb);
    let f = atk_token_alloc_function(cb, tok, lf);
    if f < 0 { return false; }
    let nft = globs[glob_of(f)].vty;
    if atk_fast_abi {
        // CB->setCalledFunction(TokenAlloc)
        set_op(cb, nops(cb) - 1, f);
        insts[inst_of(cb)].ty2 = nft;
        return true;
    }
    var opsv: i32[>..<] = [];
    for k in cb_nargs(cb) { opsv.push(cb_arg(cb, k)); }
    opsv.push(c_int(atk_intptr, tok as! i64));
    let is_inv = iop(cb) == OP_INVOKE;
    if is_inv { opsv.push(invoke_normal_dest(cb)); opsv.push(invoke_unwind_dest(cb)); }
    opsv.push(f);
    let nc = create_inst(if is_inv { OP_INVOKE } else { OP_CALL }, ty_fn_ret(nft), opsv);
    let ni = inst_of(nc);
    let oi = inst_of(cb);
    insts[ni].ty2 = nft;
    // setTailCall(CB->isTailCall())
    if !is_inv { insts[ni].pred = if insts[oi].pred == 1 || insts[oi].pred == 2 { 1 } else { 0 }; }
    inst_insert_before(nc, cb);
    let dl = inst_get_md(cb, 0);
    if dl >= 0 { inst_set_md(nc, 0, dl); }
    insts[ni].cc = insts[oi].cc;
    ic::inst_copy_metadata(nc, cb);
    insts[ni].attrs = insts[oi].attrs;
    rauw(cb, nc);
    inst_erase_from_parent(cb);
    return true;
}

// instrumentFunction(F)
fn atk_instrument_function(f: i32) -> bool {
    if func_has_fn_attr(f, AK_Naked) { return false; }
    if globs[glob_of(f)].linkage as i64 == LK_AVAILABLE_EXTERNALLY { return false; }
    let instr = func_has_fn_attr(f, AK_SanitizeAllocToken) && !func_has_fn_attr(f, AK_DisableSanitizerInstrumentation);
    if instr { tli_cur_fn = f; tli_init(globs[glob_of(f)].module); }
    var calls: i32[>..<] = [];
    var lfs: i32[>..<] = [];
    var intrs: i32[>..<] = [];
    var bb = func_first_block(f);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if iop(i) == OP_CALL && inst_iid(i) == IID_alloc_token_id { intrs.push(i); }
            else if instr && is_callbase(i) {
                let lf = atk_should_instrument(i);
                if lf != -1 { calls.push(i); lfs.push(lf); }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    if calls.len == 0 && intrs.len == 0 { return false; }
    var modified = false;
    for k in calls.len { if atk_replace_call(calls[k], lfs[k]) { modified = true; } }
    for ii in intrs {
        // replaceIntrinsicInst
        let tok = atk_get_token(ii);
        rauw(ii, c_int(atk_intptr, tok as! i64));
        inst_erase_from_parent(ii);
        modified = true;
    }
    return modified;
}

// AllocTokenPass::run(M, MAM)
fn alloc_token_full_run(m: i32, mode: i32) -> u32 {
    atk_resolve_options(m, mode as i64);
    atk_intptr = ty_int(dl_ptr(0).bits);
    let mask: u64 = if dl_ptr(0).bits >= 64 { 0xFFFFFFFFFFFFFFFF } else { ((1 as u64) << (dl_ptr(0).bits as u64)) - 1 };
    if atk_max == 0 { atk_max = mask; }
    atk_counter = 0;
    atk_cache_lf.clear(); atk_cache_tok.clear(); atk_cache_fn.clear();
    if atk_mode == ATM_RANDOM {
        // Module::createRNG("alloc-token")
        let seed = flag_u64("rng-seed", 0);
        var v: u32[>..<] = [];
        v.push((seed & 0xFFFFFFFF) as u32);
        v.push((seed >> 32) as u32);
        var salt: u8[>..] = [];
        salt.append("alloc-token");
        let mid = if modules[m].module_id >= 0 { sbytes(modules[m].module_id) } else { "" };
        var st: i64 = 0;
        for k in mid.len { if mid[k] == '/' { st = k + 1; } }
        salt.append(mid[st..]);
        for c in salt { v.push(if c >= 128 { 0xFFFFFF00 | (c as u32) } else { c as u32 }); }
        lac_seed(v[..]);
    }
    var modified = false;
    var f = modules[m].first_func;
    while f >= 0 {
        let nf = globs[glob_of(f)].next;
        if !func_is_decl(f) && atk_instrument_function(f) { modified = true; }
        f = nf;
    }
    return if modified { PA_CFG } else { PA_ALL };
}
