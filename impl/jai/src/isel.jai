// The instruction-selection layer of the backend (see DESIGN.md "Backend"): SelectionDAGISel's matcher
// (isel_matcher.jai) over the DAG adaptor (isel_dag_api.jai), the X86 selector (isel_x86*.jai), the -O0 source
// list scheduler (isel_sched.jai) and InstrEmitter (isel_emit.jai).
#load "isel_dag_api.jai";
#load "isel_matcher.jai";
#load "isel_x86.jai";
#load "isel_x86_addr.jai";
#load "isel_x86_select.jai";
#load "isel_sched.jai";
#load "isel_unfold.jai";
#load "isel_emit.jai";
#load "isel_driver.jai";
#load "isel_function.jai";

// A test driver, not an LLVM tool (run bin/opt under the name jai-isel-selftest; `-trace` prints the matcher's
// steps): selects, schedules and emits hand-built DAGs (isel_driver.jai). It also keeps this layer type-checked
// until the llc driver calls it.
isel_selftest_main :: (args: [] string) {
    tool_name = "jai-isel-selftest";
    for args if it == "-trace" isel_trace = true;
    isel_selftest();
}
