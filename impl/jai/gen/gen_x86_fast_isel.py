#!/usr/bin/env python3
"""Generate impl/jai/src/cgt_x86_fast_isel.jai from LLVM 23.1.5's X86GenFastISel.inc (llvm-tblgen -gen-fast-isel).

The .inc is a set of X86FastISel members: the FastEmit immediate predicates (Predicate_*), one leaf
fastEmit_<OPC>_MVT_<vt>[_MVT_<retvt>]_<kind> per (opcode, type) pattern, per-opcode dispatchers on VT, and the
top-level overrides fastEmit_r / _rr / _ri / _i (switch on the ISD / X86ISD opcode). Every function is translated
line by line into a Jai procedure, in the same order and with the same checks:

  fastEmit_<X>(...)        -> fig_<X>(fi: *Fast_Isel, ...)
  Predicate_<X>(int64_t)   -> fig_Predicate_<X>(imm: s64)
  fastEmit_r/_rr/_ri/_i    -> fi_fast_emit_r/_rr/_ri/_i; missing top-levels (fastEmit_, fastEmit_f) -> stubs returning 0
  fastEmitInst_<K>         -> fi_emit_inst_<K> (fi_core.jai)
  Subtarget->X()           -> as gen_x86_cg_isel.py's CheckPatternPredicate (st_X(fi.xl), xs_has, x86pp_X(fi.pp))

Any line or predicate the translator does not recognise is a hard error (no partial output).

Usage: impl/jai/gen/gen_x86_fast_isel.py [--tblgen PATH] [--inc DIR]
The .inc goes to /tmp/jai_cg_tables/inc unless --inc is given (never committed).
"""
import os, re, sys, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
_argv = sys.argv[1:]
sys.argv = sys.argv[:1]            # gen_x86_cg parses sys.argv at import time
import gen_x86_cg
from gen_x86_cg import LLVM, SRC, jn, write
from gen_x86_cg_isel import pp_expr

TBLGEN = gen_x86_cg.TBLGEN
INC = gen_x86_cg.INC
while _argv:
    a = _argv.pop(0)
    if a == '--tblgen': TBLGEN = _argv.pop(0)
    elif a == '--inc': INC = _argv.pop(0)
    else: sys.exit('gen_x86_fast_isel.py: unknown argument ' + a)

INC_NAME = 'X86GenFastISel.inc'
OUT = 'cgt_x86_fast_isel.jai'

def tblgen():
    os.makedirs(INC, exist_ok=True)
    p = os.path.join(INC, INC_NAME)
    if not os.path.exists(p):
        subprocess.check_call([TBLGEN, '-gen-fast-isel', '-I', LLVM + '/include', '-I', LLVM + '/lib/Target/X86',
                               LLVM + '/lib/Target/X86/X86.td', '-o', p])
    return open(p).read()

class GenError(Exception): pass

def fail(lineno, line, why):
    raise GenError('%s:%d: %s: %r' % (INC_NAME, lineno, why, line))

# ---------------------------------------------------------------------------------------------------------------
# Expressions

TOP_LEVEL = {'fastEmit_': 'fi_fast_emit_', 'fastEmit_r': 'fi_fast_emit_r', 'fastEmit_rr': 'fi_fast_emit_rr',
             'fastEmit_ri': 'fi_fast_emit_ri', 'fastEmit_i': 'fi_fast_emit_i', 'fastEmit_f': 'fi_fast_emit_f'}
TOP_SIGS = {
    'fastEmit_':   '(fi: *Fast_Isel, vt: MVT, ret_vt: MVT, opcode: u32) -> Mreg',
    'fastEmit_r':  '(fi: *Fast_Isel, vt: MVT, ret_vt: MVT, opcode: u32, op0: Mreg) -> Mreg',
    'fastEmit_rr': '(fi: *Fast_Isel, vt: MVT, ret_vt: MVT, opcode: u32, op0: Mreg, op1: Mreg) -> Mreg',
    'fastEmit_ri': '(fi: *Fast_Isel, vt: MVT, ret_vt: MVT, opcode: u32, op0: Mreg, imm1: u64) -> Mreg',
    'fastEmit_i':  '(fi: *Fast_Isel, vt: MVT, ret_vt: MVT, opcode: u32, imm0: u64) -> Mreg',
    'fastEmit_f':  '(fi: *Fast_Isel, vt: MVT, ret_vt: MVT, opcode: u32, fp: Value_Id) -> Mreg',
}
PARAM_TYPES = {'MVT': 'MVT', 'Register': 'Mreg', 'uint64_t': 'u64', 'unsigned': 'u32', 'int64_t': 's64'}

def var_name(n):
    if n == 'RetVT': return 'ret_vt'
    if n == 'VT': return 'vt'
    if n == 'Opcode': return 'opcode'
    if n == 'Imm': return 'imm'
    m = re.fullmatch(r'(Op|imm)(\d)', n)
    if m: return m.group(1).lower() + m.group(2)
    raise GenError('unknown variable ' + n)

def proc_name(n):
    if n in TOP_LEVEL: return TOP_LEVEL[n]
    if n.startswith('fastEmit_') and '_' not in n[len('fastEmit_'):] : raise GenError('unexpected top-level ' + n)
    if n.startswith('fastEmit_'): return 'fig_' + n[len('fastEmit_'):]
    if n.startswith('Predicate_'): return 'fig_' + n
    raise GenError('unknown function ' + n)

def params(p):
    out = []
    for item in [x.strip() for x in p.split(',') if x.strip()]:
        t, n = item.rsplit(' ', 1)
        if t not in PARAM_TYPES: raise GenError('unknown parameter type ' + t)
        out.append('%s: %s' % (var_name(n), PARAM_TYPES[t]))
    return out

def expr(e):
    """C++ argument / value expression -> Jai."""
    e = re.sub(r'&X86::(\w+)RegClass\b', lambda m: 'X86.' + m.group(1) + 'RegClassID', e)
    e = re.sub(r'\bMVT::(\w+)', lambda m: '.' + jn(m.group(1)), e)
    e = re.sub(r'\b(X86ISD|ISD|X86)::(\w+)', lambda m: m.group(1) + '.' + jn(m.group(2)), e)
    e = re.sub(r'\bfastEmitInst_(\w+)\(', r'fi_emit_inst_\1(fi, ', e)
    e = re.sub(r'\b(Predicate_\w+)\((\w+)\)', lambda m: '%s(cast,no_check(s64) %s)' % (proc_name(m.group(1)), var_name(m.group(2))), e)
    e = re.sub(r'\b(fastEmit_\w+)\(', lambda m: proc_name(m.group(1)) + '(fi, ', e)
    e = re.sub(r'\b(RetVT|VT|Opcode|Op\d|imm\d)\b', lambda m: var_name(m.group(1)), e)
    e = e.replace('(fi, )', '(fi)')
    if re.search(r'::|->|&(?!&)|\bRegister\b|\bMF\b|Subtarget', e.replace('&&', '')): raise GenError('untranslated expression: ' + e)
    return e

_ST = None
def subtarget_pred(e):
    """CheckPatternPredicate-style condition (Subtarget->X(), shouldOptForSize(MF), module flag) -> Jai, via
    gen_x86_cg_isel.pp_expr (which writes it against c: *X86_Pattern_Pred_Ctx), then c -> fi.pp / c.st -> fi.xl."""
    global _ST
    if _ST is None:
        srcs = ''.join(open(os.path.join(SRC, f)).read() for f in ('x86_lowering.jai', 'tti_x86.jai', 'gen_x86_tti.jai'))
        _ST = (set(re.findall(r'^st_(\w+) ::', srcs, re.M)), set(re.findall(r'^X86FLD_(\w+) ::', srcs, re.M)))
    j = pp_expr(e, _ST[0], _ST[1])
    j = re.sub(r'\bc\.st\b', 'fi.xl', j)
    j = re.sub(r'\bc\.', 'fi.pp.', j)
    j = re.sub(r'\(c\)', '(fi.pp)', j)
    j = re.sub(r'\(c,', '(fi.pp,', j)
    if re.search(r'\bc\b', j): raise GenError('untranslated predicate context: ' + j)
    return j

def imm_pred(e):
    """Body of a FastEmit immediate predicate (int64_t Imm) -> Jai."""
    e = re.sub(r'\bisUInt<(\d+)>\(', r'fig_isUInt_\1(', e)
    e = re.sub(r'\bisInt<(\d+)>\(', r'fig_isInt_\1(', e)
    e = re.sub(r'\b(isMask_64|isPowerOf2_64)\(', r'fig_\1(', e)
    e = re.sub(r'\bImm\b', 'imm', e)
    rest = re.sub(r'\bfig_(isUInt_32|isInt_32|isMask_64|isPowerOf2_64)\b|\bimm\b|[()~!&| ]', '', e)
    if rest: raise GenError('untranslated immediate predicate: ' + e)
    return e

# ---------------------------------------------------------------------------------------------------------------
# Statements

def stmt(line, lineno, nxt):
    """Translate one body statement. Returns (jai lines, number of extra input lines consumed, depth delta)."""
    s = line.strip()
    m = re.fullmatch(r'if \(RetVT\.SimpleTy != MVT::(\w+)\)', s)
    if m:
        if nxt[0].strip() != 'return Register();': fail(lineno, line, 'RetVT check not followed by return Register()')
        return ['if ret_vt != .%s return 0;' % jn(m.group(1))], 1, 0
    m = re.fullmatch(r'if \((VT == MVT::\w+) && (Predicate_\w+\(\w+\))\)', s)
    if m:
        m2 = re.fullmatch(r'if \(Register Reg = (fastEmit_\w+\(.*\))\)', nxt[0].strip())
        if not m2 or nxt[1].strip() != 'return Reg;': fail(lineno, line, 'unexpected immediate-predicate preamble')
        return ['if %s && %s {' % (expr(m.group(1)), expr(m.group(2))),
                '    reg := %s;' % expr(m2.group(1)), '    if reg return reg;', '}'], 2, 0
    m = re.fullmatch(r'if \((.*)\) \{', s)
    if m: return ['if (%s) {' % subtarget_pred(m.group(1))], 0, 1
    if s == '}': return ['}'], 0, -1
    if s == 'return Register();': return ['return 0;'], 0, 0
    m = re.fullmatch(r'return (fastEmit\w*\(.*\));', s)
    if m: return ['return %s;' % expr(m.group(1))], 0, 0
    m = re.fullmatch(r'BuildMI\(\*FuncInfo\.MBB, FuncInfo\.InsertPt, MIMD, TII\.get\(TargetOpcode::COPY\), X86::(\w+)\)\.addReg\((Op\d)\);', s)
    if m: return ['fi_build_copy(fi, X86.%s, %s);' % (jn(m.group(1)), var_name(m.group(2)))], 0, 0
    m = re.fullmatch(r'switch \((VT\.SimpleTy|RetVT\.SimpleTy|Opcode)\) \{', s)
    if m: return ['if %s == {' % var_name(m.group(1).split('.')[0])], 0, 1
    m = re.fullmatch(r'case ((?:MVT|ISD|X86ISD)::\w+): return (fastEmit_\w+\(.*\));', s)
    if m: return ['case %s; return %s;' % (expr(m.group(1)), expr(m.group(2)))], 0, 0
    if s == 'default: return Register();': return ['case; return 0;'], 0, 0
    fail(lineno, line, 'unrecognised statement')

def parse(text):
    """-> [(kind, name, params, [(lineno, line)])] in file order."""
    lines = text.split('\n')
    funcs = []
    i = 0
    in_comment = False
    while i < len(lines):
        l = lines[i]
        s = l.strip()
        if in_comment:
            if '*/' in s: in_comment = False
            i += 1; continue
        if s.startswith('/*'):
            in_comment = '*/' not in s
            i += 1; continue
        if not s or s.startswith('//'):
            i += 1; continue
        m = re.fullmatch(r'(static bool|Register) (\w+)\((.*)\)( override)? \{', l)
        if not m: fail(i + 1, l, 'unrecognised top-level line')
        depth = 1
        body = []
        i += 1
        while depth:
            if i >= len(lines): fail(i, '', 'unterminated function ' + m.group(2))
            l2 = lines[i]
            depth += l2.count('{') - l2.count('}')
            if depth: body.append((i + 1, l2))
            i += 1
        funcs.append(('pred' if m.group(1) == 'static bool' else 'emit', m.group(2), m.group(3), body))
    return funcs

def translate(funcs):
    o = []
    for kind, name, ps, body in funcs:
        if kind == 'pred':
            code = ' '.join(l.strip() for _, l in body if l.strip())
            m = re.fullmatch(r'return (.*);', code)
            if not m: fail(body[0][0], code, 'unexpected immediate predicate body')
            o.append('%s :: (%s) -> bool { return %s; }\n\n' % (proc_name(name), ', '.join(params(ps)), imm_pred(m.group(1))))
            continue
        pn = proc_name(name)
        if name in TOP_LEVEL:
            sig = '(%s) -> Mreg' % ', '.join(['fi: *Fast_Isel'] + params(ps))
            if sig != TOP_SIGS.get(name): raise GenError('unexpected top-level signature %s%s' % (name, sig))
            o.append('// X86FastISel::%s (top-level FastEmit function)\n' % name)
        o.append('%s :: (%s) -> Mreg {\n' % (pn, ', '.join(['fi: *Fast_Isel'] + params(ps))))
        depth = 1
        k = 0
        while k < len(body):
            lineno, l = body[k]
            if not l.strip(): k += 1; continue
            nxt = [b[1] for b in body[k + 1:k + 3]] + ['', '']
            out, extra, dd = stmt(l, lineno, nxt)
            if dd < 0: depth += dd
            for x in out: o.append('    ' * depth + x + '\n')
            if dd > 0: depth += dd
            k += 1 + extra
        if depth != 1: raise GenError('unbalanced braces in ' + name)
        o.append('}\n\n')
    return o

HELPERS = '''// llvm/Support/MathExtras.h helpers used by the immediate predicates (kept local to this file).
fig_isMask_64 :: (v: s64) -> bool { x := cast,no_check(u64) v; return x != 0 && ((x + 1) & x) == 0; }
fig_isPowerOf2_64 :: (v: s64) -> bool { x := cast,no_check(u64) v; return x != 0 && (x & (x - 1)) == 0; }
fig_isUInt_32 :: (v: s64) -> bool { return cast,no_check(u64) v <= 0xFFFF_FFFF; }
fig_isInt_32 :: (v: s64) -> bool { return v >= -0x8000_0000 && v <= 0x7FFF_FFFF; }

'''

def main():
    text = tblgen()
    funcs = parse(text)
    o = ['// Generated by impl/jai/gen/gen_x86_fast_isel.py from X86GenFastISel.inc (llvm-tblgen -gen-fast-isel, LLVM 23.1.5). Do not edit.\n',
         '// X86FastISel\'s TableGen\'erated fastEmit_* functions: leaf fig_<OPC>_MVT_<vt>[_MVT_<retvt>]_<kind>, per-opcode\n',
         '// dispatchers on VT, and the top-level fi_fast_emit_* (FastISel::fastEmit_* overrides). Same functions, same order\n',
         '// of checks as the .inc. Subtarget predicates as in cgt_x86_isel.jai (fi.xl / fi.pp).\n\n', HELPERS]
    o += translate(funcs)
    have = {n for k, n, _, _ in funcs}
    for top in ('fastEmit_', 'fastEmit_f'):
        if top not in have:
            o.append('// X86FastISel does not override FastISel::%s: the base class returns 0.\n' % top)
            o.append('%s :: %s { return 0; }\n\n' % (TOP_LEVEL[top], TOP_SIGS[top]))
    for top in ('fastEmit_r', 'fastEmit_rr', 'fastEmit_ri', 'fastEmit_i'):
        if top not in have:
            o.append('// X86FastISel does not override FastISel::%s: the base class returns 0.\n' % top)
            o.append('%s :: %s { return 0; }\n\n' % (TOP_LEVEL[top], TOP_SIGS[top]))
    text_out = ''.join(o)
    # sanity: every C++ function has exactly one Jai procedure
    n_src = len(funcs)
    n_out = len(re.findall(r'^(fig_\w+|fi_fast_emit_\w*) :: \(', text_out, re.M)) - 4   # minus HELPERS
    stubs = sum(1 for t in TOP_SIGS if t not in have)
    if n_out != n_src + stubs: raise GenError('function count mismatch: %d in .inc, %d generated' % (n_src, n_out - stubs))
    hooks = sorted(set(re.findall(r'\bx86pp_\w+', text_out)))
    print('%d functions translated (%d stub top-levels); x86pp hooks used: %s' % (n_src, stubs, ', '.join(hooks) or 'none'))
    write(OUT, text_out)

if __name__ == '__main__':
    try:
        main()
    except GenError as e:
        sys.exit('gen_x86_fast_isel.py: error: %s' % e)
