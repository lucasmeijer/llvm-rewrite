#!/usr/bin/env python3
"""Differential fuzzer: random inputs through LLVM's opt and an implementation's opt, compared like the ::opt check.

    scripts/fuzz/run.py fuzz [--impl jai] [--gen c,stress,lto] [--count N] [--seed S] [-j J] [--out DIR]
    scripts/fuzz/run.py reduce CMPDIR [--match REGEX]       llvm-reduce one kept comparison (writes reduced.ll)
    scripts/fuzz/run.py interesting --args ARGS [--want differs|bad-ir] [--match REGEX] FILE   (llvm-reduce's test)

Inputs (--gen, a comma list; each input takes the next seed):
  c       scripts/fuzz/gen_c.py (UB-free random C), compiled by clang like the corpus's pipeline/ configuration
          (-O2 -Xclang -disable-llvm-passes), pipeline-g (the same with -g) or O0 (-O0 -Xclang -disable-O0-optnone),
          picked by the seed. Compared under -O1, -O2, -O3, and under 3 random single passes on a mid-pipeline
          input (LLVM's own `opt -O2 -opt-bisect-limit=K` output for a random K).
  stress  llvm-stress (built from the assertions tree, impl/jai/tools/build_llvm_assert.sh) of a random size, half
          of them with the x86-64 triple and datalayout; compared under -O2 and 3 random single passes.
  c2, lto2  the same with gen_c.py --rich (builtins, rotates, min/max/abs, saturation, floating point, struct copies)
  c3, lto3  the same with gen_c.py --kernels (--rich plus array kernels: reductions, element-wise and conditional
          updates, fills/copies, reverse, strided and early-exit loops, runtime trip counts)
  popt    (cl_opts.py) llvm-stress input like `stress`, each of --singles comparisons one random pass the Jai opt
          supports with random textual parameters, random values for 0-4 of its cl::opts (from the pass's LLVM
          sources) and, on x86 inputs of target-dependent passes, a random -mcpu/-mattr.
  corpus  (cl_opts.py) a random `::opt` test the implementation passes (its passing.txt), one of its @opt lines,
          plus random cl::opts of the passes it names (and -mcpu/-mattr): the corpus under changed thresholds.
  cvec    gen_vec.py (vector/floating point loops: reductions, SIMD-style element-wise kernels, fast-math
          flags varied on clang's command line), compiled like `c`; compared under -O2, -O3 and 3 random singles
          from the vectorizer neighbourhood with random cl::opts and -mcpu/-mattr.
  lto     two translation units from gen_c.py --lto: each compared under lto-pre-link<O2> (LLVM's output kept), the
          two LLVM outputs llvm-link'ed, then `internalize,lto<O2>` -internalize-public-api-list=main compared.

Comparison (as `::opt`): `opt ARGS -S input.ll` by both, both outputs through llvm-as | llvm-dis. Outcomes:
identical, differs (silent mismatch), bad-ir (ours exits 0 but its output doesn't assemble/verify), loud (ours
exits nonzero or times out), llvm-failed (skipped). Each non-identical comparison is kept in
OUT/<gen>-<seed>/<n>/ (input.ll, args.txt, expected.ll, actual.ll, diff.txt, stderr.txt); a case with only
identical results is deleted. OUT/results.tsv gets one line per comparison, OUT/summary.txt the counts and groups.
Tool runs take machine-wide job slots like the harness (harness/lrh/proc.py), ours under a CPU limit (--timeout).
"""
import argparse
import difflib
import os
import random
import re
import shlex
import shutil
import subprocess
import sys
import threading
from collections import Counter, defaultdict
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "harness"))
from lrh import proc  # noqa: E402

LLVM = Path("/opt/llvm-23.1.5/bin")
STRESS = Path("/persistent/llvm-rewrite/llvm-23.1.5-assert/bin/llvm-stress")
GEN_C = Path(__file__).resolve().parent / "gen_c.py"
GEN_VEC = Path(__file__).resolve().parent / "gen_vec.py"
sys.path.insert(0, str(Path(__file__).resolve().parent))
import cl_opts  # noqa: E402
CFLAGS = ["-w"]
C_CONFIGS = {
    "pipeline": ["-O2", "-Xclang", "-disable-llvm-passes"],
    "pipeline-g": ["-O2", "-g", "-fdebug-compilation-dir=.", "-Xclang", "-disable-llvm-passes"],
    "O0": ["-O0", "-Xclang", "-disable-O0-optnone"],
}
X86_HEADER = ('target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"\n'
              'target triple = "x86_64-unknown-linux-gnu"\n')
WHOLE = ["-O1", "-O2", "-O3"]
# instcombine alone: no-verify-fixpoint, since LLVM's opt fails on a missed fixpoint (that only checks LLVM, not us)
SINGLE = [
    "instcombine<no-verify-fixpoint>", "instsimplify", "simplifycfg", "sroa", "early-cse<memssa>", "gvn", "newgvn", "sccp", "ipsccp",
    "jump-threading", "correlated-propagation", "reassociate", "loop-mssa(licm)", "loop(loop-rotate)",
    "loop(indvars)", "loop-unroll<O2>", "loop(loop-unroll-full)", "loop-vectorize", "slp-vectorizer", "dse",
    "memcpyopt", "adce", "bdce", "aggressive-instcombine", "inline", "globalopt", "function-attrs", "mem2reg",
    "loop(loop-idiom)", "loop(loop-deletion)", "simple-loop-unswitch<nontrivial>", "mldst-motion", "tailcallelim",
    "div-rem-pairs", "float2int", "vector-combine", "constraint-elimination", "loop-sink", "instcombine<no-verify-fixpoint>,simplifycfg",
    "lower-expect", "called-value-propagation", "deadargelim", "globaldce", "argpromotion", "loop-load-elim",
    "loop-distribute", "loop(loop-instsimplify)", "loop(loop-simplifycfg)", "sink", "gvn-hoist", "gvn-sink",
    "callsite-splitting", "speculative-execution", "lower-constant-intrinsics", "infer-alignment", "elim-avail-extern",
    "rpo-function-attrs", "partial-inliner", "hotcoldsplit", "mergefunc", "loop-fusion", "loop-data-prefetch",
]
GEN_FLAGS = {"": [], "2": ["--rich"], "3": ["--kernels"]}   # gen c/lto, c2/lto2, c3/lto3
STATUSES = ["identical", "differs", "bad-ir", "loud", "llvm-failed"]


def run(cmd, cwd=None, stdin=None, timeout=120):
    return proc.run([str(c) for c in cmd], cwd=cwd, stdin=stdin, timeout=timeout)


def canon(text: bytes):
    # llvm-as / llvm-dis can hit the 120 s wall-clock limit on a heavily loaded machine: retry once with a long limit
    # instead of reporting a timeout as bad-ir
    a = run([LLVM / "llvm-as", "-", "-o", "-"], stdin=text)
    if not a.ok and a.timed_out:
        a = run([LLVM / "llvm-as", "-", "-o", "-"], stdin=text, timeout=900)
    if not a.ok:
        return False, a.err_tail()
    d = run([LLVM / "llvm-dis", "-", "-o", "-"], stdin=a.out)
    if not d.ok and d.timed_out:
        d = run([LLVM / "llvm-dis", "-", "-o", "-"], stdin=a.out, timeout=900)
    return d.ok, d.out.decode(errors="replace") if d.ok else d.err_tail()


def compare(opt, d: Path, args: str, timeout: float) -> dict:
    """Run both opts on d/input.ll (cwd d, so the ModuleID is `input.ll` for both). Returns status and details."""
    argv = shlex.split(args)
    e = run([LLVM / "opt", *argv, "-S", "input.ll", "-o", "-"], cwd=d, timeout=timeout * 4)
    if not e.ok:
        return {"status": "llvm-failed", "group": e.err_tail(300).strip().splitlines()[-1:] or [""]}
    ok, exp = canon(e.out)
    if not ok:
        return {"status": "llvm-failed", "group": ["LLVM's output does not re-assemble"]}
    a = proc.run_limited([opt, *argv, "-S", "input.ll", "-o", "-"], cwd=d, cpu_limit=timeout)
    err = a.err.decode(errors="replace")
    if not a.ok:
        first = a.timeout_msg if a.timed_out else next((l for l in err.splitlines() if l.strip()), f"exit {a.rc}")
        first = re.sub(r"input\.ll:\d+:\d+", "input.ll", first)
        return {"status": "loud", "group": [first[:200]], "stderr": err, "expected": exp}
    ok, act = canon(a.out)
    if not ok:
        return {"status": "bad-ir", "group": [act.strip().splitlines()[0][:200] if act.strip() else "?"],
                "stderr": err, "expected": exp, "actual_raw": a.out.decode(errors="replace"), "why": act}
    if act == exp:
        return {"status": "identical"}
    diff = "".join(difflib.unified_diff(exp.splitlines(True), act.splitlines(True), "expected", "actual", n=2))
    return {"status": "differs", "group": [first_diff(diff)], "expected": exp, "actual": act, "diff": diff,
            "stderr": err}


def first_diff(diff: str) -> str:
    """A crude signature of a mismatch for grouping: the first removed/added line, value names blurred."""
    for l in diff.splitlines()[2:]:
        if l[:1] in "+-":
            return re.sub(r"%[\w.]+", "%v", re.sub(r"@[\w.]+", "@g", l))[:160]
    return "?"


def keep(d: Path, n: int, args: str, r: dict, src: Path):
    c = d / str(n)
    c.mkdir(parents=True, exist_ok=True)
    shutil.copy(src / "input.ll", c / "input.ll")
    (c / "args.txt").write_text(args + "\n")
    for k, f in [("expected", "expected.ll"), ("actual", "actual.ll"), ("actual_raw", "actual.ll"),
                 ("diff", "diff.txt"), ("stderr", "stderr.txt"), ("why", "why.txt")]:
        if r.get(k):
            (c / f).write_text(r[k])
    (c / "status.txt").write_text(r["status"] + "\n" + "\n".join(r.get("group", [])) + "\n")


class Fuzzer:
    def __init__(self, a):
        self.a = a
        self.opt = a.opt or str(REPO / "impl" / a.impl / "bin" / "opt")
        self.out = Path(a.out)
        self.out.mkdir(parents=True, exist_ok=True)
        self.lock = threading.Lock()
        self.tsv = open(self.out / "results.tsv", "a")
        self.counts = defaultdict(Counter)    # args -> status -> n
        self.groups = defaultdict(list)       # (status, group) -> [case/n]

    def record(self, d: Path, n: int, gen: str, args: str, r: dict, src: Path | None = None):
        st = r["status"]
        if st not in ("identical", "llvm-failed"):
            keep(d, n, args, r, src or d)
        with self.lock:
            self.counts[(gen, args)][st] += 1
            g = (r.get("group") or [""])[0]
            if st not in ("identical", "llvm-failed"):
                self.groups[(st, g)].append(f"{d.name}/{n}")
            self.tsv.write(f"{st}\t{d.name}/{n}\t{args}\t{g}\n")
            self.tsv.flush()
            if st in ("differs", "bad-ir"):
                print(f"  {st:9} {d.name}/{n}  {args}  | {g}", flush=True)

    def singles(self, d: Path, rnd: random.Random, n: int, gen: str, mid: bool):
        """--singles random single passes; with mid, on LLVM's -O2 output after its first K passes (random K)."""
        src = d
        if mid:
            m = d / "mid"
            m.mkdir(exist_ok=True)
            k = rnd.randint(5, 400)
            r = run([LLVM / "opt", "-O2", f"-opt-bisect-limit={k}", "-S", "input.ll", "-o", m / "input.ll"], cwd=d)
            if r.ok:
                src = m
        for p in rnd.sample(SINGLE, self.a.singles):
            args = f"-passes='{p}'"
            self.record(d, n, gen, args, compare(self.opt, src, args, self.a.timeout), src)
            n += 1
        return n

    def case_c2(self, seed: int):
        return self.case_c(seed, variant="2")

    def case_lto2(self, seed: int):
        return self.case_lto(seed, variant="2")

    def case_c3(self, seed: int):
        return self.case_c(seed, variant="3")

    def case_lto3(self, seed: int):
        return self.case_lto(seed, variant="3")

    def case_c(self, seed: int, variant=""):
        rnd = random.Random(seed * 7919 + 1)
        d = self.out / f"c{variant}-{seed}"
        d.mkdir(parents=True, exist_ok=True)
        cfg = rnd.choice(list(C_CONFIGS))
        src = subprocess.run([sys.executable, GEN_C, str(seed)] + GEN_FLAGS[variant], capture_output=True,
                             text=True, check=True).stdout
        (d / "prog.c").write_text(src)
        r = run([LLVM / "clang", *CFLAGS, *C_CONFIGS[cfg], "-S", "-emit-llvm", "prog.c", "-o", "input.ll"], cwd=d)
        if not r.ok:
            print(f"  clang failed on c-{seed}: {r.err_tail(300)}", flush=True)
            return d
        (d / "config.txt").write_text(cfg + "\n")
        n = 0
        g = "c" + variant
        for o in WHOLE:
            self.record(d, n, g, o, compare(self.opt, d, o, self.a.timeout))
            n += 1
        self.singles(d, rnd, n, g, mid=True)
        return d

    def case_stress(self, seed: int):
        rnd = random.Random(seed * 104729 + 3)
        d = self.out / f"stress-{seed}"
        d.mkdir(parents=True, exist_ok=True)
        size = rnd.choice([20, 50, 100, 200, 400])
        r = run([STRESS, f"-seed={seed}", f"-size={size}", "-o", "-"])
        if not r.ok:
            return d
        text = r.out.decode()
        if rnd.random() < 0.5:
            text = text.replace('source_filename = "/tmp/autogen.bc"\n',
                                'source_filename = "/tmp/autogen.bc"\n' + X86_HEADER)
        (d / "input.ll").write_text(text)
        n = 0
        self.record(d, n, "stress", "-O2", compare(self.opt, d, "-O2", self.a.timeout))
        self.singles(d, rnd, 1, "stress", mid=False)
        return d

    def case_lto(self, seed: int, variant=""):
        d = self.out / f"lto{variant}-{seed}"
        d.mkdir(parents=True, exist_ok=True)
        subprocess.run([sys.executable, GEN_C, str(seed), "--lto", str(d)] + GEN_FLAGS[variant], check=True)
        n = 0
        mods = []
        for tu in ["a", "b"]:
            r = run([LLVM / "clang", *CFLAGS, "-O2", "-flto", "-Xclang", "-disable-llvm-passes", "-S", "-emit-llvm",
                     f"{tu}.c", "-o", "input.ll"], cwd=d)
            if not r.ok:
                print(f"  clang failed on lto-{seed}: {r.err_tail(300)}", flush=True)
                return d
            args = "-passes='lto-pre-link<O2>'"
            self.record(d, n, "lto" + variant, args, compare(self.opt, d, args, self.a.timeout))
            n += 1
            r = run([LLVM / "opt", *shlex.split(args), "-S", "input.ll", "-o", f"{tu}.ll"], cwd=d)
            if not r.ok:
                return d
            mods.append(f"{tu}.ll")
        r = run([LLVM / "llvm-link", "-S", *mods, "-o", "input.ll"], cwd=d)
        if not r.ok:
            return d
        args = "-passes='internalize,lto<O2>' -internalize-public-api-list=main"
        self.record(d, n, "lto" + variant, args, compare(self.opt, d, args, self.a.timeout))
        return d

    def supported(self):
        """The passes of PassRegistry.def our opt accepts on a trivial module (cached in OUT/supported.txt)."""
        with self.lock:
            if getattr(self, "_supported", None) is not None:
                return self._supported
            f = self.out / "supported.txt"
            if not f.exists():
                t = cl_opts.table()
                ok = []
                with proc.Workdir() as wd:
                    (wd / "input.ll").write_text("define i32 @f(i32 %x) {\n  ret i32 %x\n}\n")
                    for name, p in sorted(t.items()):
                        if p.kind not in ("module", "function", "loop", "cgscc") or cl_opts.SKIP.search(name):
                            continue
                        if re.search(r"^(trigger-|invalidate|require|no-op|instrprof|.*san|.*-instr-|pgo|memprof|"
                                     r"ctx-|sample-|function-import|extract-blocks|module-inline|"
                                     r"default|thinlto|lto|fatlto|.*-pre-link)", name):
                            continue
                        w = {"loop": f"loop({name})", "cgscc": f"cgscc({name})"}.get(p.kind, name)
                        r = proc.run_limited([self.opt, f"-passes={w}", "-S", "input.ll", "-o", "-"], cwd=wd,
                                             cpu_limit=20)
                        if r.ok:
                            ok.append(name)
                f.write_text("\n".join(ok) + "\n")
            self._supported = f.read_text().split()
            return self._supported

    def pass_args(self, rnd: random.Random, name: str, x86: bool, extra_passes=()):
        t = cl_opts.table()
        p = t[name]
        text = cl_opts.random_params(rnd, p)
        if p.kind == "loop":
            text = f"loop-mssa({text})" if name in ("licm", "lnicm", "loop-sink") or rnd.random() < 0.3 else \
                f"loop({text})"
        elif p.kind == "cgscc":
            text = f"cgscc({text})"
        argv = cl_opts.random_opts(rnd, [name, *extra_passes])
        if x86 and name in cl_opts.TTI and rnd.random() < 0.6:
            argv += cl_opts.random_target(rnd)
        return " ".join([shlex.quote(f"-passes={text}"), *argv])

    def case_popt(self, seed: int):
        rnd = random.Random(seed * 15485863 + 5)
        d = self.out / f"popt-{seed}"
        d.mkdir(parents=True, exist_ok=True)
        size = rnd.choice([20, 50, 100, 200, 400])
        r = run([STRESS, f"-seed={seed}", f"-size={size}", "-o", "-"])
        if not r.ok:
            return d
        text = r.out.decode()
        x86 = rnd.random() < 0.7
        if x86:
            text = text.replace('source_filename = "/tmp/autogen.bc"\n',
                                'source_filename = "/tmp/autogen.bc"\n' + X86_HEADER)
        (d / "input.ll").write_text(text)
        sup = self.supported()
        n = 0
        for _ in range(self.a.singles):
            args = self.pass_args(rnd, rnd.choice(sup), x86)
            self.record(d, n, "popt", args, compare(self.opt, d, args, self.a.timeout))
            n += 1
        return d

    def corpus_tests(self):
        with self.lock:
            if getattr(self, "_corpus", None) is None:
                lines = (REPO / "impl" / self.a.impl / "passing.txt").read_text().split()
                self._corpus = sorted({l[:-5] for l in lines if l.endswith("::opt") and "/perf/" not in l})
            return self._corpus

    def case_corpus(self, seed: int):
        rnd = random.Random(seed * 32452843 + 7)
        d = self.out / f"corpus-{seed}"
        d.mkdir(parents=True, exist_ok=True)
        t = cl_opts.table()
        tests = self.corpus_tests()
        test = REPO / rnd.choice(tests)
        txt = test.read_text(errors="replace")
        lines = re.findall(r"^; @opt: (.*)$", txt, re.M)
        if not lines:
            return d
        (d / "test.txt").write_text(str(test.relative_to(REPO)) + "\n")
        x86 = "x86_64" in txt or "target triple" not in txt
        retarget = x86 and '"target-cpu"=' in txt and rnd.random() < 0.5
        if retarget:
            # the functions' own target: -mcpu doesn't override a "target-cpu" attribute, so rewrite it
            cpu = rnd.choice(cl_opts.CPUS)
            txt = re.sub(r'"target-cpu"="[^"]*"', f'"target-cpu"="{cpu}"', txt)
            (d / "test.txt").write_text(f"{test.relative_to(REPO)} with target-cpu={cpu}\n")
        (d / "input.ll").write_text(txt)
        n = 0
        seen = set()
        for _ in range(self.a.singles):
            base = rnd.choice(lines).strip()
            names = [w for w in re.findall(r"[a-z][a-z0-9-]*", base) if w in t]
            if base.startswith("-O") or "default<" in base or "lto<" in base or "pre-link" in base:
                names = rnd.sample(sorted(cl_opts.EXTRA), 4)
            argv = cl_opts.random_opts(rnd, names)
            if x86 and (any(w in cl_opts.TTI for w in names) or base.startswith("-O")) and rnd.random() < 0.5:
                argv += cl_opts.random_target(rnd)
            if retarget and rnd.random() < 0.5:
                argv = []
            if not argv and not retarget:
                continue
            args = " ".join([base, *argv])
            if args in seen:
                continue
            seen.add(args)
            self.record(d, n, "corpus", args, compare(self.opt, d, args, self.a.timeout))
            n += 1
        return d

    VEC_SINGLES = ["loop-vectorize", "slp-vectorizer", "vector-combine", "instcombine", "loop-unroll",
                   "loop-unroll-full", "load-store-vectorizer", "simplifycfg", "loop-idiom", "licm", "indvars",
                   "reassociate", "early-cse", "gvn", "loop-rotate", "aggressive-instcombine", "float2int",
                   "loop-load-elim", "loop-distribute", "instsimplify", "sccp", "dse"]

    def case_cvec(self, seed: int):
        rnd = random.Random(seed * 49979687 + 11)
        d = self.out / f"cvec-{seed}"
        d.mkdir(parents=True, exist_ok=True)
        src = subprocess.run([sys.executable, GEN_VEC, str(seed)], capture_output=True, text=True,
                             check=True).stdout
        (d / "prog.c").write_text(src)
        fm = rnd.choice([[], [], ["-ffast-math"], ["-fno-math-errno"], ["-ffp-contract=fast"],
                         ["-fno-signed-zeros", "-freciprocal-math"], ["-fassociative-math", "-fno-signed-zeros",
                         "-fno-trapping-math"], ["-ffinite-math-only"], ["-ffast-math", "-fno-finite-math-only"]])
        tgt = rnd.choice([[], ["-march=x86-64-v3"], ["-march=x86-64-v4"], ["-mavx2", "-mfma"],
                          ["-march=skylake-avx512"], ["-march=znver4"], ["-msse4.2"], ["-march=sapphirerapids"],
                          ["-march=sapphirerapids", "-mprefer-vector-width=512"], ["-mavx512fp16", "-mavx512vl"],
                          ["-march=x86-64-v4", "-mprefer-vector-width=512"], ["-march=alderlake"],
                          ["-march=btver2"], ["-march=atom"], ["-march=icelake-server"], ["-march=znver3"],
                          ["-march=znver5"], ["-march=haswell"], ["-mavx", "-mno-avx2"], ["-march=goldmont"]])
        cfg = rnd.choice(["pipeline", "pipeline", "pipeline-g", "O0"])
        r = run([LLVM / "clang", *CFLAGS, *C_CONFIGS[cfg], *fm, *tgt, "-S", "-emit-llvm", "prog.c", "-o",
                 "input.ll"], cwd=d)
        if not r.ok:
            print(f"  clang failed on cvec-{seed}: {r.err_tail(300)}", flush=True)
            return d
        (d / "config.txt").write_text(" ".join([cfg, *fm, *tgt]) + "\n")
        n = 0
        for o in ["-O2", "-O3"]:
            self.record(d, n, "cvec", o, compare(self.opt, d, o, self.a.timeout))
            n += 1
        # singles on a mid-pipeline input, the vectorizer neighbourhood with random options
        m = d / "mid"
        m.mkdir(exist_ok=True)
        k = rnd.randint(5, 600)
        src_dir = d
        if run([LLVM / "opt", "-O3", f"-opt-bisect-limit={k}", "-S", "input.ll", "-o", m / "input.ll"], cwd=d).ok:
            src_dir = m
        if rnd.random() < 0.5:
            # clang's "target-cpu"/"target-features" attributes win over -mcpu/-mattr: retarget the functions
            t = (src_dir / "input.ll").read_text()
            cpu = rnd.choice(cl_opts.CPUS)
            t = re.sub(r'"target-cpu"="[^"]*"', f'"target-cpu"="{cpu}"', t)
            if rnd.random() < 0.5:
                t = re.sub(r' "target-features"="[^"]*"', "", t)
            r2 = d / "retarget"
            r2.mkdir(exist_ok=True)
            (r2 / "input.ll").write_text(t)
            (d / "config.txt").write_text((d / "config.txt").read_text().strip() + f" singles-retarget={cpu}\n")
            src_dir = r2
        for p in rnd.sample(self.VEC_SINGLES, self.a.singles):
            args = self.pass_args(rnd, p, True)
            self.record(d, n, "cvec", args, compare(self.opt, src_dir, args, self.a.timeout), src_dir)
            n += 1
        return d

    def one(self, gen: str, seed: int):
        try:
            d = getattr(self, "case_" + gen)(seed)
        except Exception as e:  # a generator bug must not stop the run
            print(f"  {gen}-{seed}: {type(e).__name__}: {e}", flush=True)
            return
        # keep only cases with a non-identical comparison
        if not any(p.is_dir() and p.name.isdigit() for p in d.iterdir()):
            shutil.rmtree(d, ignore_errors=True)

    def main(self):
        gens = self.a.gen.split(",")
        jobs = [(gens[i % len(gens)], self.a.seed + i) for i in range(self.a.count)]
        with ThreadPoolExecutor(self.a.jobs) as ex:
            list(ex.map(lambda j: self.one(*j), jobs))
        self.summary()

    def summary(self):
        lines = ["inputs per pipeline (identical / differs / bad-ir / loud / llvm-failed):"]
        for gen, args in sorted(self.counts):
            c = self.counts[(gen, args)]
            lines.append(f"  {gen:6} {args:60} " + " / ".join(str(c[s]) for s in STATUSES))
        tot = Counter()
        for c in self.counts.values():
            tot.update(c)
        lines.append("total: " + ", ".join(f"{s} {tot[s]}" for s in STATUSES))
        for st in ["differs", "bad-ir", "loud"]:
            gs = sorted(((g, v) for (s, g), v in self.groups.items() if s == st), key=lambda x: -len(x[1]))
            if gs:
                lines.append(f"\n{st} groups:")
                for g, v in gs[:40]:
                    lines.append(f"  {len(v):4}  {g}    e.g. {' '.join(v[:3])}")
        text = "\n".join(lines) + "\n"
        (self.out / "summary.txt").write_text(text)
        print(text)


# ---------------------------------------------------------------- reduction

def interesting(a) -> int:
    """Exit 0 if FILE still shows the mismatch: LLVM succeeds and our opt exits 0 with different output (--want
    differs) or with output that doesn't assemble (--want bad-ir), or fails (--want loud); with --match, the diff
    (or the assembler error, or our stderr) must also match REGEX."""
    f = Path(a.file).resolve()
    with proc.Workdir() as wd:
        shutil.copy(f, wd / "input.ll")
        r = compare(a.opt or str(REPO / "impl" / a.impl / "bin" / "opt"), wd, a.args, a.timeout)
    if r["status"] != a.want:
        return 1
    if a.match and not re.search(a.match, r.get("diff") or r.get("why") or r.get("stderr") or ""):
        return 1
    return 0


def bisect(c: Path, opt: str, timeout: float) -> Path | None:
    """For a whole-pipeline comparison: find the first pass after which the outputs differ (-opt-bisect-limit=N on
    both tools), and if running that pass alone on LLVM's output after N-1 passes reproduces the mismatch, make it
    a new comparison c/bisect/ (smaller and faster to reduce). Returns that directory or None."""
    args = shlex.split((c / "args.txt").read_text().strip())
    trace = run([LLVM / "opt", *args, "-opt-bisect-limit=1000000", "-disable-output", "input.ll"], cwd=c)
    names = re.findall(r"BISECT: running pass \((\d+)\) (.*) on (.*)", trace.err.decode(errors="replace"))
    if not names:
        return None

    def same(n):
        r = compare(opt, c, " ".join(shlex.quote(x) for x in args + [f"-opt-bisect-limit={n}"]), timeout)
        return r["status"] == "identical"
    lo, hi = 0, len(names)       # same(lo) (assumed), not same(hi)
    if same(hi):
        return None
    while hi - lo > 1:
        mid = (lo + hi) // 2
        if same(mid):
            lo = mid
        else:
            hi = mid
    _, pname, unit = names[hi - 1]
    print(f"first differing pass: ({hi}) {pname} on {unit}", flush=True)
    b = c / "bisect"
    b.mkdir(exist_ok=True)
    r = run([LLVM / "opt", *args, f"-opt-bisect-limit={lo}", "-S", "input.ll", "-o", b / "input.ll"], cwd=c)
    if not r.ok:
        return None
    # the pass as the pipeline spells it (instcombine<max-iterations=1;no-verify-fixpoint>, ...), then plain
    pp = run([LLVM / "opt", *args, "-print-pipeline-passes", "-disable-output", "input.ll"], cwd=c).out.decode()
    spelled = sorted(set(re.findall(re.escape(pname) + r"<[^<>]*>", pp)))
    wraps = []
    for p in spelled + [pname]:
        wraps += [p, f"function({p})", f"loop-mssa({p})", f"loop({p})", f"cgscc({p})"]
    for wrap in wraps:
        pa = f"-passes='{wrap}'"
        res = compare(opt, b, pa, timeout)
        if res["status"] in ("differs", "bad-ir"):
            keep(b, 0, pa, res, b)
            print(f"reproduces alone: {pa} on {b / '0' / 'input.ll'}", flush=True)
            return b / "0"
    print("the pass alone does not reproduce it", flush=True)
    return None


def reduce(a) -> int:
    c = Path(a.dir).resolve()
    if a.bisect:
        c = bisect(c, a.opt or str(REPO / "impl" / a.impl / "bin" / "opt"), 60) or c
    args = (c / "args.txt").read_text().strip()
    want = (c / "status.txt").read_text().split("\n")[0]
    test = c / "interesting.sh"
    m = f" --match {shlex.quote(a.match)}" if a.match else ""
    sys.stdout.flush()
    test.write_text(f"#!/bin/sh\nexec {shlex.quote(sys.executable)} {shlex.quote(str(Path(__file__).resolve()))} "
                    f"interesting --impl {a.impl}{' --opt=' + shlex.quote(a.opt) if a.opt else ''} --args={shlex.quote(args)} --want {want}{m} \"$1\"\n")
    test.chmod(0o755)
    r = subprocess.run([LLVM / "llvm-reduce", f"--test={test}", f"-j={a.jobs}", "-o", c / "reduced.ll",
                        c / "input.ll"], cwd=c)
    if r.returncode == 0:
        print(f"{c / 'reduced.ll'}: {sum(1 for _ in open(c / 'reduced.ll'))} lines; args: {args}")
    return r.returncode


def recheck(a) -> int:
    """Rerun every kept comparison under OUT (after a fix); prints the ones that still don't match."""
    opt = a.opt or str(REPO / "impl" / a.impl / "bin" / "opt")
    dirs = sorted(p.parent for p in Path(a.out).glob("*/*/args.txt"))
    def one(c):
        r = compare(opt, c, (c / "args.txt").read_text().strip(), 60)
        return c, r
    with ThreadPoolExecutor(a.jobs) as ex:
        for c, r in ex.map(one, dirs):
            g = (r.get("group") or [""])[0]
            print(f"{r['status']:10} {c.relative_to(a.out)}  {(c / 'args.txt').read_text().strip()}  | {g}", flush=True)
    return 0


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    f = sub.add_parser("fuzz")
    f.add_argument("--impl", default="jai")
    f.add_argument("--gen", default="c,stress,lto")
    f.add_argument("--count", type=int, default=30)
    f.add_argument("--seed", type=int, default=1)
    f.add_argument("-j", "--jobs", type=int, default=max(1, (os.cpu_count() or 2) // 2))
    f.add_argument("--singles", type=int, default=3, help="random single passes per input")
    f.add_argument("--timeout", type=float, default=60, help="CPU seconds per run of our opt")
    f.add_argument("--out", default="/tmp/fuzz-out")
    r = sub.add_parser("reduce")
    r.add_argument("dir")
    r.add_argument("--impl", default="jai")
    r.add_argument("--match", default="")
    r.add_argument("--bisect", action="store_true", help="first narrow a pipeline down to the first differing pass")
    r.add_argument("-j", "--jobs", type=int, default=4)
    i = sub.add_parser("interesting")
    i.add_argument("file")
    i.add_argument("--impl", default="jai")
    i.add_argument("--args", required=True)
    i.add_argument("--want", default="differs")
    i.add_argument("--match", default="")
    i.add_argument("--timeout", type=float, default=60)
    rc = sub.add_parser("recheck")
    rc.add_argument("out")
    rc.add_argument("--impl", default="jai")
    rc.add_argument("-j", "--jobs", type=int, default=8)
    for p in (f, r, i, rc):
        p.add_argument("--opt", default="", help="our opt binary (default impl/<impl>/bin/opt); use a copy while "
                       "rebuilding the implementation, or reductions see a changing tool")
    a = ap.parse_args()
    if a.cmd == "fuzz":
        Fuzzer(a).main()
        return 0
    return {"reduce": reduce, "recheck": recheck, "interesting": interesting}[a.cmd](a)


if __name__ == "__main__":
    sys.exit(main())
