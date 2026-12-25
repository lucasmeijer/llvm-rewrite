// IR2Vec: port of llvm/lib/Analysis/IR2Vec.cpp and llvm/include/llvm/Analysis/IR2Vec.h (Embedding arithmetic and
// print, Vocabulary's layout / keys / getOperandKind / getPredicateLocalIndex, readVocabularyFromFile,
// VocabStorage::parseVocabSection, buildVocabStorage, Vocabulary::fromFile, IR2VecVocabAnalysis::run, the Symbolic
// and FlowAware embedders, IR2VecPrinterPass, IR2VecVocabPrinterPass). The vocabulary JSON is read like llvm::json
// (lib/Support/JSON.cpp Parser: numbers through strtoll / strtoull / strtod, objects keyed by string); a section is a
// std::map, so its keys are sorted and a repeated key keeps the last value.
//
// Data: the vocabulary is one flat f64 array (slot * dim + k) in Vocabulary's slot order (opcodes, canonical
// types, operand kinds, predicates); an embedding is a run of `dim` f64s.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import apfloat;
import fpu;
import binary;
import ic;

let IV_MAX_OPCODES = 69;
let IV_TYPE_NAMES: const u8[:][13] = ["FloatTy", "VoidTy", "LabelTy", "MetadataTy", "VectorTy", "TokenTy", "IntegerTy",
    "ByteTy", "FunctionTy", "PointerTy", "StructTy", "ArrayTy", "UnknownTy"];
let IV_OPERAND_NAMES: const u8[:][4] = ["Function", "Pointer", "Constant", "Variable"];
// Instruction.def's opcode names, opcode 1..69 (the goose OP_* numbering is LLVM's)
let IV_OPCODE_NAMES: const u8[:][69] = [
    "Ret", "UncondBr", "CondBr", "Switch", "IndirectBr", "Invoke", "Resume", "Unreachable", "CleanupRet", "CatchRet",
    "CatchSwitch", "CallBr", "FNeg", "Add", "FAdd", "Sub", "FSub", "Mul", "FMul", "UDiv", "SDiv", "FDiv", "URem", "SRem",
    "FRem", "Shl", "LShr", "AShr", "And", "Or", "Xor", "Alloca", "Load", "Store", "GetElementPtr", "Fence",
    "AtomicCmpXchg", "AtomicRMW", "Trunc", "ZExt", "SExt", "FPToUI", "FPToSI", "UIToFP", "SIToFP", "FPTrunc", "FPExt",
    "PtrToInt", "PtrToAddr", "IntToPtr", "BitCast", "AddrSpaceCast", "CleanupPad", "CatchPad", "ICmp", "FCmp", "PHI",
    "Call", "Select", "UserOp1", "UserOp2", "VAArg", "ExtractElement", "InsertElement", "ShuffleVector", "ExtractValue",
    "InsertValue", "LandingPad", "Freeze"];
// getVocabKeyForPredicate in the dense predicate order (FCMP_FALSE..FCMP_TRUE, ICMP_EQ..ICMP_SLE)
let IV_PRED_NAMES: const u8[:][26] = ["FCMP_false", "FCMP_oeq", "FCMP_ogt", "FCMP_oge", "FCMP_olt", "FCMP_ole",
    "FCMP_one", "FCMP_ord", "FCMP_uno", "FCMP_ueq", "FCMP_ugt", "FCMP_uge", "FCMP_ult", "FCMP_ule", "FCMP_une",
    "FCMP_true", "ICMP_eq", "ICMP_ne", "ICMP_ugt", "ICMP_uge", "ICMP_ult", "ICMP_ule", "ICMP_sgt", "ICMP_sge",
    "ICMP_slt", "ICMP_sle"];
let IV_TYPE_BASE = 69;
let IV_OPERAND_BASE = 82;
let IV_PRED_BASE = 86;
let IV_NUM_ENTRIES = 112;

var iv_loaded: bool = false;
var iv_dim: i64 = 0;
var iv_vocab: f64[>..<];

fn iv_f64(bits: u64) -> f64 {
    var b: u8[8] = [0, 0, 0, 0, 0, 0, 0, 0];
    for k in 8 { b[k] = ((bits >> ((k * 8) as u64)) & 0xFF) as u8; }
    let d, ok = binary::read_f64le(b[..], 0);
    return d;
}

// ---------------------------------------------------------------------------------------------
// JSON (llvm::json::parse): values in a flat table

let JV_NULL = 0;
let JV_BOOL = 1;
let JV_NUM = 2;
let JV_STR = 3;
let JV_ARR = 4;
let JV_OBJ = 5;
struct JVal { kind: u8, num: f64, s: i32, first: i32, next: i32, key: i32 }   // s / key: string ids; children linked
var jv: JVal[>..<];
var jv_text: u8[>..];
var jv_pos: i64 = 0;
var jv_err: u8[>..];

fn iv_vocab_error(msg: const u8[:]) {
    write_stderr(str("LLVM ERROR: error reading vocabulary: ", msg, "\n"));
    exit(1);
}
fn jv_fail(msg: const u8[:]) -> i32 { if jv_err.len == 0 { jv_err.append(msg); } return -1; }
fn jv_ws() { while jv_pos < jv_text.len && (jv_text[jv_pos] == ' ' || jv_text[jv_pos] == '\t' || jv_text[jv_pos] == '\n' || jv_text[jv_pos] == '\r') { jv_pos++; } }
fn jv_new(kind: i64) -> i32 {
    let id = jv.len as i32;
    jv.push(JVal { kind: kind as u8, num: 0.0, s: -1, first: -1, next: -1, key: -1 });
    return id;
}
fn jv_lit(w: const u8[:]) -> bool {
    if jv_pos + w.len > jv_text.len { return false; }
    return jv_text[jv_pos..jv_pos + w.len] == w;
}
// Parser::parseString (escapes other than \uXXXX)
fn jv_parse_string() -> i32 {
    jv_pos++;
    var b: u8[>..] = [];
    loop {
        if jv_pos >= jv_text.len { return jv_fail("Unterminated string"); }
        let c = jv_text[jv_pos];
        jv_pos++;
        if c == '"' { break; }
        if c == '\\' {
            if jv_pos >= jv_text.len { return jv_fail("Unterminated string"); }
            let e = jv_text[jv_pos];
            jv_pos++;
            if e == '"' { b.push('"'); } else if e == '\\' { b.push('\\'); } else if e == '/' { b.push('/'); }
            else if e == 'b' { b.push(8); } else if e == 'f' { b.push(12); } else if e == 'n' { b.push('\n'); }
            else if e == 'r' { b.push('\r'); } else if e == 't' { b.push('\t'); }
            else if e == 'u' { fatal("print<ir2vec>: \\u escapes in the vocabulary JSON are not ported yet"); }
            else { return jv_fail("Invalid escape sequence"); }
            continue;
        }
        b.push(c);
    }
    let v = jv_new(JV_STR);
    jv[v].s = intern(b[..]);
    return v;
}
// Parser::parseNumber: strtoll, then strtoull, then strtod over the number characters
fn jv_parse_number() -> i32 {
    let st = jv_pos;
    jv_pos++;
    while jv_pos < jv_text.len {
        let d = jv_text[jv_pos];
        if (d >= '0' && d <= '9') || d == '-' || d == '+' || d == '.' || d == 'e' || d == 'E' { jv_pos++; } else { break; }
    }
    let t = jv_text[st..jv_pos];
    // strtod's syntax: [-+]digits[.digits][e[-+]digits] covering the whole text (an integer too: the double of the
    // int64 / uint64 is the correctly rounded decimal value as well)
    var k: i64 = 0;
    if k < t.len && (t[k] == '-' || t[k] == '+') { k++; }
    let d0 = k;
    while k < t.len && t[k] >= '0' && t[k] <= '9' { k++; }
    var nd = k - d0;
    if k < t.len && t[k] == '.' {
        k++;
        let f0 = k;
        while k < t.len && t[k] >= '0' && t[k] <= '9' { k++; }
        nd += k - f0;
    }
    if nd == 0 { return jv_fail("Invalid JSON value (number?)"); }
    if k < t.len && (t[k] == 'e' || t[k] == 'E') {
        var j = k + 1;
        if j < t.len && (t[j] == '-' || t[j] == '+') { j++; }
        let e0 = j;
        while j < t.len && t[j] >= '0' && t[j] <= '9' { j++; }
        if j > e0 { k = j; }
    }
    if k != t.len { return jv_fail("Invalid JSON value (number?)"); }
    let lo, hi, ok = fp_parse_decimal(TK_DOUBLE, t);
    if !ok { return jv_fail("Invalid JSON value (number?)"); }
    let v = jv_new(JV_NUM);
    jv[v].num = iv_f64(lo);
    return v;
}
recursive fn jv_parse_value() -> i32 {
    jv_ws();
    if jv_pos >= jv_text.len { return jv_fail("Unexpected EOF"); }
    let c = jv_text[jv_pos];
    if c == '{' {
        jv_pos++;
        let o = jv_new(JV_OBJ);
        var last: i32 = -1;
        jv_ws();
        if jv_pos < jv_text.len && jv_text[jv_pos] == '}' { jv_pos++; return o; }
        loop {
            jv_ws();
            if jv_pos >= jv_text.len || jv_text[jv_pos] != '"' { return jv_fail("Expected object key"); }
            let ks = jv_parse_string();
            if ks < 0 { return -1; }
            jv_ws();
            if jv_pos >= jv_text.len || jv_text[jv_pos] != ':' { return jv_fail("Expected : after object key"); }
            jv_pos++;
            let v = jv_parse_value();
            if v < 0 { return -1; }
            jv[v].key = jv[ks].s;
            if last < 0 { jv[o].first = v; } else { jv[last].next = v; }
            last = v;
            jv_ws();
            if jv_pos < jv_text.len && jv_text[jv_pos] == ',' { jv_pos++; continue; }
            if jv_pos < jv_text.len && jv_text[jv_pos] == '}' { jv_pos++; return o; }
            return jv_fail("Expected , or } after object property");
        }
    }
    if c == '[' {
        jv_pos++;
        let a = jv_new(JV_ARR);
        var last: i32 = -1;
        jv_ws();
        if jv_pos < jv_text.len && jv_text[jv_pos] == ']' { jv_pos++; return a; }
        loop {
            let v = jv_parse_value();
            if v < 0 { return -1; }
            if last < 0 { jv[a].first = v; } else { jv[last].next = v; }
            last = v;
            jv_ws();
            if jv_pos < jv_text.len && jv_text[jv_pos] == ',' { jv_pos++; continue; }
            if jv_pos < jv_text.len && jv_text[jv_pos] == ']' { jv_pos++; return a; }
            return jv_fail("Expected , or ] after array element");
        }
    }
    if c == '"' { return jv_parse_string(); }
    if jv_lit("true") { jv_pos += 4; let v = jv_new(JV_BOOL); jv[v].num = 1.0; return v; }
    if jv_lit("false") { jv_pos += 5; return jv_new(JV_BOOL); }
    if jv_lit("null") { jv_pos += 4; return jv_new(JV_NULL); }
    if c == '-' || (c >= '0' && c <= '9') { return jv_parse_number(); }
    return jv_fail("Invalid JSON value");
}
// json::Object::get: the last property with the key (json::Object is a DenseMap; a repeated key keeps the last)
fn jv_get(o: i32, key: const u8[:]) -> i32 {
    var r: i32 = -1;
    var c = jv[o].first;
    while c >= 0 { if sbytes(jv[c].key) == key { r = c; } c = jv[c].next; }
    return r;
}

// ---------------------------------------------------------------------------------------------
// The vocabulary

// the parsed sections (std::map<std::string, Embedding>; 0 Opcodes, 1 Types, 2 Arguments): one entry per key, its
// values a run in ivs_vals
var ivs_sec: i64[>..<];
var ivs_key: i32[>..<];
var ivs_at: i64[>..<];
var ivs_n: i64[>..<];
var ivs_vals: f64[>..<];
fn ivs_find(sec: i64, key: i32) -> i64 {
    for k in ivs_key.len { if ivs_sec[k] == sec && ivs_key[k] == key { return k; } }
    return -1;
}

// VocabStorage::parseVocabSection(Key, ...): the section's dimension
fn iv_parse_section(root: i32, key: const u8[:], sec: i64) -> i64 {
    if jv[root].kind as i64 != JV_OBJ { iv_vocab_error("JSON root is not an object"); }
    let sv = jv_get(root, key);
    if sv < 0 { iv_vocab_error(str("Missing '", key, "' section in vocabulary file")); }
    if jv[sv].kind as i64 != JV_OBJ { iv_vocab_error(str("Unable to parse '", key, "' section from vocabulary")); }
    var c = jv[sv].first;
    while c >= 0 {
        if jv[c].kind as i64 != JV_ARR { iv_vocab_error(str("Unable to parse '", key, "' section from vocabulary")); }
        let at = ivs_vals.len;
        var x = jv[c].first;
        while x >= 0 {
            if jv[x].kind as i64 != JV_NUM { iv_vocab_error(str("Unable to parse '", key, "' section from vocabulary")); }
            ivs_vals.push(jv[x].num);
            x = jv[x].next;
        }
        let n = ivs_vals.len - at;
        let p = ivs_find(sec, jv[c].key);
        if p >= 0 { ivs_at[p] = at; ivs_n[p] = n; }
        else { ivs_sec.push(sec); ivs_key.push(jv[c].key); ivs_at.push(at); ivs_n.push(n); }
        c = jv[c].next;
    }
    // Dim = TargetVocab.begin()->second.size(): the smallest key
    var first: i64 = -1;
    for k in ivs_key.len {
        if ivs_sec[k] != sec { continue; }
        if first < 0 || iv_str_less(sbytes(ivs_key[k]), sbytes(ivs_key[first])) { first = k; }
    }
    if first < 0 { iv_vocab_error(str("Dimension of '", key, "' section of the vocabulary is zero")); }
    let dim = ivs_n[first];
    if dim == 0 { iv_vocab_error(str("Dimension of '", key, "' section of the vocabulary is zero")); }
    for k in ivs_key.len {
        if ivs_sec[k] == sec && ivs_n[k] != dim { iv_vocab_error(str("All vectors in the '", key, "' section of the vocabulary are not of the same dimension")); }
    }
    return dim;
}
fn iv_str_less(a: const u8[:], b: const u8[:]) -> bool {
    var k: i64 = 0;
    while k < a.len && k < b.len { if a[k] != b[k] { return a[k] < b[k]; } k++; }
    return a.len < b.len;
}
// scaleVocabSection: Entry.second *= (double) Weight
fn iv_scale(sec: i64, w: f64) {
    for k in ivs_key.len {
        if ivs_sec[k] != sec { continue; }
        for j in ivs_n[k] { ivs_vals[ivs_at[k] + j] = ivs_vals[ivs_at[k] + j] * w; }
    }
}
// cl::opt<float> parsing (strtod, then to float), widened to double
fn iv_weight(name: const u8[:], dflt_bits: u32) -> f64 {
    var fbits = dflt_bits as u64;
    if flag_given(name) {
        let lo, hi, ok = fp_parse_decimal(TK_FLOAT, flag_str(name));
        if !ok { fatal(str("print<ir2vec>: could not parse -", name)); }
        fbits = lo;
    }
    let dlo, dhi = fp_convert(TK_FLOAT, TK_DOUBLE, fbits, 0);
    return iv_f64(dlo);
}
// the run of a key (a missing entity is a zero vector)
fn iv_push_entry(sec: i64, key: const u8[:]) {
    let p = ivs_find(sec, intern(key));
    for k in iv_dim { iv_vocab.push(if p >= 0 { ivs_vals[ivs_at[p] + k] } else { 0.0 }); }
}

// IR2VecVocabAnalysis::run: Vocabulary::fromFile(VocabFile, OpcWeight, TypeWeight, ArgWeight)
fn iv_get_vocab() {
    if iv_loaded { return; }
    let path = if flag_given("ir2vec-vocab-path") { flag_str("ir2vec-vocab-path") } else { "" };
    if path.len == 0 {
        write_stderr("LLVM ERROR: IR2Vec vocabulary file path not specified; You may need to set it using --ir2vec-vocab-path\n");
        exit(1);
    }
    jv_text.clear();
    if !read_file(path, jv_text) { iv_vocab_error(str("'", path, "': No such file or directory")); }
    jv.clear();
    jv_pos = 0;
    jv_err.clear();
    let root = jv_parse_value();
    if root >= 0 { jv_ws(); if jv_pos != jv_text.len { jv_fail("Text after end of document"); } }
    if jv_err.len > 0 { iv_vocab_error(jv_err[..]); }
    let od = iv_parse_section(root, "Opcodes", 0);
    let td = iv_parse_section(root, "Types", 1);
    let ad = iv_parse_section(root, "Arguments", 2);
    if !(od == td && td == ad) { iv_vocab_error("Vocabulary sections have different dimensions"); }
    iv_scale(0, iv_weight("ir2vec-opc-weight", 0x3F800000));
    iv_scale(1, iv_weight("ir2vec-type-weight", 0x3F000000));
    iv_scale(2, iv_weight("ir2vec-arg-weight", 0x3E4CCCCD));
    // buildVocabStorage
    iv_dim = od;
    iv_vocab.clear();
    for nm in IV_OPCODE_NAMES { iv_push_entry(0, nm); }
    for nm in IV_TYPE_NAMES { iv_push_entry(1, nm); }
    for nm in IV_OPERAND_NAMES { iv_push_entry(2, nm); }
    for nm in IV_PRED_NAMES { iv_push_entry(2, nm); }
    iv_loaded = true;
}

// getCanonicalTypeID(Type::getTypeID())
fn iv_canonical_type(t: i32) -> i64 {
    let k = ty_kind(t);
    if k == TK_HALF || k == TK_BFLOAT || k == TK_FLOAT || k == TK_DOUBLE || k == TK_X86_FP80 || k == TK_FP128 || k == TK_PPC_FP128 { return 0; }
    if k == TK_VOID { return 1; }
    if k == TK_LABEL { return 2; }
    if k == TK_METADATA { return 3; }
    if k == TK_X86_AMX || k == TK_FVEC || k == TK_SVEC { return 4; }
    if k == TK_TOKEN { return 5; }
    if k == TK_INT { return 6; }
    if k == TK_BYTE { return 7; }
    if k == TK_FUNC { return 8; }
    if k == TK_PTR { return 9; }
    if k == TK_STRUCT { return 10; }
    if k == TK_ARRAY { return 11; }
    return 12;
}
// Vocabulary::getOperandKind
fn iv_operand_kind(v: i32) -> i64 {
    if vals[v].kind == VK_FUNC { return 0; }
    if ty_kind(vals[v].ty) == TK_PTR { return 1; }
    if is_constant(v) { return 2; }
    return 3;
}
// getPredicateLocalIndex
fn iv_pred_index(p: i64) -> i64 { if p <= 15 { p } else { p - 32 + 16 } }

// ---------------------------------------------------------------------------------------------
// Embedders

var iv_flow: bool = false;
var iv_map_at: i64[>..<];    // FlowAwareEmbedder::InstVecMap: value id -> run in iv_pool (-1)
var iv_pool: f64[>..<];

fn iv_add_slot(acc: f64[>..<]&, at: i64, slot: i64) { for k in iv_dim { acc[at + k] = acc[at + k] + iv_vocab[slot * iv_dim + k]; } }
fn iv_add_pool(acc: f64[>..<]&, at: i64, p: i64) { for k in iv_dim { acc[at + k] = acc[at + k] + iv_pool[p + k]; } }

// I.operands() (a switch's case values are not operands in LLVM 23)
fn iv_operands(i: i32, out: i32[>..<]&) {
    out.clear();
    if iop(i) == OP_SWITCH {
        out.push(op(i, 0));
        out.push(op(i, 1));
        var k: i64 = 3;
        while k < nops(i) { out.push(op(i, k)); k += 2; }
        return;
    }
    for k in nops(i) { out.push(op(i, k)); }
}

// computeEmbeddings(const Instruction &): the run in iv_pool
fn iv_inst(i: i32) -> i64 {
    if iv_flow && (i as i64) < iv_map_at.len && iv_map_at[i] >= 0 { return iv_map_at[i]; }
    // ArgEmb, then Vocab[Opcode] + Vocab[TypeID] + ArgEmb (+ Vocab[Predicate])
    var arg: f64[>..<] = [];
    for k in iv_dim { arg.push(0.0); }
    var ops: i32[>..<] = [];
    iv_operands(i, ops);
    for o in ops {
        if iv_flow && is_inst(o) && (o as i64) < iv_map_at.len && iv_map_at[o] >= 0 { iv_add_pool(arg, 0, iv_map_at[o]); }
        else { iv_add_slot(arg, 0, IV_OPERAND_BASE + iv_operand_kind(o)); }
    }
    let at = iv_pool.len;
    let ob = (iop(i) - 1) * iv_dim;
    let tb = (IV_TYPE_BASE + iv_canonical_type(vals[i].ty)) * iv_dim;
    for k in iv_dim { iv_pool.push(iv_vocab[ob + k] + iv_vocab[tb + k]); }
    for k in iv_dim { iv_pool[at + k] = iv_pool[at + k] + arg[k]; }
    if iop(i) == OP_ICMP || iop(i) == OP_FCMP {
        let pb = (IV_PRED_BASE + iv_pred_index(insts[inst_of(i)].pred as i64)) * iv_dim;
        for k in iv_dim { iv_pool[at + k] = iv_pool[at + k] + iv_vocab[pb + k]; }
    }
    if iv_flow {
        while iv_map_at.len <= (i as i64) { iv_map_at.push(-1); }
        iv_map_at[i] = at;
    }
    return at;
}
// computeEmbeddings(const BasicBlock &): into acc[at..]
fn iv_block(bb: i32, acc: f64[>..<]&, at: i64) {
    var i = block_first(bb);
    while i >= 0 {
        if !ic::is_debug_or_pseudo_inst(i) { let p = iv_inst(i); iv_add_pool(acc, at, p); }
        i = inst_next(i);
    }
}
// depth_first(&F): preorder, each block's successors in order
fn iv_depth_first(fv: i32, out: i32[>..<]&) {
    out.clear();
    var seen: i32[>..<] = [];
    var st_b: i32[>..<] = [];
    var st_k: i64[>..<] = [];
    let e = func_entry(fv);
    out.push(e); seen.push(e); st_b.push(e); st_k.push(0);
    while st_b.len > 0 {
        let b = st_b[st_b.len - 1];
        let k = st_k[st_k.len - 1];
        let t = block_terminator(b);
        let n = if t >= 0 { term_nsucc(t) } else { 0 };
        if k >= n { st_b.pop(); st_k.pop(); continue; }
        st_k[st_k.len - 1] = k + 1;
        let s = term_succ(t, k);
        if position(seen, s) >= 0 { continue; }
        seen.push(s); out.push(s); st_b.push(s); st_k.push(0);
    }
}

// Embedding::print: " [" then " %.2f " per element, "]\n"
fn iv_print_emb(e: const f64[:]) {
    errs(" [");
    for x in e { errs(" "); iv_fmt2(x); errs(" "); }
    errs("]\n");
}
// format("%.2f", x): printf's rounding (round-half-even on the exact binary value)
fn iv_fmt2(x: f64) {
    let bits = binary::bits_of_f64(x);
    let neg = (bits >> 63) != 0;
    let eb = ((bits >> 52) & 0x7FF) as i64;
    let frac = bits & 0xFFFFFFFFFFFFF;
    if eb == 0x7FF {
        if neg { errs("-"); }
        errs(if frac != 0 { "nan" } else { "inf" });
        return;
    }
    var mant: u64 = 0;
    var e: i64 = 0;
    if eb == 0 { mant = frac; e = -1074; } else { mant = frac | ((1 as u64) << 52); e = eb - 1075; }
    if e >= 0 {
        // an integer: mant * 2^e exactly, in base-1e9 limbs (least significant first)
        if neg { errs("-"); }
        var limbs: u64[>..<] = [];
        limbs.push(mant % 1000000000);
        limbs.push(mant / 1000000000 % 1000000000);
        limbs.push(mant / 1000000000 / 1000000000);
        for k in e {
            var carry: u64 = 0;
            for j in limbs.len { let v = limbs[j] * 2 + carry; limbs[j] = v % 1000000000; carry = v / 1000000000; }
            if carry > 0 { limbs.push(carry); }
        }
        var top = limbs.len - 1;
        while top > 0 && limbs[top] == 0 { top--; }
        errs(str(limbs[top]));
        var j = top;
        while j > 0 {
            j--;
            let d = str(limbs[j]);
            for z in 9 - d.len { errs("0"); }
            errs(d);
        }
        errs(".00");
        return;
    }
    // x * 100 = mant * 100 * 2^e, mant * 100 < 2^60
    let m100 = mant * 100;
    var q: u64 = 0;
    if -e < 62 {
        let sh = (-e) as u64;
        q = m100 >> sh;
        let r = m100 & (((1 as u64) << sh) - 1);
        let half = (1 as u64) << (sh - 1);
        if r > half || (r == half && (q & 1) != 0) { q += 1; }
    }
    if neg { errs("-"); }
    let d = q % 100;
    errs(str(q / 100, if d < 10 { ".0" } else { "." }, d));
}

// IR2VecPrinterPass::run
fn ir2vec_print(m: i32) {
    iv_get_vocab();
    iv_flow = flag_given("ir2vec-kind") && flag_str("ir2vec-kind") == "flow-aware";
    if flag_given("ir2vec-kind") && flag_str("ir2vec-kind") != "flow-aware" && flag_str("ir2vec-kind") != "symbolic" {
        fatal(str("opt: for the --ir2vec-kind option: Cannot find option named '", flag_str("ir2vec-kind"), "'!"));
    }
    var f = modules[m].first_func;
    var order: i32[>..<] = [];
    var acc: f64[>..<] = [];
    while f >= 0 {
        iv_map_at.clear();
        iv_pool.clear();
        errs(str("IR2Vec embeddings for function ", val_name(f), ":\n"));
        errs("Function vector: ");
        acc.clear();
        for k in iv_dim { acc.push(0.0); }
        if !func_is_decl(f) {
            // FuncVector += computeEmbeddings(*BB) for each block in depth_first order
            iv_depth_first(f, order);
            var bv: f64[>..<] = [];
            for b in order {
                bv.clear();
                for k in iv_dim { bv.push(0.0); }
                iv_block(b, bv, 0);
                for k in iv_dim { acc[k] = acc[k] + bv[k]; }
            }
        }
        iv_print_emb(acc[..]);
        errs("Basic block vectors:\n");
        var bb = func_first_block(f);
        while bb >= 0 {
            errs(str("Basic block: ", val_name(bb), ":\n"));
            acc.clear();
            for k in iv_dim { acc.push(0.0); }
            iv_block(bb, acc, 0);
            iv_print_emb(acc[..]);
            bb = block_next(bb);
        }
        errs("Instruction vectors:\n");
        bb = func_first_block(f);
        while bb >= 0 {
            var i = block_first(bb);
            while i >= 0 {
                errs("Instruction: ");
                errs_inst(i, f);
                let p = iv_inst(i);
                iv_print_emb(iv_pool[p..p + iv_dim]);
                i = inst_next(i);
            }
            bb = block_next(bb);
        }
        f = globs[glob_of(f)].next;
    }
}

// IR2VecVocabPrinterPass::run
fn ir2vec_vocab_print(m: i32) {
    iv_get_vocab();
    for s in IV_NUM_ENTRIES {
        var nm: const u8[:] = "";
        if s < IV_TYPE_BASE { nm = IV_OPCODE_NAMES[s]; }
        else if s < IV_OPERAND_BASE { nm = IV_TYPE_NAMES[s - IV_TYPE_BASE]; }
        else if s < IV_PRED_BASE { nm = IV_OPERAND_NAMES[s - IV_OPERAND_BASE]; }
        else { nm = IV_PRED_NAMES[s - IV_PRED_BASE]; }
        errs(str("Key: ", nm, ": "));
        iv_print_emb(iv_vocab[s * iv_dim..(s + 1) * iv_dim]);
    }
}
