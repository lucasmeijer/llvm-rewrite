// SSA machine passes of llc -O1+ (DESIGN.md "Backend / SSA machine passes")
#load "ms_core.jai";
#load "ms_tii.jai";
#load "ms_peephole.jai";
#load "ms_cse.jai";
#load "ms_licm.jai";
#load "ms_sink.jai";
#load "ms_split_edge.jai";
#load "ms_x86_misc.jai";
#load "ms_flags_copy.jai";
#load "ms_stack_coloring.jai";
#load "ms_fold.jai";
#load "ms_copy_rewrite.jai";
#load "ms_ssa_updater.jai";
#load "ms_call_frame_opt.jai";
#load "ms_combiner.jai";
#load "ms_cmov.jai";
#load "ms_cycles.jai";
