// STUB until jai_cg_tables' X86 instruction printer (cgt_x86_asm_printer.jai) is on main; then opt.jai loads
// mi_mc_lower.jai instead of this file.
asm_emit_target_instruction :: (i: Mi) {
    fatal("unsupported: emitting % (the X86 instruction printer is not wired yet)", mi_target_opcode_name(mi(i).opcode));
}
