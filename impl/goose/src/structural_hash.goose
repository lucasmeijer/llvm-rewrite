// StructuralHash: port of llvm/lib/IR/StructuralHash.cpp (StructuralHashImpl: hashType, hashAPInt / hashAPFloat,
// hashGlobalVariable / hashGlobalValue, hashConstant, hashValue / hashOperand, hashInstruction, update of functions,
// global variables and modules; StructuralHash(F | M, Detailed), StructuralHashWithDifferences) and
// llvm/lib/Analysis/StructuralHash.cpp (StructuralHashPrinterPass), with llvm/include/llvm/ADT/StableHashing.h's
// get_stable_name / stable_hash_name. xxh3_64bits and stable_hash_combine are mergefunc.goose's.
// IndexOperandHashMap is a DenseMap<std::pair<unsigned, unsigned>, stable_hash> printed in bucket order: shp_*
// reproduces its layout (linear probing from combineHashValue(a * 37, b * 37), 64 buckets first, doubling when
// 4 * (entries + 1) >= 3 * buckets, rehashed in old bucket order).
import std;
import ir;
import irutil;
import calls;
import flags;
import mergefunc;
import ir2vec;
import constfold;

// ValueToId: value id / metadata id (MetadataAsValue is uniqued per Metadata) -> insertion index + 1
var sh_vid: i32[>..];
var sh_mid: i32[>..];
var sh_count: i32 = 0;
var sh_touched_v: i32[>..<];
var sh_touched_m: i32[>..<];
// InlineAsm is uniqued per (function type, asm string, constraints, flags): its ids by key
var sh_asm_key: u64[>..<];
var sh_asm_fty: i32[>..<];
var sh_asm_id: i32[>..<];
var sh_cur_fty: i32 = -1;   // the function type of the call whose operand is being hashed
fn sh_reset_ids() {
    sh_asm_key.clear(); sh_asm_fty.clear(); sh_asm_id.clear();
    for v in sh_touched_v { sh_vid[v] = 0; }
    for m in sh_touched_m { sh_mid[m] = 0; }
    sh_touched_v.clear();
    sh_touched_m.clear();
    sh_count = 0;
}
fn sh_value_id(v: i32) -> i64 {
    if vals[v].kind == VK_INLINEASM {
        let a = asms[vals[v].sub];
        let key = ((a.asm_ as u64) << 32) | ((a.cons as u64) << 4) | ((a.side as u64) << 3) | ((a.align as u64) << 2) | ((a.dialect as u64) << 1) | (a.unwind as u64);
        for k in sh_asm_key.len { if sh_asm_key[k] == key && sh_asm_fty[k] == sh_cur_fty { return sh_asm_id[k] as i64; } }
        sh_asm_key.push(key); sh_asm_fty.push(sh_cur_fty); sh_asm_id.push(sh_count);
        sh_count++;
        return (sh_count - 1) as i64;
    }
    if vals[v].kind == VK_MDVAL {
        let m = vals[v].sub;
        while sh_mid.len <= (m as i64) { sh_mid.push(0); }
        if sh_mid[m] == 0 { sh_count++; sh_mid[m] = sh_count; sh_touched_m.push(m); }
        return (sh_mid[m] - 1) as i64;
    }
    while sh_vid.len <= (v as i64) { sh_vid.push(0); }
    if sh_vid[v] == 0 { sh_count++; sh_vid[v] = sh_count; sh_touched_v.push(v); }
    return (sh_vid[v] - 1) as i64;
}

fn sh_combine1(a: u64) -> u64 { let h: u64[1] = [a]; return stable_hash_combine(h[..]); }
fn sh_combine2(a: u64, b: u64) -> u64 { let h: u64[2] = [a, b]; return stable_hash_combine(h[..]); }

// Type::getTypeID()
fn sh_type_id(t: i32) -> u64 {
    let k = ty_kind(t);
    if k == TK_HALF { return 0; } if k == TK_BFLOAT { return 1; } if k == TK_FLOAT { return 2; } if k == TK_DOUBLE { return 3; }
    if k == TK_X86_FP80 { return 4; } if k == TK_FP128 { return 5; } if k == TK_PPC_FP128 { return 6; } if k == TK_VOID { return 7; }
    if k == TK_LABEL { return 8; } if k == TK_METADATA { return 9; } if k == TK_X86_AMX { return 10; } if k == TK_TOKEN { return 11; }
    if k == TK_INT { return 12; } if k == TK_BYTE { return 13; } if k == TK_FUNC { return 14; } if k == TK_PTR { return 15; }
    if k == TK_STRUCT { return 16; } if k == TK_ARRAY { return 17; } if k == TK_FVEC { return 18; } if k == TK_SVEC { return 19; }
    return 21;   // TargetExtTyID
}
// hashType
fn sh_hash_type(t: i32) -> u64 {
    if ty_kind(t) == TK_INT { return sh_combine2(sh_type_id(t), ty_bits(t) as u64); }
    return sh_combine1(sh_type_id(t));
}

// get_stable_name / stable_hash_name
fn sh_rsplit_first(s: const u8[:], sep: const u8[:]) -> const u8[:], const u8[:], bool {
    var k = s.len - sep.len;
    while k >= 0 { if s[k..k + sep.len] == sep { return s[..k], s[k + sep.len..], true; } k--; }
    return s, "", false;
}
fn sh_stable_name(s: const u8[:]) -> const u8[:] {
    let p0, s0, f0 = sh_rsplit_first(s, ".content.");
    if s0.len > 0 { return s0; }
    let p1, s1, f1 = sh_rsplit_first(s, ".llvm.");
    let p2, s2, f2 = sh_rsplit_first(p1, ".__uniq.");
    return p2;
}
fn sh_hash_name(s: const u8[:]) -> u64 { xxh3_64bits(sh_stable_name(s)) }

// hashAPInt of a ConstantInt: the bit width, then the raw words
fn sh_hash_cint(v: i32) -> u64 {
    let bw = ty_bits(ty_scalar(vals[v].ty));
    var hs: u64[>..<] = [];
    hs.push(bw as u64);
    let c = csts[vals[v].sub];
    let nw = (bw + 63) / 64;
    if c.ext >= 0 { for k in nw { hs.push(words[c.ext + k]); } }
    else { hs.push(c.lo); if nw > 1 { hs.push(c.hi); } }
    return stable_hash_combine(hs[..]);
}
// hashAPFloat: hashAPInt(F.bitcastToAPInt())
fn sh_hash_cfp(v: i32) -> u64 {
    let t = ty_scalar(vals[v].ty);
    let k = ty_kind(t);
    let c = csts[vals[v].sub];
    var hs: u64[>..<] = [];
    if k == TK_X86_FP80 {
        // bitcastToAPInt re-encodes unnormals and pseudo-denormals (utility-and-analysis-misc.md)
        // (initFromF80LongDoubleAPInt / convertF80LongDoubleAPFloatToAPInt): an unnormal is a NaN and leaves with
        // exponent 0x7fff, a pseudo-denormal is a normal and leaves with exponent 1
        var hi = c.hi & 0xFFFF;
        let e = hi & 0x7FFF;
        let int_bit = (c.lo >> 63) != 0;
        if e != 0 && e != 0x7FFF && !int_bit { hi = (hi & 0x8000) | 0x7FFF; }
        else if e == 0 && int_bit { hi = (hi & 0x8000) | 1; }
        hs.push(80); hs.push(c.lo); hs.push(hi);
    } else if k == TK_FP128 || k == TK_PPC_FP128 {
        hs.push(128); hs.push(c.lo); hs.push(c.hi);
    } else {
        let bw: u64 = if k == TK_HALF || k == TK_BFLOAT { 16 } else if k == TK_FLOAT { 32 } else { 64 };
        hs.push(bw); hs.push(c.lo);
    }
    return stable_hash_combine(hs[..]);
}

// GlobalValue::hasName / getName
fn sh_hash_global_value(g: i32) -> u64 { let n = val_name(g); if n.len == 0 { 0 } else { sh_hash_name(n) } }
// ConstantDataSequential::isString and getAsString
fn sh_cds_is_string(c: i32) -> bool {
    if vals[c].kind != VK_CDARRAY { return false; }
    let et = types[vals[c].ty].a;
    return ty_kind(et) == TK_INT && ty_bits(et) == 8;
}
fn sh_cds_string(c: i32, out: u8[>..]&) { out.clear(); for i in nops(c) { out.push(cint_lo(op(c, i)) as! u8); } }
// hashGlobalVariable
recursive fn sh_hash_global_variable(g: i32) -> u64 {
    let gi = glob_of(g);
    if globs[gi].is_decl != 0 || nops(g) == 0 { return sh_hash_global_value(g); }
    let init = op(g, 0);
    let nm = val_name(g);
    if nm.len >= 4 && nm[..4] == ".str" && sh_cds_is_string(init) { return sh_hash_cds_string(init); }
    if globs[gi].section >= 0 {
        let sn = sbytes(globs[gi].section);
        let names: const u8[:][5] = ["__cfstring", "__cstring", "__objc_classrefs", "__objc_methname", "__objc_selrefs"];
        for x in names { if find(sn, x) >= 0 { return sh_hash_constant(init); } }
    }
    return sh_hash_global_value(g);
}
// Constant::isNullValue
fn sh_is_null(c: i32) -> bool {
    let k = vals[c].kind;
    if k == VK_CINT { return cint_is_zero(c); }
    if k == VK_CFP {
        let x = csts[vals[c].sub];
        return x.lo == 0 && x.hi == 0;
    }
    return k == VK_AGGZERO || k == VK_CNULL || k == VK_CTOKENNONE || k == VK_CTARGETNONE;
}
// ConstantDataSequential::isElementTypeCompatible with every element a ConstantInt / ConstantFP / ConstantByte
fn sh_is_cds_like(c: i32) -> bool {
    let et = types[vals[c].ty].a;
    let k = ty_kind(et);
    let ok = k == TK_HALF || k == TK_BFLOAT || k == TK_FLOAT || k == TK_DOUBLE ||
        ((k == TK_INT || k == TK_BYTE) && (ty_bits(et) == 8 || ty_bits(et) == 16 || ty_bits(et) == 32 || ty_bits(et) == 64));
    if !ok || nops(c) == 0 { return false; }
    for i in nops(c) { let e = op(c, i); if vals[e].kind != VK_CINT && vals[e].kind != VK_CFP { return false; } }
    return true;
}
// hashConstant (the Hashes vector is a run on sh_stk: no growable local may live across the recursion)
var sh_stk: u64[>..<];
fn sh_stk_combine(mark: i64) -> u64 {
    let h = stable_hash_combine(sh_stk[mark..]);
    sh_stk.resize(mark);
    return h;
}
recursive fn sh_hash_constant(c: i32) -> u64 {
    let mark = sh_stk.len;
    sh_stk.push(sh_hash_type(vals[c].ty));
    let k = vals[c].kind;
    if sh_is_null(c) { sh_stk.push('N' as u64); return sh_stk_combine(mark); }
    // an FP splat is a vector-typed ConstantFP in LLVM 23 (c_is_vector_cfp), scalable ones too (here the
    // shufflevector (insertelement) constant expression of c_splat)
    var fp_splat = (k == VK_CVECTOR || k == VK_CDVECTOR) && c_is_vector_cfp(c);
    // a byte splat is a vector-typed ConstantByte (ConstantVector::getSplat): only the type
    if k == VK_CEXPR && ty_kind(vals[c].ty) == TK_SVEC && ty_kind(ty_scalar(vals[c].ty)) == TK_BYTE {
        let sv = c_splat_value(c);
        if sv >= 0 && vals[sv].kind == VK_CINT { return sh_stk_combine(mark); }
    }
    if k == VK_CEXPR && ty_kind(vals[c].ty) == TK_SVEC && ty_is_fp(ty_scalar(vals[c].ty)) {
        let sv = c_splat_value(c);
        fp_splat = sv >= 0 && vals[sv].kind == VK_CFP;
    }
    if fp_splat {
        let e = c_splat_value(c);
        let x = csts[vals[e].sub];
        if x.lo == 0 && x.hi == 0 { sh_stk.push('N' as u64); return sh_stk_combine(mark); }
        sh_stk.push(sh_hash_cfp(e));
        return sh_stk_combine(mark);
    }
    if k == VK_GVAR { let h = sh_hash_global_variable(c); sh_stk.push(h); return sh_stk_combine(mark); }
    if k == VK_FUNC || k == VK_ALIAS || k == VK_IFUNC { sh_stk.push(sh_hash_global_value(c)); return sh_stk_combine(mark); }
    if sh_cds_is_string(c) {
        let h = sh_hash_cds_string(c);
        sh_stk.push(h);
        return sh_stk_combine(mark);
    }
    if k == VK_CINT {
        // a ConstantByte (bN) is its own value kind: only the type
        if ty_kind(ty_scalar(vals[c].ty)) == TK_BYTE { return sh_stk_combine(mark); }
        sh_stk.push(sh_hash_cint(c));
        return sh_stk_combine(mark);
    }
    if k == VK_CFP { sh_stk.push(sh_hash_cfp(c)); return sh_stk_combine(mark); }
    // an array / vector of plain ConstantInt / ConstantFP / ConstantByte elements of a ConstantDataSequential element
    // type is a ConstantDataSequential in LLVM (ConstantArray::get / ConstantVector::get; byte elements too)
    if (k == VK_CARRAY || k == VK_CVECTOR) && sh_is_cds_like(c) { return sh_stk_combine(mark); }
    if k == VK_CARRAY || k == VK_CSTRUCT || k == VK_CVECTOR || k == VK_CEXPR {
        for i in nops(c) { let h = sh_hash_constant(op(c, i)); sh_stk.push(h); }
        return sh_stk_combine(mark);
    }
    if k == VK_BLOCKADDR || k == VK_DSOLOCAL { sh_stk.push(sh_hash_global_value(op(c, 0))); return sh_stk_combine(mark); }
    return sh_stk_combine(mark);
}
fn sh_hash_cds_string(c: i32) -> u64 {
    var b: u8[>..] = [];
    sh_cds_string(c, b);
    return sh_hash_name(b[..]);
}
// hashValue
fn sh_hash_value(v: i32) -> u64 {
    if is_constant(v) { return sh_hash_constant(v); }
    var hs: u64[>..<] = [];
    if vals[v].kind == VK_ARG { hs.push(args_no[vals[v].sub] as u64); }
    hs.push(sh_value_id(v) as u64);
    return stable_hash_combine(hs[..]);
}
fn sh_hash_operand(v: i32) -> u64 { sh_combine2(sh_hash_type(vals[v].ty), sh_hash_value(v)) }

// IndexOperandHashMap (DenseMap<std::pair<unsigned, unsigned>, stable_hash>)
var shp_used: bool[>..<];
var shp_a: u32[>..<];
var shp_b: u32[>..<];
var shp_h: u64[>..<];
var shp_n: i64 = 0;
var sh_ignore_calls: bool = false;   // the call-target-ignored IgnoreOp
var sh_inst_count: u32 = 0;          // IndexInstruction->size()
fn shp_hash(a: u32, b: u32) -> u64 {
    let x = (((a as u64) * 37) & 0xFFFFFFFF) << 32 | (((b as u64) * 37) & 0xFFFFFFFF);
    var y = x * 0xbf58476d1ce4e5b9;
    y = y ^ (y >> 31);
    return y & 0xFFFFFFFF;
}
fn shp_place(a: u32, b: u32, h: u64) {
    let mask = (shp_used.len - 1) as u64;
    var k = (shp_hash(a, b) & mask) as i64;
    while shp_used[k] { k = (((k + 1) as u64) & mask) as i64; }
    shp_used[k] = true; shp_a[k] = a; shp_b[k] = b; shp_h[k] = h;
}
fn shp_insert(a: u32, b: u32, h: u64) {
    if (shp_n + 1) * 4 >= (shp_used.len as i64) * 3 {
        let nb = if shp_used.len == 0 { 64 } else { shp_used.len * 2 };
        var oa: u32[>..<] = []; var ob: u32[>..<] = []; var oh: u64[>..<] = [];
        for k in shp_used.len { if shp_used[k] { oa.push(shp_a[k]); ob.push(shp_b[k]); oh.push(shp_h[k]); } }
        shp_used.clear(); shp_a.clear(); shp_b.clear(); shp_h.clear();
        for k in nb { shp_used.push(false); shp_a.push(0); shp_b.push(0); shp_h.push(0); }
        for k in oa.len { shp_place(oa[k], ob[k], oh[k]); }
    }
    shp_place(a, b, h);
    shp_n++;
}

// hashInstruction
fn sh_hash_instruction(i: i32, detailed: bool) -> u64 {
    var hs: u64[>..<] = [];
    hs.push(iop(i) as u64);
    if !detailed { return stable_hash_combine(hs[..]); }
    hs.push(sh_hash_type(vals[i].ty));
    if iop(i) == OP_ICMP || iop(i) == OP_FCMP { hs.push(insts[inst_of(i)].pred as u64); }
    let idx = sh_inst_count;
    sh_inst_count++;
    var ops: i32[>..<] = [];
    iv_operands(i, ops);
    sh_cur_fty = if is_callbase(i) { insts[inst_of(i)].ty2 } else { -1 };
    for k in ops.len {
        let o = ops[k];
        let h = sh_hash_operand(o);
        if sh_ignore_calls && iop(i) == OP_CALL && is_constant(o) { shp_insert(idx, k as u32, h); }
        else { hs.push(h); }
    }
    return stable_hash_combine(hs[..]);
}

var sh_seen: i32[>..];
var sh_stamp_v: i32 = 0;
// update(const Function &): the new running hash
fn sh_update_function(hash: u64, f: i32, detailed: bool) -> u64 {
    if func_is_decl(f) { return hash; }
    var hs: u64[>..<] = [];
    hs.push(hash);
    hs.push(0x62642d6b6b2d6b72);
    hs.push(if ty_fn_vararg(func_type(f)) { 1 } else { 0 });
    hs.push(func_nargs(f) as u64);
    sh_stamp_v++;
    var stack: i32[>..<] = [];
    let e = func_entry(f);
    fn visit(b: i32) -> bool {
        while sh_seen.len <= (b as i64) { sh_seen.push(0); }
        if sh_seen[b] == sh_stamp_v { return false; }
        sh_seen[b] = sh_stamp_v;
        return true;
    }
    stack.push(e);
    visit(e);
    while stack.len > 0 {
        let bb = stack.pop();
        hs.push(45798);
        var i = block_first(bb);
        while i >= 0 { hs.push(sh_hash_instruction(i, detailed)); i = inst_next(i); }
        let t = block_terminator(bb);
        if t >= 0 { for k in term_nsucc(t) { let s = term_succ(t, k); if visit(s) { stack.push(s); } } }
    }
    return stable_hash_combine(hs[..]);
}

// StructuralHash(M, Detailed)
fn sh_module_hash(m: i32, detailed: bool) -> u64 {
    sh_reset_ids();
    sh_ignore_calls = false;
    sh_inst_count = 0;
    var h: u64 = 4;
    var g = modules[m].first_gvar;
    while g >= 0 {
        let gi = glob_of(g);
        let nm = val_name(g);
        if globs[gi].is_decl == 0 && nops(g) > 0 && !(nm.len >= 5 && nm[..5] == "llvm.") {
            let hs: u64[3] = [h, 23456, sh_type_id(globs[gi].vty)];
            h = stable_hash_combine(hs[..]);
        }
        g = globs[gi].next;
    }
    var f = modules[m].first_func;
    while f >= 0 { h = sh_update_function(h, f, detailed); f = globs[glob_of(f)].next; }
    return h;
}

fn sh_hex16(x: u64) -> u8[] {
    var b: u8[>..] = [];
    var k: i64 = 60;
    while k >= 0 { b.push("0123456789abcdef"[((x >> (k as u64)) & 15) as i64]); k -= 4; }
    return str(b[..]);
}

// StructuralHashPrinterPass::run; opt: 0 None, 1 Detailed, 2 CallTargetIgnored
fn structural_hash_print(m: i32, opt: i32) {
    let mh = sh_module_hash(m, opt != 0);
    errs(str("Module Hash: ", sh_hex16(mh), "\n"));
    var f = modules[m].first_func;
    while f >= 0 {
        if !func_is_decl(f) {
            sh_reset_ids();
            sh_inst_count = 0;
            if opt == 2 {
                sh_ignore_calls = true;
                shp_used.clear(); shp_a.clear(); shp_b.clear(); shp_h.clear();
                shp_n = 0;
                let h = sh_update_function(4, f, true);
                sh_ignore_calls = false;
                errs(str("Function ", val_name(f), " Hash: ", sh_hex16(h), "\n"));
                for k in shp_used.len {
                    if !shp_used[k] { continue; }
                    errs(str("\tIgnored Operand Hash: ", sh_hex16(shp_h[k]), " at (", shp_a[k], ",", shp_b[k], ")\n"));
                }
            } else {
                let h = sh_update_function(4, f, opt == 1);
                errs(str("Function ", val_name(f), " Hash: ", sh_hex16(h), "\n"));
            }
        }
        f = globs[glob_of(f)].next;
    }
}
