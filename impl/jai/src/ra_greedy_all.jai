// The greedy register allocator and its helpers (llc -O1+; DESIGN.md "Backend: greedy register allocation").
#load "ra_greedy_base.jai";
#load "ra_tii_queries.jai";
#load "ra_spill_weights.jai";
#load "ra_lre.jai";
#load "ra_inline_spiller.jai";
#load "ra_fold_memory.jai";
#load "ra_hoist_spills.jai";
#load "ra_split_kit.jai";
#load "ra_greedy_split.jai";
#load "ra_greedy.jai";
#load "ra_vrm_rewriter.jai";
#load "ra_stack_slot_coloring.jai";
