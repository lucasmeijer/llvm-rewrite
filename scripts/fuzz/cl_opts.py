#!/usr/bin/env python3
"""The option space of single passes, read from LLVM's sources, for scripts/fuzz/run.py's `popt` and `corpus`
generators: each pass in PassRegistry.def with its textual parameters (`simplifycfg<bonus-inst-threshold=N;...>`)
and the cl::opts of the .cpp files that implement it (plus the analyses it is known to lean on).

    scripts/fuzz/cl_opts.py table [PASS...]     print the table (pass, kind, params, files, cl::opts)

Library: table() -> {pass: Pass}; random_args(rnd, passes, x86) -> (pass pipeline text, extra argv list).
"""
import functools
import random
import re
import subprocess
import sys
from dataclasses import dataclass, field
from pathlib import Path

LLVM_SRC = Path("/opt/llvm-project-23.1.5/llvm")

# Options never randomized: debugging/printing/output files, options that make LLVM assert or loop forever by
# design, and options that only select inputs we don't have.
SKIP = re.compile(r"print|debug|view|dump|verify|stats|dot|remark|file|graph|-only$|trace|crash|abort|"
                  r"write|read|path|profile-|sample|pgo|^disable-.*-pass$|bisect|time|-bc$|^stress-|"
                  r"output|cfg-func-name|^vplan-build-stress-test$|^vplan-print|^tail-predication$|"
                  r"^extra-vectorizer-passes$|^enable-lto-internalization$|-wpd|import|summary|^lint-|"
                  r"^safe-stack|^sanitizer|^asan|^hwasan|^msan|^tsan|^dfsan|^memprof|^instrprof|^ctx-")

# Analyses a pass's result depends on whose cl::opts are worth randomizing too (file globs under lib/).
SHARED = {
    "loop": ["Analysis/ScalarEvolution.cpp", "Transforms/Utils/LoopUtils.cpp"],
    "lvlike": ["Analysis/LoopAccessAnalysis.cpp", "Analysis/ScalarEvolution.cpp"],
    "mem": ["Analysis/MemorySSA.cpp", "Analysis/BasicAliasAnalysis.cpp", "Analysis/MemoryDependenceAnalysis.cpp"],
    "inline": ["Analysis/InlineCost.cpp", "Analysis/InlineAdvisor.cpp"],
    "lvi": ["Analysis/LazyValueInfo.cpp"],
    "vt": ["Analysis/ValueTracking.cpp", "Analysis/InstructionSimplify.cpp"],
    "ic": ["Transforms/InstCombine/InstructionCombining.cpp"],
}
EXTRA = {
    "loop-vectorize": ["lvlike", "Transforms/Vectorize/VPlan*.cpp", "Transforms/Vectorize/LoopVectorizationLegality.cpp",
                       "Transforms/Vectorize/LoopVectorizationPlanner.cpp"],
    "loop-load-elim": ["lvlike"], "loop-distribute": ["lvlike"], "loop-versioning-licm": ["lvlike"],
    "loop-versioning": ["lvlike"], "loop-fusion": ["loop"], "loop-interchange": ["loop"],
    "inline": ["inline"], "always-inline": ["inline"], "partial-inliner": ["inline"],
    "jump-threading": ["lvi"], "correlated-propagation": ["lvi"],
    "gvn": ["mem"], "dse": ["mem"], "licm": ["mem"], "memcpyopt": ["mem"], "early-cse": ["mem"], "newgvn": ["mem"],
    "instcombine": ["vt"], "instsimplify": ["vt"],
    "simplifycfg": ["Transforms/Utils/SimplifyCFG.cpp"],
    "slp-vectorizer": ["Transforms/Vectorize/SLPVectorizer.cpp"],
    "indvars": ["loop", "Transforms/Utils/ScalarEvolutionExpander.cpp", "Transforms/Utils/SimplifyIndVar.cpp"],
    "loop-unroll": ["loop", "Transforms/Utils/LoopUnroll*.cpp", "Transforms/Utils/LoopPeel.cpp"],
    "loop-unroll-full": ["loop", "Transforms/Utils/LoopUnroll*.cpp", "Transforms/Utils/LoopPeel.cpp",
                         "Transforms/Scalar/LoopUnrollPass.cpp"],
    "loop-rotate": ["Transforms/Utils/LoopRotationUtils.cpp"],
    "simple-loop-unswitch": ["loop"],
    "loop-idiom": ["loop"], "loop-deletion": ["loop"], "loop-reduce": ["loop"],
    "ipsccp": ["Transforms/IPO/FunctionSpecialization.cpp", "Transforms/Utils/SCCPSolver.cpp"],
    "sccp": ["Transforms/Utils/SCCPSolver.cpp"],
    "globalopt": ["Transforms/Utils/Evaluator.cpp"],
    "sroa": [], "mem2reg": ["Transforms/Utils/PromoteMemoryToRegister.cpp"],
}
# Passes whose decisions depend on the target (TTI): -mcpu/-mattr are varied for them (x86 inputs only).
TTI = {"loop-vectorize", "slp-vectorizer", "vector-combine", "loop-unroll", "loop-unroll-full", "simplifycfg",
       "instcombine", "loop-idiom", "aggressive-instcombine", "loop-data-prefetch", "load-store-vectorizer",
       "inline", "speculative-execution", "consthoist", "loop-reduce", "indvars", "licm", "gvn-hoist",
       "separate-const-offset-from-gep", "slsr", "loop-interchange", "loop-flatten", "infer-address-spaces",
       "codegenprepare", "interleaved-access", "expand-memcmp", "partially-inline-libcalls", "jump-threading",
       "simple-loop-unswitch", "loop-rotate", "hotcoldsplit", "function-specialization", "ipsccp", "sroa",
       "loop-unroll-and-jam", "tailcallelim", "lower-matrix-intrinsics", "scalarizer", "dfa-jump-threading",
       "loop-sink", "sink", "memcpyopt", "x86-partial-reduction", "early-cse"}
CPUS = ["x86-64", "x86-64-v2", "x86-64-v3", "x86-64-v4", "haswell", "skylake", "skylake-avx512", "znver2",
        "znver3", "znver4", "btver2", "atom", "silvermont", "sandybridge", "icelake-server", "sapphirerapids",
        "goldmont", "core2", "nehalem", "alderlake"]
FEATS = ["sse4.1", "sse4.2", "ssse3", "avx", "avx2", "fma", "avx512f", "avx512bw", "avx512vl", "avx512dq",
         "bmi", "bmi2", "popcnt", "lzcnt", "f16c", "avx512fp16", "avx512vnni", "prefer-256-bit", "slow-unaligned-mem-16",
         "fast-variable-perlane-shuffle", "sse2", "cmov", "avxvnni", "avx512bf16", "xop", "fma4", "sse4a"]


@dataclass
class Opt:
    name: str
    type: str
    init: str
    values: list = field(default_factory=list)


@dataclass
class Pass:
    name: str
    kind: str               # module, function, loop, cgscc, ...
    cls: str
    params: list            # "no-x;x;name=N" items
    files: list = field(default_factory=list)
    opts: list = field(default_factory=list)


def _registry():
    text = (LLVM_SRC / "lib/Passes/PassRegistry.def").read_text()
    out = {}
    for m in re.finditer(r"\b([A-Z_]+)_PASS(_WITH_PARAMS)?\s*\(\s*\"([^\"]+)\"\s*,\s*(?:\"(\w+)\"|(\w+))", text):
        macro, wp, name, cls1, cls2 = m.groups()
        if "ANALYSIS" in macro or "ALIAS" in macro:
            continue
        kind = macro.split("_")[0].lower()
        params = []
        if wp:
            # the last string literal of the macro call is the params list
            end = text.find("\n" + macro[:3], m.end())
            body = text[m.end(): end if end > 0 else len(text)]
            body = body[: body.find(")\n") + 1] if ")\n" in body else body
            lits = re.findall(r"\"((?:[^\"\\]|\\.)*)\"", body)
            if lits:
                params = [p for p in "".join(lits).split(";") if p]
        out.setdefault(name, Pass(name, kind, cls1 or cls2, params))
    return out


@functools.lru_cache(None)
def _run_index():
    """ClassName -> .cpp defining ClassName::run."""
    r = subprocess.run(["grep", "-rnoE", r"^[A-Za-z_:<>]*[ *&]*\b[A-Za-z0-9_]+::run\(", "--include=*.cpp",
                        str(LLVM_SRC / "lib")], capture_output=True, text=True)
    idx = {}
    for line in r.stdout.splitlines():
        f, _, s = line.split(":", 2)
        m = re.search(r"([A-Za-z0-9_]+)::run\($", s)
        if m:
            idx.setdefault(m.group(1), f)
    return idx


def parse_opts(path: Path):
    text = path.read_text(errors="replace")
    m = re.search(r"#define DEBUG_TYPE \"([^\"]+)\"", text)
    dt = m.group(1) if m else ""
    out = []
    for m in re.finditer(r"cl::opt<\s*([^>]*?)\s*>\s*(?:\w+\s*)?\(", text):
        # find the end of the constructor call
        i, depth = m.end(), 1
        while i < len(text) and depth:
            if text[i] == "(":
                depth += 1
            elif text[i] == ")":
                depth -= 1
            elif text[i] == '"':
                i += 1
                while i < len(text) and text[i] != '"':
                    i += 2 if text[i] == "\\" else 1
            i += 1
        body = text[m.end(): i - 1]
        # the name: adjacent string literals and DEBUG_TYPE ("disable-" DEBUG_TYPE "-all")
        nm = re.match(r"\s*((?:\"[^\"]*\"|DEBUG_TYPE)(?:\s*(?:\"[^\"]*\"|DEBUG_TYPE))*)", body)
        if not nm:
            continue
        if "DEBUG_TYPE" in nm.group(1) and not dt:
            continue
        name = "".join(dt if t == "DEBUG_TYPE" else t[1:-1]
                       for t in re.findall(r"\"[^\"]*\"|DEBUG_TYPE", nm.group(1)))
        ty = m.group(1).split(",")[0].strip()
        init = re.search(r"cl::init\(([^()]*(?:\([^()]*\))?[^()]*)\)", body)
        vals = re.findall(r"clEnumValN\([^,]+,\s*\"([^\"]*)\"", body)
        out.append(Opt(name, ty, init.group(1).strip() if init else "", vals))
    return out


@functools.lru_cache(None)
def table():
    reg = _registry()
    idx = _run_index()
    for p in reg.values():
        files = []
        f = idx.get(p.cls)
        if f:
            files.append(f)
        for e in EXTRA.get(p.name, []):
            for g in SHARED.get(e, [e]):
                files += [str(x) for x in sorted((LLVM_SRC / "lib").glob(g))]
        seen, opts = set(), []
        for f in dict.fromkeys(files):
            for o in parse_opts(Path(f)):
                if o.name in seen or SKIP.search(o.name):
                    continue
                if o.type in ("std::string",) or (o.values == [] and o.type not in INTS + FLOATS + ["bool", "ElementCount"]):
                    continue
                seen.add(o.name)
                opts.append(o)
        p.files = list(dict.fromkeys(files))
        p.opts = opts
    return reg


INTS = ["unsigned", "int", "uint32_t", "uint64_t", "unsigned int", "size_t", "unsigned long", "int64_t", "int32_t"]
FLOATS = ["float", "double"]


def _num(s: str):
    s = s.strip().rstrip("uUlL")
    try:
        return int(s, 0)
    except ValueError:
        try:
            return float(s.rstrip("f"))
        except ValueError:
            return None


def random_value(rnd: random.Random, o: Opt) -> str:
    if o.values:
        return rnd.choice(o.values)
    if o.type == "ElementCount":
        return str(rnd.choice([1, 2, 4, 8, 16]))
    if o.type == "bool":
        d = o.init.strip() == "true"
        return "false" if (rnd.random() < 0.8 and d) else ("true" if not d or rnd.random() < 0.5 else "false")
    d = _num(o.init)
    if o.type in FLOATS:
        c = [0.0, 0.5, 1.0, 2.0, 10.0, 0.1]
        if isinstance(d, (int, float)):
            c += [d * 2, d / 2, d * 10]
        return repr(round(rnd.choice(c), 4))
    c = [0, 1, 2, 3, 4, 8, 16, 32, 64, 100, 1000]
    if isinstance(d, (int, float)):
        d = int(d)
        c += [d + 1, max(d - 1, 0), d * 2, d // 2, d * 4, d // 4] * 2
    v = rnd.choice(c)
    if o.type.startswith("int") and rnd.random() < 0.05:
        v = -1
    return str(v)


def random_params(rnd: random.Random, p: Pass) -> str:
    """Random textual parameters for a pass, e.g. `simplifycfg<bonus-inst-threshold=3;no-hoist-common-insts>`."""
    if not p.params or rnd.random() < 0.3:
        return p.name
    chosen = []
    for item in rnd.sample(p.params, min(len(p.params), rnd.randint(1, 3))):
        if "=N" in item or item.endswith("=N") or "=" in item:
            k = item.split("=")[0]
            if k.startswith("no-"):
                continue
            if "N" in item.split("=", 1)[1] or "<" in item:
                chosen.append(f"{k}={rnd.choice([0, 1, 2, 3, 4, 8, 16, 100])}")
            continue
        if re.fullmatch(r"[\w.-]+", item) and item not in ("O0",):
            chosen.append(item)
    # O1/O2/O3 style levels are mutually exclusive: keep one
    lv = [c for c in chosen if re.fullmatch(r"O[0-3]|Os|Oz", c)]
    chosen = [c for c in chosen if c not in lv[1:]]
    return f"{p.name}<{';'.join(chosen)}>" if chosen else p.name


def random_opts(rnd: random.Random, passes, n=None):
    t = table()
    pool = [o for p in passes if p in t for o in t[p].opts]
    if not pool:
        return []
    n = n if n is not None else rnd.choice([1, 1, 2, 2, 3, 4])
    return [f"-{o.name}={random_value(rnd, o)}" for o in rnd.sample(pool, min(n, len(pool)))]


def random_target(rnd: random.Random):
    a = []
    if rnd.random() < 0.7:
        a.append(f"-mcpu={rnd.choice(CPUS)}")
    if rnd.random() < 0.5:
        a.append("-mattr=" + ",".join(f"{rnd.choice('+-')}{f}" for f in rnd.sample(FEATS, rnd.randint(1, 3))))
    return a


def main():
    if len(sys.argv) < 2 or sys.argv[1] != "table":
        print(__doc__)
        return 2
    t = table()
    names = sys.argv[2:] or sorted(t)
    for n in names:
        p = t[n]
        print(f"{n} [{p.kind}] {p.cls} params={';'.join(p.params)}")
        for f in p.files:
            print(f"    file {Path(f).relative_to(LLVM_SRC)}")
        for o in p.opts:
            print(f"    -{o.name} <{o.type}> init={o.init} {'|'.join(o.values)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
