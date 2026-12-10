#!/usr/bin/env python3
"""Check x86_att_print_inst (cgt_x86_asm_printer.jai) against LLVM: compile the e2e tests with llc -O0 / -O2, let
llvm-mc -show-inst parse the assembly into MCInsts, print those MCInsts with `jai-cgt-dump mc` and compare the text
with llvm-mc's own printing. Usage: impl/jai/gen/check_asm_printer.py [N files]"""
import os, re, subprocess, sys, glob
HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.abspath(os.path.join(HERE, '..', '..', '..'))
BIN = '/opt/llvm-23.1.5/bin'
WORK = '/tmp/jai_cg_tables/asmcheck'
os.makedirs(WORK, exist_ok=True)
regs = dict(re.findall(r'^    (\w+) :: (\d+);', open(os.path.join(HERE, '..', 'src', 'cgt_x86_enums.jai')).read(), re.M))
n = int(sys.argv[1]) if len(sys.argv) > 1 else 40
files = sorted(glob.glob(ROOT + '/tests/e2e/**/*.ll', recursive=True))[::max(1, 1165 // n)]
insts, expect = [], []
for f in files:
    for opt in (['-O0', '-fast-isel=false'], ['-O2']):
        r = subprocess.run([BIN + '/llc', *opt, '-o', '-', f], capture_output=True, text=True)
        if r.returncode: continue
        asm = '\n'.join(l for l in r.stdout.split('\n') if l.startswith('\t') and not l.startswith('\t.'))
        m = subprocess.run([BIN + '/llvm-mc', '-show-inst', '-triple', 'x86_64-unknown-linux-gnu'], input=asm, capture_output=True, text=True)
        cur = None
        for line in m.stdout.split('\n'):
            mm = re.match(r'^(\t[^#]*?)\s*# <MCInst #(\d+) \w+(>?)$', line)
            if mm:
                cur = [mm.group(2)]
                exp = mm.group(1)
                if mm.group(3): insts.append('\t'.join(cur)); expect.append(exp); cur = None
                continue
            mo = re.match(r'^\s+#  <MCOperand (Reg|Imm|Expr):(.*?)>(>?)$', line)
            if mo and cur is not None:
                k, v, end = mo.groups()
                if k == 'Reg': cur.append('R' + (regs[v] if v else '0'))
                elif k == 'Imm': cur.append('I' + v)
                else: cur.append('E' + v)
                if end:
                    insts.append('\t'.join(cur)); expect.append(exp); cur = None
open(WORK + '/insts.txt', 'w').write('\n'.join(insts) + '\n')
out = subprocess.run([ROOT + '/impl/jai/bin/jai-cgt-dump', 'mc', WORK + '/insts.txt'], capture_output=True, text=True)
got = out.stdout.split('\n')
bad = 0
seen = set()
for i, e in enumerate(expect):
    g = got[i] if i < len(got) else '<missing>'
    if g != e and (e, g) not in seen:
        seen.add((e, g)); bad += 1
        if bad <= 30: print('MISMATCH %r: expected %r got %r' % (insts[i], e, g))
print('%d instructions, %d distinct mismatches; %s' % (len(expect), bad, out.stderr[-500:]))
