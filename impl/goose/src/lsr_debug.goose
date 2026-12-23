// -debug-only=loop-reduce traces for the LoopStrengthReduce port: the lines LLVM's assertions build prints
// (LSRInstance::print_uses, Formula::print, Cost::print, the chosen solution). Release LLVM rejects
// -debug-only, so no test uses it; it is for reading the port's decisions next to the LLVM source.
import std;
import ir;
import flags;
import scev;
import lsr;
import lsr_solve;

var lsr_dbg_on: bool = false;
fn lsr_dbg_init() {
    lsr_dbg_on = false;
    if !flag_given("debug-only") { return; }
    let s = flag_str("debug-only");
    let w = "loop-reduce";
    var i: i64 = 0;
    while i + w.len <= s.len {
        var m = true;
        for k in w.len { if s[i + k] != w[k] { m = false; break; } }
        if m && (i == 0 || s[i - 1] == ',') && (i + w.len == s.len || s[i + w.len] == ',') { lsr_dbg_on = true; }
        i++;
    }
}
fn lsr_dbg_flush() { if errbuf.len > 0 { write_stderr(errbuf); errbuf.clear(); } }

// Formula::print
fn lsr_dbg_formula(f: LF) {
    var first = true;
    if f.gv >= 0 { errs("reg("); errs_operand(f.gv, sc_fv, false); errs(")"); first = false; }
    if f.boff != 0 { if !first { errs(" + "); } first = false; errs_int(f.boff); }
    for k in f.n { if !first { errs(" + "); } first = false; errs("reg("); sc_print(lf_reg(f, k)); errs(")"); }
    if f.scale != 0 {
        if !first { errs(" + "); }
        first = false;
        errs_int(f.scale);
        errs("*reg(");
        if f.sreg >= 0 { sc_print(f.sreg); } else { errs("<unknown>"); }
        errs(")");
    }
    if f.unf != 0 { if !first { errs(" + "); } errs("imm("); errs_int(f.unf); errs(")"); }
}
// LSRUse::print
fn lsr_dbg_use(u: i64) {
    let x = lsr_uses[u];
    errs("LSR Use: Kind=");
    if x.kind == LU_BASIC { errs("Basic"); }
    else if x.kind == LU_SPECIAL { errs("Special"); }
    else if x.kind == LU_ICMPZERO { errs("ICmpZero"); }
    else {
        errs("Address of ");
        if x.mty == T_VOID || x.mty < 0 { errs("void"); } else { sc_errs_type(x.mty); }
        errs(" in addrspace(");
        errs_int(x.mas);
        errs(")");
    }
    errs(", Offsets={");
    for k in lu_nfx(u) {
        if k > 0 { errs(","); }
        errs_int(lsr_fx[lu_fxi(u, k)].off);
    }
    errs("}");
    if x.all_out { errs(", all-fixups-outside-loop"); }
}
// print_uses
fn lsr_dbg_uses(title: const u8[:]) {
    if !lsr_dbg_on { return; }
    errs(title);
    errs("\n");
    for u in lsr_uses.len {
        errs("  ");
        lsr_dbg_use(u);
        errs("\n");
        for k in lu_nf(u) {
            errs("    ");
            lsr_dbg_formula(lu_f(u, k));
            errs("\n");
        }
    }
    lsr_dbg_flush();
}
// Cost::print
fn lsr_dbg_cost(c: LsrCost) {
    if c.insns != 0 { errs_int(c.insns as i64); errs(if c.insns == 1 { " instruction " } else { " instructions " }); }
    errs_int(c.nregs as i64);
    errs(if c.nregs == 1 { " reg" } else { " regs" });
    if c.addrec != 0 { errs(", with addrec cost "); errs_int(c.addrec as i64); }
    if c.ivmuls != 0 { errs(", plus "); errs_int(c.ivmuls as i64); errs(if c.ivmuls == 1 { " IV mul" } else { " IV muls" }); }
    if c.baseadds != 0 { errs(", plus "); errs_int(c.baseadds as i64); errs(if c.baseadds == 1 { " base add" } else { " base adds" }); }
    if c.scale != 0 { errs(", plus "); errs_int(c.scale as i64); errs(" scale cost"); }
    if c.imm != 0 { errs(", plus "); errs_int(c.imm as i64); errs(" imm cost"); }
    if c.setup != 0 { errs(", plus "); errs_int(c.setup as i64); errs(" setup cost"); }
}
// Solve's report
fn lsr_dbg_solution() {
    if !lsr_dbg_on { return; }
    if lsr_sol.len == 0 { errs("\nNo Satisfactory Solution\n"); lsr_dbg_flush(); return; }
    errs("\nThe chosen solution requires ");
    lsr_dbg_cost(lsr_sol_cost);
    errs(":\n");
    for u in lsr_uses.len {
        errs("  ");
        lsr_dbg_use(u);
        errs("\n    ");
        lsr_dbg_formula(lsr_sol[u]);
        errs("\n");
    }
    lsr_dbg_flush();
}
