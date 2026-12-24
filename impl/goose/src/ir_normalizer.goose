// IRNormalizer: port of llvm/lib/Transforms/Utils/IRNormalizer.cpp (hash_16_bytes, runOnFunction,
// nameFunctionArguments, nameBasicBlocks, nameInstruction, sortCommutativeOperands, nameAsInitialInstruction,
// nameAsRegularInstruction, foldInstructionName, reorderInstructions, reorderDefinition,
// reorderInstructionOperandsByNames, reorderPHIIncomingValues, collectOutputInstructions, isOutput,
// isInitialInstruction, hasOnlyImmediateOperands, getOutputFootprint, IRNormalizerPass::run) and
// parseIRNormalizerPassOptions (llvm/lib/Passes/PassBuilder.cpp). Value::printAsOperand(OS, false) is printer.goose's
// put_operand; an operand that needs a slot number (an unnamed global or local, metadata) fails loudly.
import std;
import ir;
import irutil;
import instinfo;
import calls;
import pm;
import gen_iids;
import printer;
import instident;
import ic_combining;
import stdsort;

// IRNormalizerOptions: bit 0 PreserveOrder, 1 RenameAll, 2 FoldPreOutputs, 3 ReorderOperands
var irn_preserve_order: bool = false;
var irn_rename_all: bool = true;
var irn_fold_pre_outputs: bool = true;
var irn_reorder_operands: bool = true;
let IRN_MAGIC: u64 = 0x6acaa36bef8325c5;

fn irn_perr(p: const u8[:]) { write_stderr(str("opt: invalid normalize pass parameter '", p, "'\n")); exit(1); }
// parseIRNormalizerPassOptions(Params)
fn irn_parse_options(ps0: const u8[:]) -> i32 {
    var po = false; var ra = true; var fo = true; var ro = true;
    var ps = ps0;
    while ps.len > 0 {
        var j: i64 = 0;
        while j < ps.len && ps[j] != ';' { j++; }
        var pn = ps[..j];
        ps = if j < ps.len { ps[j + 1..] } else { ps[ps.len..] };
        var en = true;
        if starts_with(pn, "no-") { en = false; pn = pn[3..]; }
        if pn == "preserve-order" { po = en; }
        else if pn == "rename-all" { ra = en; }
        else if pn == "fold-all" { fo = en; }
        else if pn == "reorder-operands" { ro = en; }
        else { irn_perr(pn); }
    }
    var a: i32 = 0;
    if po { a |= 1; }
    if ra { a |= 2; }
    if fo { a |= 4; }
    if ro { a |= 8; }
    return a;
}

fn irn_hash_16_bytes(low: u64, high: u64) -> u64 {
    let k: u64 = 0x9ddfea08eb382d69;
    var a = (low ^ high) * k;
    a ^= a >> 47;
    var b = (high ^ a) * k;
    b ^= b >> 47;
    b = b * k;
    return b;
}
// std::to_string(Hash).substr(0, 5)
fn irn_hash5(h: u64, out: u8[>..]&) {
    var s: u8[>..] = [];
    format_u64_dec(s, h);
    let n = if s.len < 5 { s.len } else { 5 };
    out.append(s[..n]);
}

// isOutput(I)
fn irn_is_output(i: i32) -> bool { inst_may_have_side_effects(i) || iop(i) == OP_RET }

// Value::printAsOperand(OS, /*PrintType=*/false)
fn irn_print_as_operand(v: i32, dst: u8[>..]&) {
    let k = vals[v].kind;
    if k == VK_MDVAL { fatal("IRNormalizer: printAsOperand of a metadata operand is not ported yet"); }
    if vals[v].name < 0 && (is_global(v) || !is_constant(v)) && k != VK_INLINEASM {
        fatal("IRNormalizer: printAsOperand of an unnamed value (a slot number) is not ported yet");
    }
    let mark = out_len();
    put_operand(v, false);
    // without a module, LLVM's TypePrinting names an unnamed struct type by its address ("type 0x...")
    if find(out_slice(mark), "type <unknown>") >= 0 { fatal("IRNormalizer: printAsOperand of a constant with an unnamed struct type (LLVM prints its address) is not supported"); }
    dst.append(out_slice(mark));
    out_truncate(mark);
}
fn out_len() -> i64 { out.len }
fn out_slice(m: i64) -> const u8[:] { out[m..] }
fn out_truncate(m: i64) { out.resize(m); }

// Strings (SmallString) and their order: byte-wise, then length
var irn_strs: u8[>..];
fn irn_str_lt(a0: i64, a1: i64, b0: i64, b1: i64) -> bool {
    let la = a1 - a0;
    let lb = b1 - b0;
    let n = if la < lb { la } else { lb };
    for k in n {
        let x = irn_strs[a0 + k];
        let y = irn_strs[b0 + k];
        if x != y { return x < y; }
    }
    return la < lb;
}

fn irn_is_commutative(i: i32) -> bool { ii_is_commutative(i) }

// sortCommutativeOperands(I, Operands) over string runs (at[k], at[k + 1])
fn irn_sort_commutative_strs(i: i32, at: i64[>..<]&) {
    if !(irn_is_commutative(i) && at.len / 2 >= 2) { return; }
    // llvm::sort of the first two
    if irn_str_lt(at[2], at[3], at[0], at[1]) {
        let a = at[0]; let b = at[1];
        at[0] = at[2]; at[1] = at[3];
        at[2] = a; at[3] = b;
    }
}
fn irn_join_ops(at: i64[>..<]&, out: u8[>..]&) {
    out.push('(');
    var k: i64 = 0;
    while k < at.len {
        out.append(irn_strs[at[k]..at[k + 1]]);
        if k + 2 < at.len { out.append(", "); }
        k += 2;
    }
    out.push(')');
}

// getOutputFootprint(I, Visited): SetVector<int> (insertion order, no duplicates)
var irn_fp_visited = hm_new();
var irn_fp: i64[>..<];
recursive fn irn_output_footprint(i: i32) {
    if hm_has(irn_fp_visited, i as u64) { return; }
    hm_put(irn_fp_visited, i as u64, 1);
    if irn_is_output(i) {
        let fv = block_func(inst_parent(i));
        var count: i64 = 0;
        var bb = func_first_block(fv);
        while bb >= 0 {
            var e = block_first(bb);
            while e >= 0 {
                if e == i {
                    var dup = false;
                    for x in irn_fp { if x == count { dup = true; } }
                    if !dup { irn_fp.push(count); }
                }
                count++;
                e = inst_next(e);
            }
            bb = block_next(bb);
        }
        return;
    }
    var u = vals[i].first_use;
    while u >= 0 {
        let nx = uses[u].next;
        let us = uses[u].user;
        if is_inst(us) { irn_output_footprint(us); }
        u = nx;
    }
}

var irn_named = hm_new();     // NamedInstructions

// nameAsInitialInstruction(I)
fn irn_name_as_initial(i: i32) {
    if vals[i].ty == T_VOID { return; }
    if !(vals[i].name < 0 || irn_rename_all) { return; }
    let base = irn_strs.len;
    var at: i64[>..<] = [];
    for k in nops(i) {
        let o = op(i, k);
        if vals[o].kind == VK_FUNC { continue; }
        let s0 = irn_strs.len;
        irn_print_as_operand(o, irn_strs);
        at.push(s0); at.push(irn_strs.len);
    }
    irn_sort_commutative_strs(i, at);
    var h = IRN_MAGIC;
    h = irn_hash_16_bytes(h, iop(i) as u64);
    hm_clear(irn_fp_visited);
    irn_fp.clear();
    irn_output_footprint(i);
    for x in irn_fp { h = irn_hash_16_bytes(h, ((x as i32) as i64) as u64); }
    var nm: u8[>..] = [];
    nm.append("vl");
    irn_hash5(h, nm);
    if iop(i) == OP_CALL {
        let f = called_function(i);
        if f >= 0 { nm.append(val_name(f)); }
    }
    irn_join_ops(at, nm);
    set_name(i, nm);
    irn_strs.resize(base);
}

// nameAsRegularInstruction(I)
recursive fn irn_name_as_regular(i: i32) {
    // the operands are named first (recursively), then their names are read
    for k in nops(i) { let o = op(i, k); if is_inst(o) { irn_name_instruction(o); } }
    let base = irn_strs.len;
    var at: i64[>..<] = [];
    for k in nops(i) {
        let o = op(i, k);
        let s0 = irn_strs.len;
        if is_inst(o) { irn_strs.append(val_name(o)); }
        else if vals[o].kind != VK_FUNC { irn_print_as_operand(o, irn_strs); }
        else { continue; }
        at.push(s0); at.push(irn_strs.len);
    }
    irn_sort_commutative_strs(i, at);
    var h = IRN_MAGIC;
    h = irn_hash_16_bytes(h, iop(i) as u64);
    var opc: i64[>..<] = [];
    for k in nops(i) { let o = op(i, k); if is_inst(o) { opc.push(iop(o)); } }
    if irn_is_commutative(i) && opc.len >= 2 && opc[1] < opc[0] { let t = opc[0]; opc[0] = opc[1]; opc[1] = t; }
    for c in opc { h = irn_hash_16_bytes(h, ((c as i32) as i64) as u64); }
    var nm: u8[>..] = [];
    nm.append("op");
    irn_hash5(h, nm);
    if iop(i) == OP_CALL {
        let f = called_function(i);
        if f >= 0 { nm.append(val_name(f)); }
    }
    irn_join_ops(at, nm);
    if (vals[i].name < 0 || irn_rename_all) && vals[i].ty != T_VOID { set_name(i, nm); }
    irn_strs.resize(base);
}

// isInitialInstruction(I): users and only non-instruction operands
fn irn_is_initial(i: i32) -> bool {
    if vals[i].first_use < 0 { return false; }
    for k in nops(i) { if is_inst(op(i, k)) { return false; } }
    return true;
}

// nameInstruction(I)
recursive fn irn_name_instruction(i: i32) {
    if hm_has(irn_named, i as u64) { return; }
    hm_put(irn_named, i as u64, 1);
    if irn_is_initial(i) { irn_name_as_initial(i); } else { irn_name_as_regular(i); }
}

// foldInstructionName(I)
fn irn_fold_name(i: i32) {
    if !irn_fold_pre_outputs {
        var u = vals[i].first_use;
        while u >= 0 { let us = uses[u].user; if is_inst(us) && irn_is_output(us) { return; } u = uses[u].next; }
    }
    if irn_is_output(i) || !starts_with(val_name(i), "op") { return; }
    let base = irn_strs.len;
    var at: i64[>..<] = [];
    for k in nops(i) {
        let o = op(i, k);
        if !is_inst(o) { continue; }
        let n = val_name(o);
        let normal = starts_with(n, "op") || starts_with(n, "vl");
        let s0 = irn_strs.len;
        irn_strs.append(if normal && n.len > 7 { n[..7] } else { n });
        at.push(s0); at.push(irn_strs.len);
    }
    irn_sort_commutative_strs(i, at);
    var nm: u8[>..] = [];
    let own = val_name(i);
    nm.append(if own.len > 7 { own[..7] } else { own });
    irn_join_ops(at, nm);
    set_name(i, nm);
    irn_strs.resize(base);
}

// reorderDefinition(Definition, TopologicalSort, Visited)
var irn_ro_visited = hm_new();
var irn_topo: i32[>..<];
recursive fn irn_reorder_definition(d: i32) {
    if hm_has(irn_ro_visited, d as u64) { return; }
    hm_put(irn_ro_visited, d as u64, 1);
    let bb = inst_parent(d);
    let first = ic::first_non_phi_or_dbg_or_alloca(bb);
    if first < 0 { return; }
    if comes_before(d, first) { return; }
    for k in nops(d) {
        let o = op(d, k);
        if is_inst(o) && inst_parent(o) == bb { irn_reorder_definition(o); }
    }
    if is_terminator(d) { return; }
    if iop(d) == OP_CALL {
        if insts[inst_of(d)].pred == 2 { return; }   // musttail
        let id = inst_iid(d) as i64;
        if id == IID_experimental_deoptimize || id == IID_experimental_convergence_entry || id == IID_experimental_convergence_loop { return; }
    }
    if iop(d) == OP_BITCAST {
        let c = op(d, 0);
        if is_inst(c) && iop(c) == OP_CALL && insts[inst_of(c)].pred == 2 { return; }
    }
    irn_topo.push(d);
}

// reorderInstructions(F)
fn irn_reorder_instructions(fv: i32) {
    var bb = func_first_block(fv);
    while bb >= 0 {
        irn_topo.clear();
        hm_clear(irn_ro_visited);
        var i = block_first(bb);
        while i >= 0 {
            let n = inst_next(i);
            if irn_is_output(i) || is_terminator(i) { irn_reorder_definition(i); }
            i = n;
        }
        i = block_first(bb);
        while i >= 0 {
            let n = inst_next(i);
            if !hm_has(irn_ro_visited, i as u64) { irn_reorder_definition(i); }
            i = n;
        }
        // std::stack: top first
        var k = irn_topo.len;
        while k > 0 {
            k--;
            let x = irn_topo[k];
            var first = ic::first_non_phi_or_dbg_or_alloca(bb);
            if first >= 0 && iop(first) == OP_CALL {
                let id = inst_iid(first) as i64;
                if id == IID_experimental_convergence_entry || id == IID_experimental_convergence_loop { first = inst_next(first); }
            }
            if first < 0 { fatal("internal: IRNormalizer: no insertion point to reorder before"); }
            // moveBefore(itself) changes nothing
            if first != x { inst_move_before(x, first); }
        }
        bb = block_next(bb);
    }
}

// reorderInstructionOperandsByNames(I)
fn irn_reorder_operands_by_names(i: i32) {
    let base = irn_strs.len;
    var at: i64[>..<] = [];
    var vs: i32[>..<] = [];
    for k in nops(i) {
        let o = op(i, k);
        let s0 = irn_strs.len;
        if is_inst(o) { irn_strs.append(val_name(o)); } else { irn_print_as_operand(o, irn_strs); }
        at.push(s0); at.push(irn_strs.len);
        vs.push(o);
    }
    // sortCommutativeOperands over pair<std::string, Value *>: the string, then the pointer
    if irn_is_commutative(i) && vs.len >= 2 {
        let lt = irn_str_lt(at[2], at[3], at[0], at[1]);
        let gt = irn_str_lt(at[0], at[1], at[2], at[3]);
        if !lt && !gt && vs[0] != vs[1] { fatal("IRNormalizer: two different operands print the same (pointer order) is not supported"); }
        if lt { let t = vs[0]; vs[0] = vs[1]; vs[1] = t; }
    }
    for k in nops(i) { set_op(i, k, vs[k]); }
    irn_strs.resize(base);
}

// reorderPHIIncomingValues(Phi)
fn irn_reorder_phi(p: i32) {
    var bs: i32[>..<] = [];
    var vs: i32[>..<] = [];
    for k in nops(p) {
        let b = phi_block(p, k);
        bs.push(b);
        vs.push(phi_value_for_block_first(p, b));
    }
    var idx: i64[>..<] = [];
    for k in bs.len { idx.push(k); }
    std_sort(idx, 0, idx.len) { a, b => irn_name_lt(bs[a], bs[b]) };
    for k in idx.len {
        phi_set_block(p, k, bs[idx[k]]);
        set_op(p, k, vs[idx[k]]);
    }
}
// StringRef operator<
fn irn_name_lt(a: i32, b: i32) -> bool {
    let x = val_name(a);
    let y = val_name(b);
    let n = if x.len < y.len { x.len } else { y.len };
    for k in n { if x[k] != y[k] { return x[k] < y[k]; } }
    return x.len < y.len;
}
fn phi_value_for_block_first(p: i32, b: i32) -> i32 { for k in nops(p) { if phi_block(p, k) == b { return op(p, k); } } return -1; }

// IRNormalizerPass::run(F, AM)
fn ir_normalizer_run(fv: i32, arg: i32) -> u32 {
    irn_preserve_order = (arg & 1) != 0;
    irn_rename_all = (arg & 2) != 0;
    irn_fold_pre_outputs = (arg & 4) != 0;
    irn_reorder_operands = (arg & 8) != 0;
    hm_clear(irn_named);
    irn_strs.clear();
    // nameFunctionArguments(F)
    var ac: i64 = 0;
    for k in func_nargs(fv) {
        let a = func_arg(fv, k);
        if irn_rename_all || vals[a].name < 0 {
            var nm: u8[>..] = [];
            format(nm, "a", ac);
            set_name(a, nm);
            ac++;
        }
    }
    // nameBasicBlocks(F)
    var bb = func_first_block(fv);
    while bb >= 0 {
        var h = IRN_MAGIC;
        var i = block_first(bb);
        while i >= 0 { if irn_is_output(i) { h = irn_hash_16_bytes(h, iop(i) as u64); } i = inst_next(i); }
        if irn_rename_all || vals[bb].name < 0 {
            var nm: u8[>..] = [];
            nm.append("bb");
            irn_hash5(h, nm);
            set_name(bb, nm);
        }
        bb = block_next(bb);
    }
    // collectOutputInstructions(F)
    var outs: i32[>..<] = [];
    bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 { if irn_is_output(i) { outs.push(i); } i = inst_next(i); }
        bb = block_next(bb);
    }
    if !irn_preserve_order { irn_reorder_instructions(fv); }
    for o in outs { irn_name_instruction(o); }
    bb = func_first_block(fv);
    while bb >= 0 {
        var i = block_first(bb);
        while i >= 0 {
            if !irn_preserve_order {
                if irn_reorder_operands { irn_reorder_operands_by_names(i); }
                if iop(i) == OP_PHI { irn_reorder_phi(i); }
            }
            irn_fold_name(i);
            i = inst_next(i);
        }
        bb = block_next(bb);
    }
    return PA_CFG;
}
