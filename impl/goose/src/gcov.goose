// insert-gcov-profiling: port of llvm/lib/Transforms/Instrumentation/GCOVProfiling.cpp (GCOVOptions::getDefault,
// GCOVProfilerPass::run, GCOVProfiler: runOnModule, AddFlushBeforeForkAndExec, emitProfileNotes with getInstrBB,
// mangleName, getFilename, functionHasLines, isUsingScopeBasedEH, createInternalFunction, emitGlobalConstructor,
// insertCounterWriteout, insertReset, the GCOVFunction / GCOVBlock / GCOVLines .gcno writer) with the CFGMST of
// llvm/include/llvm/Transforms/Instrumentation/CFGMST.h (buildEdges, sortEdgesByWeight,
// computeMinimumSpanningTree, addEdge, the union-find), SplitIndirectBrCriticalEdges from
// llvm/lib/Transforms/Utils/BreakCriticalEdges.cpp (IgnoreBlocksWithoutPHI = false, with BPI / BFI updates),
// isPresplitCoroSuspendExitEdge (llvm/lib/Analysis/CFG.cpp), setKCFIType (llvm/lib/Transforms/Utils/ModuleUtils.cpp)
// with getKCFITypeID / xxHash64 (llvm/lib/Transforms/Utils/KCFIHash.cpp), JamCRC (llvm/lib/Support/CRC.cpp),
// hash_value(std::string) (llvm/include/llvm/ADT/Hashing.h: xxh3 ^ the release build's fixed seed) and
// sys::path::replace_extension (llvm/lib/Support/Path.cpp). The file system is hostfs.c.
// opt's "insert-gcov-profiling" is GCOVProfilerPass() with GCOVOptions::getDefault(): EmitNotes, EmitData, no
// NoRedZone, empty Filter / Exclude (so createRegexesFromString and isFunctionInstrumented's regexes never apply).
// Not ported (fail loudly): XCOFF targets (emitModuleInitFunctionPtrs and the counters' section), a notes file named
// "-" (raw_fd_ostream's stdout), a compile unit whose FileChecksums index is out of range (LLVM reads past the end).
import std;
import ir;
import irutil;
import calls;
import instinfo;
import flags;
import gen_attrs;
import gen_iids;
import gen_tli;
import datalayout;
import triple;
import gen_triple;
import tli;
import constfold;
import sroa;
import breakcrit;
import bpi;
import bfi;
import dinfo;
import sys_path;
import local;
import mem2reg;
import clone_function;
import value_mapper;
import inline_function;
import loopsimplify;
import mergefunc;
import ipo_globals;
import ipo_args;
import build_libcalls;
import sancov;
import instrumentor_cfg;
import debugify;

extern fn goose_fs_exists(path: const u8[:]) -> i64;
extern fn goose_fs_current_path(out: u8[:]) -> i64;
extern fn goose_fs_write_file_errno(path: const u8[:], data: const u8[:], err: u8[:]) -> i64;

fn gcv_fail(what: const u8[:]) { fatal(str("opt: insert-gcov-profiling: ", what, " is not implemented yet in the Goose opt")); }

let GCV_ARC_ON_TREE: u32 = 1;
let GCV_TAG_FUNCTION: u32 = 0x01000000;
let GCV_TAG_BLOCKS: u32 = 0x01410000;
let GCV_TAG_ARCS: u32 = 0x01430000;
let GCV_TAG_LINES: u32 = 0x01450000;

// ---------------------------------------------------------------------------------------------
// Options

// GCOVOptions::getDefault: the -default-gcov-version check (reportFatalUsageError). Called when the pass is
// created (parsing the pipeline).
fn gcv_check_options() {
    let v = gcv_default_version();
    if v.len != 4 {
        write_stderr(str("LLVM ERROR: Invalid -default-gcov-version: ", v, "\n"));
        exit(1);
    }
}
fn gcv_default_version() -> const u8[:] { if flag_given("default-gcov-version") { flag_str("default-gcov-version") } else { "0000" } }

// ---------------------------------------------------------------------------------------------
// Hashes

// JamCRC (init 0xFFFFFFFF): CRC-32 without the final xor
fn gcv_jam_crc(data: const u8[:]) -> u32 {
    var crc: u32 = 0xFFFFFFFF;
    for b in data {
        crc = crc ^ (b as u32);
        for k in 8 {
            if (crc & 1) != 0 { crc = (crc >> 1) ^ 0xEDB88320; } else { crc = crc >> 1; }
        }
    }
    return crc;
}

// hash_value(std::string): xxh3_64bits ^ get_execution_seed() (release builds: the fixed 0xff51afd7ed558ccd)
fn gcv_hash_string(s: const u8[:]) -> u64 { xxh3_64bits(s) ^ 0xff51afd7ed558ccd }

fn gcv_rotl64(x: u64, r: u64) -> u64 { (x << r) | (x >> (64 - r)) }
let GCV_P64_1: u64 = 11400714785074694791;
let GCV_P64_2: u64 = 14029467366897019727;
let GCV_P64_3: u64 = 1609587929392839161;
let GCV_P64_4: u64 = 9650029242287828579;
let GCV_P64_5: u64 = 2870177450012600261;
fn gcv_xx_round(acc0: u64, input: u64) -> u64 {
    var acc = acc0 + input * GCV_P64_2;
    acc = gcv_rotl64(acc, 31);
    return acc * GCV_P64_1;
}
fn gcv_xx_merge_round(acc0: u64, v0: u64) -> u64 {
    let v = gcv_xx_round(0, v0);
    var acc = acc0 ^ v;
    return acc * GCV_P64_1 + GCV_P64_4;
}
fn gcv_rd64(b: const u8[:], at: i64) -> u64 {
    var r: u64 = 0;
    for k in 8 { r = r | ((b[at + k] as u64) << ((8 * k) as u64)); }
    return r;
}
fn gcv_rd32(b: const u8[:], at: i64) -> u64 {
    var r: u64 = 0;
    for k in 4 { r = r | ((b[at + k] as u64) << ((8 * k) as u64)); }
    return r;
}
// xxHash64 of KCFIHash.cpp (seed 0)
fn gcv_xxhash64(b: const u8[:]) -> u64 {
    let len = b.len;
    var p: i64 = 0;
    var h: u64 = 0;
    if len >= 32 {
        let limit = len - 32;
        var v1: u64 = GCV_P64_1 + GCV_P64_2;
        var v2: u64 = GCV_P64_2;
        var v3: u64 = 0;
        var v4: u64 = 0 - GCV_P64_1;
        loop {
            v1 = gcv_xx_round(v1, gcv_rd64(b, p)); p += 8;
            v2 = gcv_xx_round(v2, gcv_rd64(b, p)); p += 8;
            v3 = gcv_xx_round(v3, gcv_rd64(b, p)); p += 8;
            v4 = gcv_xx_round(v4, gcv_rd64(b, p)); p += 8;
            if p > limit { break; }
        }
        h = gcv_rotl64(v1, 1) + gcv_rotl64(v2, 7) + gcv_rotl64(v3, 12) + gcv_rotl64(v4, 18);
        h = gcv_xx_merge_round(h, v1);
        h = gcv_xx_merge_round(h, v2);
        h = gcv_xx_merge_round(h, v3);
        h = gcv_xx_merge_round(h, v4);
    } else {
        h = GCV_P64_5;
    }
    h = h + (len as u64);
    while p + 8 <= len {
        h = h ^ gcv_xx_round(0, gcv_rd64(b, p));
        h = gcv_rotl64(h, 27) * GCV_P64_1 + GCV_P64_4;
        p += 8;
    }
    if p + 4 <= len {
        h = h ^ (gcv_rd32(b, p) * GCV_P64_1);
        h = gcv_rotl64(h, 23) * GCV_P64_2 + GCV_P64_3;
        p += 4;
    }
    while p < len {
        h = h ^ ((b[p] as u64) * GCV_P64_5);
        h = gcv_rotl64(h, 11) * GCV_P64_1;
        p += 1;
    }
    h = h ^ (h >> 33);
    h = h * GCV_P64_2;
    h = h ^ (h >> 29);
    h = h * GCV_P64_3;
    h = h ^ (h >> 32);
    return h;
}

// a module flag's value metadata (Module::getModuleFlag), -1 if absent
fn gcv_module_flag(m: i32, key: const u8[:]) -> i32 {
    for &nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.module.flags" { continue; }
        for i in nm.nops {
            let e = md_ops[nm.ops + i];
            if e < 0 || mds[e].kind != MK_TUPLE || mds[e].nops < 3 { continue; }
            let kk = md_op(e, 1);
            if kk < 0 || mds[kk].kind != MK_STRING || sbytes(mds[kk].extra) != key { continue; }
            return md_op(e, 2);
        }
    }
    return -1;
}

// setKCFIType(M, F, MangledType)
fn gcv_set_kcfi_type(m: i32, f: i32, mangled: const u8[:]) {
    if gcv_module_flag(m, "kcfi") < 0 { return; }
    var ty: u8[>..] = [];
    ty.append(mangled);
    if gcv_module_flag(m, "cfi-normalize-integers") >= 0 { ty.append(".normalized"); }
    let hm = gcv_module_flag(m, "kcfi-hash");
    let fnv = hm >= 0 && mds[hm].kind == MK_STRING && sbytes(mds[hm].extra) == "FNV-1a";
    var id: u32 = 0;
    if fnv {
        id = 2166136261;
        for c in ty { id = (id ^ (c as u32)) * 16777619; }
    } else {
        id = (gcv_xxhash64(ty[..]) & 0xFFFFFFFF) as u32;
    }
    let node = md_get(MK_TUPLE, -1, [md_value(c_int(T_I32, id as i64))], false);
    glob_set_md(f, MDK_KCFI_TYPE, node);
    let off = gcv_module_flag(m, "kcfi-offset");
    if off >= 0 && mds[off].kind == MK_VALUE && vals[mds[off].extra].kind == VK_CINT {
        let o = cint_lo(mds[off].extra) & 0xFFFFFFFF;
        if o != 0 {
            var s: u8[>..] = [];
            s.append(str(o));
            gcv_add_fn_str_attr(f, "patchable-function-prefix", s[..]);
        }
    }
}
fn gcv_add_fn_str_attr(f: i32, k: const u8[:], v: const u8[:]) {
    let g = glob_of(f);
    let l = globs[g].attrs;
    let s = alist_fn(l);
    var xs: i32[>..<] = [];
    for j in aset_n(s) {
        let a = aset_attr(s, j);
        if attrs[a].kind == 0 && sbytes(attrs[a].skey) == k { continue; }
        xs.push(a);
    }
    xs.push(attr_str(k, v, true));
    var sets: i32[>..<] = [];
    sets.push(aset_get(xs));
    if l != 0 { for j in (alists[l].n as i64) { if j > 0 { sets.push(alist_runs[alists[l].at + j]); } } }
    globs[g].attrs = alist_get(sets);
}

// ---------------------------------------------------------------------------------------------
// Names and paths

fn gcv_exists(p: const u8[:]) -> bool { goose_fs_exists(p) != 0 }

// vfs::getRealFileSystem()->getCurrentWorkingDirectory(): (ok, path)
fn gcv_cwd() -> bool, u8[] {
    var buf: u8[>..] = [];
    buf.resize(65536, 0);
    let n = goose_fs_current_path(buf[..]);
    if n < 0 { return false, str(""); }
    return true, str(buf[..n]);
}

// DIScope::getFile / getFilename / getDirectory (a DIFile is its own file)
fn gcv_scope_file(sc: i32) -> i32 {
    if sc < 0 || mds[sc].kind != MK_DI { return -1; }
    if di_kind(sc) == DIK_FILE { return sc; }
    if di_field_index(di_kind(sc), "file") < 0 { return -1; }
    return di_slot(sc, "file");
}
fn gcv_scope_filename(sc: i32) -> const u8[:] { let f = gcv_scope_file(sc); if f < 0 { "" } else { di_str(f, "filename") } }
fn gcv_scope_directory(sc: i32) -> const u8[:] { let f = gcv_scope_file(sc); if f < 0 { "" } else { di_str(f, "directory") } }

// getFilename(SP, VFS): the relative path if it exists, else directory + filename
fn gcv_get_filename(sc: i32) -> u8[] {
    let rel = gcv_scope_filename(sc);
    if gcv_exists(rel) { return str(rel); }
    let d = sp_append("", gcv_scope_directory(sc), false);
    return sp_append(d[..], rel, false);
}

// getFunctionName(SP): the linkage name if any, else the name
fn gcv_function_name(sp: i32) -> const u8[:] {
    let ln = di_str(sp, "linkageName");
    if ln.len > 0 { return ln; }
    return di_str(sp, "name");
}
fn gcv_sp_line(sp: i32) -> u32 { (di_int(sp, "line") & 0xFFFFFFFF) as u32 }
// DIFlagArtificial (1 << 6)
fn gcv_sp_artificial(sp: i32) -> bool { (di_int(sp, "flags") & 64) != 0 }

// sys::path::replace_extension (posix)
fn gcv_replace_extension(p: const u8[:], ext: const u8[:]) -> u8[] {
    var n = p.len;
    var pos: i64 = -1;
    for i in p.len { if p[i] == '.' { pos = i; } }
    if pos >= 0 && pos >= sp_filename_pos(p, false) { n = pos; }
    var b: u8[>..] = [];
    b.append(p[..n]);
    if ext.len > 0 && ext[0] != '.' { b.push('.'); }
    b.append(ext);
    return str(b[..]);
}

// mangleName(CU, GCNO / GCDA)
fn gcv_mangle_name(m: i32, cu: i32, notes: bool) -> u8[] {
    let ext: const u8[:] = if notes { "gcno" } else { "gcda" };
    for &nm in named_mds {
        if nm.module != m || sbytes(nm.name) != "llvm.gcov" { continue; }
        for i in nm.nops {
            let n = md_ops[nm.ops + i];
            if n < 0 || !md_is_node(n) { continue; }
            let three = mds[n].nops == 3;
            if !three && mds[n].nops != 2 { continue; }
            if md_op(n, if three { 2 } else { 1 }) != cu { continue; }
            if three {
                let nf = md_op(n, 0);
                let df = md_op(n, 1);
                if nf < 0 || df < 0 || mds[nf].kind != MK_STRING || mds[df].kind != MK_STRING { continue; }
                return str(sbytes(mds[if notes { nf } else { df }].extra));
            }
            let gf = md_op(n, 0);
            if gf < 0 || mds[gf].kind != MK_STRING { continue; }
            return gcv_replace_extension(sbytes(mds[gf].extra), ext);
        }
        break;
    }
    let rep = gcv_replace_extension(gcv_scope_filename(cu), ext);
    let fname = sp_filename(rep[..], false);
    let ok, cwd = gcv_cwd();
    if !ok { return fname; }
    return sp_append(cwd[..], fname[..], false);
}

// ---------------------------------------------------------------------------------------------
// GCOVFunction / GCOVBlock / GCOVLines (global parallel arrays; one profiler run at a time)

// functions (Funcs): blocks [bstart, bstart + nblk): EntryBlock (Number 0), ReturnBlock (1), then the MapVector
// Blocks in function order (Number 2, 3, ...)
var gcv_f_sp: i32[>..<];
var gcv_f_end: u32[>..<];
var gcv_f_ident: u32[>..<];
var gcv_f_cksum: u32[>..<];
var gcv_f_bstart: i32[>..<];
var gcv_f_nblk: i32[>..<];
// blocks: Number, OutEdges (a list of arcs), Lines (a list of GCOVLines groups)
var gcv_b_number: u32[>..<];
var gcv_b_afirst: i32[>..<];
var gcv_b_alast: i32[>..<];
var gcv_b_gfirst: i32[>..<];
var gcv_b_glast: i32[>..<];
// arcs: (successor Number, flags)
var gcv_a_dst: u32[>..<];
var gcv_a_flags: u32[>..<];
var gcv_a_next: i32[>..<];
// line groups: one file name and a run of gcv_lines (a group only grows while it is its block's last)
var gcv_g_fname: i32[>..<];
var gcv_g_start: i32[>..<];
var gcv_g_n: i32[>..<];
var gcv_g_next: i32[>..<];
var gcv_lines: u32[>..<];
// the current function's BasicBlock -> global block index
var gcv_bmap = hm_new();

fn gcv_reset_notes() {
    gcv_f_sp.clear(); gcv_f_end.clear(); gcv_f_ident.clear(); gcv_f_cksum.clear(); gcv_f_bstart.clear(); gcv_f_nblk.clear();
    gcv_b_number.clear(); gcv_b_afirst.clear(); gcv_b_alast.clear(); gcv_b_gfirst.clear(); gcv_b_glast.clear();
    gcv_a_dst.clear(); gcv_a_flags.clear(); gcv_a_next.clear();
    gcv_g_fname.clear(); gcv_g_start.clear(); gcv_g_n.clear(); gcv_g_next.clear(); gcv_lines.clear();
}
fn gcv_new_block(number: u32) -> i32 {
    let b = gcv_b_number.len as i32;
    gcv_b_number.push(number); gcv_b_afirst.push(-1); gcv_b_alast.push(-1); gcv_b_gfirst.push(-1); gcv_b_glast.push(-1);
    return b;
}
// GCOVFunction(P, F, SP, EndLine, Ident, Version)
fn gcv_new_function(fv: i32, sp: i32, end_line: u32, ident: u32) -> i64 {
    let k = gcv_f_sp.len;
    gcv_f_sp.push(sp); gcv_f_end.push(end_line); gcv_f_ident.push(ident);
    gcv_f_bstart.push(gcv_b_number.len as i32);
    gcv_new_block(0);
    gcv_new_block(1);
    hm_clear(gcv_bmap);
    var i: u32 = 2;
    var bb = func_first_block(fv);
    while bb >= 0 {
        let b = gcv_new_block(i);
        hm_put(gcv_bmap, (bb as i64) as u64, b as i64);
        i += 1;
        bb = block_next(bb);
    }
    gcv_f_nblk.push((i as i64) as i32);
    var s: u8[>..] = [];
    s.append(gcv_function_name(sp));
    s.append(str(gcv_sp_line(sp) as i64));
    gcv_f_cksum.push((gcv_hash_string(s[..]) & 0xFFFFFFFF) as u32);
    return k;
}
// Func.getBlock(BB) / getEntryBlock / getReturnBlock: the global block index
fn gcv_block_of(fk: i64, bb: i32, is_src: bool) -> i32 {
    if bb < 0 { return gcv_f_bstart[fk] + (if is_src { 0 } else { 1 }); }
    let b = hm_get(gcv_bmap, (bb as i64) as u64, -1);
    if b < 0 { fatal("internal: insert-gcov-profiling: a block outside the GCOVFunction"); }
    return b as i32;
}
// GCOVBlock::addEdge
fn gcv_add_arc(b: i32, dst: u32, flags: u32) {
    let a = gcv_a_dst.len as i32;
    gcv_a_dst.push(dst); gcv_a_flags.push(flags); gcv_a_next.push(-1);
    if gcv_b_alast[b] >= 0 { gcv_a_next[gcv_b_alast[b]] = a; } else { gcv_b_afirst[b] = a; }
    gcv_b_alast[b] = a;
}
fn gcv_narcs(b: i32) -> u32 {
    var n: u32 = 0;
    var a = gcv_b_afirst[b];
    while a >= 0 { n += 1; a = gcv_a_next[a]; }
    return n;
}
// GCOVBlock::getFile(Filename).addLine(Line)
fn gcv_add_line(b: i32, fname: const u8[:], line: u32) {
    let id = intern(fname);
    var g = gcv_b_glast[b];
    if g < 0 || gcv_g_fname[g] != id {
        let ng = gcv_g_fname.len as i32;
        gcv_g_fname.push(id); gcv_g_start.push(gcv_lines.len as i32); gcv_g_n.push(0); gcv_g_next.push(-1);
        if g >= 0 { gcv_g_next[g] = ng; } else { gcv_b_gfirst[b] = ng; }
        gcv_b_glast[b] = ng;
        g = ng;
    }
    if gcv_g_start[g] + gcv_g_n[g] != gcv_lines.len as i32 { fatal("internal: insert-gcov-profiling: a line group that is not the last"); }
    gcv_lines.push(line);
    gcv_g_n[g] += 1;
}

// ---------------------------------------------------------------------------------------------
// The .gcno writer

var gcv_out: u8[>..];
var gcv_big: bool = false;

fn gcv_words_of_string(s: const u8[:]) -> u32 { ((s.len / 4) + 2) as u32 }
fn gcv_write(x: u32) {
    if gcv_big { for k in 4 { gcv_out.push(((x >> ((8 * (3 - k)) as u32)) & 0xFF) as u8); } }
    else { for k in 4 { gcv_out.push(((x >> ((8 * k) as u32)) & 0xFF) as u8); } }
}
fn gcv_write_string(s: const u8[:]) {
    gcv_write(gcv_words_of_string(s) - 1);
    gcv_out.append(s);
    for k in (4 - s.len % 4) { gcv_out.push(0); }
}
fn gcv_write_arcs(b: i32) {
    let n = gcv_narcs(b);
    if n == 0 { return; }
    gcv_write(GCV_TAG_ARCS);
    gcv_write(n * 2 + 1);
    gcv_write(gcv_b_number[b]);
    var a = gcv_b_afirst[b];
    while a >= 0 { gcv_write(gcv_a_dst[a]); gcv_write(gcv_a_flags[a]); a = gcv_a_next[a]; }
}
// GCOVBlock::writeOut
fn gcv_write_block_lines(b: i32) {
    var len: u32 = 3;
    var g = gcv_b_gfirst[b];
    while g >= 0 { len += 1 + gcv_words_of_string(sbytes(gcv_g_fname[g])) + (gcv_g_n[g] as u32); g = gcv_g_next[g]; }
    gcv_write(GCV_TAG_LINES);
    gcv_write(len);
    gcv_write(gcv_b_number[b]);
    g = gcv_b_gfirst[b];
    while g >= 0 {
        gcv_write(0);
        gcv_write_string(sbytes(gcv_g_fname[g]));
        for k in gcv_g_n[g] { gcv_write(gcv_lines[gcv_g_start[g] + k]); }
        g = gcv_g_next[g];
    }
    gcv_write(0);
    gcv_write(0);
}
// GCOVFunction::writeOut(CfgChecksum)
fn gcv_write_function(fk: i64, cfg: u32) {
    let sp = gcv_f_sp[fk];
    gcv_write(GCV_TAG_FUNCTION);
    let filename = gcv_get_filename(sp);
    let name = gcv_function_name(sp);
    var blen = 3 + gcv_words_of_string(name);
    blen += 1 + gcv_words_of_string(filename[..]) + 4;
    gcv_write(blen);
    gcv_write(gcv_f_ident[fk]);
    gcv_write(gcv_f_cksum[fk]);
    gcv_write(cfg);
    gcv_write_string(name);
    gcv_write(if gcv_sp_artificial(sp) { 1 } else { 0 });
    gcv_write_string(filename[..]);
    gcv_write(gcv_sp_line(sp));
    gcv_write(0);
    gcv_write(gcv_f_end[fk]);
    gcv_write(0);
    gcv_write(GCV_TAG_BLOCKS);
    gcv_write(1);
    gcv_write(gcv_f_nblk[fk] as u32);
    let st = gcv_f_bstart[fk];
    gcv_write_arcs(st);
    for k in 2..(gcv_f_nblk[fk] as i64) { gcv_write_arcs(st + (k as i32)); }
    for k in 2..(gcv_f_nblk[fk] as i64) { gcv_write_block_lines(st + (k as i32)); }
}

// ---------------------------------------------------------------------------------------------
// CFGMST<Edge, BBInfo>(F, InstrumentFuncEntry = false, InstrumentLoopEntries = false, BPI, BFI)

// AllEdges (block -1 = the fake entry / exit node)
var gcv_e_src: i32[>..<];
var gcv_e_dst: i32[>..<];
var gcv_e_w: u64[>..<];
var gcv_e_place: i32[>..<];
var gcv_e_inmst: bool[>..<];
var gcv_e_removed: bool[>..<];
var gcv_e_crit: bool[>..<];
var gcv_e_srcn: u32[>..<];
var gcv_e_dstn: u32[>..<];
// BBInfos: block + 1 -> info index; Group / Rank of the union-find
var gcv_bi = hm_new();
var gcv_bi_grp: i32[>..<];
var gcv_bi_rank: u32[>..<];
var gcv_exit_found: bool = false;

fn gcv_mst_clear() {
    gcv_e_src.clear(); gcv_e_dst.clear(); gcv_e_w.clear(); gcv_e_place.clear(); gcv_e_inmst.clear();
    gcv_e_removed.clear(); gcv_e_crit.clear(); gcv_e_srcn.clear(); gcv_e_dstn.clear();
    hm_clear(gcv_bi); gcv_bi_grp.clear(); gcv_bi_rank.clear();
    gcv_exit_found = false;
}
fn gcv_bi_key(bb: i32) -> u64 { ((bb as i64) + 1) as u64 }
fn gcv_bi_touch(bb: i32) {
    if hm_has(gcv_bi, gcv_bi_key(bb)) { return; }
    let k = gcv_bi_grp.len as i32;
    hm_put(gcv_bi, gcv_bi_key(bb), k as i64);
    gcv_bi_grp.push(k);
    gcv_bi_rank.push(0);
}
// addEdge(Src, Dest, W): the edge index
fn gcv_add_edge(src: i32, dst: i32, w: u64) -> i64 {
    gcv_bi_touch(src);
    gcv_bi_touch(dst);
    let e = gcv_e_src.len;
    gcv_e_src.push(src); gcv_e_dst.push(dst); gcv_e_w.push(w); gcv_e_place.push(-1); gcv_e_inmst.push(false);
    gcv_e_removed.push(false); gcv_e_crit.push(false); gcv_e_srcn.push(0); gcv_e_dstn.push(0);
    return e;
}
// findAndCompressGroup (iteratively: every node on the path ends up pointing at the root)
fn gcv_find(g0: i32) -> i32 {
    var r = g0;
    while gcv_bi_grp[r] != r { r = gcv_bi_grp[r]; }
    var g = g0;
    while gcv_bi_grp[g] != g { let nx = gcv_bi_grp[g]; gcv_bi_grp[g] = r; g = nx; }
    return r;
}
// unionGroups(BB1, BB2)
fn gcv_union(b1: i32, b2: i32) -> bool {
    let g1 = gcv_find(hm_get(gcv_bi, gcv_bi_key(b1), -1) as i32);
    let g2 = gcv_find(hm_get(gcv_bi, gcv_bi_key(b2), -1) as i32);
    if g1 == g2 { return false; }
    if gcv_bi_rank[g1] < gcv_bi_rank[g2] { gcv_bi_grp[g1] = g2; }
    else {
        gcv_bi_grp[g2] = g1;
        if gcv_bi_rank[g1] == gcv_bi_rank[g2] { gcv_bi_rank[g1] += 1; }
    }
    return true;
}
// BasicBlock::getFirstInsertionPt (-1 = end())
fn gcv_first_insertion_pt(bb: i32) -> i32 {
    var i = block_first(bb);
    while i >= 0 && iop(i) == OP_PHI { i = inst_next(i); }
    if i >= 0 && inst_is_eh_pad(i) { i = inst_next(i); }
    return i;
}
fn gcv_is_landing_pad(bb: i32) -> bool { let i = first_non_phi(bb); i >= 0 && iop(i) == OP_LANDINGPAD }
// isPresplitCoroSuspendExitEdge(Src, Dest)
fn gcv_presplit_coro_suspend_exit_edge(src: i32, dst: i32) -> bool {
    if !func_has_fn_attr(block_func(src), AK_PresplitCoroutine) { return false; }
    let t = block_terminator(src);
    if iop(t) != OP_SWITCH { return false; }
    let c = op(t, 0);
    if !is_inst(c) || iop(c) != OP_CALL || call_iid(c) != IID_coro_suspend { return false; }
    return op(t, 1) == dst;
}

// buildEdges
fn gcv_build_edges(fv: i32) {
    let entry = func_entry(fv);
    let entry_w = bfi_freq(entry);
    var entry_in: i64 = -1;
    var entry_out: i64 = -1;
    var exit_out: i64 = -1;
    var exit_in: i64 = -1;
    var max_entry_out: u64 = 0;
    var max_exit_out: u64 = 0;
    var max_exit_in: u64 = 0;
    entry_in = gcv_add_edge(-1, entry, entry_w);
    if block_nsucc(entry) == 0 { gcv_add_edge(entry, -1, entry_w); return; }
    var bb = entry;
    while bb >= 0 {
        let ti = block_terminator(bb);
        let bbw = bfi_freq(bb);
        let ns = term_nsucc(ti);
        if ns > 0 {
            for i in ns {
                let tb = term_succ(ti, i);
                let crit = is_critical_edge(ti, i, false);
                var scale = bbw;
                if crit {
                    if scale < 0xFFFFFFFFFFFFFFFF / 1000 { scale = scale * 1000; } else { scale = 0xFFFFFFFFFFFFFFFF; }
                }
                var w = bp_scale(bpi_edge_prob_to(bb, tb), scale);
                if w == 0 { w = 1; }
                let e = gcv_add_edge(bb, tb, w);
                gcv_e_crit[e] = crit;
                // handleCoroSuspendEdge
                if gcv_presplit_coro_suspend_exit_edge(bb, tb) { gcv_e_removed[e] = true; }
                if bb == entry && w > max_entry_out { max_entry_out = w; entry_out = e; }
                let tt = block_terminator(tb);
                if tt >= 0 && term_nsucc(tt) == 0 && w > max_exit_in { max_exit_in = w; exit_in = e; }
            }
        } else {
            gcv_exit_found = true;
            let e = gcv_add_edge(bb, -1, bbw);
            if bbw > max_exit_out { max_exit_out = bbw; exit_out = e; }
        }
        bb = block_next(bb);
    }
    let ein = entry_w;
    if ein >= max_exit_out && ein * 2 < max_exit_out * 3 {
        gcv_e_w[entry_in] = max_exit_out;
        gcv_e_w[exit_out] = ein + 1;
    }
    if max_entry_out >= max_exit_in && max_entry_out * 2 < max_exit_in * 3 {
        gcv_e_w[entry_out] = max_exit_in;
        gcv_e_w[exit_in] = max_entry_out + 1;
    }
}

// reorder the edge arrays by the permutation perm (new position k holds old edge perm[k])
fn gcv_permute_edges(perm: const i32[:]) {
    var s: i32[>..<] = []; var d: i32[>..<] = []; var w: u64[>..<] = []; var pl: i32[>..<] = [];
    var im: bool[>..<] = []; var rm: bool[>..<] = []; var cr: bool[>..<] = []; var sn: u32[>..<] = []; var dn: u32[>..<] = [];
    for p in perm {
        s.push(gcv_e_src[p]); d.push(gcv_e_dst[p]); w.push(gcv_e_w[p]); pl.push(gcv_e_place[p]); im.push(gcv_e_inmst[p]);
        rm.push(gcv_e_removed[p]); cr.push(gcv_e_crit[p]); sn.push(gcv_e_srcn[p]); dn.push(gcv_e_dstn[p]);
    }
    gcv_e_src.clear(); gcv_e_dst.clear(); gcv_e_w.clear(); gcv_e_place.clear(); gcv_e_inmst.clear();
    gcv_e_removed.clear(); gcv_e_crit.clear(); gcv_e_srcn.clear(); gcv_e_dstn.clear();
    for k in perm.len {
        gcv_e_src.push(s[k]); gcv_e_dst.push(d[k]); gcv_e_w.push(w[k]); gcv_e_place.push(pl[k]); gcv_e_inmst.push(im[k]);
        gcv_e_removed.push(rm[k]); gcv_e_crit.push(cr[k]); gcv_e_srcn.push(sn[k]); gcv_e_dstn.push(dn[k]);
    }
}
// "a goes strictly before b": mode 0 = by Weight descending, 1 = by (SrcNumber, DstNumber)
fn gcv_edge_less(mode: i64, a: i32, b: i32) -> bool {
    if mode == 0 { return gcv_e_w[a] > gcv_e_w[b]; }
    if gcv_e_srcn[a] != gcv_e_srcn[b] { return gcv_e_srcn[a] < gcv_e_srcn[b]; }
    return gcv_e_dstn[a] < gcv_e_dstn[b];
}
// std::stable_sort of the edges [0, n) (a bottom-up merge sort of a permutation; any stable sort gives the same order)
fn gcv_stable_sort_edges(n: i64, mode: i64) {
    var a: i32[>..<] = [];
    var t: i32[>..<] = [];
    for k in gcv_e_src.len { a.push(k as i32); t.push(k as i32); }
    var width: i64 = 1;
    while width < n {
        var lo: i64 = 0;
        while lo < n {
            let mid = if lo + width < n { lo + width } else { n };
            let hi = if lo + 2 * width < n { lo + 2 * width } else { n };
            var i = lo;
            var j = mid;
            var k = lo;
            while i < mid || j < hi {
                if j >= hi || (i < mid && !gcv_edge_less(mode, a[j], a[i])) { t[k] = a[i]; i++; }
                else { t[k] = a[j]; j++; }
                k++;
            }
            lo = hi;
        }
        for k in n { a[k] = t[k]; }
        width = width * 2;
    }
    gcv_permute_edges(a[..]);
}

// computeMinimumSpanningTree
fn gcv_compute_mst() {
    for e in gcv_e_src.len {
        if gcv_e_removed[e] { continue; }
        if gcv_e_crit[e] {
            let d = gcv_e_dst[e];
            if d >= 0 && gcv_is_landing_pad(d) {
                if gcv_union(gcv_e_src[e], d) { gcv_e_inmst[e] = true; }
            }
        }
    }
    for e in gcv_e_src.len {
        if gcv_e_removed[e] { continue; }
        if !gcv_exit_found && gcv_e_src[e] < 0 { continue; }
        if gcv_union(gcv_e_src[e], gcv_e_dst[e]) { gcv_e_inmst[e] = true; }
    }
}

// CFGMST(F, false, false, BPI, BFI)
fn gcv_build_mst(fv: i32) {
    gcv_mst_clear();
    gcv_build_edges(fv);
    gcv_stable_sort_edges(gcv_e_src.len, 0);
    gcv_compute_mst();
}

// getInstrBB(MST, E, ExecBlocks): the block to instrument, or -1
fn gcv_get_instr_bb(e: i64) -> i32 {
    if gcv_e_inmst[e] || gcv_e_removed[e] { return -1; }
    let src = gcv_e_src[e];
    let dst = gcv_e_dst[e];
    if src < 0 { return dst; }
    if dst < 0 { return src; }
    let ti = block_terminator(src);
    if term_nsucc(ti) <= 1 && position(gcv_exec_blocks, src) < 0 { return gcv_can_instrument(src); }
    if !gcv_e_crit[e] { return gcv_can_instrument(dst); }
    var succ: i64 = 0;
    for k in term_nsucc(ti) { if term_succ(ti, k) == dst { succ = k; break; } }
    var ib: i32 = -1;
    if iop(ti) != OP_INDIRECTBR { ib = split_critical_edge(ti, succ, ces_opts(false, false, false), ""); }
    if ib < 0 { return -1; }
    gcv_add_edge(src, ib, 0);
    let ne = gcv_add_edge(ib, dst, 0);
    gcv_e_inmst[ne] = true;
    gcv_e_removed[e] = true;
    return gcv_can_instrument(ib);
}
fn gcv_can_instrument(bb: i32) -> i32 { if gcv_first_insertion_pt(bb) < 0 { -1 } else { bb } }

// ---------------------------------------------------------------------------------------------
// SplitIndirectBrCriticalEdges(F, IgnoreBlocksWithoutPHI = false, BPI, BFI) (no DomTreeUpdater)

fn gcv_split_indirectbr_critical_edges(fv: i32) {
    var targets: i32[>..<] = [];
    var b = func_first_block(fv);
    while b >= 0 {
        let t = block_terminator(b);
        if t >= 0 && iop(t) == OP_INDIRECTBR {
            for k in term_nsucc(t) { let s = term_succ(t, k); if position(targets, s) < 0 { targets.push(s); } }
        }
        b = block_next(b);
    }
    for target in targets {
        // findIBRPredecessor(Target, OtherPreds)
        var other: i32[>..<] = [];
        var ibr: i32 = -1;
        var bad = false;
        each_pred(target) { pb =>
            if !bad {
                let o = iop(block_terminator(pb));
                if o == OP_INDIRECTBR { if ibr >= 0 { bad = true; } else { ibr = pb; } }
                else if o == OP_BR || o == OP_CONDBR || o == OP_SWITCH { other.push(pb); }
                else { bad = true; }
            }
        };
        if bad || ibr < 0 || other.len == 0 { continue; }
        let fnp = first_non_phi(target);
        if inst_is_eh_pad(fnp) { continue; }
        var probs: u32[>..<] = [];
        for k in term_nsucc(block_terminator(target)) { probs.push(bpi_edge_prob_idx(target, k)); }
        bpi_erase_block(target);
        // SplitBlock(Target, FirstNonPHIIt, nullptr, nullptr, nullptr, ".split") (the iterator has the head bit)
        let body = split_block_head(target, fnp, ".split");
        bpi_set_edge_probability(body, probs);
        bfi_set_freq(body, bfi_freq(target));
        if ibr == target { ibr = body; }
        let vmark = vmm_mark();
        let vm = vmm_new();
        let direct = clone_basic_block(target, vm, ".clone", fv, true);
        vmm_release(vmark);
        var freq_direct: u64 = 0;
        for pred in other {
            let src = if pred != target { pred } else { body };
            term_replace_uses_of_with(block_terminator(src), target, direct);
            let add = bf_mul(bfi_freq(src), bpi_edge_prob_to(src, direct));
            freq_direct = if freq_direct + add < freq_direct { 0xFFFFFFFFFFFFFFFF } else { freq_direct + add };
        }
        bfi_set_freq(direct, freq_direct);
        let ft = bfi_freq(target);
        bfi_set_freq(target, if ft > freq_direct { ft - freq_direct } else { 0 });
        var ind = block_first(target);
        var dir = block_first(direct);
        let merge_at = gcv_first_insertion_pt(body);
        while ind >= 0 && iop(ind) == OP_PHI {
            let dphi = dir;
            let iphi = ind;
            phi_remove_incoming_block(dphi, ibr, true);
            dir = inst_next(dir);
            ind = inst_next(ind);
            let nind = new_inst(OP_PHI, vals[iphi].ty, 1);
            vals[nind].nops = 0;
            inst_insert_before(nind, iphi);
            set_name(nind, "ind");
            phi_add_incoming(nind, phi_value(iphi, phi_block_index(iphi, ibr)), ibr);
            let idl = inst_get_md(iphi, 0);
            if idl >= 0 { inst_set_md(nind, 0, idl); }
            let mp = new_inst(OP_PHI, vals[iphi].ty, 2);
            vals[mp].nops = 0;
            if merge_at >= 0 { inst_insert_before_head(mp, merge_at); } else { block_append_inst(body, mp); }
            set_name(mp, "merge");
            phi_add_incoming(mp, nind, target);
            phi_add_incoming(mp, dphi, direct);
            inst_set_md(mp, 0, m2r_merged_location(inst_get_md(dphi, 0), idl));
            rauw(iphi, mp);
            inst_erase_from_parent(iphi);
        }
    }
}

// ---------------------------------------------------------------------------------------------
// AddFlushBeforeForkAndExec

var gcv_exec_blocks: i32[>..<];   // ExecBlocks

fn gcv_call(callee: i32, fty: i32, argsv: const i32[:]) -> i32 {
    var opsv: i32[>..<] = [];
    for a in argsv { opsv.push(a); }
    opsv.push(callee);
    let c = create_inst(OP_CALL, ty_fn_ret(fty), opsv);
    insts[inst_of(c)].ty2 = fty;
    return irb_insert(c, "", false);
}
// TLI->getExtAttrForI32Param(Signed) / getExtAttrForI32Return(Signed): an attribute kind, or -1
fn gcv_ext_param(signed: bool) -> i64 {
    let a = triple_parse(tli_triple_str(cur_module)).arch;
    if a == TA_ppc64 || a == TA_ppc64le || a == TA_sparcv9 || a == TA_systemz { return if signed { AK_SExt } else { AK_ZExt }; }
    if a == TA_loongarch32 || a == TA_loongarch64 || a == TA_mips || a == TA_mipsel || a == TA_mips64 ||
       a == TA_mips64el || a == TA_riscv64 || a == TA_riscv64be { return AK_SExt; }
    return -1;
}
fn gcv_ext_ret(signed: bool) -> i64 {
    let a = triple_parse(tli_triple_str(cur_module)).arch;
    if a == TA_ppc64 || a == TA_ppc64le || a == TA_sparcv9 || a == TA_systemz { return if signed { AK_SExt } else { AK_ZExt }; }
    if a == TA_loongarch32 || a == TA_loongarch64 || a == TA_riscv64 || a == TA_riscv64be { return AK_SExt; }
    return -1;
}
// TLI->getAttrList(Ctx, ArgNos, Signed, Ret)
fn gcv_attr_list(nparams: i64, argnos: const i64[:], signed: bool, ret: bool) -> i32 {
    let ap = gcv_ext_param(signed);
    let ar = if ret { gcv_ext_ret(signed) } else { -1 };
    if ap < 0 && ar < 0 { return 0; }
    var sets: i32[>..<] = [];
    sets.push(0);
    sets.push(if ar >= 0 { aset_get([attr_enum(ar)]) } else { 0 });
    for k in nparams {
        var s: i32 = 0;
        if ap >= 0 { for x in argnos { if x == k { s = aset_get([attr_enum(ap)]); } } }
        sets.push(s);
    }
    return alist_get(sets);
}
fn gcv_add_call_param_attr(c: i32, k: i64, kind: i64) {
    let i = inst_of(c);
    insts[i].attrs = alist_set_param(insts[i].attrs, k, aset_with(alist_param(insts[i].attrs, k), attr_enum(kind)));
}

fn gcv_add_flush_before_fork_and_exec(m: i32) -> bool {
    var forks: i32[>..<] = [];
    var execs: i32[>..<] = [];
    var first_fn: i32 = -1;
    var f = modules[m].first_func;
    while f >= 0 {
        if first_fn < 0 { first_fn = f; }
        var bb = func_first_block(f);
        while bb >= 0 {
            var i = block_first(bb);
            while i >= 0 {
                if iop(i) == OP_CALL {
                    let callee = called_function(i);
                    if callee >= 0 {
                        let lf = tli_get_libfunc(callee);
                        if lf == LF_fork { forks.push(i); }
                        else if lf == LF_execl || lf == LF_execle || lf == LF_execlp || lf == LF_execv ||
                                lf == LF_execvp || lf == LF_execve || lf == LF_execvpe || lf == LF_execvP { execs.push(i); }
                    }
                }
                i = inst_next(i);
            }
            bb = block_next(bb);
        }
        f = globs[glob_of(f)].next;
    }
    let none: i32[0] = [];
    irb_prefixed = false;
    for c in forks {
        let parent = inst_parent(c);
        let next = inst_next(c);
        let fty = ty_func_of(T_I32, none[..], false);
        let gf = module_get_or_insert_function("__gcov_fork", fty, gcv_attr_list(0, [], true, true));
        // setCalledFunction(GCOVFork)
        set_op(c, nops(c) - 1, gf);
        insts[inst_of(c)].ty2 = fty;
        split_block(parent, next, "");
        inst_set_md(block_terminator(parent), 0, inst_get_md(c, 0));
    }
    for e in execs {
        let parent = inst_parent(e);
        let next = inst_next(e);
        let fty = ty_func_of(T_VOID, none[..], false);
        irb_set_before(e);
        let wf = module_get_or_insert_function("llvm_writeout_files", fty, 0);
        gcv_call(wf, fty, none[..]);
        let loc = inst_get_md(e, 0);
        irb_set_before(next);
        let rf = module_get_or_insert_function("llvm_reset_counters", fty, 0);
        let rc = gcv_call(rf, fty, none[..]);
        inst_set_md(rc, 0, loc);
        gcv_exec_blocks.push(parent);
        split_block(parent, next, "");
        inst_set_md(block_terminator(parent), 0, loc);
    }
    return forks.len > 0 || execs.len > 0;
}

// ---------------------------------------------------------------------------------------------
// emitProfileNotes

var gcv_version_str: u8[4] = [0, 0, 0, 0];
var gcv_file_checksums: u32[>..<];
var gcv_counters: i32[>..<];   // CountersBySP (the globals)

fn gcv_nosanitize(iv: i32) { let empty: i32[0] = []; inst_set_md(iv, MDK_NOSANITIZE, md_get(MK_TUPLE, -1, empty[..], false)); }

// functionHasLines(F, EndLine): (has, EndLine)
fn gcv_function_has_lines(fv: i32) -> bool, u32 {
    var bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            let loc = inst_get_md(i, 0);
            if loc >= 0 {
                let l = di_int(loc, "line");
                if l != 0 { return true, (l & 0xFFFFFFFF) as u32; }
            }
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    return false, 0;
}
// isUsingScopeBasedEH(F)
fn gcv_is_using_scope_based_eh(fv: i32) -> bool {
    if globs[glob_of(fv)].has_personality == 0 { return false; }
    return if_is_scoped_eh(strip_ptr_casts(op(fv, 0)));
}

fn gcv_emit_profile_notes(m: i32, cu_k: i64, has_exec_or_fork: bool) {
    let vs = gcv_default_version();
    for k in 4 { gcv_version_str[k] = vs[k]; }
    let c3 = gcv_version_str[0] as i64;
    let c2 = gcv_version_str[1] as i64;
    let c1 = gcv_version_str[2] as i64;
    var version = if c3 >= ('A' as i64) { (c3 - ('A' as i64)) * 100 + (c2 - ('0' as i64)) * 10 + c1 - ('0' as i64) }
                  else { (c3 - ('0' as i64)) * 10 + c1 - ('0' as i64) };
    if version < 111 {
        version = 111;
        let b11: const u8[:] = "B11*";
        for k in 4 { gcv_version_str[k] = b11[k]; }
    }
    var emit_gcda = true;
    var cus: i32[>..<] = [];
    for j in named_mds[cu_k].nops { cus.push(md_ops[named_mds[cu_k].ops + j]); }
    for cu in cus {
        if cu < 0 || mds[cu].kind != MK_DI || di_kind(cu) != DIK_COMPILEUNIT { fatal("insert-gcov-profiling: an llvm.dbg.cu operand that is not a DICompileUnit"); }
        if di_int(cu, "dwoId") != 0 { continue; }
        var edge_dest: u8[>..] = [];
        gcv_counters.clear();
        gcv_big = dl_big_endian;
        var ident: u32 = 0;
        var fns: i32[>..<] = [];
        var f0 = modules[m].first_func;
        while f0 >= 0 { fns.push(f0); f0 = globs[glob_of(f0)].next; }
        for fv in fns {
            let sp = func_subprogram(fv);
            if sp < 0 { continue; }
            let has, end_line = gcv_function_has_lines(fv);
            if !has { continue; }
            if gcv_is_using_scope_based_eh(fv) { continue; }
            if func_has_fn_attr(fv, AK_NoProfile) { continue; }
            if func_has_fn_attr(fv, AK_SkipProfile) { continue; }
            var line = gcv_sp_line(sp);
            let filename = gcv_get_filename(sp);
            tli_cur_fn = fv;
            bpi_get(fv);
            bfi_get(fv);
            gcv_split_indirectbr_critical_edges(fv);
            gcv_build_mst(fv);
            let n0 = gcv_e_src.len;
            for e in n0 {
                if has_exec_or_fork { gcv_e_inmst[e] = false; }
                gcv_e_place[e] = gcv_get_instr_bb(e);
            }
            let entry_block = func_entry(fv);
            let fk = gcv_new_function(fv, sp, end_line, ident);
            ident += 1;
            // erase_if(Removed || (!InMST && !Place)), then stable_partition by Place
            var keep_p: i32[>..<] = [];
            var keep_t: i32[>..<] = [];
            for e in gcv_e_src.len {
                if gcv_e_removed[e] || (!gcv_e_inmst[e] && gcv_e_place[e] < 0) { continue; }
                if gcv_e_place[e] >= 0 { keep_p.push(e as i32); } else { keep_t.push(e as i32); }
            }
            let measured = keep_p.len;
            for x in keep_t { keep_p.push(x); }
            gcv_permute_edges(keep_p[..]);
            for e in measured {
                gcv_e_srcn[e] = gcv_b_number[gcv_block_of(fk, gcv_e_src[e], true)];
                gcv_e_dstn[e] = gcv_b_number[gcv_block_of(fk, gcv_e_dst[e], false)];
            }
            gcv_stable_sort_edges(measured, 1);
            for e in gcv_e_src.len {
                let sb = gcv_block_of(fk, gcv_e_src[e], true);
                let db = gcv_block_of(fk, gcv_e_dst[e], false);
                gcv_add_arc(sb, gcv_b_number[db], if gcv_e_place[e] >= 0 { 0 } else { GCV_ARC_ON_TREE });
            }
            if !gcv_sp_artificial(sp) { gcv_add_line(gcv_block_of(fk, entry_block, true), filename[..], line); }
            var bb = func_first_block(fv);
            while bb >= 0 {
                let blk = gcv_block_of(fk, bb, true);
                var a = gcv_b_afirst[blk];
                while a >= 0 {
                    var idx = gcv_a_dst[a];
                    loop {
                        edge_dest.push((idx & 255) as u8);
                        idx = idx >> 8;
                        if idx == 0 { break; }
                    }
                    a = gcv_a_next[a];
                }
                var i = block_first(bb);
                while i >= 0 {
                    let loc = inst_get_md(i, 0);
                    if loc >= 0 {
                        let l = (di_int(loc, "line") & 0xFFFFFFFF) as u32;
                        if l != 0 && di_int(loc, "isImplicitCode") == 0 && line != l {
                            line = l;
                            let scope = di_slot(loc, "scope");
                            if sp == di_scope_subprogram(scope) {
                                let fnm = gcv_get_filename(scope);
                                gcv_add_line(blk, fnm[..], l);
                            }
                        }
                    }
                    i = inst_next(i);
                }
                line = 0;
                bb = block_next(bb);
            }
            if emit_gcda { gcv_insert_counters(m, measured); }
        }
        let stamp = gcv_jam_crc(edge_dest[..]);
        gcv_file_checksums.push(stamp);
        // Options.EmitNotes
        let notes = gcv_mangle_name(m, cu, true);
        if notes[..] == "-" { gcv_fail("a coverage notes file named '-' (stdout)"); }
        gcv_out.clear();
        if gcv_big { gcv_out.append("gcno"); for k in 4 { gcv_out.push(gcv_version_str[k]); } }
        else { gcv_out.append("oncg"); for k in 4 { gcv_out.push(gcv_version_str[3 - k]); } }
        gcv_write(stamp);
        gcv_write_string(".");
        gcv_write(0);
        for fk in gcv_f_sp.len { gcv_write_function(fk, stamp); }
        gcv_write(0);
        gcv_write(0);
        var err: u8[>..] = [];
        err.resize(512, 0);
        let r = goose_fs_write_file_errno(notes[..], gcv_out[..], err[..]);
        if r < 0 { fatal(str("opt: IO failure writing the coverage notes file ", notes[..])); }
        if r > 0 {
            inm_error(str("failed to open coverage notes file for writing: ", err[..r]));
            continue;
        }
        if emit_gcda {
            gcv_emit_global_constructor(m, cus[..]);
            emit_gcda = false;
        }
    }
}

fn gcv_is_xcoff() -> bool { triple_parse(tli_triple_str(cur_module)).fmt == TOF_XCOFF }

// the EmitGCDA part of emitProfileNotes for one function: __llvm_gcov_ctr and the counter updates
fn gcv_insert_counters(m: i32, measured: i64) {
    let cty = ty_array(T_I64, measured);
    if gcv_is_xcoff() { gcv_fail("XCOFF targets (__llvm_gcov_ctr_section, emitModuleInitFunctionPtrs)"); }
    let ctrs = san_new_gvar(m, cty, false, LK_INTERNAL, c_null(cty), "__llvm_gcov_ctr");
    gcv_counters.push(ctrs);
    let atomic = flag_bool("gcov-atomic-counter", false);
    irb_prefixed = false;
    for k in measured {
        let place = gcv_e_place[k];
        irb_dl = -1;
        irb_set_at(place, gcv_first_insertion_pt(place), true);
        let v = ce_gep(cty, ctrs, [c_int(T_I64, 0), c_int(T_I64, k)], GEP_INBOUNDS | GEP_NUSW, -1);
        var ins: i32 = -1;
        if atomic {
            let x = create_inst(OP_ATOMICRMW, T_I64, [v, c_int(T_I64, 1)]);
            let ii = inst_of(x);
            insts[ii].pred = 1;   // AtomicRMWInst::Add
            insts[ii].ord = 2;    // monotonic
            insts[ii].ss = -1;
            sr_set_inst_align(x, dl_store_size(T_I64));
            ins = irb_insert(x, "", false);
        } else {
            let old = irb_load(T_I64, v, dl_align(T_I64, true), false, "gcov_ctr", true);
            gcv_nosanitize(old);
            let nc = irb_binop(OP_ADD, old, c_int(T_I64, 1), "", false);
            ins = irb_store(nc, v, dl_align(T_I64, true), false);
        }
        gcv_nosanitize(ins);
    }
}

// createInternalFunction(FTy, Name, MangledType)
fn gcv_create_internal_function(m: i32, fty: i32, name: const u8[:], mangled: const u8[:]) -> i32 {
    let f = san_create_with_default_attr(m, fty, LK_INTERNAL, name);
    globs[glob_of(f)].unnamed = 2;
    ce_add_fn_attr(f, AK_NoUnwind);
    if mangled.len > 0 { gcv_set_kcfi_type(m, f, mangled); }
    return f;
}
// M->getFunction(Name): a function of that name, or -1
fn gcv_get_function(m: i32, name: const u8[:]) -> i32 {
    let v = symtab_lookup(modules[m].symtab, intern(name));
    if v >= 0 && vals[v].kind == VK_FUNC { return v; }
    return -1;
}
// BasicBlock::Create(Ctx, Name, F): appended
fn gcv_new_block_in(f: i32, name: const u8[:]) -> i32 {
    let bb = create_block_after(f, -1, name);
    globs[glob_of(f)].is_decl = 0;
    return bb;
}
// StructType::create(Elements, Name)
fn gcv_struct_create(elts: const i32[:], name: const u8[:]) -> i32 {
    let t = ty_named_struct(intern(name));
    let at = ints.len as i32;
    for e in elts { ints.push(e); }
    ty_set_body(t, at, elts.len, false);
    return t;
}
fn gcv_ret_void() { irb_insert(create_inst(OP_RET, T_VOID, []), "", false); }
fn gcv_br(d: i32) { irb_insert(create_inst(OP_BR, T_VOID, [d]), "", false); }
fn gcv_condbr(c: i32, t: i32, f: i32) { irb_insert(create_inst(OP_CONDBR, T_VOID, [c, t, f]), "", false); }
fn gcv_icmp_slt(a: i32, b: i32) -> i32 {
    let c = create_inst(OP_ICMP, T_I1, [a, b]);
    insts[inst_of(c)].pred = 40;   // ICMP_SLT
    return irb_insert(c, "", false);
}
// CreateStructGEP(Ty, Ptr, Idx, Name)
fn gcv_struct_gep(t: i32, p: i32, idx: i64, name: const u8[:]) -> i32 {
    return irb_gep(t, p, [c_int(T_I32, 0), c_int(T_I32, idx)], GEP_INBOUNDS | GEP_NUSW | GEP_NUW, name, name.len > 0);
}
fn gcv_load(t: i32, p: i32, name: const u8[:]) -> i32 { irb_load(t, p, dl_align(t, true), false, name, true) }

// emitGlobalConstructor(CountersBySP)
fn gcv_emit_global_constructor(m: i32, cus: const i32[:]) {
    let wf = gcv_insert_counter_writeout(m, cus);
    let rf = gcv_insert_reset(m);
    let none: i32[0] = [];
    let vft = ty_func_of(T_VOID, none[..], false);
    let f = gcv_create_internal_function(m, vft, "__llvm_gcov_init", "_ZTSFvvE");
    ce_add_fn_attr(f, AK_NoInline);
    let bb = gcv_new_block_in(f, "entry");
    irb_dl = -1;
    irb_set_end(bb);
    let pt = ty_ptr(0);
    let ift = ty_func_of(T_VOID, [pt, pt], false);
    let init = module_get_or_insert_function("llvm_gcov_init", ift, 0);
    gcv_call(init, ift, [wf, rf]);
    gcv_ret_void();
    san_append_to_global_array(m, "llvm.global_ctors", f, 0, -1);
}

// insertReset(CountersBySP)
fn gcv_insert_reset(m: i32) -> i32 {
    let none: i32[0] = [];
    let fty = ty_func_of(T_VOID, none[..], false);
    var rf = gcv_get_function(m, "__llvm_gcov_reset");
    if rf < 0 { rf = gcv_create_internal_function(m, fty, "__llvm_gcov_reset", "_ZTSFvvE"); }
    ce_add_fn_attr(rf, AK_NoInline);
    let entry = gcv_new_block_in(rf, "entry");
    irb_dl = -1;
    irb_set_end(entry);
    for gv in gcv_counters {
        let gt = globs[glob_of(gv)].vty;
        let size = types[gt].cnt * ty_bits(ty_scalar(types[gt].a)) / 8;
        let al = globs[glob_of(gv)].align as i64;
        let align: i64 = if al == 0 { 0 } else { (1 as i64) << ((al - 1) as u64) };
        irb_memset(gv, c_int(T_I8, 0), c_int(T_I64, size), align, false);
    }
    let rt = ty_fn_ret(globs[glob_of(rf)].vty);
    if rt == T_VOID { gcv_ret_void(); }
    else if types[rt].kind == TK_INT { irb_insert(create_inst(OP_RET, T_VOID, [c_int(rt, 0)]), "", false); }
    else { write_stderr("LLVM ERROR: invalid return type for __llvm_gcov_reset\n"); exit(1); }
    return rf;
}

// insertCounterWriteout(CountersBySP)
fn gcv_insert_counter_writeout(m: i32, cus: const i32[:]) -> i32 {
    let none: i32[0] = [];
    let vft = ty_func_of(T_VOID, none[..], false);
    var wf = gcv_get_function(m, "__llvm_gcov_writeout");
    if wf < 0 { wf = gcv_create_internal_function(m, vft, "__llvm_gcov_writeout", "_ZTSFvvE"); }
    ce_add_fn_attr(wf, AK_NoInline);
    let bb = gcv_new_block_in(wf, "entry");
    irb_dl = -1;
    irb_set_end(bb);
    let pt = ty_ptr(0);
    let i32t = T_I32;
    let sf_ty = ty_func_of(T_VOID, [pt, i32t, i32t], false);
    let start_file = module_get_or_insert_function("llvm_gcda_start_file", sf_ty, gcv_attr_list(3, [1, 2], false, false));
    let ef_ty = ty_func_of(T_VOID, [i32t, i32t, i32t], false);
    let emit_function = module_get_or_insert_function("llvm_gcda_emit_function", ef_ty, gcv_attr_list(3, [0, 1, 2], false, false));
    let ea_ty = ty_func_of(T_VOID, [i32t, pt], false);
    let emit_arcs = module_get_or_insert_function("llvm_gcda_emit_arcs", ea_ty, gcv_attr_list(2, [0], false, false));
    let summary_info = module_get_or_insert_function("llvm_gcda_summary_info", vft, 0);
    let end_file = module_get_or_insert_function("llvm_gcda_end_file", vft, 0);
    // (CUNodes is non-null: emitProfileNotes only runs with one)
    let sfa_ty = gcv_struct_create([pt, i32t, i32t], "start_file_args_ty");
    let efa_ty = gcv_struct_create([i32t, i32t, i32t], "emit_function_args_ty");
    let eaa_ty = gcv_struct_create([i32t, pt], "emit_arcs_args_ty");
    let fi_ty = gcv_struct_create([sfa_ty, i32t, pt, pt], "file_info");
    let version_be = ((gcv_version_str[0] as u32) << 24) | ((gcv_version_str[1] as u32) << 16) |
                     ((gcv_version_str[2] as u32) << 8) | (gcv_version_str[3] as u32);
    var file_infos: i32[>..<] = [];
    for cu, i in cus {
        if di_int(cu, "dwoId") != 0 { continue; }
        let gcda = gcv_mangle_name(m, cu, false);
        var cfg: u32 = 0;
        if gcv_file_checksums.len > 0 {
            if i >= gcv_file_checksums.len { gcv_fail("a module with more compile units than file checksums when the writeout is built (several compile units, or a DWO one first: LLVM reads FileChecksums past its end, uninitialized memory)"); }
            cfg = gcv_file_checksums[i];
        }
        let gs = inm_create_global_string(gcda[..], "", dl_globals_as);
        let sfa = c_aggregate(sfa_ty, [gs, c_int(i32t, version_be as i64), c_int(i32t, cfg as i64)]);
        var efs: i32[>..<] = [];
        var eas: i32[>..<] = [];
        for gv, j in gcv_counters {
            let fck: u32 = if gcv_f_cksum.len > 0 { gcv_f_cksum[j] } else { 0 };
            efs.push(c_aggregate(efa_ty, [c_int(i32t, j), c_int(i32t, fck as i64), c_int(i32t, cfg as i64)]));
            let arcs = types[globs[glob_of(gv)].vty].cnt;
            eas.push(c_aggregate(eaa_ty, [c_int(i32t, arcs), gv]));
        }
        let n = gcv_counters.len;
        let efa_arr = ty_array(efa_ty, n);
        let efa_gv = san_new_gvar(m, efa_arr, true, LK_INTERNAL, c_aggregate(efa_arr, efs), str("__llvm_internal_gcov_emit_function_args.", i));
        let eaa_arr = ty_array(eaa_ty, n);
        globs[glob_of(efa_gv)].unnamed = 2;
        let eaa_gv = san_new_gvar(m, eaa_arr, true, LK_INTERNAL, c_aggregate(eaa_arr, eas), str("__llvm_internal_gcov_emit_arcs_args.", i));
        globs[glob_of(eaa_gv)].unnamed = 2;
        file_infos.push(c_aggregate(fi_ty, [sfa, c_int(i32t, n), efa_gv, eaa_gv]));
    }
    if file_infos.len == 0 { gcv_ret_void(); return wf; }
    let fia_ty = ty_array(fi_ty, file_infos.len);
    let fia_gv = san_new_gvar(m, fia_ty, true, LK_INTERNAL, c_aggregate(fia_ty, file_infos), "__llvm_internal_gcov_emit_file_info");
    globs[glob_of(fia_gv)].unnamed = 2;
    let flh = gcv_new_block_in(wf, "file.loop.header");
    let clh = gcv_new_block_in(wf, "counter.loop.header");
    let fll = gcv_new_block_in(wf, "file.loop.latch");
    let exit_bb = gcv_new_block_in(wf, "exit");
    gcv_br(flh);
    irb_set_end(flh);
    let iv = irb_phi(i32t, 2, "file_idx");
    phi_add_incoming(iv, c_int(i32t, 0), bb);
    let zero = c_int(i32t, 0);
    let fip = irb_gep(fia_ty, fia_gv, [zero, iv], GEP_INBOUNDS | GEP_NUSW, "", false);
    let sfp = gcv_struct_gep(fi_ty, fip, 0, "start_file_args");
    let a0 = gcv_load(pt, gcv_struct_gep(sfa_ty, sfp, 0, ""), "filename");
    let a1 = gcv_load(i32t, gcv_struct_gep(sfa_ty, sfp, 1, ""), "version");
    let a2 = gcv_load(i32t, gcv_struct_gep(sfa_ty, sfp, 2, ""), "stamp");
    let sfc = gcv_call(start_file, sf_ty, [a0, a1, a2]);
    let ak = gcv_ext_param(false);
    if ak >= 0 { gcv_add_call_param_attr(sfc, 2, ak); }
    let num_ctrs = gcv_load(i32t, gcv_struct_gep(fi_ty, fip, 1, ""), "num_ctrs");
    let efa = gcv_load(pt, gcv_struct_gep(fi_ty, fip, 2, ""), "emit_function_args");
    let eaa = gcv_load(pt, gcv_struct_gep(fi_ty, fip, 3, ""), "emit_arcs_args");
    let enter = gcv_icmp_slt(zero, num_ctrs);
    gcv_condbr(enter, clh, fll);
    irb_set_end(clh);
    let jv = irb_phi(i32t, 2, "ctr_idx");
    phi_add_incoming(jv, zero, flh);
    let efp = irb_gep(efa_ty, efa, [jv], GEP_INBOUNDS | GEP_NUSW, "", false);
    let e0 = gcv_load(i32t, gcv_struct_gep(efa_ty, efp, 0, ""), "ident");
    let e1 = gcv_load(i32t, gcv_struct_gep(efa_ty, efp, 1, ""), "func_checkssum");
    let e2 = gcv_load(i32t, gcv_struct_gep(efa_ty, efp, 2, ""), "cfg_checksum");
    let efc = gcv_call(emit_function, ef_ty, [e0, e1, e2]);
    if ak >= 0 { gcv_add_call_param_attr(efc, 0, ak); gcv_add_call_param_attr(efc, 1, ak); gcv_add_call_param_attr(efc, 2, ak); }
    let eap = irb_gep(eaa_ty, eaa, [jv], GEP_INBOUNDS | GEP_NUSW, "", false);
    let c0 = gcv_load(i32t, gcv_struct_gep(eaa_ty, eap, 0, ""), "num_counters");
    let c1 = gcv_load(pt, gcv_struct_gep(eaa_ty, eap, 1, ""), "counters");
    let eac = gcv_call(emit_arcs, ea_ty, [c0, c1]);
    if ak >= 0 { gcv_add_call_param_attr(eac, 0, ak); }
    let next_jv = irb_binop(OP_ADD, jv, c_int(i32t, 1), "", false);
    let clc = gcv_icmp_slt(next_jv, num_ctrs);
    gcv_condbr(clc, clh, fll);
    phi_add_incoming(jv, next_jv, clh);
    irb_set_end(fll);
    gcv_call(summary_info, vft, none[..]);
    gcv_call(end_file, vft, none[..]);
    let next_iv = irb_binop(OP_ADD, iv, c_int(i32t, 1), "next_file_idx", true);
    let flc = gcv_icmp_slt(next_iv, c_int(i32t, file_infos.len));
    gcv_condbr(flc, flh, exit_bb);
    phi_add_incoming(iv, next_iv, fll);
    irb_set_end(exit_bb);
    gcv_ret_void();
    return wf;
}

// GCOVProfilerPass::run / GCOVProfiler::runOnModule
fn gcov_run(m: i32) -> u32 {
    let cu_k = dbgify_named_md_find(m, "llvm.dbg.cu");
    if cu_k < 0 { return PA_ALL; }
    gcv_exec_blocks.clear();
    gcv_file_checksums.clear();
    gcv_counters.clear();
    gcv_reset_notes();
    irb_set_prefix("");
    irb_prefixed = false;
    let has_exec_or_fork = gcv_add_flush_before_fork_and_exec(m);
    gcv_emit_profile_notes(m, cu_k, has_exec_or_fork);
    return PA_NONE;
}
