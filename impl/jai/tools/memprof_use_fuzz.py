#!/usr/bin/env python3
"""Random MemProf profiles for real debug-info modules, to compare `memprof-use` of LLVM and impl/jai.

For each input file (with !dbg locations; e.g. tests/e2e/O0-g/**): `malloc` becomes `_Znwm` (an allocation with a
hot/cold variant, so alloc sites match), every call's inline chain of DILocations gives frames (GUID of the
subprogram's linkage name or name, line offset from the subprogram line, column), and a YAML MemProf profile gets
allocation contexts (the allocation's frames plus 0-3 random caller frames, cold / not cold / hot by random
MemInfoBlocks) and call sites for the functions; sometimes columns are dropped or line offsets drift (for
-memprof-salvage-stale-profile). LLVM's llvm-profdata makes the indexed profile; both opts run memprof-use under
several flag sets; outputs are canonicalized with LLVM's opt -S and compared, stderr too.

usage: memprof_use_fuzz.py [-j N] [--seeds K] [--keep DIR] [--pre '-O2'] files...   (report on stdout; exit 0)
"""
import argparse, os, random, re, subprocess, sys, tempfile, zlib
from concurrent.futures import ThreadPoolExecutor

LLVM = "/opt/llvm-23.1.5/bin"
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
JAI = os.path.join(REPO, "impl/jai/bin/opt")
PROFDATA = subprocess.run([os.path.join(REPO, "scripts/ensure-llvm-profdata.sh")], capture_output=True, text=True).stdout.strip()
FLAGS = [
    [],
    ["-memprof-print-match-info", "-memprof-print-matched-alloc-stack"],
    ["-memprof-report-hinted-sizes", "-memprof-keep-all-not-cold-contexts"],
    ["-memprof-callsite-cold-threshold=60", "-memprof-matching-cold-threshold=70", "-memprof-report-hinted-sizes"],
    ["-memprof-salvage-stale-profile", "-memprof-use-hot-hints", "-memprof-ave-lifetime-cold-threshold=0"],
    ["-pass-remarks=memprof|memory-profile-info", "-pass-remarks-analysis=memprof", "-pgo-warn-missing-function"],
    ["PIPELINE", "-O2"],                       # -O2 -memory-profile-file=<profile> (MemProfUse after the pre-inliner)
    ["PIPELINE", "-passes=thinlto-pre-link<O2>"],
]
MD_LINE = re.compile(r"^!(\d+) = (distinct )?!(DILocation|DISubprogram|DILexicalBlock|DILexicalBlockFile)\((.*)\)$", re.M)


def fields(body):
    out = {}
    for m in re.finditer(r'(\w+): ("(?:[^"\\]|\\.)*"|![0-9]+|[\w.-]+)', body):
        out[m.group(1)] = m.group(2).strip('"')
    return out


def frames_of(md, n):
    """[(name, line offset, column)] for the DILocation !n and its inlinedAt chain, leaf first."""
    out = []
    while n is not None:
        kind, f = md[n]
        if kind != "DILocation":
            return out
        s = f.get("scope", "!")[1:]
        while s and md.get(s) and md[s][0] in ("DILexicalBlock", "DILexicalBlockFile"):
            s = md[s][1].get("scope", "!")[1:]
        if not s or s not in md or md[s][0] != "DISubprogram":
            return []
        sp = md[s][1]
        name = sp.get("linkageName") or sp.get("name", "")
        off = (int(f.get("line", 0)) - int(sp.get("line", 0))) & 0xffff
        out.append((name, off, int(f.get("column", 0))))
        ia = f.get("inlinedAt")
        n = ia[1:] if ia else None
    return out


def make_profile(text, R):
    md = {m.group(1): (m.group(3), fields(m.group(4))) for m in MD_LINE.finditer(text)}
    calls = []   # (is_alloc, frames)
    for m in re.finditer(r"call [^\n]*?@([\w.$]+)\([^\n]*!dbg !(\d+)", text):
        fr = frames_of(md, m.group(2))
        if fr:
            calls.append((m.group(1) == "_Znwm", fr))
    if not calls:
        return None
    no_columns = R.random() < 0.2
    drift = R.random() < 0.25
    def fr(f):
        name, off, col = f
        if drift and R.random() < 0.3:
            off = (off + R.choice([1, 2, -1])) & 0xffff
        return "{ Function: %s, LineOffset: %d, Column: %d, IsInlineFrame: %s }" % (
            name, off, 0 if no_columns else col, "true" if R.random() < 0.2 else "false")
    records = {}
    for is_alloc, frames in calls:
        root = frames[-1][0]
        rec = records.setdefault(root, {"alloc": [], "sites": []})
        if is_alloc or R.random() < 0.05:
            for _ in range(R.randint(1, 4)):
                extra = [R.choice(calls)[1][-1] for _ in range(R.randint(0, 3))]
                kind = R.choice(["cold", "notcold", "notcold", "hot"])
                cnt = R.randint(1, 4)
                life = {"cold": 300000 * cnt, "notcold": R.randint(0, 1000), "hot": 0}[kind]
                dens = {"cold": 0, "notcold": 20000, "hot": 10000000}[kind]
                rec["alloc"].append(([fr(f) for f in frames + extra], cnt, R.choice([10, 20, 80, 100, 500, 4096]), life, dens))
        elif R.random() < 0.7:
            rec["sites"].append([fr(f) for f in frames])
    out = ["---", "HeapProfileRecords:"]
    for g, rec in records.items():
        if not rec["alloc"] and not rec["sites"]:
            continue
        out.append(f"  - GUID: {g}")
        out.append("    AllocSites:" + ("" if rec["alloc"] else " []"))
        for stack, cnt, size, life, dens in rec["alloc"]:
            out.append("      - Callstack:")
            out += [f"          - {s}" for s in stack]
            out += ["        MemInfoBlock:", f"          AllocCount: {cnt}", f"          TotalSize: {size}",
                    f"          TotalLifetime: {life}", f"          TotalLifetimeAccessDensity: {dens}"]
        out.append("    CallSites:" + ("" if rec["sites"] else " []"))
        for s in rec["sites"]:
            out.append("      - Frames:")
            out += [f"        - {x}" for x in s]
    out.append("...")
    return "\n".join(out) + "\n"


def canon(ir):
    r = subprocess.run([f"{LLVM}/opt", "-S", "-o", "-"], input=ir, capture_output=True)
    return r.stdout if r.returncode == 0 else b"INVALID:" + r.stderr


def one(path, seed, keep, pre):
    text = open(path).read().replace("@malloc(", "@_Znwm(")
    if pre:
        # e.g. -O2: inlined calls give multi-frame inline chains
        r = subprocess.run([f"{LLVM}/opt", *pre.split(), "-S", "-o", "-"], input=text.encode(), capture_output=True)
        if r.returncode != 0:
            return []
        text = r.stdout.decode("latin-1")
    R = random.Random(zlib.crc32(f"{path}/{seed}".encode()))
    y = make_profile(text, R)
    if y is None:
        return []
    with tempfile.TemporaryDirectory(dir="/tmp/jai_pgo_use") as d:
        open(f"{d}/in.ll", "w").write(text)
        open(f"{d}/p.yaml", "w").write(y)
        r = subprocess.run([PROFDATA, "merge", f"{d}/p.yaml", "-o", f"{d}/p.profdata"], capture_output=True)
        if r.returncode != 0:
            return [("profdata-failed", path, seed, r.stderr.decode()[:200])]
        res = []
        for flags in FLAGS:
            if flags and flags[0] == "PIPELINE":
                args = [*flags[1:], f"-memory-profile-file={d}/p.profdata", "-S", f"{d}/in.ll", "-o", "-"]
            else:
                args = [f"-passes=memprof-use<profile-filename={d}/p.profdata>", *flags, "-S", f"{d}/in.ll", "-o", "-"]
            a = subprocess.run([f"{LLVM}/opt", *args], capture_output=True)
            b = subprocess.run([JAI, *args], capture_output=True)
            if a.returncode != 0:
                res.append(("llvm-failed", path, seed, " ".join(flags)))
                continue
            if b.returncode != 0:
                res.append(("failed", path, seed, " ".join(flags) + ": " + b.stderr.decode(errors="replace").splitlines()[-1][:200] if b.stderr else ""))
                continue
            same_out = canon(a.stdout) == canon(b.stdout)
            same_err = a.stderr.replace(d.encode(), b"D") == b.stderr.replace(d.encode(), b"D")
            if same_out and same_err:
                res.append(("identical", path, seed, " ".join(flags)))
            else:
                res.append(("differs" if not same_out else "stderr-differs", path, seed, " ".join(flags)))
                if keep:
                    k = os.path.join(keep, f"{os.path.basename(path)}.{seed}")
                    os.makedirs(k, exist_ok=True)
                    for n, c in (("in.ll", text.encode()), ("p.yaml", y.encode()), ("llvm.ll", a.stdout), ("jai.ll", b.stdout),
                                 ("llvm.err", a.stderr), ("jai.err", b.stderr), ("flags", " ".join(flags).encode())):
                        open(os.path.join(k, n), "wb").write(c)
        return res


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="+")
    ap.add_argument("-j", type=int, default=6)
    ap.add_argument("--seeds", type=int, default=2)
    ap.add_argument("--keep", default="")
    ap.add_argument("--pre", default="", help="LLVM opt arguments applied to each input first (e.g. -O2)")
    a = ap.parse_args()
    os.makedirs("/tmp/jai_pgo_use", exist_ok=True)
    jobs = [(f, s) for f in a.files for s in range(a.seeds)]
    with ThreadPoolExecutor(a.j) as ex:
        results = [r for rs in ex.map(lambda j: one(j[0], j[1], a.keep, a.pre), jobs) for r in rs]
    counts = {}
    for st, *_ in results:
        counts[st] = counts.get(st, 0) + 1
    print(counts)
    for st, path, seed, info in results:
        if st not in ("identical", "llvm-failed"):
            print(st, path, seed, info)


if __name__ == "__main__":
    main()
