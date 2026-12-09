#!/usr/bin/env python3
"""A text instrumentation profile (.proftext) for many IR files at once, for sweeping `pgo-instr-use`.

For every file, LLVM's `opt -passes=<gen pipeline>` (default `pgo-instr-gen`) instruments it; each function's PGO name,
CFG hash, number of counters and number of value-profile sites per kind are read off the llvm.instrprof.* calls, and
the function gets random (seeded, reproducible) counter values and value profiles (indirect-call targets are names of
functions of the same file, memop sizes small integers). Some functions get all-zero counters. Merge the result
with LLVM's llvm-profdata (scripts/ensure-llvm-profdata.sh) into the indexed profile opt reads, then sweep:

  impl/jai/tools/pgo_use_profile_gen.py --out /tmp/x/corpus.proftext $(cut -d: -f1 impl/jai/passing.txt | sort -u | grep '\\.ll$')
  $(scripts/ensure-llvm-profdata.sh) merge /tmp/x/corpus.proftext -o /tmp/x/corpus.profdata
  ./harness/run sweep --impl jai --passes pgo-instr-use --extra=-pgo-test-profile-file=/tmp/x/corpus.profdata

Options: --cs (with --pipeline '... -cspgo-kind=cspgo-instr-gen-pipeline -cs-profilegen-file=x': the CS records,
merged with the non-CS profile by llvm-profdata merge a.proftext b.proftext), --gen '<passes>', --gen-flags '<flags>' (e.g. -pgo-instrument-entry, then add --entry-first), --pipeline
'<opt args>' (e.g. '-O2 -pgo-kind=pgo-instr-gen-pipeline': the IR after the pipeline's own pgo-instr-gen, so the
hashes match what the -pgo-instr-use-pipeline's pgo-instr-use sees after the pre-inliner), -j N.
"""
import argparse, os, random, re, shlex, subprocess, sys, zlib
from concurrent.futures import ThreadPoolExecutor

OPT = "/opt/llvm-23.1.5/bin/opt"
NAME_VAR = re.compile(r'^@(__profn_[^ ]+|"__profn_[^"]+") = .*?c"((?:[^"\\]|\\[0-9A-Fa-f]{2}|\\\\)*)"', re.M)
INC = re.compile(r'@llvm\.instrprof\.(increment|increment\.step|cover|timestamp)\(ptr (@[^,]+), i64 (-?\d+), i32 (\d+), i32 (\d+)')
VP = re.compile(r'@llvm\.instrprof\.value\.profile\(ptr (@[^,]+), i64 (-?\d+), i64 [^,]+, i32 (\d+), i32 (\d+)\)')
FUNC = re.compile(r'^define [^@]*@("[^"]+"|[\w.$-]+)\(', re.M)


def unescape(s: str) -> str:
    out = bytearray()
    i = 0
    while i < len(s):
        if s[i] == "\\" and i + 2 < len(s) + 1 and re.match(r"[0-9A-Fa-f]{2}", s[i + 1:i + 3]):
            out.append(int(s[i + 1:i + 3], 16)); i += 3
        elif s[i] == "\\" and s[i + 1:i + 2] == "\\":
            out.append(0x5c); i += 2
        else:
            out += s[i].encode(); i += 1
    return out.decode("latin-1")


def one(path, gen, gen_flags, pipeline):
    try:
        return one_inner(path, gen, gen_flags, pipeline)
    except subprocess.TimeoutExpired:
        print(f"timeout: {path}", file=sys.stderr)
        return []


def one_inner(path, gen, gen_flags, pipeline):
    if pipeline:
        # a whole pipeline (`-O2 -pgo-kind=pgo-instr-gen-pipeline`): the IR right after its PGOInstrumentationGen
        # (which -print-after knows by the class's last registered name, ctx-instr-gen)
        r = subprocess.run([OPT, *shlex.split(pipeline), "-print-after=ctx-instr-gen", "-disable-output", path],
                           capture_output=True, timeout=300)
        if r.returncode != 0:
            return []
        text = r.stderr.decode("latin-1")
    else:
        r = subprocess.run([OPT, f"-passes={gen}", *shlex.split(gen_flags), "-S", path, "-o", "-"], capture_output=True, timeout=120)
        if r.returncode != 0:
            return []
        text = r.stdout.decode("latin-1")
    names = {"@" + m.group(1): unescape(m.group(2)) for m in NAME_VAR.finditer(text)}
    funcs = {}
    for m in INC.finditer(text):
        var, h, n = m.group(2), int(m.group(3)), int(m.group(4))
        if var not in names:
            continue
        funcs.setdefault((names[var], h & 0xFFFFFFFFFFFFFFFF), {"n": n, "vp": {}})
    for m in VP.finditer(text):
        var, h, kind, idx = m.group(1), int(m.group(2)) & 0xFFFFFFFFFFFFFFFF, int(m.group(3)), int(m.group(4))
        if var in names and (names[var], h) in funcs:
            vp = funcs[(names[var], h)]["vp"]
            vp[kind] = max(vp.get(kind, 0), idx + 1)
    targets = sorted({m.group(1).strip('"') for m in FUNC.finditer(text)} - {""}) or ["main"]
    targets = [t for t in targets if not t.startswith("$")] or ["main"]
    return [(name, h, d["n"], d["vp"], targets) for (name, h), d in funcs.items()]


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="+")
    ap.add_argument("--out", required=True)
    ap.add_argument("--gen", default="pgo-instr-gen")
    ap.add_argument("--gen-flags", default="")
    ap.add_argument("--pipeline", default="", help="opt arguments of an instrumenting pipeline, e.g. '-O2 -pgo-kind=pgo-instr-gen-pipeline'")
    ap.add_argument("--entry-first", action="store_true")
    ap.add_argument("--cs", action="store_true", help="a context-sensitive profile (:csir; the records' hashes carry the CS bit)")
    ap.add_argument("-j", type=int, default=6)
    a = ap.parse_args()
    with ThreadPoolExecutor(a.j) as ex:
        results = list(ex.map(lambda f: one(f, a.gen, a.gen_flags, a.pipeline), a.files))
    seen = set()
    out = [":csir" if a.cs else ":ir"] + ([":entry_first"] if a.entry_first else [])
    nfun = 0
    for recs in results:
        for name, h, n, vp, targets in recs:
            # a line starting with '$' is a bitmap line in the text format: skip such (Swift) names
            if (name, h) in seen or "\n" in name or not name or name.startswith("$"):
                continue
            seen.add((name, h))
            R = random.Random(zlib.crc32(f"{name}/{h}".encode()))
            zero = R.random() < 0.08
            big = R.random() < 0.05
            counts = [0 if zero else (R.choice([0, 0, 1, 2, 5, 10, 100, 1000, 12345]) * (10**10 if big else 1) + R.randint(0, 3)) for _ in range(n)]
            out += [name, "# Func Hash:", str(h), "# Num Counters:", str(n), "# Counter Values:"] + [str(c) for c in counts]
            if vp:
                kinds = sorted(vp)
                out += ["# Num Value Kinds:", str(len(kinds))]
                for k in kinds:
                    out += [f"# ValueKind = {['IPVK_IndirectCallTarget', 'IPVK_MemOPSize', 'IPVK_VTableTarget'][k]}:", str(k),
                            "# NumValueSites:", str(vp[k])]
                    for _ in range(vp[k]):
                        nv = R.choice([0, 1, 2, 3, 5])
                        if k == 0:
                            vals = R.sample(targets, min(nv, len(targets)))
                        else:
                            vals = [str(v) for v in R.sample(range(0, 300), nv)]
                        out.append(str(len(vals)))
                        out += [f"{v}:{R.randint(1, 5000)}" for v in vals]
            out.append("")
            nfun += 1
    with open(a.out, "w") as f:
        f.write("\n".join(out) + "\n")
    print(f"{nfun} functions from {len(a.files)} files -> {a.out}", file=sys.stderr)


if __name__ == "__main__":
    main()
