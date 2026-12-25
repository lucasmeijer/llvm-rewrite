// print<predicate-info>: port of PredicateInfoPrinterPass and PredicateInfoAnnotatedWriter
// (llvm/lib/Transforms/Utils/PredicateInfo.cpp) with replaceCreatedSSACopys, over predinfo.goose's PredicateInfo.
import std;
import ir;
import irutil;
import instinfo;
import analyses;
import domtree;
import printer;
import flags;
import memoryssa;
import predinfo;

// Value::print of an instruction (the operand form for an argument), without the newline
fn pdp_value_str(v: i32, s: u8[>..]&) {
    let mark = out.len;
    if is_inst(v) { print_inst(v); } else { put_operand(v, true); }
    var end = out.len;
    while end > mark && out[end - 1] == '\n' { end--; }
    s.append(out[mark..end]);
    out.resize(mark);
}
// Value::printAsOperand(OS, PrintType)
fn pdp_operand_str(v: i32, with_ty: bool, s: u8[>..]&) {
    let mark = out.len;
    put_operand(v, with_ty);
    s.append(out[mark..]);
    out.resize(mark);
}

// PredicateInfoPrinterPass::run
fn predicate_info_print(fv: i32) {
    errs("PredicateInfo for function: ");
    errs(val_name(fv));
    errs("\n");
    pi_reset();
    dt_get(fv, DT_DOM);
    pi_build(fv);
    // the annotations (emitInstructionAnnot), with the slots of the function as it is now
    let md_mark = md_order.len;
    let as_mark = as_order.len;
    slots_begin(fv);
    var line: u8[>..] = [];
    var copies: i32[>..<] = [];
    each_inst(fv) { i => if pi_info_for(i) >= 0 { copies.push(i); } };
    for c in copies {
        let x = pis[pi_info_for(c)];
        line.clear();
        if x.kind == PT_BRANCH {
            line.append(str("; branch predicate info { TrueEdge: ", if x.true_edge { 1 } else { 0 }, " Comparison:"));
            pdp_value_str(x.cond, line);
            line.append(" Edge: [");
            pdp_operand_str(x.from, true, line);
            line.push(',');
            pdp_operand_str(x.to, true, line);
            line.push(']');
        } else if x.kind == PT_SWITCH {
            line.append("; switch predicate info { CaseValue: ");
            pdp_value_str(x.case_val, line);
            line.append(" Edge: [");
            pdp_operand_str(x.from, true, line);
            line.push(',');
            pdp_operand_str(x.to, true, line);
            line.push(']');
        } else {
            line.append("; assume predicate info {");
            if x.kind == PT_BUNDLE_ASSUME { line.append(" Attribute: nonnull"); }
            else { line.append(" Comparison:"); pdp_value_str(x.cond, line); }
        }
        line.append(", RenamedOp: ");
        pdp_operand_str(x.renamed, false, line);
        line.append(" }\n");
        pr_annot_set(c, line);
    }
    slots_end();
    // F.print(OS, &Writer)
    slots_begin(fv);
    slots_end();
    if mssa_have_numbered_structs() { type_finder(globs[glob_of(fv)].module); }
    let mark = out.len;
    pr_annot_on = true;
    print_function(fv);
    pr_annot_on = false;
    errbuf.append(out[mark..]);
    out.resize(mark);
    pr_annot_reset();
    while md_order.len > md_mark { mdslot[md_order[md_order.len - 1]] = -1; md_order.resize(md_order.len - 1); }
    while as_order.len > as_mark { asslot[as_order[as_order.len - 1]] = -1; as_order.resize(as_order.len - 1); }
    // replaceCreatedSSACopys
    for c in copies {
        rauw(c, op(c, 0));
        inst_erase_from_parent(c);
    }
    pi_reset();
}
