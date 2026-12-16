// Test driver for the L5 register-allocation passes (not an LLVM tool): with -jai-ra-mir=<MIR file>,
// `-jai-run-pass=p1,p2,...` (mi_llc.jai / ra_mir_parse.jai) runs the named passes on each parsed function, like `llc -run-pass=p1,p2,...` does on
// MIR input, then prints the MIR. The pseudo pass `print<live-intervals>` prints LiveIntervals in the format of
// `llc -passes='print<live-intervals>'` (the INTERVALS part) instead.
//
//   llc -O2 in.ll -jai-ra-mir=<llc -O2 -stop-after=X output> -jai-run-pass=livevars,phi-node-elimination -o -

// one -jai-run-pass name that is not an Mi_Pass; returns true when the function's output was written already
ra_l5_run_pass :: (p: string, sb: *String_Builder) -> bool {
    if p == {
        case "print<live-intervals>";
            lis_analyze();
            print_to_builder(sb, "Live intervals for machine function: %:\n", mfn.name);
            append(sb, lis_print_llvm());
            return true;
        case "debug"; ra_l5_debug = true;
        case "print<live-intervals-current>";   // the incrementally maintained LiveIntervals (no recompute), with
            // the slot indexes renumbered densely (as a fresh SlotIndexes would) so they compare with print<live-intervals>
            sl_pack_dense_for_print();
            print_to_builder(sb, "Live intervals for machine function: %:\n", mfn.name);
            append(sb, lis_print_llvm());
            return true;
        case "slot-indexes"; sl_analyze();
        case "liveintervals"; lis_analyze();
        case "livevars"; lv_analyze();
        case "register-coalescer"; lis_analyze(); ra_register_coalescer_run();
        case "machine-scheduler"; lis_analyze(); ra_machine_scheduler_run();
        case "phi-node-elimination-lv"; ra_phi_elimination_lv_run();   // needs livevars first
        case "twoaddressinstruction-lv"; ra_two_address_lv_run();      // needs livevars first
        case;
            if !ra_greedy_driver_pass(p) ra_fatal(tprint("-jai-run-pass: unknown pass %", p));   // ra_greedy.jai
    }
    return false;
}

// printRegUnit: the unit's root register names, '~'-joined
lis_print_reg_unit :: (unit: u32) -> string {
    roots := lis_reg_unit_roots(unit);
    s := "";
    for roots s = ifx it_index == 0 then x86_reg_name(it) else tprint("%~%", s, x86_reg_name(it));
    return s;
}

// LiveIntervals::print, the INTERVALS part
lis_print_llvm :: () -> string {
    sb: String_Builder; sb.allocator = temp;
    append(*sb, "********** INTERVALS **********\n");
    for lr, u: lis.reg_unit_ranges if lr print_to_builder(*sb, "% %\n", lis_print_reg_unit(cast(u32) u), lr_print(lr));
    for li: lis.vreg_intervals if li {
        print_to_builder(*sb, "%1%2 %3  weight:%4\n", "%", mreg_virt_index(li.reg), lr_print(li), lis_format_weight(li.weight));
    }
    append(*sb, "RegMasks:");
    for lis.reg_mask_slots print_to_builder(*sb, " %", si_print(it));
    append(*sb, "\n");
    return builder_to_string(*sb);
}

// raw_ostream << float: "%e" (6 digits after the point)
lis_format_weight :: (w: float32) -> string {
    if w == HUGE_VALF return "inf";
    if w == 0 return "0.000000e+00";
    v := cast(float64) w;
    e := 0;
    a := ifx v < 0 then -v else v;
    while a >= 10 { a /= 10; e += 1; }
    while a < 1 { a *= 10; e -= 1; }
    m := formatFloat(ifx v < 0 then -a else a, trailing_width = 6, zero_removal = .NO);
    if begins_with(tprint("%", m), "10.") { a /= 10; e += 1; m = formatFloat(ifx v < 0 then -a else a, trailing_width = 6, zero_removal = .NO); }
    return tprint("%1e%2%3", m, ifx e < 0 then "-" else "+", formatInt(ifx e < 0 then -e else e, minimum_digits = 2));
}
ra_l5_debug := false;

// renumber the index list 0, 16, 32, ... skipping entries of removed instructions (debug printing only)
sl_pack_dense_for_print :: () {
    is_block_entry: [..] bool; is_block_entry.allocator = temp; array_resize(*is_block_entry, sli.entries.count);
    for r: sli.mbb_ranges { if si_is_valid(r.start) is_block_entry[si_entry(r.start)] = true; if si_is_valid(r.end) is_block_entry[si_entry(r.end)] = true; }
    e := sli.head;
    i: u32 = 0;
    while e != MI_NONE {
        if sli.entries[e].mi != MI_NONE || is_block_entry[e] { sli.entries[e].index = i * SI_INSTR_DIST; i += 1; }
        else sli.entries[e].index = (i - 1) * SI_INSTR_DIST + 1 * 4;   // a removed instruction: just after its predecessor
        e = sli.entries[e].next;
    }
}
