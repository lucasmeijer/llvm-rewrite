// The pre-RA machine scheduler (jai_l5_liveness). TargetSchedModel (tsm_*, cgt_x86_sched_model.jai), the DAG builder
// and LiveIntervals::handleMove are always loaded; the scheduler proper (ra_sched_pressure.jai, ra_sched_generic.jai)
// needs the pressure-set tables cgt_x86_pressure.jai (jai_l5_ssa) and is a stub that fails loudly until they land.
#load "cgt_x86_sched_model.jai";
#load "ra_sched_dag.jai";
#load "ra_lis_handle_move.jai";
ra_machine_scheduler_run :: () { ra_fatal("unsupported: the machine scheduler is not built yet (needs cgt_x86_pressure.jai)"); }
pd_init :: (n: s64) {}
rp_build_hook :: (id: u32, m: Mi) {}
