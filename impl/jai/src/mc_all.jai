// Machine analyses (mc_*) and the post-RA machine passes of llc -O2 (pr_*; L5.post-ra)
#load "mc_loops.jai";
#load "mc_bfi.jai";
#load "pr_driver.jai";
#load "mc_branch.jai";
#load "pr_machine_cp.jai";
#load "pr_branch_folder.jai";
#load "pr_break_false_deps.jai";
#load "pr_block_placement.jai";
#load "pr_tail_dup.jai";
#load "pr_shrink_wrap.jai";
#load "pr_live_phys.jai";
#load "pr_late_cleanup.jai";
#load "pr_postra_sink.jai";
#load "pr_machine_licm.jai";
#load "pr_fixup_bw.jai";
#load "pr_exec_domain.jai";
#load "pr_fixup_lea.jai";
