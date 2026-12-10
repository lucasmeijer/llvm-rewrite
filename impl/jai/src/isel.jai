// The instruction-selection layer of the backend (see DESIGN.md "Backend"): SelectionDAGISel's matcher
// (isel_matcher.jai) over the DAG adaptor (isel_dag_api.jai), the X86 selector (isel_x86*.jai), the -O0 source
// list scheduler (isel_sched.jai) and InstrEmitter (isel_emit.jai).
#load "isel_dag_api.jai";
#load "isel_matcher.jai";
#load "isel_x86.jai";
#load "isel_x86_addr.jai";
#load "isel_x86_select.jai";
#load "isel_sched.jai";
#load "isel_emit.jai";
#load "isel_driver.jai";

// Not wired into llc yet: `llc -jai-isel-compile-check` only makes the compiler type-check this layer (Jai only
// checks reachable code). Remove once CodeGenAndEmitDAG is called from the llc driver.
isel_compile_check :: () {
    st: Isel_State;
    if st.dag == null return;
    isel_do_instruction_selection(*st);
    s := isel_schedule(*st);
    isel_emit_schedule(s, 0, MI_NONE);
}
