// The abstract attributes of llvm/lib/Transforms/IPO/OpenMPOpt.cpp (AAICVTracker, AAExecutionDomain,
// AAHeapToShared, AAKernelInfo, AAFoldRuntimeCall) and OpenMPOpt::registerAAs / registerAAsForFunction.
import std;
import ir;
import irutil;
import calls;
import instinfo;
import gen_omp_kinds;
import attributor;
import attributor_query;
import attributor_aas;
import openmp_opt;

// OpenMPOpt::registerAAs
recursive fn omp_register_aas(is_module_pass: bool) {
    if omp_scc.len == 0 { return; }
    if is_module_pass && omp_is_device() { omp_fail("the device AAs (AAKernelInfo, AAFoldRuntimeCall)"); }
    // Create CallSite AA for all Getters.
    if omp_deduce_icv_values {
        for idx in ICV_COUNT - 1 {
            let gr = ICV_GETTERS[idx];
            omp_foreach_use(gr) { u, caller =>
                let ci = omp_call_if_regular_call_use(u, gr);
                if ci >= 0 { atr_get_aa(AAK_ICV_TRACKER, irp_cs_function(ci), -1, DEP_REQUIRED); }
                false
            };
        }
    }
    if !omp_is_device() { return; }
    omp_fail("the device AAs (AAExecutionDomain, AAHeapToShared)");
}
// OpenMPOpt::registerAAsForFunction (the InitializationCallback)
recursive fn omp_register_aas_for_function(f: i32) {
    omp_fail("registerAAsForFunction");
}
