// The -O0 machine pipeline after instruction selection (DESIGN.md "Backend: -O0 machine passes"):
// PHI elimination, two-address, RegAllocFast, PEI + X86FrameLowering, post-RA pseudo expansion.
#load "ra_mir.jai";
#load "ra_phi_two_addr.jai";
#load "ra_regalloc_fast.jai";
#load "ra_pei.jai";
#load "ra_post_ra.jai";
#load "ra_mir_parse.jai";
#load "ra_fp_stackifier.jai";
#load "ra_cfi_inserter.jai";
#load "ra_mi_queries.jai";
// L5 register allocation infrastructure (jai_l5_liveness)
#load "ra_slot_indexes.jai";
#load "ra_live_range.jai";
#load "ra_live_intervals.jai";
#load "ra_live_variables.jai";
#load "ra_coalescer.jai";
#load "ra_x86_commute.jai";
#load "ra_two_address.jai";
#load "ra_phi_elim.jai";
#load "ra_l5_misc.jai";
#load "ra_sched_all.jai";   // the machine scheduler
#load "ra_l5_driver.jai";
#load "ra_greedy_all.jai";   // greedy register allocation (jai_l5_greedy)
