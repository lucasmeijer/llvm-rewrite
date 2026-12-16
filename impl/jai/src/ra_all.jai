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
