// MachineBranchProbabilityInfo and MachineBlockFrequencyInfo.
// Ported from llvm/lib/CodeGen/MachineBranchProbabilityInfo.cpp, MachineBasicBlock::getSuccProbability
// (MachineBasicBlock.cpp) and llvm/lib/CodeGen/MachineBlockFrequencyInfo.cpp. The frequency computation itself is
// BlockFrequencyInfoImpl<MachineBasicBlock>: block_freq.jai's bfi_calculate with `machine = true` (the same template
// in LLVM).
//
// One machine function at a time: `mbfi` (a *Bfi keyed by Mbb ids) is recomputed by mbfi_compute(), which also
// computes mdt and mloops. Passes that change the CFG and keep MBFI up to date use mbfi_set_block_freq (as
// MBFIWrapper / MachineBlockFrequencyInfo::setBlockFreq do).

mbfi: *Bfi;
mbfi_dense: [..] u64;   // mbfi's frequencies by block id (U64_MAX = not in the table): the hot lookups skip the hash

// BranchProbability(1, n)
mbpi_uniform :: (n: s64) -> u32 { return bp_make(1, cast(u64) n); }

// MachineBasicBlock::getSuccProbability(succ_begin() + k)
mbpi_get_edge_prob_idx :: (src: Mbb, k: s64) -> u32 {
    b := mbb(src);
    if b.succ_probs.count == 0 return mbpi_uniform(b.succs.count);
    p := b.succ_probs[k];
    if p != MBB_PROB_UNKNOWN return p;
    known := 0;
    sum: u32 = 0;
    for b.succ_probs if it != MBB_PROB_UNKNOWN { sum = bp_add(sum, it); known += 1; }
    return cast(u32) ((cast(u64) BP_D - sum) / cast(u64) (b.succ_probs.count - known));
}

// MachineBranchProbabilityInfo::getEdgeProbability(Src, Dst)
mbpi_get_edge_prob :: (src: Mbb, dst: Mbb) -> u32 {
    for mbb(src).succs if it == dst return mbpi_get_edge_prob_idx(src, it_index);
    // find() == succ_end(): LLVM would read past the end; never asked for non-edges
    fatal("mbpi_get_edge_prob: bb.% is not a successor of bb.%", mbb(dst).number, mbb(src).number);
    return 0;
}

mbpi_static_likely_prob: u32 = 80;    // -static-likely-prob
mbpi_profile_likely_prob: u32 = 51;   // -profile-likely-prob

// isEdgeHot
mbpi_is_edge_hot :: (src: Mbb, dst: Mbb) -> bool {
    return mbpi_get_edge_prob(src, dst) > bp_make(mbpi_static_likely_prob, 100);
}

// MachineBasicBlock::getIrrLoopHeaderWeight (copied from the IR block when the MBB was created)
mbb_irr_loop_header_weight :: (b: Mbb) -> (bool, u64) {
    ir_b := mbb(b).ir_block;
    if ir_b == NONE return false, 0;
    ok, w := block_irr_loop_header_weight(ir_b);
    return ok, w;
}

// MachineBlockFrequencyInfo::calculate (recomputes the dominator tree and loops it depends on)
mbfi_compute :: () {
    mdt_compute();
    mloop_compute();
    mbfi_compute_with_loops();
}
// MBFI only (mdt / mloops are current)
mbfi_compute_with_loops :: () {
    if mbfi bfi_free(mbfi);
    mbfi = null;
    mbfi_dense.count = 0;
    if mfn.first_block == MI_NONE return;
    mbfi = bfi_calculate(mfn.ir_func, null, mloops, machine = true);
    array_resize(*mbfi_dense, mfn.blocks.count, initialize = false);
    for * mbfi_dense it.* = 0xFFFF_FFFF_FFFF_FFFF;
    for f, b: mbfi.freq if b < mbfi_dense.count mbfi_dense[b] = f;
}

mbfi_get_block_freq :: (b: Mbb) -> u64 {
    if b < mbfi_dense.count { f := mbfi_dense[b]; if f != 0xFFFF_FFFF_FFFF_FFFF return f; }
    return bfi_get_block_freq(mbfi, b);
}
mbfi_entry_freq :: () -> u64 { return mbfi.entry_freq; }
mbfi_relative_to_entry :: (b: Mbb) -> float64 {
    return cast(float64) mbfi_get_block_freq(b) / cast(float64) mbfi_entry_freq();
}
mbfi_set_block_freq :: (b: Mbb, f: u64) {
    bfi_set_block_freq(mbfi, b, f);
    if b < mbfi_dense.count mbfi_dense[b] = f;
}

// -jai-print-mbfi: the MBFI printer's text (printBlockFreq relative to the entry), for checking against
// `llc -passes='print<machine-block-freq>'` on the same MIR
mbfi_print :: (sb: *String_Builder) {
    print_to_builder(sb, "Machine block frequency for machine function: %\n", mfn.name);
    print_to_builder(sb, "block-frequency-info: %\n", mfn.name);
    b := mfn.first_block;
    while b != MI_NONE {
        found, s := table_find(*mbfi.scaled, b);
        if !found s = sn_zero();
        print_to_builder(sb, " - BB%[]: float = %, int = %\n", mbb(b).number, sn_to_string(s.digits, s.scale, 5), mbfi_get_block_freq(b));
        b = mbb(b).next;
    }
    append(sb, "\n");
}
