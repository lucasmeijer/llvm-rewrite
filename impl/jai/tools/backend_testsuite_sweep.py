#!/usr/bin/env python3
# usage: [MULTI=1] [LANG_SEL=c++] OUT=/tmp/<task>/sweep J=5 impl/jai/tools/backend_testsuite_sweep.py <dir>/llc [substring filter]
#   <dir>/llc must be a copy of impl/jai/bin/llc named llc (the binary dispatches on argv[0]). Needs the test-suite
#   IR set (scripts/fuzz/testsuite.py build). Prints one line per program: ok / DIFF / jai-llc-fail <first error> /
#   jai-link-fail / ref-* (LLVM side failed: not our problem), then a SUMMARY.
# Backend sweep: llvm-test-suite single-TU C programs (O0-g IR, debug info stripped) through jai llc -O0 vs LLVM llc -O0.
import os, subprocess, sys, concurrent.futures as cf
ROOT = '/persistent/llvm-rewrite/test-suite-ir'
OUT = os.environ.get('OUT', '/tmp/backend-sweep')
JAI = sys.argv[1]
B = '/opt/llvm-23.1.5/bin'
progs = []
for line in open(f'{ROOT}/programs.tsv').read().splitlines()[1:]:
    f = line.split('\t')
    if f[2] == os.environ.get('LANG_SEL', 'c') and f[3] == 'ok' and (f[1] == '1' or os.environ.get('MULTI')): progs.append(f[0])
if len(sys.argv) > 2:
    if sys.argv[2].startswith('@'):   # @file: one program per line
        want = set(open(sys.argv[2][1:]).read().split())
        progs = [p for p in progs if p in want]
    else:
        progs = [p for p in progs if sys.argv[2] in p]
def run(cmd, timeout, **kw):
    try:
        r = subprocess.run(cmd, capture_output=True, timeout=timeout, stdin=subprocess.DEVNULL, **kw)
        return r.returncode, r.stdout, r.stderr
    except subprocess.TimeoutExpired:
        return 'timeout', b'', b''
def one(p):
    d = f'{ROOT}/O0-g/{p}'
    lls = [x for x in os.listdir(d) if x.endswith('.ll')] if os.path.isdir(d) else []
    if 'linked.ll' in lls: lls = ['linked.ll']   # MULTI=1: multi-TU programs, linked by llvm-link
    if len(lls) != 1: return p, 'skip', ''
    w = f'{OUT}/{p.replace("/", "~")}'
    os.makedirs(w, exist_ok=True)
    ll = f'{w}/in.ll'
    rc, _, e = run([f'{B}/opt', '-strip-debug', '-S', f'{d}/{lls[0]}', '-o', ll], 60)
    if rc != 0: return p, 'prep-fail', e.decode()[:200]
    rc, _, e = run([f'{B}/llc', '-O0', ll, '-o', f'{w}/ref.s'], 60)
    if rc != 0: return p, 'ref-llc-fail', ''
    drv = f'{B}/clang++' if os.environ.get('LANG_SEL') == 'c++' else f'{B}/clang'
    rc, _, e = run([drv, '-no-pie', f'{w}/ref.s', '-o', f'{w}/ref', '-lm'], 60)
    if rc != 0: return p, 'ref-link-fail', e.decode()[:200]
    rc, _, e = run(['bash', '-c', f'ulimit -t 120; exec {JAI} -O0 {ll} -o {w}/jai.s'], 150)
    if rc != 0:
        msg = [l for l in e.decode(errors='replace').splitlines() if 'unsupported' in l or 'error' in l.lower() or 'failed' in l.lower()]
        return p, 'jai-llc-fail', (msg[0] if msg else str(rc))[:300]
    rc, _, e = run([drv, '-no-pie', f'{w}/jai.s', '-o', f'{w}/jai', '-lm'], 60)
    if rc != 0: return p, 'jai-link-fail', e.decode()[:300]
    r1 = run([f'{w}/ref'], 20, cwd=w)
    r2 = run([f'{w}/jai'], 20, cwd=w)
    if r1[0] == 'timeout': return p, 'ref-timeout', ''
    if r1[0] != r2[0] or r1[1] != r2[1]:
        return p, 'DIFF', f'exit {r1[0]} vs {r2[0]}; stdout same={r1[1]==r2[1]}'
    return p, 'ok', ''
res = {}
with cf.ThreadPoolExecutor(int(os.environ.get('J', '4'))) as ex:
    for p, st, msg in ex.map(one, progs):
        res.setdefault(st, []).append((p, msg))
        print(f'{st}\t{p}\t{msg}', flush=True)
print('SUMMARY', {k: len(v) for k, v in res.items()})
