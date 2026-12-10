#!/usr/bin/env python3
"""Find fail-loudly sites (and crashes) that real programs reach: compile llvm-test-suite with clang, run jai on it.

  testsuite_loud.py compile OUT FLAGSET [SRCDIR]  clang every .c/.cpp of /opt/llvm-test-suite-23.1.5 (or SRCDIR) to
                                               pre-optimization IR (clang -O2 -Xclang -disable-llvm-passes) into
                                               OUT/FLAGSET/, and record the pipeline clang itself would run for these
                                               flags (-mllvm -print-pipeline-passes) in OUT/FLAGSET/pipeline-{c,cxx}.txt.
                                               FLAGSET: see FLAGS (plain, g, distro, v4, asan, ubsan, tsan, fastmath,
                                               profgen, thin, coro, msan, irpgo, harden). Files clang rejects are skipped.
  testsuite_loud.py run OUT FLAGSET MODE BIN   run BIN (impl/jai/bin/opt or llc; the optimized build is 5-8x faster) on
                                               every file, MODE O2 | O3 | lto-pre-link (opt), clang (opt -passes=<the
                                               recorded clang pipeline>: sanitizer / instrprof passes, -O3, ThinLTO
                                               pre-link), llc (llc -O2 -stop-before=x86-isel on LLVM's opt -O2 output) or
                                               llc-clang (the same on LLVM's output of the clang pipeline); prints the
                                               failures grouped by their first stderr line, writes
                                               OUT/res-FLAGSET-MODE.json.
Keep -j modest (JOBS, default 4). NOTES.md "Fail-loudly inventory" has the results of 2026-12-09 and later.
"""
import collections, json, os, subprocess, sys
from concurrent.futures import ThreadPoolExecutor

ROOT = '/opt/llvm-test-suite-23.1.5'
LLVM = '/opt/llvm-23.1.5/bin/'
JOBS = int(os.environ.get('JOBS', '4'))
FLAGS = {'plain': [], 'g': ['-g'],
         'distro': ['-g', '-fstack-protector-strong', '-D_FORTIFY_SOURCE=2', '-march=x86-64-v3', '-fPIC'],
         # /root/jai_loud_audit2 (2026-12-10): run with MODE clang / llc-clang
         'v4': ['-O3', '-march=x86-64-v4'],
         'asan': ['-fsanitize=address'], 'ubsan': ['-fsanitize=undefined'], 'tsan': ['-fsanitize=thread'],
         'fastmath': ['-ffast-math'], 'profgen': ['-fprofile-instr-generate'], 'thin': ['-flto=thin'],
         'coro': ['-std=c++20', '-g'],
         'msan': ['-fsanitize=memory'], 'irpgo': ['-fprofile-generate'],
         'harden': ['-ftrivial-auto-var-init=pattern', '-fstack-protector-all', '-fcf-protection=full',
                    '-fsanitize-coverage=trace-pc-guard,trace-cmp', '-g']}


def base_cmd(src, flagset, root):
    d = os.path.dirname(src)
    cxx = not src.endswith('.c')
    cmd = [LLVM + ('clang++' if cxx else 'clang'), '-target', 'x86_64-unknown-linux-gnu', '-O2', '-w', '-I', d,
           '-I', os.path.dirname(d), '-I', root + '/include', '-DNDEBUG'] + FLAGS[flagset]
    if not cxx:
        cmd += ['-std=gnu17', '-fcommon', '-Wno-error=implicit-function-declaration', '-Wno-error=int-conversion',
                '-Wno-error=incompatible-pointer-types', '-Wno-error=implicit-int']
    return cmd


def compile_all(out, flagset, root=ROOT):
    srcs = sorted(os.path.join(d, f) for d, _, fs in os.walk(root) for f in fs if f.endswith(('.c', '.cpp', '.cc', '.C')))
    od = os.path.join(out, flagset)
    os.makedirs(od, exist_ok=True)
    # the pipeline clang runs for these flags (it does not depend on the source)
    for lang, ext in (('c', '.c'), ('cxx', '.cpp')):
        src = os.path.join(od, 'pipeline-probe' + ext)
        open(src, 'w').write('int f(int *p) { return *p; }\n')
        r = subprocess.run(base_cmd(src, flagset, root) + ['-c', src, '-o', '/dev/null', '-mllvm', '-print-pipeline-passes'],
                           capture_output=True, text=True)
        os.remove(src)
        pipe = r.stdout.strip().splitlines()[-1]
        # the bitcode writer clang appends (-flto=thin) is no registered pass: opt -S stands in for it
        for w in (',ThinLTOBitcodeWriterPass', ',BitcodeWriterPass'):
            pipe = pipe[:-len(w)] if pipe.endswith(w) else pipe
        open(os.path.join(od, 'pipeline-%s.txt' % lang), 'w').write(pipe + '\n')

    def one(src):
        dst = os.path.join(od, os.path.relpath(src, root).replace('/', '__') + '.ll')
        if os.path.exists(dst):
            return True
        cmd = base_cmd(src, flagset, root) + ['-Xclang', '-disable-llvm-passes', '-emit-llvm', '-S']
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

    pipes = {}
    for lang in ('c', 'cxx'):
        pf = os.path.join(out, flagset, 'pipeline-%s.txt' % lang)
        if os.path.exists(pf):
            pipes[lang] = '-passes=' + open(pf).read().strip()

    def one(f):
        pipe = pipes.get('c' if f.endswith('.c.ll') else 'cxx')
        try:
            if mode in ('llc', 'llc-clang'):
                inp = subprocess.run([LLVM + 'opt', '-O2' if mode == 'llc' else pipe, '-S', f, '-o', '-'], capture_output=True,
                                     timeout=600).stdout
                tmp = f + '.opt-O2.tmp.ll'
                open(tmp, 'wb').write(inp)
                r = subprocess.run([binary, '-O2', '-stop-before=x86-isel', tmp, '-o', '/dev/null'], capture_output=True,
                                   text=True, timeout=900)
                os.remove(tmp)
            else:
                args = {'O2': ['-O2'], 'O3': ['-O3'], 'lto-pre-link': ['-passes=lto-pre-link<O2>'], 'clang': [pipe]}[mode]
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
    if len(sys.argv) in (4, 5) and sys.argv[1] == 'compile':
        compile_all(*sys.argv[2:])
    elif len(sys.argv) == 6 and sys.argv[1] == 'run':
        run_all(*sys.argv[2:])
    else:
        sys.exit(__doc__)
