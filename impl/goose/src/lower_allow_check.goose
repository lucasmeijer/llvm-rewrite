// lower-allow-check: port of llvm/lib/Transforms/Instrumentation/LowerAllowCheckPass.cpp (lowerAllowChecks,
// LowerAllowCheckPass::run) and parseLowerAllowCheckPassOptions (llvm/lib/Passes/PassBuilder.cpp), with
// Module::createRNG / RandomNumberGenerator (llvm/lib/IR/Module.cpp, llvm/lib/Support/RandomNumberGenerator.cpp):
// std::mt19937_64 seeded by std::seed_seq{seed & 0xffffffff, seed >> 32, chars of the salt}, and libstdc++'s
// bernoulli_distribution (generate_canonical<double, 53>: one 64-bit draw / 2^64, compared with p).
// emitRemark's "Removed check" / "Allowed check" remarks print to stderr (remarks.goose).
// Not ported (fail loudly): those remarks into a remark file.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_iids;
import gen_attrs;
import psi;
import remarks;
import binary;
import apfloat;
import fpu;
import passmgr;

// ---------------------------------------------------------------------------------------------
// std::seed_seq::generate and std::mt19937_64 (libstdc++)

let LAC_N = 312;
var lac_mt: u64[312];
var lac_mti: i64 = 313;
var lac_rng_ready: bool = false;

fn lac_t(x: u64) -> u64 { x ^ (x >> 27) }
let LAC_M32: u64 = 0xFFFFFFFF;
// mersenne_twister_engine::seed(seed_seq&) with seed_seq(v) (32-bit arithmetic in u64, masked)
fn lac_seed(v: const u32[:]) {
    let n: i64 = 624;
    var b: u64[624];
    for k in n { b[k] = 0x8b8b8b8b; }
    let s = v.len;
    let t: i64 = 11;
    let p = (n - t) / 2;
    let q = p + t;
    let m = if s + 1 > n { s + 1 } else { n };
    for k in m {
        let r1 = (1664525 * lac_t(b[k % n] ^ b[(k + p) % n] ^ b[(k + n - 1) % n])) & LAC_M32;
        var r2 = r1;
        if k == 0 { r2 = r2 + (s as u64); }
        else if k <= s { r2 = r2 + ((k % n) as u64) + (v[k - 1] as u64); }
        else { r2 = r2 + ((k % n) as u64); }
        r2 = r2 & LAC_M32;
        b[(k + p) % n] = (b[(k + p) % n] + r1) & LAC_M32;
        b[(k + q) % n] = (b[(k + q) % n] + r2) & LAC_M32;
        b[k % n] = r2;
    }
    for k in m..m + n {
        let r3 = (1566083941 * lac_t((b[k % n] + b[(k + p) % n] + b[(k + n - 1) % n]) & LAC_M32)) & LAC_M32;
        let r4 = (r3 + 0x100000000 - ((k % n) as u64)) & LAC_M32;
        b[(k + p) % n] = b[(k + p) % n] ^ r3;
        b[(k + q) % n] = b[(k + q) % n] ^ r4;
        b[k % n] = r4;
    }
    let upper: u64 = 0xFFFFFFFFFFFFFFFF << 31;
    var zero = true;
    for i in LAC_N {
        lac_mt[i] = b[2 * i] | (b[2 * i + 1] << 32);
        if zero {
            if i == 0 { if (lac_mt[0] & upper) != 0 { zero = false; } }
            else if lac_mt[i] != 0 { zero = false; }
        }
    }
    if zero { lac_mt[0] = (1 as u64) << 63; }
    lac_mti = LAC_N;
}
fn lac_next() -> u64 {
    if lac_mti >= LAC_N {
        let upper: u64 = 0xFFFFFFFFFFFFFFFF << 31;
        let lower: u64 = ~upper;
        for k in LAC_N {
            let y = (lac_mt[k] & upper) | (lac_mt[(k + 1) % LAC_N] & lower);
            var x = lac_mt[(k + 156) % LAC_N] ^ (y >> 1);
            if (y & 1) != 0 { x = x ^ 0xb5026f5aa96619e9; }
            lac_mt[k] = x;
        }
        lac_mti = 0;
    }
    var z = lac_mt[lac_mti];
    lac_mti++;
    z = z ^ ((z >> 29) & 0x5555555555555555);
    z = z ^ ((z << 17) & 0x71d67fffeda60000);
    z = z ^ ((z << 37) & 0xfff7eee000000000);
    z = z ^ (z >> 43);
    return z;
}
// Module::createRNG(Name): salt = Name + sys::path::filename(ModuleIdentifier)
fn lac_create_rng(fv: i32) {
    let m = globs[glob_of(fv)].module;
    let seed = flag_u64("rng-seed", 0);
    var v: u32[>..<] = [];
    v.push((seed & 0xFFFFFFFF) as u32);
    v.push((seed >> 32) as u32);
    var salt: u8[>..] = [];
    salt.append(val_name(fv));
    let mid = if modules[m].module_id >= 0 { sbytes(modules[m].module_id) } else { "" };
    var st: i64 = 0;
    for k in mid.len { if mid[k] == '/' { st = k + 1; } }
    salt.append(mid[st..]);
    // chars are signed: sign-extended to uint32
    for c in salt { v.push(if c >= 128 { 0xFFFFFF00 | (c as u32) } else { c as u32 }); }
    lac_seed(v[..]);
    lac_rng_ready = true;
}
fn lac_f64(bits: u64) -> f64 {
    var b: u8[8] = [0, 0, 0, 0, 0, 0, 0, 0];
    for k in 8 { b[k] = ((bits >> ((k * 8) as u64)) & 0xFF) as u8; }
    let d, ok = binary::read_f64le(b[..], 0);
    return d;
}
// std::bernoulli_distribution(p)(rng): generate_canonical<double, 53> < p
fn lac_bernoulli(fv: i32, p: f64) -> bool {
    if !lac_rng_ready { lac_create_rng(fv); }
    let x = lac_next();
    // (double) x / 2^64, nextafter(1, 0) when it rounds to 1
    let lo, hi = fp_convert_from_u64(x);
    var r = lac_f64(lo) / lac_f64(0x43F0000000000000);
    if r >= 1.0 { r = lac_f64(0x3FEFFFFFFFFFFFFF); }
    return r < p;
}
// (double) of a u64, rounded to nearest even
fn fp_convert_from_u64(x: u64) -> u64, u64 {
    if x == 0 { return 0, 0; }
    var lz: u64 = 0;
    while (x >> (63 - lz)) & 1 == 0 { lz++; }
    let msb = 63 - lz;                 // position of the top bit
    var mant: u64 = 0;
    var e = msb;
    if msb <= 52 { mant = x << (52 - msb); }
    else {
        let sh = msb - 52;
        mant = x >> sh;
        let rem = x & (((1 as u64) << sh) - 1);
        let half = (1 as u64) << (sh - 1);
        if rem > half || (rem == half && (mant & 1) != 0) { mant++; }
        if (mant >> 53) != 0 { mant = mant >> 1; e++; }
    }
    return ((e + 1023) << 52) | (mant & 0xFFFFFFFFFFFFF), 0;
}

// ---------------------------------------------------------------------------------------------
// The pass

// LowerAllowCheckPass::Options from parseLowerAllowCheckPassOptions (cutoffs, runtime_check)
var lac_cutoffs: i64[>..<];
var lac_runtime_check: i64 = 0;
var lac_opt_sets: i32[>..<];       // per parsed pass instance: index of its first cutoff in lac_opt_pool, count, runtime
var lac_opt_pool: i64[>..<];

fn lac_parse_int(s: const u8[:]) -> bool, i64 {
    // StringRef::getAsInteger(0, ...): decimal, 0x hex, 0 octal
    if s.len == 0 { return false, 0; }
    var k: i64 = 0;
    var neg = false;
    if s[0] == '-' { neg = true; k = 1; }
    var radix: i64 = 10;
    if k + 1 < s.len && s[k] == '0' && (s[k + 1] == 'x' || s[k + 1] == 'X') { radix = 16; k += 2; }
    else if k + 1 < s.len && s[k] == '0' { radix = 8; k += 1; }
    if k >= s.len { return false, 0; }
    var v: i64 = 0;
    while k < s.len {
        let c = s[k];
        var d: i64 = -1;
        if c >= '0' && c <= '9' { d = (c - '0') as i64; }
        else if c >= 'a' && c <= 'f' { d = (c - 'a') as i64 + 10; }
        else if c >= 'A' && c <= 'F' { d = (c - 'A') as i64 + 10; }
        if d < 0 || d >= radix { return false, 0; }
        v = v * radix + d;
        k++;
    }
    return true, if neg { -v } else { v };
}
fn lac_find(s: const u8[:], sep: const u8[:]) -> i64 {
    if sep.len > s.len { return -1; }
    for k in s.len - sep.len + 1 { if s[k..k + sep.len] == sep { return k; } }
    return -1;
}
// parseLowerAllowCheckPassOptions: the options' id (an index into lac_opt_sets / 3)
fn lower_allow_check_parse(params: const u8[:]) -> i32 {
    var cut: i64[>..<] = [];
    var rc: i64 = 0;
    var rest = params;
    while rest.len > 0 {
        let semi = lac_find(rest, ";");
        let pn = if semi < 0 { rest } else { rest[..semi] };
        rest = if semi < 0 { "" } else { rest[semi + 1..] };
        if pn.len >= 8 && pn[..8] == "cutoffs[" {
            let sp = lac_find(pn, "]=");
            let idxs0 = if sp < 0 { pn } else { pn[..sp] };
            let cs = if sp < 0 { "" } else { pn[sp + 2..] };
            let okc, cutoff = lac_parse_int(cs);
            if !okc || cutoff < -2147483648 || cutoff > 2147483647 {
                perr_pipeline(str("invalid LowerAllowCheck pass cutoffs parameter '", cs, "' (", rest, ")"));
            }
            var idxs = idxs0[8..];
            if idxs.len == 0 { perr_pipeline(str("invalid LowerAllowCheck pass index parameter '", idxs, "' (", cs, ")")); }
            while idxs.len > 0 {
                let bar = lac_find(idxs, "|");
                let fi = if bar < 0 { idxs } else { idxs[..bar] };
                idxs = if bar < 0 { "" } else { idxs[bar + 1..] };
                let oki, index = lac_parse_int(fi);
                if !oki || index < 0 || index > 4294967295 {
                    perr_pipeline(str("invalid LowerAllowCheck pass index parameter '", fi, "' (", idxs, ") {}"));
                }
                while cut.len <= index { cut.push(0); }
                // stored as unsigned int
                cut[index] = cutoff & 0xFFFFFFFF;
            }
        } else if pn.len >= 13 && pn[..13] == "runtime_check" {
            let eq = lac_find(pn, "=");
            let vs = if eq < 0 { "" } else { pn[eq + 1..] };
            let okr, r = lac_parse_int(vs);
            if !okr || r < -2147483648 || r > 2147483647 {
                perr_pipeline(str("invalid LowerAllowCheck pass runtime_check parameter '", vs, "' (", rest, ")"));
            }
            rc = r & 0xFFFFFFFF;
        } else {
            perr_pipeline(str("invalid LowerAllowCheck pass parameter '", pn, "'"));
        }
    }
    let id = (lac_opt_sets.len / 3) as i32;
    lac_opt_sets.push(lac_opt_pool.len as i32);
    lac_opt_sets.push(cut.len as i32);
    lac_opt_sets.push(rc as i32);
    for c in cut { lac_opt_pool.push(c); }
    return id;
}

// cl::opt<float> RandomRate, widened to double
fn lac_random_rate() -> f64 {
    let lo, hi, ok = fp_parse_decimal(TK_FLOAT, flag_str("lower-allow-check-random-rate"));
    if !ok { fatal("lower-allow-check: could not parse -lower-allow-check-random-rate"); }
    let dlo, dhi = fp_convert(TK_FLOAT, TK_DOUBLE, lo, 0);
    return lac_f64(dlo);
}

// ore::NV("Kind", II->getArgOperand(0)): a constant prints as an operand without its type, a metadata string as
// itself
fn lac_kind_text(v: i32, out: u8[>..]&) {
    out.clear();
    if vals[v].kind == VK_CINT { out.append(str(cint_sext(v))); return; }
    if vals[v].kind == VK_MDVAL {
        let m = vals[v].sub;
        if m >= 0 && mds[m].kind == MK_STRING { out.append(sbytes(mds[m].extra)); }
        return;
    }
    if is_constant(v) { fatal("lower-allow-check: a remark about a non-integer constant check kind is not ported yet"); }
}
// emitRemark(II, ORE, Removed)
fn lac_emit_remark(fv: i32, i: i32, removed: bool) {
    let kind = if removed { RK_PASSED } else { RK_MISSED };
    if !rm_stderr_enabled(kind, "lower-allow-check") { return; }
    rm_start(kind, "lower-allow-check", if removed { "Removed" } else { "Allowed" }, inst_get_md(i, 0), inst_parent(i));
    var k: u8[>..] = [];
    lac_kind_text(cb_arg(i, 0), k);
    var fname = val_name(fv);
    if fname.len > 0 && fname[0] == 1 { fname = fname[1..]; }
    rm_str(if removed { "Removed check: Kind=" } else { "Allowed check: Kind=" });
    rm_nv("Kind", k[..], -1);
    rm_str(" F=");
    rm_nv("Function", fname, -1);
    rm_str(" BB=");
    rm_nv("Block", val_name(inst_parent(i)), -1);
    rm_finish();
}

// LowerAllowCheckPass::run(F, AM)
fn lower_allow_check_run(fv: i32, opts: i32) -> u32 {
    if func_is_decl(fv) { return PA_ALL; }
    if rm_yaml { fatal("lower-allow-check: remarks into a remark file are not ported yet"); }
    let at = lac_opt_sets[opts * 3] as i64;
    let ncut = lac_opt_sets[opts * 3 + 1] as i64;
    let rtc = (lac_opt_sets[opts * 3 + 2] as i64) & 0xFFFFFFFF;
    let has_rate = flag_given("lower-allow-check-random-rate");
    let rate = if has_rate { lac_random_rate() } else { 0.0 };
    let has_hot = flag_given("lower-allow-check-percentile-cutoff-hot");
    let hot = if has_hot { flag_int("lower-allow-check-percentile-cutoff-hot", 0) & 0xFFFFFFFF } else { 0 };
    lac_rng_ready = false;
    var repl: i32[>..<] = [];
    var keep: bool[>..<] = [];
    let attrs = alist_fn(globs[glob_of(fv)].attrs);
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let id = inst_iid(i);
            if id == IID_allow_ubsan_check || id == IID_allow_runtime_check {
                // GetCutoff
                var cutoff: i64 = 0;
                if has_hot { cutoff = hot; }
                else if id == IID_allow_ubsan_check {
                    let kind = cint_lo(cb_arg(i, 0));
                    if kind < (ncut as u64) { cutoff = lac_opt_pool[at + (kind as! i64)]; }
                } else { cutoff = rtc; }
                // ShouldRemoveRandom() || ShouldRemoveHot(BB, cutoff)
                var remove = has_rate && !lac_bernoulli(fv, rate);
                if !remove {
                    if cutoff == 1000000 { remove = true; }
                    else if psi_cached() {
                        let okt, thr = psi_compute_threshold(cutoff);
                        if okt {
                            let okc, cnt = bfi_block_profile_count(bb);
                            remove = (if okc { cnt } else { 0 }) >= thr;
                        }
                    }
                }
                repl.push(i);
                keep.push(!remove);
                lac_emit_remark(fv, i, remove);
            } else if id == IID_allow_sanitize_address {
                repl.push(i); keep.push(aset_has(attrs, AK_SanitizeAddress));
            } else if id == IID_allow_sanitize_thread {
                repl.push(i); keep.push(aset_has(attrs, AK_SanitizeThread));
            } else if id == IID_allow_sanitize_memory {
                repl.push(i); keep.push(aset_has(attrs, AK_SanitizeMemory));
            } else if id == IID_allow_sanitize_hwaddress {
                repl.push(i); keep.push(aset_has(attrs, AK_SanitizeHWAddress));
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    for k in repl.len {
        let i = repl[k];
        rauw(i, if keep[k] { c_true() } else { c_false() });
        inst_erase_from_parent(i);
    }
    return if repl.len > 0 { PA_CFG } else { PA_ALL };
}
