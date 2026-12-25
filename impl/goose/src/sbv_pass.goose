// SandboxVectorizerPass and its passes. Ports of
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/SandboxVectorizer.cpp     the pass, -sbvec-passes, -sbvec-allow-files,
//                                                                            -sbvec-print-pass-pipeline
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/SandboxVectorizerPassBuilder.cpp (and SandboxIR/PassManager.h's
//                                                                            pipeline syntax)
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Legality.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/InstrMaps.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Passes/SeedCollection.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Passes/RegionsFromBBs.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Passes/RegionsFromMetadata.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Passes/BottomUpVec.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Passes/LoadStoreVec.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Passes/PackReuse.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Passes/TransactionSave.cpp
//   llvm/lib/Transforms/Vectorize/SandboxVectorizer/Passes/TransactionAcceptOrRevert.cpp
// and the header-only passes (null, print-instruction-count, print-region, tr-accept, tr-revert). The SandboxIR
// layer, the dependency graph and the scheduler are in sbv.goose.
import std;
import ir;
import irutil;
import instinfo;
import flags;
import datalayout;
import constfold;
import vt;
import aa;
import scev;
import tti;
import tti_x86_vec;
import vecutils;
import ic_muldivrem;
import sbv;

// ---------------------------------------------------------------------------------------------
// The pipeline (sandboxir::PassManager::setPassPipeline): function passes with their region pipelines

let SFP_SEED: i64 = 0;
let SFP_BBS: i64 = 1;
let SFP_MD: i64 = 2;
let SRP_NULL: i64 = 0;
let SRP_PACK_REUSE: i64 = 1;
let SRP_PRINT_COUNT: i64 = 2;
let SRP_PRINT_REGION: i64 = 3;
let SRP_TR_SAVE: i64 = 4;
let SRP_TR_ACCEPT: i64 = 5;
let SRP_TR_REVERT: i64 = 6;
let SRP_TR_AOR: i64 = 7;
let SRP_BOTTOM_UP: i64 = 8;
let SRP_LSV: i64 = 9;

var spf_k: i64[>..<];
var spf_diff: bool[>..<];      // seed-collection(enable-diff-types)
var spf_rs: i64[>..<];
var spf_rn: i64[>..<];
var spr_k: i64[>..<];
var sp_done: bool = false;

fn sp_fail(msg: const u8[:]) { write_stderr(msg); exit(1); }
// the parser: (name, args, aux) triples
var spp_name: i32[>..<];
var spp_args: i32[>..<];
var spp_aux: i32[>..<];
fn spp_add(name: const u8[:], args: const u8[:], aux: const u8[:]) {
    if name.len == 0 { sp_fail("Found empty pass name.\n"); }
    spp_name.push(intern(name)); spp_args.push(intern(args)); spp_aux.push(intern(aux));
}
fn sp_parse(p0: const u8[:]) {
    spp_name.clear(); spp_args.clear(); spp_aux.clear();
    if p0.len == 0 { return; }
    var p: u8[>..] = [];
    p.append(p0);
    p.push(0);
    // ScanName, ScanArgs, ArgsEnded, ScanAuxArgs, AuxArgsEnded
    var st: i64 = 0;
    var pb: i64 = 0;
    var ab: i64 = 0;
    var xb: i64 = 0;
    var name_s: i64 = 0;
    var name_e: i64 = 0;
    var aux_s: i64 = 0;
    var aux_e: i64 = 0;
    var nargs: i64 = 0;
    var naux: i64 = 0;
    for idx in p.len {
        let c = p[idx];
        if st == 0 {
            if c == '<' { name_s = pb; name_e = idx; ab = idx + 1; nargs++; st = 1; continue; }
            if c == '(' { name_s = pb; name_e = idx; xb = idx + 1; naux++; st = 3; aux_s = 0; aux_e = 0; continue; }
            if c == '>' || c == ')' { sp_fail(str("Unexpected '", p[idx..idx + 1], "' in pass pipeline.\n")); }
            if c == 0 || c == ',' { spp_add(p[pb..idx], "", p[aux_s..aux_e]); pb = idx + 1; }
        } else if st == 1 {
            if c == '<' { nargs++; continue; }
            if c == '>' {
                nargs--;
                if nargs == 0 { spp_add(p[name_s..name_e], p[ab..idx], p[aux_s..aux_e]); st = 2; }
                else if nargs < 0 { sp_fail("Unexpected '>' in pass pipeline.\n"); }
                continue;
            }
            if c == 0 {
                sp_fail(str("Missing '>' in pass pipeline. End-of-string reached while reading arguments for pass '", p[name_s..name_e], "'.\n"));
            }
        } else if st == 2 {
            if c == 0 || c == ',' { pb = idx + 1; aux_s = 0; aux_e = 0; st = 0; }
            else { sp_fail("Expected delimiter or end-of-string after pass arguments.\n"); }
        } else if st == 3 {
            if c == '(' { naux++; continue; }
            if c == ')' {
                naux--;
                if naux == 0 { aux_s = xb; aux_e = idx; st = 4; }
                else if naux < 0 { sp_fail("Unexpected ')' in pass pipeline.\n"); }
                continue;
            }
            if c == 0 {
                sp_fail(str("Missing ')' in pass pipeline. End-of-string reached while reading arguments for pass '", p[name_s..name_e], "'.\n"));
            }
        } else {
            if c == 0 { spp_add(p[name_s..name_e], "", p[aux_s..aux_e]); st = 0; }
            else if c == ',' { spp_add(p[name_s..name_e], "", p[aux_s..aux_e]); pb = idx + 1; aux_s = 0; aux_e = 0; st = 0; }
            else if c == '<' { nargs++; ab = idx + 1; st = 1; }
            else { sp_fail("Expected delimiter, begin-of-args or end-of-string after pass aux argument.\n"); }
        }
    }
}
fn sp_region_kind(name: const u8[:]) -> i64 {
    if name == "null" { return SRP_NULL; }
    if name == "pack-reuse" { return SRP_PACK_REUSE; }
    if name == "print-instruction-count" { return SRP_PRINT_COUNT; }
    if name == "print-region" { return SRP_PRINT_REGION; }
    if name == "tr-save" { return SRP_TR_SAVE; }
    if name == "tr-accept" { return SRP_TR_ACCEPT; }
    if name == "tr-revert" { return SRP_TR_REVERT; }
    if name == "tr-accept-or-revert" { return SRP_TR_AOR; }
    if name == "bottom-up-vec" { return SRP_BOTTOM_UP; }
    if name == "load-store-vec" { return SRP_LSV; }
    return -1;
}
// SandboxVectorizerPass(): the -sbvec-passes pipeline (or the default one)
fn sp_build() {
    if sp_done { return; }
    sp_done = true;
    var pipe: u8[>..] = [];
    if flag_given("sbvec-passes") && flag_str("sbvec-passes") != "*" { pipe.append(flag_str("sbvec-passes")); }
    else if !flag_given("sbvec-passes") || flag_str("sbvec-passes") == "*" { pipe.append("seed-collection<tr-save,bottom-up-vec,load-store-vec,tr-accept-or-revert>"); }
    sp_parse(pipe);
    var fn_: i32[>..<] = [];
    var fa: i32[>..<] = [];
    var fx: i32[>..<] = [];
    for k in spp_name.len { fn_.push(spp_name[k]); fa.push(spp_args[k]); fx.push(spp_aux[k]); }
    for k in fn_.len {
        let name = sbytes(fn_[k]);
        var kind: i64 = -1;
        if name == "seed-collection" { kind = SFP_SEED; }
        else if name == "regions-from-bbs" { kind = SFP_BBS; }
        else if name == "regions-from-metadata" { kind = SFP_MD; }
        if kind < 0 { sp_fail(str("Pass '", name, "' not registered!\n")); }
        var diff = false;
        let aux = sbytes(fx[k]);
        if kind == SFP_SEED && aux.len > 0 {
            if aux != "enable-diff-types" { write_stderr("LLVM ERROR: SeedCollection only supports 'enable-diff-types' aux argument!\n\n"); exit(1); }
            diff = true;
        }
        // the region pipeline
        var args: u8[>..] = [];
        args.append(sbytes(fa[k]));
        sp_parse(args);
        let rs = spr_k.len;
        for j in spp_name.len {
            let rk = sp_region_kind(sbytes(spp_name[j]));
            if rk < 0 { sp_fail(str("Pass '", sbytes(spp_name[j]), "' not registered!\n")); }
            spr_k.push(rk);
        }
        spf_k.push(kind); spf_diff.push(diff); spf_rs.push(rs); spf_rn.push(spr_k.len - rs);
    }
}
fn sp_region_name(k: i64) -> const u8[:] {
    if k == SRP_NULL || k == SRP_PRINT_COUNT { return "null"; }
    if k == SRP_PACK_REUSE { return "pack-reuse"; }
    if k == SRP_PRINT_REGION { return "print-region"; }
    if k == SRP_TR_SAVE { return "tr-save"; }
    if k == SRP_TR_ACCEPT { return "tr-accept"; }
    if k == SRP_TR_REVERT { return "tr-revert"; }
    if k == SRP_TR_AOR { return "tr-accept-or-revert"; }
    if k == SRP_BOTTOM_UP { return "bottom-up-vec"; }
    return "load-store-vec";
}
// FunctionPassManager::printPipeline
fn sp_print_pipeline() {
    var o: u8[>..] = [];
    o.append("fpm\n");
    for f in spf_k.len {
        let k = spf_k[f];
        o.append(if k == SFP_SEED { "seed-collection\n" } else if k == SFP_BBS { "regions-from-bbs\n" } else { "regions-from-metadata\n" });
        o.append("rpm\n");
        for j in spf_rn[f] { o.append(sp_region_name(spr_k[spf_rs[f] + j])); o.push('\n'); }
    }
    write_stdout(o);
}

// ---------------------------------------------------------------------------------------------
// -sbvec-allow-files: Regex(".*" + Name + "$").match(SourceFileName), a POSIX ERE subset (literals, '.', bracket
// expressions, '*', '+', '?', '^', '$', '\' escapes); anything else fails loudly

recursive fn sre_match_here(re: const u8[:], ri: i64, s: const u8[:], si: i64) -> bool {
    if ri >= re.len { return true; }
    if re[ri] == '$' && ri + 1 == re.len { return si == s.len; }
    let ae = sre_atom_end(re, ri);
    if ae < re.len && (re[ae] == '*' || re[ae] == '+' || re[ae] == '?') {
        let q = re[ae];
        let mn: i64 = if q == '+' { 1 } else { 0 };
        let mx: i64 = if q == '?' { 1 } else { s.len - si };
        // greedy: count how many atoms match, then back off
        var n: i64 = 0;
        while n < mx && si + n < s.len && sre_atom_matches(re, ri, ae, s[si + n]) { n++; }
        while n >= mn {
            if sre_match_here(re, ae + 1, s, si + n) { return true; }
            if n == 0 { break; }
            n--;
        }
        return false;
    }
    if si < s.len && sre_atom_matches(re, ri, ae, s[si]) { return sre_match_here(re, ae, s, si + 1); }
    return false;
}
fn sre_atom_end(re: const u8[:], ri: i64) -> i64 {
    let c = re[ri];
    if c == '(' || c == ')' || c == '|' || c == '{' || c == '}' || c == '*' || c == '+' || c == '?' || c == '^' {
        sbv_unported("-sbvec-allow-files regular expressions beyond literals, '.', brackets, '*', '+', '?' and '$'");
    }
    if c == '\\' { return ri + 2; }
    if c == '[' {
        var k = ri + 1;
        if k < re.len && re[k] == '^' { k++; }
        if k < re.len && re[k] == ']' { k++; }
        while k < re.len && re[k] != ']' { k++; }
        return k + 1;
    }
    return ri + 1;
}
fn sre_atom_matches(re: const u8[:], ri: i64, ae: i64, ch: u8) -> bool {
    let c = re[ri];
    if c == '.' { return ch != '\n' || true; }
    if c == '\\' { return re[ri + 1] == ch; }
    if c == '[' {
        var k = ri + 1;
        var neg = false;
        if re[k] == '^' { neg = true; k++; }
        var hit = false;
        var first = true;
        while k < ae - 1 && (first || re[k] != ']') {
            first = false;
            if k + 2 < ae - 1 && re[k + 1] == '-' {
                if ch >= re[k] && ch <= re[k + 2] { hit = true; }
                k += 3;
            } else {
                if re[k] == ch { hit = true; }
                k++;
            }
        }
        return hit != neg;
    }
    return c == ch;
}
fn sre_match(re: const u8[:], s: const u8[:]) -> bool {
    // Regex::match: anywhere in the string
    for st in 0..(s.len + 1) { if sre_match_here(re, 0, s, st) { return true; } }
    return false;
}
// SandboxVectorizerPass::allowFile
fn sp_allow_file(path: const u8[:]) -> bool {
    let af = flag_str("sbvec-allow-files");
    var last: i64 = 0;
    loop {
        var d = last;
        while d < af.len && af[d] != ',' { d++; }
        let name = af[last..d];
        if name.len == 0 { return false; }
        var re: u8[>..] = [];
        re.append(".*");
        re.append(name);
        re.push('$');
        if sre_match(re, path) { return true; }
        if d >= af.len { break; }
        last = d + 1;
    }
    return false;
}

// ---------------------------------------------------------------------------------------------
// Actions and legality results (BottomUpVec / LegalityAnalysis)

let LR_PACK: i64 = 0;
let LR_WIDEN: i64 = 1;
let LR_REUSE: i64 = 2;
let LR_REUSE_SHUFFLE: i64 = 3;
let LR_REUSE_MULTI: i64 = 4;

var sv_pool: i32[>..<];         // bundles (values)
var ac_lr: i64[>..<];
var ac_bs: i64[>..<];           // Bndl
var ac_bn: i64[>..<];
var ac_us: i64[>..<];           // UserBndl
var ac_un: i64[>..<];
var ac_depth: i64[>..<];
var ac_os: i64[>..<];           // Operands (actions, in ac_opool)
var ac_on: i64[>..<];
var ac_vec: i32[>..<];
var ac_rv: i64[>..<];           // DiamondReuse / WithShuffle: the reused action
var ac_ms: i64[>..<];           // WithShuffle mask / MultiInput descriptors (in ac_mpool / ac_dpool)
var ac_mn: i64[>..<];
var ac_opool: i64[>..<];
var ac_mpool: i32[>..<];
var cd_act: i64[>..<];          // CollectDescr: (action or -1, scalar, extract index)
var cd_val: i32[>..<];
var cd_idx: i64[>..<];
// InstrMaps
var im_orig = hm_new();         // OrigToVectorMap: value -> action
var im_lane = hm_new();         // VectorToOrigLaneMap: (action, value) -> lane
fn im_clear() { hm_clear(im_orig); hm_clear(im_lane); }
fn im_key(a: i64, v: i32) -> u64 { ((a as u64) << 32) | (v as u32 as u64) }
fn im_register(bs: i64, bn: i64, a: i64) {
    var lane: i64 = 0;
    for k in bn {
        let v = sv_pool[bs + k];
        if !hm_has(im_orig, v as u64) { hm_put(im_orig, v as u64, a); }
        hm_put(im_lane, im_key(a, v), lane);
        lane += sbv_lanes(v);
    }
}
fn im_is_vectorized(v: i32) -> bool { hm_has(im_orig, v as u64) }

fn sv_push_bundle(l: const i32[:]) -> i64 { let s = sv_pool.len; for v in l { sv_pool.push(v); } return s; }

// LegalityAnalysis::notVectorizableBasedOnOpcodesAndTypes: true when the bundle must be packed
fn lg_not_vectorizable(bs: i64, bn: i64) -> bool {
    let i0 = sv_pool[bs];
    let o = iop(i0);
    for k in 1..bn { if iop(sv_pool[bs + k]) != o { return true; } }
    let e0 = sbv_elem_ty(sbv_expected_ty(i0));
    for k in 1..bn { if sbv_elem_ty(sbv_expected_ty(sv_pool[bs + k])) != e0 { return true; } }
    if is_fp_math_operator(i0) {
        let f0 = insts[inst_of(i0)].fmf;
        for k in 1..bn { if insts[inst_of(sv_pool[bs + k])].fmf != f0 { return true; } }
    }
    if o == OP_ADD || o == OP_SUB || o == OP_MUL || o == OP_SHL || o == OP_TRUNC {
        let w0 = op_flags(i0) & (FL_NUW | FL_NSW);
        for k in 1..bn { if (op_flags(sv_pool[bs + k]) & (FL_NUW | FL_NSW)) != w0 { return true; } }
    }
    if is_cast_op(o) {
        if o == OP_ADDRSPACECAST { return true; }
        let t0 = sbv_expected_ty(op(i0, 0));
        for k in 1..bn { if sbv_expected_ty(op(sv_pool[bs + k], 0)) != t0 { return true; } }
        return false;
    }
    if o == OP_ICMP || o == OP_FCMP {
        let p0 = insts[inst_of(i0)].pred;
        let t0 = vals[op(i0, 0)].ty;
        for k in bn { let c = sv_pool[bs + k]; if insts[inst_of(c)].pred != p0 || vals[op(c, 0)].ty != t0 { return true; } }
        return false;
    }
    if o == OP_SELECT { return sbv_lanes(op(i0, 0)) != sbv_lanes(i0); }
    if o == OP_FNEG || is_binary_op(o) { return false; }
    if o == OP_LOAD || o == OP_STORE {
        var l: i32[>..<] = [];
        for k in bn { l.push(sv_pool[bs + k]); }
        return !sbv_consecutive(l);
    }
    // PHI, branches, ret, vector element / aggregate ops, calls, GEPs, switch: Unimplemented; the rest Infeasible
    return true;
}

// the result of canVectorize goes into action a
fn lg_can_vectorize(a: i64, bs: i64, bn: i64) {
    for k in bn { if !is_inst(sv_pool[bs + k]) { ac_lr[a] = LR_PACK; return; } }
    let bb0 = inst_parent(sv_pool[bs]);
    for k in 1..bn { if inst_parent(sv_pool[bs + k]) != bb0 { ac_lr[a] = LR_PACK; return; } }
    for k in bn { for j in k { if sv_pool[bs + k] == sv_pool[bs + j] { ac_lr[a] = LR_PACK; return; } } }
    // getHowToCollectValues
    let ds = cd_act.len;
    var vec_inputs = false;
    for k in bn {
        let v = sv_pool[bs + k];
        let va = hm_get(im_orig, v as u64, -1);
        if va >= 0 {
            let lane = hm_get(im_lane, im_key(va, v), -1);
            for ln in sbv_lanes(v) { cd_act.push(va); cd_val.push(-1); cd_idx.push(if lane >= 0 { lane + ln } else { -1 }); }
            vec_inputs = true;
        } else {
            cd_act.push(-1); cd_val.push(v); cd_idx.push(0);
        }
    }
    let dn = cd_act.len - ds;
    if vec_inputs {
        // getSingleInput
        var single = cd_act[ds] >= 0;
        if single { for k in 1..dn { if cd_act[ds + k] != cd_act[ds] { single = false; } } }
        if single {
            var ident = true;
            for k in dn { if cd_idx[ds + k] != k { ident = false; } }
            ac_rv[a] = cd_act[ds];
            if ident { ac_lr[a] = LR_REUSE; return; }
            ac_lr[a] = LR_REUSE_SHUFFLE;
            ac_ms[a] = ac_mpool.len;
            ac_mn[a] = dn;
            for k in dn { ac_mpool.push(cd_idx[ds + k] as i32); }
            return;
        }
        ac_lr[a] = LR_REUSE_MULTI;
        ac_ms[a] = ds;
        ac_mn[a] = dn;
        return;
    }
    if lg_not_vectorizable(bs, bn) { ac_lr[a] = LR_PACK; return; }
    var l: i32[>..<] = [];
    for k in bn { l.push(sv_pool[bs + k]); }
    if !sch_try_schedule(l) { ac_lr[a] = LR_PACK; return; }
    ac_lr[a] = LR_WIDEN;
}

var buv_actions: i64[>..<];     // Actions (in creation order: operands first)
var buv_dbg_cnt: i64 = 0;       // DebugBndlCnt
var buv_invocations: u64 = 0;   // BottomUpInvocationCnt
var buv_change: bool = false;
var buv_dead: i32[>..<];        // DeadInstrCandidates
var buv_dead_set = hm_new();

fn ac_new(bs: i64, bn: i64, us: i64, un: i64, depth: i64) -> i64 {
    let a = ac_lr.len;
    ac_lr.push(LR_PACK); ac_bs.push(bs); ac_bn.push(bn); ac_us.push(us); ac_un.push(un); ac_depth.push(depth);
    ac_os.push(0); ac_on.push(0); ac_vec.push(-1); ac_rv.push(-1); ac_ms.push(0); ac_mn.push(0);
    return a;
}
// getOperand(Bndl, OpIdx)
fn buv_operand_bundle(bs: i64, bn: i64, k: i64) -> i64 {
    let s = sv_pool.len;
    for j in bn { sv_pool.push(op(sv_pool[bs + j], k)); }
    return s;
}
// vectorizeRec(Bndl, UserBndl, Depth)
recursive fn buv_vectorize_rec(bs: i64, bn: i64, us: i64, un: i64, depth: i64) -> i64 {
    let stop_bndl = flag_u64("sbvec-stop-bndl", 0xFFFFFFFFFFFFFFFF);
    let stop = (buv_dbg_cnt as u64) >= stop_bndl && stop_bndl != 0xFFFFFFFFFFFFFFFF;
    buv_dbg_cnt++;
    let a = ac_new(bs, bn, us, un, depth);
    if !stop { lg_can_vectorize(a, bs, bn); }
    if ac_lr[a] == LR_WIDEN {
        let i = sv_pool[bs];
        let n = if iop(i) == OP_STORE { 1 } else if iop(i) == OP_LOAD { 0 } else { nops(i) };
        let slot = ac_opool.len;
        for k in n { ac_opool.push(-1); }
        ac_os[a] = slot;
        ac_on[a] = n;
        for k in n {
            let ob = buv_operand_bundle(bs, bn, k);
            let r = buv_vectorize_rec(ob, bn, bs, bn, depth + 1);
            ac_opool[slot + k] = r;
        }
        im_register(bs, bn, a);
    }
    buv_actions.push(a);
    return a;
}

// getInsertPointAfterInstrs(Vals, BB): (block, position); position -1 is the end
fn buv_insert_point_after(l: const i32[:], bb: i32) -> i32 {
    let low = sbv_lowest_in(l, bb);
    if low < 0 {
        let f = block_first(bb);
        if f < 0 { return -1; }
        return inst_next(sbv_last_phi_or_self(f));
    }
    return inst_next(sbv_last_phi_or_self(low));
}
fn sv_bundle(s: i64, n: i64, out: i32[>..<]&) { out.clear(); for k in n { out.push(sv_pool[s + k]); } }
// createVectorInstr(Bndl, Operands)
fn buv_create_vector_instr(bs: i64, bn: i64, opsv: const i32[:]) -> i32 {
    let i0 = sv_pool[bs];
    var bl: i32[>..<] = [];
    sv_bundle(bs, bn, bl);
    let st = sbv_elem_ty(sbv_expected_ty(i0));
    let vt = sbv_wide_ty(st, sbv_lanes_of(bl));
    let bb = inst_parent(i0);
    let pos = buv_insert_point_after(bl, bb);
    let o = iop(i0);
    if o == OP_ZEXT || o == OP_SEXT || o == OP_FPTOUI || o == OP_FPTOSI || o == OP_FPEXT || o == OP_PTRTOINT ||
       o == OP_INTTOPTR || o == OP_SITOFP || o == OP_UITOFP || o == OP_TRUNC || o == OP_FPTRUNC || o == OP_BITCAST {
        return sbv_create_cast(o, vt, opsv[0], bb, pos, "VCast");
    }
    if o == OP_ICMP || o == OP_FCMP { return sbv_create_cmp(insts[inst_of(i0)].pred as i64, opsv[0], opsv[1], bb, pos, "VCmp"); }
    if o == OP_SELECT { return sbv_create_select(opsv[0], opsv[1], opsv[2], bb, pos, "Vec"); }
    if o == OP_FNEG { return sbv_create_fneg(opsv[0], i0, bb, pos, "Vec"); }
    if is_binary_op(o) { return sbv_create_binop(o, opsv[0], opsv[1], i0, bb, pos, "Vec"); }
    if o == OP_LOAD {
        let al = insts[inst_of(i0)].align;
        return sbv_create_load(vt, op(i0, 0), if al == 0 { 1 } else { (1 as i64) << ((al - 1) as i64) }, bb, pos, "VecL");
    }
    if o == OP_STORE {
        let al = insts[inst_of(i0)].align;
        return sbv_create_store(opsv[0], opsv[1], if al == 0 { 1 } else { (1 as i64) << ((al - 1) as i64) }, bb, pos);
    }
    sbv_unported("widening this opcode (llvm_unreachable in createVectorInstr)");
    return -1;
}
// collectPotentiallyDeadInstrs(Bndl)
fn buv_add_dead(i: i32) { if !hm_has(buv_dead_set, i as u64) { hm_put(buv_dead_set, i as u64, 1); buv_dead.push(i); } }
fn buv_collect_dead(bs: i64, bn: i64) {
    for k in bn { buv_add_dead(sv_pool[bs + k]); }
    let o = iop(sv_pool[bs]);
    if o == OP_LOAD || o == OP_STORE {
        for k in 1..bn {
            let p = sbv_ptr(sv_pool[bs + k]);
            if is_inst(p) { buv_add_dead(p); }
        }
    }
}
// The blocks' order in tryEraseDeadInstrs is a DenseMap's (block addresses): dry-run every order on use counts
// and fail loudly when the erased set depends on it
fn buv_dry_run(order: const i64[:], bbs: const i32[:]) -> u64 {
    var cnt: i64[>..<] = [];
    for i in buv_dead { cnt.push(sbv_num_uses(i)); }
    var gone: bool[>..<] = [];
    for i in buv_dead { gone.push(false); }
    fn idx(v: i32) -> i64 { for k in buv_dead.len { if buv_dead[k] == v { return k; } } return -1; }
    for oi in order {
        let b = bbs[oi];
        var l: i64[>..<] = [];
        for k in buv_dead.len { if inst_parent(buv_dead[k]) == b { l.push(k); } }
        var a: i64 = 1;
        while a < l.len {
            let x = l[a];
            var j = a - 1;
            while j >= 0 && sbv_before(buv_dead[x], buv_dead[l[j]]) { l[j + 1] = l[j]; j--; }
            l[j + 1] = x;
            a++;
        }
        var k = l.len;
        while k > 0 {
            k--;
            let c = l[k];
            if cnt[c] != 0 { continue; }
            gone[c] = true;
            let i = buv_dead[c];
            for o in nops(i) { let d = idx(op(i, o)); if d >= 0 { cnt[d] = cnt[d] - 1; } }
        }
    }
    // a fingerprint of the erased set
    var h: u64 = 1469598103934665603;
    for k in gone.len { if gone[k] { h = (h ^ (k as u64)) * 1099511628211; } }
    return h;
}
fn buv_check_block_orders(bbs: const i32[:]) {
    if bbs.len > 6 { sbv_unported("dead instructions in more than 6 blocks (DenseMap order)"); }
    var p: i64[>..<] = [];
    for k in bbs.len { p.push(k); }
    let h0 = buv_dry_run(p, bbs);
    // every permutation (std::next_permutation)
    loop {
        var i = p.len - 2;
        while i >= 0 && p[i] >= p[i + 1] { i--; }
        if i < 0 { break; }
        var j = p.len - 1;
        while p[j] <= p[i] { j--; }
        let t = p[i]; p[i] = p[j]; p[j] = t;
        var lo = i + 1;
        var hi = p.len - 1;
        while lo < hi { let u = p[lo]; p[lo] = p[hi]; p[hi] = u; lo++; hi--; }
        if buv_dry_run(p, bbs) != h0 { sbv_unported("dead instructions in several blocks whose erasure depends on DenseMap order"); }
    }
}
// tryEraseDeadInstrs: per block (a DenseMap over blocks: their order is not reproduced, so a result that depends
// on it fails loudly), bottom to top
fn buv_try_erase_dead() {
    var bbs: i32[>..<] = [];
    for i in buv_dead { let b = inst_parent(i); var seen = false; for x in bbs { if x == b { seen = true; } } if !seen { bbs.push(b); } }
    if bbs.len > 1 { buv_check_block_orders(bbs); }
    var kept: i32[>..<] = [];
    for b in bbs {
        var l: i32[>..<] = [];
        for i in buv_dead { if inst_parent(i) == b { l.push(i); } }
        // sort by comesBefore
        var a: i64 = 1;
        while a < l.len {
            let x = l[a];
            var j = a - 1;
            while j >= 0 && sbv_before(x, l[j]) { l[j + 1] = l[j]; j--; }
            l[j + 1] = x;
            a++;
        }
        var k = l.len;
        while k > 0 {
            k--;
            if vals[l[k]].first_use < 0 { sbv_erase(l[k]); } else { kept.push(l[k]); }
        }
    }
    buv_dead.clear();
    hm_clear(buv_dead_set);
}
// createShuffle(VecOp, Mask, UserBB)
fn buv_create_shuffle(v: i32, ms: i64, mn: i64, bb: i32) -> i32 {
    let pos = buv_insert_point_after([v], bb);
    var m: i32[>..<] = [];
    for k in mn { m.push(ac_mpool[ms + k]); }
    return sbv_create_shuffle(v, v, m, bb, pos, "VShuf");
}
// createPack(ToPack, UserBB)
fn buv_create_pack(bs: i64, bn: i64, bb: i32) -> i32 {
    var l: i32[>..<] = [];
    sv_bundle(bs, bn, l);
    var pos = buv_insert_point_after(l, bb);
    let st = sbv_elem_ty(sbv_expected_ty(l[0]));
    let vt = sbv_wide_ty(st, sbv_lanes_of(l));
    var last = c_poison(vt);
    var idx: i64 = 0;
    for e in l {
        let et = vals[e].ty as i32;
        if ty_kind(et) == TK_FVEC {
            for ln in ty_count(et) {
                let ex = sbv_create_extract(e, sbv_i32(ln), bb, pos, "VPack");
                if !is_constant(ex) { pos = inst_next(ex); }
                let ins = sbv_create_insert(last, ex, sbv_i32(idx), bb, pos, "VPack");
                idx++;
                last = ins;
                if !is_constant(ins) { pos = inst_next(last); }
            }
        } else {
            last = sbv_create_insert(last, e, sbv_i32(idx), bb, pos, "Pack");
            idx++;
            if is_inst(last) { pos = inst_next(last); }
        }
    }
    return last;
}
// VecUtils::unpack(FromVec, ExtrTy, Lane, WhereIt)
fn sbv_unpack(v: i32, ty: i32, lane: i64, bb: i32, pos: i32) -> i32 {
    if ty_kind(ty) != TK_FVEC { return sbv_create_extract(v, sbv_i32(lane), bb, pos, "Unpack"); }
    var m: i32[>..<] = [];
    for k in ty_count(ty) { m.push((lane + k) as i32); }
    return sbv_create_shuffle(v, c_poison(vals[v].ty as i32), m, bb, pos, "Unpack");
}
// emitUnpacksForExternalUses(Bndl, Vec): the user iterator keeps walking the moved use's list after a RAUW
fn buv_emit_unpacks(bs: i64, bn: i64, vec: i32) {
    var bb: i32 = -1;
    var pos: i32 = -1;
    if is_inst(vec) {
        bb = inst_parent(vec);
        pos = inst_next(vec);
    } else {
        bb = inst_parent(sv_pool[bs]);
        let f = block_first(bb);
        pos = if f < 0 { -1 } else { inst_next(sbv_last_phi_or_self(f)) };
    }
    var lane: i64 = 0;
    for k in bn {
        let e = sv_pool[bs + k];
        var u = vals[e].first_use;
        while u >= 0 {
            let us = uses[u].user;
            if !im_is_vectorized(us) {
                let un = sbv_unpack(vec, vals[e].ty as i32, lane, bb, pos);
                sbv_rauw(e, un);
            }
            u = uses[u].next;
        }
        lane += sbv_lanes(e);
    }
}
// emitVectors()
fn buv_emit_vectors() -> i32 {
    var nv: i32 = -1;
    for a in buv_actions {
        let bs = ac_bs[a];
        let bn = ac_bn[a];
        let ubb = if ac_un[a] > 0 { inst_parent(sv_pool[ac_us[a]]) } else { inst_parent(sv_pool[bs]) };
        let lr = ac_lr[a];
        if lr == LR_WIDEN {
            let i = sv_pool[bs];
            var vo: i32[>..<] = [];
            if iop(i) == OP_LOAD { vo.push(op(i, 0)); }
            else if iop(i) == OP_STORE { vo.push(ac_vec[ac_opool[ac_os[a]]]); vo.push(op(i, 1)); }
            else { for k in ac_on[a] { vo.push(ac_vec[ac_opool[ac_os[a] + k]]); } }
            nv = buv_create_vector_instr(bs, bn, vo);
            if nv >= 0 { buv_collect_dead(bs, bn); }
            buv_emit_unpacks(bs, bn, nv);
        } else if lr == LR_REUSE {
            nv = ac_vec[ac_rv[a]];
        } else if lr == LR_REUSE_SHUFFLE {
            nv = buv_create_shuffle(ac_vec[ac_rv[a]], ac_ms[a], ac_mn[a], ubb);
        } else if lr == LR_REUSE_MULTI {
            let rt = sbv_wide_ty(vals[sv_pool[bs]].ty as i32, bn);
            var di: i32[>..<] = [];
            let ds = ac_ms[a];
            let dn = ac_mn[a];
            for k in dn {
                let v = if cd_act[ds + k] >= 0 { ac_vec[cd_act[ds + k]] } else { cd_val[ds + k] };
                if is_inst(v) { di.push(v); }
            }
            let pos = buv_insert_point_after(di, ubb);
            var last = c_poison(rt);
            var lane: i64 = 0;
            for k in dn {
                var ins_v: i32 = -1;
                if cd_act[ds + k] >= 0 {
                    let vo = ac_vec[cd_act[ds + k]];
                    ins_v = sbv_create_extract(vo, c_int(T_I32, cd_idx[ds + k]), ubb, pos, "VExt");
                } else {
                    ins_v = cd_val[ds + k];
                }
                let nl = sbv_lanes(ins_v);
                if nl == 1 {
                    last = sbv_create_insert(last, ins_v, c_int(T_I32, lane), ubb, pos, "VIns");
                } else {
                    for lc in nl {
                        let ex = sbv_create_extract(ins_v, c_int(T_I32, lc), ubb, pos, "VExt");
                        last = sbv_create_insert(last, ex, c_int(T_I32, lane + lc), ubb, pos, "VIns");
                    }
                }
                lane += nl;
            }
            nv = last;
        } else {
            if ac_depth[a] == 0 { return -1; }
            nv = buv_create_pack(bs, bn, ubb);
        }
        if nv >= 0 {
            buv_change = true;
            ac_vec[a] = nv;
        }
    }
    return nv;
}
fn buv_clear_actions() {
    buv_actions.clear();
    ac_lr.clear(); ac_bs.clear(); ac_bn.clear(); ac_us.clear(); ac_un.clear(); ac_depth.clear(); ac_os.clear();
    ac_on.clear(); ac_vec.clear(); ac_rv.clear(); ac_ms.clear(); ac_mn.clear(); ac_opool.clear(); ac_mpool.clear();
    cd_act.clear(); cd_val.clear(); cd_idx.clear();
    sv_pool.clear();
}
// BottomUpVec::runOnRegion (tryVectorize)
fn buv_run_on_region(r: i32) -> bool {
    var seeds: i32[>..<] = [];
    sbr_aux(r, seeds);
    im_clear();
    sch_begin();
    buv_change = false;
    let stop_at = flag_u64("sbvec-stop-at", 0xFFFFFFFFFFFFFFFF);
    let cnt = buv_invocations;
    buv_invocations++;
    if cnt >= stop_at && stop_at != 0xFFFFFFFFFFFFFFFF { sch_end(); return false; }
    buv_dead.clear();
    hm_clear(buv_dead_set);
    sch_clear();
    im_clear();
    buv_clear_actions();
    buv_dbg_cnt = 0;
    let bs = sv_push_bundle(seeds);
    buv_vectorize_rec(bs, seeds.len, 0, 0, 0);
    buv_emit_vectors();
    buv_try_erase_dead();
    sch_end();
    return buv_change;
}

// ---------------------------------------------------------------------------------------------
// LoadStoreVec

// VecUtils::getCombinedVectorTypeFor
fn lsvx_combined_ty(l: const i32[:]) -> i32 {
    var total: i64 = 0;
    var minb: i64 = 0x7FFFFFFF;
    var mint: i32 = -1;
    for v in l {
        let et = sbv_elem_ty(sbv_expected_ty(v));
        let b = dl_size_bits(et);
        total += b * sbv_lanes(v);
        if b < minb { minb = b; mint = et; }
    }
    return ty_vector(mint, total / minb, false);
}
// LoadStoreVec::canVectorize
fn lsvx_can_vectorize(l: const i32[:]) -> bool {
    let bb = inst_parent(l[0]);
    for i in l { if inst_parent(i) != bb { return false; } }
    for k in l.len { for j in k { if l[k] == l[j] { return false; } } }
    return sch_try_schedule(l);
}
// LoadStoreVec::tryEraseDeadInstrs(Stores, Operands): a SmallPtrSet<_, 8> of pointers, walked in insertion order
fn lsvx_erase_dead(stores: const i32[:], opsv: const i32[:]) {
    var dc: i32[>..<] = [];
    fn add(p: i32) { for x in dc { if x == p { return; } } dc.push(p); }
    for s in stores {
        let p = op(s, 1);
        if is_inst(p) { add(p); }
        sbv_erase(s);
    }
    for o in opsv {
        if is_inst(o) && iop(o) == OP_LOAD {
            let p = op(o, 0);
            if is_inst(p) { add(p); }
            sbv_erase(o);
        }
    }
    // past 8 elements the set iterates in hash order, which only matters when one candidate uses another
    if dc.len > 8 {
        for p in dc {
            var u = vals[p].first_use;
            while u >= 0 {
                for q in dc { if uses[u].user == q { sbv_unported("dependent dead pointer candidates in a SmallPtrSet in hash order"); } }
                u = uses[u].next;
            }
        }
    }
    for p in dc { if vals[p].first_use < 0 { sbv_erase(p); } }
}
// the elements of a constant (LoadStoreVec's constant operands)
fn lsvx_push_elements(c: i32, out: i32[>..<]&) {
    let t = vals[c].ty as i32;
    if ty_kind(t) != TK_FVEC { out.push(c); return; }
    let k = vals[c].kind;
    if k == VK_UNDEF || k == VK_POISON { sbv_unported("storing an undef or poison vector constant"); }
    for e in ty_count(t) {
        let x = ce_extractelement(c, c_int(T_I64, e));
        if x < 0 { sbv_unported("an element of this vector constant"); }
        out.push(x);
    }
}
fn lsvx_run_on_region(r: i32) -> bool {
    var b: i32[>..<] = [];
    sbr_aux(r, b);
    if b.len < 2 { return false; }
    sch_begin();
    let ok = lsvx_run(r, b);
    sch_end();
    return ok;
}
fn lsvx_run(r: i32, b: const i32[:]) -> bool {
    if !sbv_consecutive(b) { return false; }
    if !lsvx_can_vectorize(b) { return false; }
    let cost_before = sbv_cost_sub(sbr_after[r], sbr_before[r]);
    var opsv: i32[>..<] = [];
    for i in b { opsv.push(op(i, 0)); }
    let bb = inst_parent(b[0]);
    var all_loads = true;
    for v in opsv {
        if !is_inst(v) || iop(v) != OP_LOAD || inst_parent(v) != bb || sbv_num_uses(v) >= 2 { all_loads = false; }
    }
    var all_consts = true;
    for v in opsv { if !is_constant(v) { all_consts = false; } }
    if !all_loads && !all_consts { return false; }
    sbt_save();
    var vec: i32 = -1;
    if all_loads {
        if !sbv_consecutive(opsv) { sbt_accept(false); return false; }
        if !lsvx_can_vectorize(opsv) { sbt_accept(false); return false; }
        let ty = lsvx_combined_ty(b);
        let lp = op(opsv[0], 0);
        let low = sbv_lowest(opsv);
        vec = sbv_create_load(ty, lp, 1, inst_parent(low), inst_next(low), "VecIinitL");
    } else {
        var cs: i32[>..<] = [];
        for v in opsv { lsvx_push_elements(v, cs); }
        // ConstantVector::get takes the first element's type: integer elements of other widths go through
        // ConstantDataVector's getZExtValue into that element type (they are truncated)
        let et = vals[cs[0]].ty as i32;
        for k in cs.len {
            let c = cs[k];
            if vals[c].ty as i32 == et { continue; }
            if vals[c].kind != VK_CINT || !ty_is_int(et) || ty_bits(vals[c].ty) > 64 {
                sbv_unported("a constant vector of mixed element types");
            }
            cs[k] = c_int(et, cint_lo(c) as i64);
        }
        vec =ic::c_vector_get(ty_vector(vals[cs[0]].ty as i32, cs.len, false), cs);
    }
    let sp = op(b[0], 1);
    let low = sbv_lowest(b);
    sbv_create_store(vec, sp, 1, inst_parent(low), inst_next(low));
    lsvx_erase_dead(b, opsv);
    let cost_after = sbv_cost_sub(sbr_after[r], sbr_before[r]);
    let gain = sbv_cost_sub(cost_after, cost_before);
    if gain > flag_int("sbvec-cost-threshold", 0) { sbt_revert(false); return false; }
    sbt_accept(false);
    return true;
}

// ---------------------------------------------------------------------------------------------
// PackReuse

// VecUtils::matchPack(I): the inserts from the last lane down, and the packed operands
fn pr_match_pack(i: i32, ins: i32[>..<]&, opsv: i32[>..<]&) -> bool {
    ins.clear();
    opsv.clear();
    if iop(i) != OP_INSERTELEMENT { return false; }
    let bb0 = inst_parent(i);
    let n = sbv_lanes(i);
    for k in n { opsv.push(-1); }
    var x = i;
    var lane = n - 1;
    while lane >= 0 {
        if x < 0 { return false; }
        if inst_parent(x) != bb0 { return false; }
        let lc = op(x, 2);
        if vals[lc].kind != VK_CINT || ty_bits(vals[lc].ty) > 64 || ap_sext64(ci_ap(lc)) != lane { return false; }
        ins.push(x);
        opsv[lane] = op(x, 1);
        let o = op(x, 0);
        if lane == 0 {
            if vals[o].kind != VK_POISON { return false; }
        } else {
            x = if is_inst(o) && iop(o) == OP_INSERTELEMENT { o } else { -1 };
        }
        lane--;
    }
    return true;
}
fn pr_run_on_region(r: i32) -> bool {
    if sbr_empty(r) { return false; }
    var rl: i32[>..<] = [];
    sbr_insts(r, rl);
    // PacksMap (a DenseMap: groups are processed in first-seen order; they are independent)
    var gk_bb: i32[>..<] = [];
    var gk_os: i64[>..<] = [];
    var gk_on: i64[>..<] = [];
    var gpool: i32[>..<] = [];
    var pk_g: i64[>..<] = [];
    var pk_s: i64[>..<] = [];
    var pk_n: i64[>..<] = [];
    var ipool: i32[>..<] = [];
    var ins: i32[>..<] = [];
    var opsv: i32[>..<] = [];
    for i in rl {
        if !pr_match_pack(i, ins, opsv) { continue; }
        let bb = inst_parent(ins[0]);
        var g: i64 = -1;
        for k in gk_bb.len {
            if gk_bb[k] != bb || gk_on[k] != opsv.len { continue; }
            var same = true;
            for j in opsv.len { if gpool[gk_os[k] + j] != opsv[j] { same = false; } }
            if same { g = k; break; }
        }
        if g < 0 {
            g = gk_bb.len;
            gk_bb.push(bb); gk_os.push(gpool.len); gk_on.push(opsv.len);
            for v in opsv { gpool.push(v); }
        }
        pk_g.push(g); pk_s.push(ipool.len); pk_n.push(ins.len);
        for x in ins { ipool.push(x); }
    }
    var change = false;
    if gk_bb.len > 1 {
        var multi: i64 = 0;
        for g in gk_bb.len { var c: i64 = 0; for p in pk_g { if p == g { c++; } } if c > 1 { multi++; } }
        if multi > 1 { sbv_unported("pack-reuse with several reusable pack groups (DenseMap order)"); }
    }
    for g in gk_bb.len {
        var ps: i64[>..<] = [];
        for p in pk_g.len { if pk_g[p] == g { ps.push(p); } }
        if ps.len <= 1 { continue; }
        // sort by the first instruction's position
        var a: i64 = 1;
        while a < ps.len {
            let x = ps[a];
            var j = a - 1;
            while j >= 0 && sbv_before(ipool[pk_s[x]], ipool[pk_s[ps[j]]]) { ps[j + 1] = ps[j]; j--; }
            ps[j + 1] = x;
            a++;
        }
        let top = ipool[pk_s[ps[0]]];
        for k in 1..ps.len {
            let p = ps[k];
            sbv_rauw(ipool[pk_s[p]], top);
            for j in pk_n[p] { sbv_erase(ipool[pk_s[p] + j]); }
        }
        change = true;
    }
    return change;
}

// ---------------------------------------------------------------------------------------------
// RegionPassManager::runOnRegion

fn sp_run_region_passes(f: i64, r: i32) -> bool {
    var change = false;
    for j in spf_rn[f] {
        let k = spr_k[spf_rs[f] + j];
        var c = false;
        if k == SRP_NULL {
        } else if k == SRP_PRINT_COUNT {
            var l: i32[>..<] = [];
            sbr_insts(r, l);
            var o: u8[>..] = [];
            o.append("InstructionCount: ");
            format(o, l.len);
            o.push('\n');
            write_stdout(o);
        } else if k == SRP_PRINT_REGION {
            write_stdout("Region dump only available in DEBUG build!");
        } else if k == SRP_TR_SAVE {
            sbt_save();
        } else if k == SRP_TR_ACCEPT {
            c = !sbt_empty();
            sbt_accept(false);
        } else if k == SRP_TR_REVERT {
            c = !sbt_empty();
            sbt_revert(false);
        } else if k == SRP_TR_AOR {
            if !sbr_score[r] { sbv_unported("tr-accept-or-revert on a region without a score"); }
            let d = sbv_cost_sub(sbr_after[r], sbr_before[r]);
            let thr = flag_int("sbvec-cost-threshold", 0);
            if d < TTI_INVALID && d < -thr {
                c = !sbt_empty();
                sbt_accept(false);
            } else {
                sbt_revert(false);
            }
        } else if k == SRP_BOTTOM_UP {
            c = buv_run_on_region(r);
        } else if k == SRP_LSV {
            c = lsvx_run_on_region(r);
        } else if k == SRP_PACK_REUSE {
            c = pr_run_on_region(r);
        }
        if c { change = true; }
    }
    return change;
}

// ---------------------------------------------------------------------------------------------
// Function passes

// SeedCollection::runOnFunction
fn sp_seed_collection(f: i64, fv: i32) -> bool {
    var change = false;
    let cs = flag_given("sbvec-collect-seeds");
    let seeds_opt = if cs { flag_str("sbvec-collect-seeds") } else { "stores" };
    let collect_stores = find(seeds_opt, "stores") >= 0;
    let collect_loads = find(seeds_opt, "loads") >= 0;
    let over = flag_int("sbvec-vec-reg-bits", 0);
    let non_pow2 = flag_bool("sbvec-allow-non-pow2", false);
    ssb_cap = flag_int("sbvec-seed-bundle-size-limit", 32);
    let groups = flag_int("sbvec-seed-groups-limit", 256);
    var bb = func_first_block(fv);
    while bb >= 0 {
        ssc_collect(bb, collect_stores, collect_loads, spf_diff[f], groups);
        // both ranges' begin() are taken before either is walked
        let sk0, sb0 = ssc_begin(true);
        let lk0, lb0 = ssc_begin(false);
        for range in 2 {
            let store = range == 0;
            var k = if store { sk0 } else { lk0 };
            var b = if store { sb0 } else { lb0 };
            while k >= 0 {
                let fu = ssb_first_unused(b);
                if fu >= ssb_n[b] { sbv_unported("a fully used seed bundle at the start of the load seeds"); }
                let elm_bits = dl_size_bits(sbv_elem_ty(sbv_expected_ty(ssb_seed(b, fu))));
                let vreg = if over != 0 { over } else { lsv_ldst_vec_reg_bits() };
                var slice = vreg / elm_bits;
                let ub = ssb_unused_bits[b] / elm_bits;
                if ub < slice { slice = ub; }
                while slice >= 2 {
                    if ssb_all_used(b) { break; }
                    let oe = ssb_n[b];
                    var off = ssb_first_unused(b);
                    while off + 1 < oe {
                        if ssb_is_used(b, off) { off++; continue; }
                        if ssb_all_used(b) { break; }
                        let n = ssb_get_slice(b, off, slice * elm_bits, !non_pow2);
                        if n == 0 { off++; continue; }
                        var sl: i32[>..<] = [];
                        for x in n { sl.push(ssb_seed(b, off + x)); }
                        let r = sbr_new(true);
                        sbr_set_aux(r, sl);
                        if sp_run_region_passes(f, r) { change = true; }
                        sbr_clear_aux(r);
                        sbr_destroy(r);
                        off++;
                    }
                    let fl = sbv_floor_pow2(slice);
                    slice = if fl == slice { fl / 2 } else { fl };
                }
                let k2, b2 = ssc_next(store, k, b);
                k = k2;
                b = b2;
            }
        }
        sbv_sc_live = false;
        bb = block_next(bb);
    }
    return change;
}
// TTI.getLoadStoreVecRegBitWidth(AS)
fn lsv_ldst_vec_reg_bits() -> i64 { if tti_kind == TTI_X86 { x86_load_store_vec_reg_bit_width() } else { 128 } }
// RegionsFromBBs::runOnFunction
fn sp_regions_from_bbs(f: i64, fv: i32) -> bool {
    var rs: i32[>..<] = [];
    var bb = func_first_block(fv);
    while bb >= 0 {
        let r = sbr_new(true);
        rs.push(r);
        var x = block_first(bb);
        while x >= 0 { sbr_add(r, x); x = inst_next(x); }
        bb = block_next(bb);
    }
    for r in rs { sp_run_region_passes(f, r); }
    for r in rs { sbr_destroy(r); }
    return false;
}
// RegionsFromMetadata::runOnFunction (Region::createRegionsFromMD with RegionWithScore)
fn sp_regions_from_md(f: i64, fv: i32) -> bool {
    var rs: i32[>..<] = [];
    var mdn: i32[>..<] = [];
    let kv = sbr_kind();
    let ka = sbr_aux_kind();
    var bb = func_first_block(fv);
    while bb >= 0 {
        var x = block_first(bb);
        while x >= 0 {
            var r: i32 = -1;
            let m = inst_get_md(x, kv);
            if m >= 0 {
                for k in mdn.len { if mdn[k] == m { r = rs[k]; } }
                if r < 0 { r = sbr_new(true); rs.push(r); mdn.push(m); }
                sbr_add_raw(r, x);
            }
            let am = inst_get_md(x, ka);
            if am >= 0 {
                let cm = md_op(am, 0);
                let cv = mds[cm].extra;
                if r < 0 {
                    var o: u8[>..] = [];
                    o.append("No region specified for Aux: '");
                    let mark = errbuf.len;
                    errs_inst(x, fv);
                    o.append(errbuf[mark..]);
                    errbuf.resize(mark, 0);
                    o.append("'\nLLVM ERROR: No region specified for Aux!\n");
                    write_stderr(o);
                    exit(1);
                }
                sbr_set_aux_at(r, ap_sext64(ci_ap(cv)), x);
            }
            x = inst_next(x);
        }
        bb = block_next(bb);
    }
    var change = false;
    for r in rs { if sp_run_region_passes(f, r) { change = true; } }
    for r in rs { sbr_destroy(r); }
    return change;
}

// ---------------------------------------------------------------------------------------------
// SandboxVectorizerPass::run / runImpl

fn sbv_run(fv: i32) -> bool {
    sp_build();
    let m = globs[glob_of(fv)].module;
    tti_init_function(fv, m);
    aa_begin(fv);
    scev_get(fv);
    if flag_bool("sbvec-print-pass-pipeline", false) { sp_print_pipeline(); return false; }
    if flag_given("sbvec-allow-files") && flag_str("sbvec-allow-files") != ".*" {
        let sf = modules[m].source_filename;
        let path = if sf >= 0 { sbytes(sf) } else { "" };
        if !sp_allow_file(path) { return false; }
    }
    if tv_number_of_registers(tv_register_class_for_type(true, -1)) == 0 { return false; }
    if func_has_fn_attr(fv, AK_NoImplicitFloat) { return false; }
    var change = false;
    for f in spf_k.len {
        let k = spf_k[f];
        let c = if k == SFP_SEED { sp_seed_collection(f, fv) } else if k == SFP_BBS { sp_regions_from_bbs(f, fv) } else { sp_regions_from_md(f, fv) };
        if c { change = true; }
    }
    return change;
}
