// -time-passes (llvm/lib/IR/PassTimingInfo.cpp, TimePassesHandler), for profiling only: CPU time per pass name,
// with LLVM's nesting rule (a pass's time excludes the passes nested in it: starting a pass pauses the running one).
// Unlike LLVM, analyses are not timed separately: an analysis computed on demand is charged to the pass that asked.
// The report goes to stderr; its layout is ours (LLVM's is not compared by any check).

tp_libc :: #system_library "libc";
Tp_Timespec :: struct { sec: s64; nsec: s64; }
tp_clock_gettime :: (clk: s32, ts: *Tp_Timespec) -> s32 #foreign tp_libc "clock_gettime";
TP_CLOCK_PROCESS_CPUTIME_ID :: 2;

time_passes := false;

Tp_Entry :: struct { name: string; ns: s64; runs: s64; temp_peak: s64; }   // temp_peak: temporary storage high-water mark at the end of a run
tp_entries: [..] Tp_Entry;
tp_index: Table(string, s64);
tp_stack: [..] s64;      // entry indices of the running passes, innermost last
tp_last: s64;            // clock at the last push/pop

tp_now :: () -> s64 {
    ts: Tp_Timespec;
    tp_clock_gettime(TP_CLOCK_PROCESS_CPUTIME_ID, *ts);
    return ts.sec * 1_000_000_000 + ts.nsec;
}

tp_begin :: (name: string) {
    now := tp_now();
    if tp_stack.count tp_entries[tp_stack[tp_stack.count - 1]].ns += now - tp_last;
    key := bisect_pass_name(name);
    found, idx := table_find(*tp_index, key);
    if !found {
        idx = tp_entries.count;
        array_add(*tp_entries, .{name = copy_string(key), ns = 0, runs = 0});
        table_set(*tp_index, tp_entries[idx].name, idx);
    }
    tp_entries[idx].runs += 1;
    array_add(*tp_stack, idx);
    ptemp_state.high_water = 0;   // (a reset between passes records the previous pass's peak)
    tp_last = now;
}

tp_end :: () {
    now := tp_now();
    e := *tp_entries[tp_stack[tp_stack.count - 1]];
    e.ns += now - tp_last;
    if context.temporary_storage e.temp_peak = max(e.temp_peak, context.temporary_storage.high_water_mark + max(ptemp_state.bytes, ptemp_state.high_water));
    ptemp_state.high_water = 0;
    tp_rss_trace(e.name);
    tp_stack.count -= 1;
    tp_last = now;
}

tp_report :: () {
    if !time_passes return;
    order := NewArray(tp_entries.count, s64,, allocator = temp);
    for 0..tp_entries.count - 1 order[it] = it;
    // insertion sort by time, descending (few dozen entries)
    for i: 1..order.count - 1 {
        j := i;
        while j > 0 && tp_entries[order[j - 1]].ns < tp_entries[order[j]].ns { order[j - 1], order[j] = order[j], order[j - 1]; j -= 1; }
    }
    total: s64 = 0;
    for tp_entries total += it.ns;
    sb: String_Builder;
    print_to_builder(*sb, "===-- jai -time-passes: CPU seconds per pass (nested passes excluded; analyses charged to the caller), peak temp storage of one run --===\n");
    for order {
        e := tp_entries[it];
        print_to_builder(*sb, "  % s %  % runs  % MB temp  %\n", formatFloat(cast(float64) e.ns / 1000000000.0, width = 9, trailing_width = 4),
            formatFloat(100.0 * cast(float64) e.ns / cast(float64) max(total, 1), width = 5, trailing_width = 1), formatInt(e.runs, minimum_digits = 6, padding = #char " "),
            formatInt(e.temp_peak / (1024 * 1024), minimum_digits = 5, padding = #char " "), e.name);
    }
    print_to_builder(*sb, "  %  total\n", formatFloat(cast(float64) total / 1000000000.0, width = 9, trailing_width = 4));
    write_string(builder_to_string(*sb), to_standard_error = true);
}

// JAI_RSS_TRACE=1 with -time-passes (profiling only): after every pass that raised the peak RSS (ru_maxrss) by more
// than 1 MB, print the peak, the pass, temp in use and glibc's heap counters (mallinfo2: arena, in use, free, mmap).
tp_c_getenv :: (name: *u8) -> *u8 #foreign tp_libc "getenv";
tp_c_getrusage :: (who: s32, buf: *u8) -> s32 #foreign tp_libc "getrusage";
tp_c_mallinfo2 :: (out: *u64) #foreign tp_libc "mallinfo2";   // struct mallinfo2 (10 size_t) returned via hidden pointer
tp_rss_last: s64;
tp_value_col_bytes :: () -> s64 {
    return size_of(Value_Kind) + size_of(Type_Id) + size_of(string) + size_of(Use_Id) * 2 + 4 * 4;
}
tp_rss_on: s64 = -1;
tp_rss_trace :: (name: string) {
    if tp_rss_on < 0 tp_rss_on = ifx tp_c_getenv("JAI_RSS_TRACE") then 1 else 0;
    if !tp_rss_on return;
    ru: [144] u8;   // struct rusage: ru_maxrss (KB) at offset 32
    tp_c_getrusage(0, ru.data);
    rss := (cast(*s64) (ru.data + 32)).* * 1024;
    if rss > tp_rss_last + 1024 * 1024 {
        mi: [10] u64;
        tp_c_mallinfo2(mi.data);
        MB :: 1024 * 1024;
        print("RSS % MB (+% MB) after %: temp % MB, heap arena % MB, in use % MB, free % MB, mmap % MB\n", rss / MB,
            (rss - tp_rss_last) / MB, name, ptemp_state.bytes / MB, mi[0] / MB, mi[7] / MB, mi[8] / MB, mi[4] / MB, to_standard_error = true);
        print("    values %/% (% B each), uses %/% (% B each), inst rows %/%\n", ir.v_kind.count, ir.v_kind.allocated,
            tp_value_col_bytes(), ir.u_val.count, ir.u_val.allocated, 5 * size_of(Value_Id), ir.insts.count, ir.insts.allocated,
            to_standard_error = true);
        tp_rss_last = rss;
    }
}
