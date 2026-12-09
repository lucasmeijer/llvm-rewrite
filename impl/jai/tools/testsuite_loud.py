#!/usr/bin/env python3
"""Find fail-loudly sites (and crashes) that real programs reach: compile llvm-test-suite with clang, run jai on it.

  testsuite_loud.py compile OUT FLAGSET        clang every .c/.cpp of /opt/llvm-test-suite-23.1.5 to pre-optimization IR
                                               (clang -O2 -Xclang -disable-llvm-passes) into OUT/FLAGSET/; FLAGSET is
                                               plain, g (-g) or distro (-g -fstack-protector-strong -D_FORTIFY_SOURCE=2
                                               -march=x86-64-v3 -fPIC). Files clang rejects are skipped.
  testsuite_loud.py run OUT FLAGSET MODE BIN   run BIN (impl/jai/bin/opt or llc; the optimized build is 5-8x faster) on
                                               every file, MODE O2 | O3 | lto-pre-link (opt) or llc (llc -O2
                                               -stop-before=x86-isel on LLVM's opt -O2 output); prints the failures
                                               grouped by their first stderr line, writes OUT/res-FLAGSET-MODE.json.
Keep -j modest (JOBS, default 4). NOTES.md "Fail-loudly inventory" has the results of 2026-12-09.
"""
import collections, json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = '/opt/llvm-test-suite-23.1.5'
LLVM = '/opt/llvm-23.1.5/bin/'
JOBS = int(os.environ.get('JOBS', '4'))
FLAGS = {'plain': [], 'g': ['-g'],
         'distro': ['-g', '-fstack-protector-strong', '-D_FORTIFY_SOURCE=2', '-march=x86-64-v3', '-fPIC']}


def compile_all(out, flagset):
    srcs = sorted(os.path.join(d, f) for d, _, fs in os.walk(ROOT) for f in fs if f.endswith(('.c', '.cpp', '.cc', '.C')))
    od = os.path.join(out, flagset)
    os.makedirs(od, exist_ok=True)

    def one(src):
        dst = os.path.join(od, os.path.relpath(src, ROOT).replace('/', '__') + '.ll')
        if os.path.exists(dst):
            return True
        d = os.path.dirname(src)
        cxx = not src.endswith('.c')
        cmd = [LLVM + ('clang++' if cxx else 'clang'), '-target', 'x86_64-unknown-linux-gnu', '-O2', '-Xclang',
               '-disable-llvm-passes', '-emit-llvm', '-S', '-w', '-I', d, '-I', os.path.dirname(d), '-I', ROOT + '/include',
               '-DNDEBUG'] + FLAGS[flagset]
        if not cxx:
            cmd += ['-std=gnu17', '-fcommon', '-Wno-error=implicit-function-declaration', '-Wno-error=int-conversion',
                    '-Wno-error=incompatible-pointer-types', '-Wno-error=implicit-int']
        try:
            r = subprocess.run(cmd + ['-o', dst, src], capture_output=True, timeout=120)
        except subprocess.TimeoutExpired:
            return False
        if r.returncode and os.path.exists(dst):
            os.remove(dst)
        return r.returncode == 0
    with ThreadPoolExecutor(JOBS) as ex:
        ok = sum(ex.map(one, srcs))
    print(f'{ok} of {len(srcs)} compiled into {od}')


def run_all(out, flagset, mode, binary):
    files = sorted(os.path.join(out, flagset, f) for f in os.listdir(os.path.join(out, flagset)) if f.endswith('.ll'))

    def one(f):
        try:
            if mode == 'llc':
                inp = subprocess.run([LLVM + 'opt', '-O2', '-S', f, '-o', '-'], capture_output=True, timeout=600).stdout
                tmp = f + '.opt-O2.tmp.ll'
                open(tmp, 'wb').write(inp)
                r = subprocess.run([binary, '-O2', '-stop-before=x86-isel', tmp, '-o', '/dev/null'], capture_output=True,
                                   text=True, timeout=900)
                os.remove(tmp)
            else:
                args = {'O2': ['-O2'], 'O3': ['-O3'], 'lto-pre-link': ['-passes=lto-pre-link<O2>']}[mode]
                r = subprocess.run([binary] + args + ['-S', f, '-o', '/dev/null'], capture_output=True, text=True, timeout=900)
        except subprocess.TimeoutExpired:
            return f, 'TIMEOUT'
        if r.returncode == 0:
            return f, ''
        lines = [l for l in r.stderr.splitlines() if l.strip()]
        return f, (lines[0] if lines else f'exit {r.returncode}')[:300]
    with ThreadPoolExecutor(JOBS) as ex:
        res = dict(ex.map(one, files))
    json.dump(res, open(os.path.join(out, f'res-{flagset}-{mode}.json'), 'w'), indent=0)
    c = collections.Counter(v for v in res.values() if v)
    print(f'{mode} on {flagset}: {len(res)} files, {sum(c.values())} failed')
    for k, n in c.most_common():
        print(n, k)


if __name__ == '__main__':
    if len(sys.argv) == 4 and sys.argv[1] == 'compile':
        compile_all(sys.argv[2], sys.argv[3])
    elif len(sys.argv) == 6 and sys.argv[1] == 'run':
        run_all(*sys.argv[2:])
    else:
        sys.exit(__doc__)
