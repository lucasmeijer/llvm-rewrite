// DAGCombiner skeleton and the legalization sequence of SelectionDAGISel::CodeGenAndEmitDAG.
// Ports the driver shape of llvm/lib/CodeGen/SelectionDAG/DAGCombiner.cpp (Run: worklist over all nodes, dead-node
// removal) — no combines are ported yet. llc -O0 runs the combiner with OptLevel None, which still folds; at -O0
// our output only has to *behave* like LLVM's after instruction selection, so a missing combine costs code quality,
// never correctness. Combines that LLVM relies on for correctness (none known at -O0) must be added here.

// CombineLevel
Xl_Combine_Level :: enum u8 { BeforeLegalizeTypes; AfterLegalizeTypes; AfterLegalizeVectorOps; AfterLegalizeDAG; }

xl_dag_combine :: (dag: *Sel_Dag, st: *X86_Lowering, level: Xl_Combine_Level) {
    // DAGCombiner::Run: visit every node (combine(N)); nothing to combine yet. Dead nodes go away as in LLVM.
    sd_remove_dead_nodes(dag);
}

// The legalization part of SelectionDAGISel::CodeGenAndEmitDAG (no LegalizeVectorOps yet: vectors fail loudly in
// the type legalizer).
xl_legalize_and_combine :: (dag: *Sel_Dag, st: *X86_Lowering) {
    xl_dag_combine(dag, st, .BeforeLegalizeTypes);
    changed := xl_legalize_types(dag, st);
    dag.new_nodes_must_have_legal_types = true;
    if changed xl_dag_combine(dag, st, .AfterLegalizeTypes);
    xl_legalize_dag(dag, st);
    xl_dag_combine(dag, st, .AfterLegalizeDAG);
}
