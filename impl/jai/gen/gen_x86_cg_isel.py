"""DAG-ISel part of gen_x86_cg.py: X86GenDAGISel.inc -> src/cgt_x86_isel.jai.

The MatcherTable / OperandLists bytes are taken by compiling the .inc's array initializers with clang++ against
LLVM's headers (so every TARGET_VAL / MVT / OPFL expression is evaluated exactly as LLVM does) and dumping them.
CheckPatternPredicate is translated to Jai; the node predicates, complex patterns and SDNodeXForms are listed
with their C++ bodies (as comments) for the isel layer to implement as switches."""
import os, re, subprocess
from gen_x86_cg import rd, LLVM, INC, SRC, HEADER, jn, parse_enum, enum_body, write, arr, strip_comments

BUILD_INC = '/persistent/llvm-rewrite/llvm-assert-src/build/include'   # llvm/Config/*.h (any LLVM 23 build)

def matcher_bytes():
    t = rd('X86GenDAGISel.inc')
    lines = t.split('\n')
    s = next(i for i, l in enumerate(lines) if 'static const uint8_t MatcherTable[] = {' in l)
    e = next(i for i, l in enumerate(lines) if '}; // Total Array size is' in l)
    s2 = next(i for i, l in enumerate(lines) if 'static const uint8_t OperandLists[] = {' in l)
    e2 = next(i for i in range(s2, len(lines)) if lines[i].startswith('  };'))
    work = '/tmp/jai_cg_tables/mt'
    os.makedirs(work, exist_ok=True)
    cpp = ['#include "llvm/CodeGen/SelectionDAGISel.h"', '#include <cstdio>',
           '#define GET_INSTRINFO_ENUM', '#include "X86GenInstrInfo.inc"',
           '#define GET_REGINFO_ENUM', '#include "X86GenRegisterInfo.inc"',
           '#define GET_SDNODE_ENUM', '#include "X86GenSDNodeInfo.inc"',
           'using namespace llvm;', 'struct T : SelectionDAGISel {', 'static void dump(const char *dir) {',
           '#define TARGET_VAL(X) X & 255, unsigned(X) >> 8',
           '#define COVERAGE_IDX_VAL(X) X & 255, (unsigned(X) >> 8) & 255, (unsigned(X) >> 16) & 255, (unsigned(X) >> 24) & 255']
    cpp += lines[s:e + 1] + lines[s2:e2 + 1]
    cpp += ['  char p[4096]; snprintf(p, sizeof p, "%s/matcher.bin", dir); FILE *o = fopen(p, "wb"); fwrite(MatcherTable, 1, sizeof MatcherTable, o); fclose(o);',
            '  snprintf(p, sizeof p, "%s/oplists.bin", dir); o = fopen(p, "wb"); fwrite(OperandLists, 1, sizeof OperandLists, o); fclose(o);',
            '}', '};', 'namespace llvm { int EnableABIBreakingChecks; int DisableABIBreakingChecks; }',
            'int main(int argc, char **argv) { T::dump(argv[1]); }']
    open(work + '/mt.cpp', 'w').write('\n'.join(cpp))
    subprocess.check_call(['clang++', '-std=c++17', '-O0', '-w', '-I', LLVM + '/include', '-I', BUILD_INC, '-I', INC,
                           work + '/mt.cpp', '-o', work + '/mt'])
    subprocess.check_call([work + '/mt', work])
    return open(work + '/matcher.bin', 'rb').read(), open(work + '/oplists.bin', 'rb').read()

def func_body(t, sig):
    i = t.index(sig)
    i = t.index('\n{\n', i) + 3
    j = t.index('\n}\n', i)
    return t[i:j]

def pp_expr(e, have_st, have_fld):
    def sub(m):
        name = m.group(1)
        if name == 'isCallingConvWin64': return m.group(0)
        if name in have_st: return 'st_%s(c.st)' % name
        if name.startswith('has') and ('Has' + name[3:]) in have_fld: return 'xs_has(c.st, X86FLD_Has%s)' % name[3:]
        return 'x86pp_%s(c)' % name
    e = e.replace('Subtarget->getFrameLowering()->hasFP(*MF)', 'c.frame_has_fp')
    e = re.sub(r'Subtarget->(\w+)\(\)', sub, e)
    e = e.replace('Subtarget->isCallingConvWin64(MF->getFunction().getCallingConv())', 'Subtarget->isCallingConvWin64(c.calling_conv)')
    e = re.sub(r'Subtarget->isCallingConvWin64\(c\.calling_conv\)', 'x86pp_isCallingConvWin64(c, c.calling_conv)', e)
    e = e.replace('shouldOptForSize(MF)', 'c.opt_for_size')
    e = e.replace('MF->getFunction().hasMinSize()', 'c.min_size')
    e = e.replace('MF->getFunction().getCallingConv()', 'c.calling_conv')
    e = e.replace('MF->getFunction().getParent()->getModuleFlag("import-call-optimization")', 'c.module_flag_import_call_optimization')
    e = e.replace('TM.isPositionIndependent()', 'c.position_independent')
    e = e.replace('TM.getCodeModel()', 'c.code_model')
    e = re.sub(r'CodeModel::(\w+)', r'CodeModel.\1', e)
    e = re.sub(r'CallingConv::(\w+)', r'CallingConv.\1', e)
    if re.search(r'->|::|MF\b|TM\.', e): raise Exception('gen_isel: untranslated pattern predicate: ' + e)
    return e

def gen_isel():
    t = rd('X86GenDAGISel.inc')
    mt, ol = matcher_bytes()
    srcs = ''.join(open(os.path.join(SRC, f)).read() for f in ('x86_lowering.jai', 'tti_x86.jai', 'gen_x86_tti.jai'))
    have_st = set(re.findall(r'^st_(\w+) ::', srcs, re.M))
    have_fld = set(re.findall(r'^X86FLD_(\w+) ::', srcs, re.M))
    h = open(LLVM + '/include/llvm/CodeGen/SelectionDAGISel.h').read()
    opcs = parse_enum(enum_body(h, r'enum BuiltinOpcodes \{'))
    opfl = parse_enum(enum_body(h, r'\n  enum \{\s*OPFL_None'))
    o = [HEADER % 'X86GenDAGISel.inc; include/llvm/CodeGen/SelectionDAGISel.h']
    o.append('''// The X86 DAG instruction selector's data: SelectionDAGISel::BuiltinOpcodes (OPC.*), the OPFL flags, the
// MatcherTable and OperandLists bytes exactly as X86GenDAGISel.inc (TARGET_VAL = 2 bytes little endian of LLVM's
// ISD / X86ISD / X86 numbers, MVTs as LLVM's SimpleValueType numbers, VBR-encoded), CheckPatternPredicate
// translated, and the lists of node predicates / complex patterns / SDNodeXForms that the isel layer implements.

// SelectionDAGISel::BuiltinOpcodes
OPC :: struct {
''')
    for n, v in opcs: o.append('    %s :: %d;\n' % (n[4:] if n.startswith('OPC_') else n, v))
    o.append('}\n// SelectionDAGISel OPFL_* (MorphNodeTo / EmitNode flags)\nOPFL :: struct {\n')
    for n, v in opfl: o.append('    %s :: %d;\n' % (n[5:], v))
    o.append('}\n\n')
    o.append('X86_MATCHER_TABLE :: ' + arr('u8', list(mt), 40) + ';\n\n')
    o.append('X86_MATCHER_OPERAND_LISTS :: ' + arr('u8', list(ol), 40) + ';\n\n')
    # --- pattern predicates
    pb = func_body(t, 'CheckPatternPredicate(unsigned PredNo) const\n')
    cases = re.findall(r'^  case (\d+): return (.*);$', pb, re.M)
    o.append('''// What CheckPatternPredicate reads besides the subtarget (X86DAGToDAGISel's MF / TM state), filled by the
// isel layer once per function.
X86_Pattern_Pred_Ctx :: struct {
    st: *X86_Lowering;
    opt_for_size: bool;              // shouldOptForSize(MF)
    min_size: bool;                  // MF->getFunction().hasMinSize()
    calling_conv: u32;               // MF->getFunction().getCallingConv()
    module_flag_import_call_optimization: bool;
    position_independent: bool;      // TM.isPositionIndependent()
    code_model: u32;                 // TM.getCodeModel() (CodeModel.*)
    frame_has_fp: bool;              // Subtarget->getFrameLowering()->hasFP(*MF)
    reloc_static: bool;              // TM.getRelocationModel() == Reloc::Static (isLegalToCallImmediateAddr)
}
// namespace CodeModel (include/llvm/Support/CodeGen.h)
CodeModel :: struct { Tiny :: 0; Small :: 1; Kernel :: 2; Medium :: 3; Large :: 4; }

// X86DAGToDAGISel::CheckPatternPredicate (generated). Subtarget queries without an st_* / X86FLD_* equivalent are
// x86pp_<name>(c) (cgt_x86_isel_api.jai).
x86_check_pattern_predicate :: (c: *X86_Pattern_Pred_Ctx, pred_no: u32) -> bool {
    if pred_no == {
''')
    hooks = set()
    for n, e in cases:
        je = pp_expr(e, have_st, have_fld)
        hooks.update(re.findall(r'x86pp_(\w+)', je))
        o.append('      case %s; return %s;\n' % (n, je))
    o.append('    }\n    fatal("x86_check_pattern_predicate: invalid predicate % in table", pred_no);\n    return false;\n}\n')
    o.append('X86_NUM_PATTERN_PREDICATES :: %d;\n\n' % len(cases))
    # --- node predicates
    nb = func_body(t, 'CheckNodePredicate(SDValue Op, unsigned PredNo) const\n')
    o.append('// X86DAGToDAGISel::CheckNodePredicate(Op, PredNo): the isel layer implements these. Names and C++ bodies:\n')
    names = []
    for m in re.finditer(r'^  case (\d+): \{\n(.*?)\n  \}\n', nb, re.M | re.S):
        body = m.group(2)
        preds = re.findall(r'// (Predicate_\w+)', body)
        code = '\n'.join(l for l in body.split('\n') if l.strip() and not l.strip().startswith('// Predicate_') and l.strip() not in ('SDNode *N = Op.getNode();', '(void)N;'))
        names.append((int(m.group(1)), preds))
        o.append('//   %s: %s\n' % (m.group(1), ', '.join(preds)))
        for l in code.split('\n'): o.append('//       %s\n' % l.strip())
    o.append('X86_NODE_PREDICATE_NAMES :: string.[\n' + ''.join('    "%s",\n' % (p[0] if p else '?') for k, p in sorted(names)) + '];\n\n')
    # with operands
    if 'CheckNodePredicateWithOperands' in t:
        wb = func_body(t, 'CheckNodePredicateWithOperands(SDValue Op, unsigned PredNo,')
        o.append('// CheckNodePredicateWithOperands:\n' + ''.join('//   %s\n' % l for l in wb.split('\n')))
    # complex patterns
    cb = func_body(t, 'CheckComplexPattern(SDNode *Root, SDNode *Parent,')
    o.append('// X86DAGToDAGISel::CheckComplexPattern(Root, Parent, N, PatternNo, Result): pattern -> (selector, results).\n')
    cps = re.findall(r'case (\d+):\s*Result\.resize\(NextRes\+(\d+)\);\s*return (\w+)\((.*?)\);', cb, re.S)
    o.append('X86_Complex_Pattern :: struct { selector: string; num_results: u8; takes_parent: bool; }\n')
    o.append('X86_COMPLEX_PATTERNS :: X86_Complex_Pattern.[\n')
    for n, k, fn, args in cps:
        o.append('    .{"%s", %s, %s}, // %s\n' % (fn, k, 'true' if args.startswith('Parent') else 'false', n))
    o.append('];\n\n')
    # xforms
    xb = func_body(t, 'RunSDNodeXForm(SDValue V, unsigned XFormNo)')
    o.append('// X86DAGToDAGISel::RunSDNodeXForm(V, XFormNo): the isel layer implements these. Names and C++ bodies:\n')
    xf = []
    for m in re.finditer(r'^  case (\d+): \{  // (\w+)\n(.*?)\n  \}\n', xb, re.M | re.S):
        xf.append(m.group(2))
        o.append('//   %s: %s\n' % (m.group(1), m.group(2)))
        for l in m.group(3).split('\n'):
            if l.strip(): o.append('//       %s\n' % l.strip())
    o.append('X86_SDNODE_XFORM_NAMES :: string.[\n' + ''.join('    "%s",\n' % x for x in xf) + '];\n\n')
    # getValueTypeForHwMode
    vb = func_body(t, 'getValueTypeForHwMode(unsigned Index) const')
    o.append('// getValueTypeForHwMode(Index) (HwMode: 0 = default, 1 = X86_64, 2 = X86_64_X32).\n')
    o.append('x86_value_type_for_hw_mode :: (index: u32, hw_mode: u32) -> MVT {\n')
    for m in re.finditer(r'case (\d+):\s*switch \(HwMode\) \{\s*default:\s*return MVT::(\w+);(.*?)\}', vb, re.S):
        o.append('    if index == %s {\n' % m.group(1))
        for mm in re.finditer(r'case (\d+):\s*return MVT::(\w+);', m.group(3)):
            o.append('        if hw_mode == %s return .%s;\n' % (mm.group(1), mm.group(2)))
        o.append('        return .%s;\n    }\n' % m.group(2))
    o.append('    fatal("x86_value_type_for_hw_mode: unexpected index %", index);\n    return .INVALID_SIMPLE_VALUE_TYPE;\n}\n')
    write('cgt_x86_isel.jai', ''.join(o))
    return sorted(hooks)
