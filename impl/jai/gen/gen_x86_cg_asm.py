"""AsmWriter part of gen_x86_cg.py: X86GenAsmWriter.inc (AT&T, variant 0) -> src/cgt_x86_asm.jai.

Data: the mnemonic string blob (AsmStrs), the per-opcode OpInfo0/1/2 bit fields, the register name blob and
offsets. Code: printInstruction's fragment switches, translated statement by statement into
x86att_print_instruction (the operand printers it calls are hand-ported in cgt_x86_asm_printer.jai)."""
import re
from gen_x86_cg import rd, HEADER, write, arr, jstr

def c_strings(text):
    """Concatenate the C string literals of text (an initializer), decoding C escapes."""
    out = bytearray()
    for m in re.finditer(r'"((?:[^"\\]|\\.)*)"', text):
        s = m.group(1)
        i = 0
        while i < len(s):
            c = s[i]
            if c == '\\':
                n = s[i + 1]
                if n in '01234567':
                    j = i + 1
                    while j < len(s) and j < i + 4 and s[j] in '01234567': j += 1
                    out.append(int(s[i + 1:j], 8)); i = j; continue
                out.append({'t': 9, 'n': 10, '\\': 92, '"': 34, "'": 39}[n]); i += 2; continue
            out.extend(c.encode()); i += 1
    return bytes(out)

def block(t, start, end_pat=r'\n  \};'):
    i = t.index(start)
    j = re.compile(end_pat).search(t, i).start()
    return t[i + len(start):j]

def jlit(s):
    return jstr(s)

def translate_print_instruction(body):
    out = []
    lines = body.split('\n')
    indent = 1
    for ln in lines:
        st = ln.strip()
        if not st or st.startswith('//'): continue
        if st in ('O << "\\t";',) and indent == 1 and not out:
            out.append('    append(p.sb, "\\t");'); continue
        if st.startswith('auto MnemonicInfo') or st.startswith('O << MnemonicInfo.first') or st.startswith('uint64_t Bits = MnemonicInfo') or st.startswith('assert('):
            continue
        m = re.match(r'switch \(\(Bits >> (\d+)\) & (\d+)\) \{$', st)
        if m:
            out.append('    ' * indent + 'if (bits >> %s) & %s == {' % m.groups()); indent += 1; continue
        m = re.match(r'if \(\(Bits >> (\d+)\) & (\d+)\) \{$', st)
        if m:
            out.append('    ' * indent + 'if (bits >> %s) & %s {' % m.groups()); indent += 1; continue
        if st == '} else {':
            out.append('    ' * (indent - 1) + '} else {'); continue
        if st == '}':
            indent -= 1; out.append('    ' * indent + '}'); continue
        if st.startswith('default: llvm_unreachable'):
            continue
        m = re.match(r'case (\d+):$', st)
        if m:
            out.append('    ' * (indent - 1) + '  case %s;' % m.group(1)); continue
        if st == 'break;': continue
        if st == 'return;':
            out.append('    ' * indent + 'return;'); continue
        m = re.match(r'O << "((?:[^"\\]|\\.)*)";$', st)
        if m:
            out.append('    ' * indent + 'append(p.sb, "%s");' % m.group(1)); continue
        m = re.match(r"O << '(.)';$", st)
        if m:
            out.append('    ' * indent + 'append(p.sb, "%s");' % m.group(1)); continue
        m = re.match(r'(print\w+)\(MI, (?:Address, )?(\d+), O\);$', st)
        if m:
            out.append('    ' * indent + 'x86att_%s(p, %s);' % m.groups()); continue
        raise Exception('gen_asm: untranslated printInstruction statement: ' + st)
    return '\n'.join(out)

def gen_asm():
    t = rd('X86GenAsmWriter.inc')
    asmstrs = c_strings(block(t, 'static const char AsmStrs[] = {', r'\n  \};'))
    op0 = [int(x) for x in re.findall(r'^\s+(\d+)U,\t//', block(t, 'static const uint32_t OpInfo0[] = {'), re.M)]
    op1 = [int(x) for x in re.findall(r'^\s+(\d+)U,\t//', block(t, 'static const uint16_t OpInfo1[] = {'), re.M)]
    op2 = [int(x) for x in re.findall(r'^\s+(\d+)U,\t//', block(t, 'static const uint8_t OpInfo2[] = {'), re.M)]
    assert len(op0) == len(op1) == len(op2)
    gi = t.index('const char *X86ATTInstPrinter::getRegisterName')
    regstrs = c_strings(block(t[gi:], 'static const char AsmStrs[] = {', r'\n  \};'))
    regoff = [int(x) for x in re.findall(r'\d+', block(t[gi:], 'static const uint16_t RegAsmOffset[] = {'))]
    pi = t.index('void X86ATTInstPrinter::printInstruction(')
    pi = t.index('{\n', pi) + 2
    pj = t.index('\n}\n', pi)
    code = translate_print_instruction(t[pi:pj])
    o = [HEADER % 'X86GenAsmWriter.inc (AT&T syntax, variant 0)']
    o.append('// X86ATTInstPrinter tables: mnemonics (X86_ASM_STRS + OpInfo bit fields), register names, and the generated\n')
    o.append('// printInstruction. The operand printers it calls are in cgt_x86_asm_printer.jai.\n\n')
    o.append('X86_ASM_STRS :: ' + arr('u8', list(asmstrs), 40) + ';\n')
    o.append('X86_ASM_OP_INFO0 :: ' + arr('u32', op0, 16) + ';\n')
    o.append('X86_ASM_OP_INFO1 :: ' + arr('u16', op1, 24) + ';\n')
    o.append('X86_ASM_OP_INFO2 :: ' + arr('u8', op2, 32) + ';\n')
    o.append('X86_ASM_REG_STRS :: ' + arr('u8', list(regstrs), 40) + ';\n')
    o.append('// getRegisterName(Reg) = X86_ASM_REG_STRS + X86_ASM_REG_OFFSETS[Reg - 1] (NUL-terminated).\n')
    o.append('X86_ASM_REG_OFFSETS :: ' + arr('u16', regoff, 24) + ';\n\n')
    o.append('''// X86ATTInstPrinter::getMnemonic: (mnemonic, Bits); the mnemonic is "" when Bits == 0.
x86att_get_mnemonic :: (opc: u32) -> string, u64 {
    bits: u64 = X86_ASM_OP_INFO0[opc];
    bits |= (cast(u64) X86_ASM_OP_INFO1[opc]) << 32;
    bits |= (cast(u64) X86_ASM_OP_INFO2[opc]) << 48;
    if bits == 0 return "", 0;
    return cstr_at(X86_ASM_STRS, cast(s64) (bits & 32767) - 1), bits;
}
// X86ATTInstPrinter::getRegisterName ("eax", no '%').
x86att_register_name :: (reg: u32) -> string {
    assert(reg > 0 && reg < X86.NUM_TARGET_REGS, "x86att_register_name: invalid register %", reg);
    return cstr_at(X86_ASM_REG_STRS, X86_ASM_REG_OFFSETS[reg - 1]);
}
#scope_file
cstr_at :: (blob: [] u8, off: s64) -> string {
    s: string;
    s.data = blob.data + off;
    n := 0;
    while s.data[n] != 0 n += 1;
    s.count = n;
    return s;
}
#scope_export

// X86ATTInstPrinter::printInstruction (generated).
x86att_print_instruction :: (p: *X86_Att_Printer) {
    mnemonic, bits := x86att_get_mnemonic(p.mi.opcode);
    if bits == 0 fatal("x86att_print_instruction: cannot print instruction %", x86_opcode_name(p.mi.opcode));
''')
    o.append('    _ = mnemonic;\n' if False else '')
    o.append(code.replace('    append(p.sb, "\\t");', '    append(p.sb, "\\t");\n    append(p.sb, mnemonic);', 1) + '\n}\n')
    write('cgt_x86_asm.jai', ''.join(o))
