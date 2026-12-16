#!/usr/bin/env python3
# usage: [MODE=O0] OUT=/tmp/<task>/sweepO2 J=5 impl/jai/tools/backend_testsuite_sweep_o2.py <dir> [substring filter | @file]
#   <dir> holds copies of impl/jai/bin/opt and impl/jai/bin/llc named opt and llc (the binary dispatches on argv[0]).
#   Needs the test-suite IR set (scripts/fuzz/testsuite.py build).
# -O2 backend sweep over every llvm-test-suite program (single and multi TU, C and C++): each `pipeline` TU (clang -O2
# -Xclang -disable-llvm-passes) goes through jai opt -O2 + jai llc -O2 and, as the reference, LLVM opt -O2 + llc -O2;
# the TUs are linked with clang/clang++ -no-pie -lm and both programs run (no arguments, stdin /dev/null, 30 s);
# exit code, stdout and stderr must match.
# Prints one line per program: ok / DIFF / jai-opt-fail / jai-llc-fail <first error> / jai-link-fail / ref-* (LLVM
# side failed or timed out: not compared), then a SUMMARY. The opt stage is ours too, so a DIFF can be an opt bug:
# rerun the TU with LLVM's opt output through our llc (the `mixed` hint in the line) to split them.
import os, subprocess, sys, concurrent.futures as cf
ROOT = '/persistent/llvm-rewrite/test-suite-ir'
OUT = os.environ.get('OUT', '/tmp/backend-sweep-o2')
# MODE=O0: the O0-g TUs (debug info stripped) through llc -O0 only (no opt), ours vs LLVM's
MODE = os.environ.get('MODE', 'O2')
JD = sys.argv[1]
B = '/opt/llvm-23.1.5/bin'
progs = []
for line in open(f'{ROOT}/programs.tsv').read().splitlines()[1:]:
    f = line.split('\t')
    if f[3] == 'ok': progs.append((f[0], f[2]))
if len(sys.argv) > 2:
    if sys.argv[2].startswith('@'):
        want = set(open(sys.argv[2][1:]).read().split())
        progs = [p for p in progs if p[0] in want]
    else:
        progs = [p for p in progs if sys.argv[2] in p[0]]
def run(cmd, timeout, **kw):
    try:
        r = subprocess.run(cmd, capture_output=True, timeout=timeout, stdin=subprocess.DEVNULL, **kw)
        return r.returncode, r.stdout, r.stderr
    except subprocess.TimeoutExpired:
        return 'timeout', b'', b''
def first_err(e):
    msg = [l for l in e.decode(errors='replace').splitlines() if 'unsupported' in l or 'error' in l.lower() or 'failed' in l.lower()]
    return (msg[0] if msg else e.decode(errors='replace')[-200:]).strip()[:300]
def one(pl):
    p, lang = pl
    d = f'{ROOT}/pipeline/{p}' if MODE == 'O2' else f'{ROOT}/O0-g/{p}'
    lls = sorted(x for x in os.listdir(d) if x.endswith('.ll') and x != 'linked.ll') if os.path.isdir(d) else []
    if not lls: return p, 'skip', ''
    w = f'{OUT}/{p.replace("/", "~")}'
    os.makedirs(w, exist_ok=True)
    cc = f'{B}/clang++' if lang == 'c++' else f'{B}/clang'
    refs, jais = [], []
    for k, ll in enumerate(lls):
        src = f'{d}/{ll}'
        ro, rs, jo, js = f'{w}/{k}.ref.ll', f'{w}/{k}.ref.s', f'{w}/{k}.jai.ll', f'{w}/{k}.jai.s'
        if MODE == 'O0':
            rc, _, e = run([f'{B}/opt', '-strip-debug', src, '-S', '-o', ro], 300)
            if rc != 0: return p, 'prep-fail', first_err(e)
            jo = ro
        else:
            rc, _, e = run([f'{B}/opt', '-O2', src, '-S', '-o', ro], 300)
            if rc != 0: return p, 'ref-opt-fail', first_err(e)
        rc, _, e = run([f'{B}/llc', '-' + MODE, ro, '-o', rs], 300)
        if rc != 0: return p, 'ref-llc-fail', first_err(e)
        if MODE == 'O2':
            rc, _, e = run(['bash', '-c', f'ulimit -t 600; exec {JD}/opt -O2 {src} -S -o {jo}'], 700)
            if rc != 0: return p, 'jai-opt-fail', f'{ll}: ' + first_err(e)
        rc, _, e = run(['bash', '-c', f'ulimit -t 300; exec {JD}/llc -{MODE} {jo} -o {js}'], 400)
        if rc != 0: return p, 'jai-llc-fail', f'{ll}: ' + first_err(e)
        refs.append(rs); jais.append(js)
    # both binaries are ./prog (programs print argv[0]), in their own directories
    os.makedirs(f'{w}/r', exist_ok=True); os.makedirs(f'{w}/j', exist_ok=True)
    rc, _, e = run([cc, '-no-pie'] + refs + ['-o', f'{w}/r/prog', '-lm'], 120)
    if rc != 0: return p, 'ref-link-fail', first_err(e)
    rc, _, e = run([cc, '-no-pie'] + jais + ['-o', f'{w}/j/prog', '-lm'], 120)
    if rc != 0: return p, 'jai-link-fail', first_err(e)
    r1 = run(['./prog'], 30, cwd=f'{w}/r')
    if r1[0] == 'timeout': return p, 'ref-timeout', ''
    r2 = run(['./prog'], 60, cwd=f'{w}/j')
    if r1[0] != r2[0] or r1[1] != r2[1] or r1[2] != r2[2]:   # Polybench prints its arrays to stderr
        return p, 'DIFF', f'exit {r1[0]} vs {r2[0]}; stdout same={r1[1]==r2[1]}; stderr same={r1[2]==r2[2]}'
    return p, 'ok', ''
res = {}
with cf.ThreadPoolExecutor(int(os.environ.get('J', '4'))) as ex:
    for p, st, msg in ex.map(one, progs):
        res.setdefault(st, []).append((p, msg))
        print(f'{st}\t{p}\t{msg}', flush=True)
print('SUMMARY', {k: len(v) for k, v in res.items()})
