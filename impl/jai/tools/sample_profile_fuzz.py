#!/usr/bin/env python3
"""Random sample profiles for corpus modules, to compare the sample profile loader of LLVM and impl/jai.

The sample loader only reads profiles of functions with the "use-sample-profile" attribute and matches samples by
debug locations (or pseudo probes), which few corpus functions have. So each input is first prepared with LLVM's opt:
`forceattrs -forceattrs-csv-path=<every defined function>,use-sample-profile=true`, plus `debugify` when it has no
!dbg locations (synthetic one-line-per-instruction locations), plus `pseudo-probe` in --mode probe. From the prepared
IR a random (seeded, reproducible) profile is made:

  plain  text profile: every instruction's inline chain of DILocations gives its place in the profile tree (line
         offset from the subprogram line, base discriminator); body samples, call targets (for direct calls the
         callee, for indirect calls random functions of the file: indirect call promotion), inlined callsite records
         for calls of defined functions (sample loader inlining), head samples; some offsets drift (stale profile),
         some functions get no or an all-zero profile, some profiles are for names not in the module.
  cs     the same as a context-sensitive profile: [caller:off @ callee] contexts from the call edges of the file.
  probe  pseudo-probe profile: block probes and call probe ids, !CFGChecksum from llvm.pseudo_probe_desc (sometimes
         wrong: checksum mismatch, stale profile matching).

The text profile is converted with LLVM's llvm-profdata into a random format (text, raw binary, ext-binary, ext-binary
with MD5 names, compressed sections, a profile symbol list), then both opts run `sample-profile` under several flag
sets and the SampleUse pipelines; outputs are canonicalized with LLVM's opt -S and compared, stderr too.

usage: sample_profile_fuzz.py [-j N] [--seeds K] [--mode plain|cs|probe] [--keep DIR] [--pre '-O2'] [--pipelines]
       files...   (report on stdout; exit 0)
"""
import argparse, os, random, re, shutil, subprocess, sys, tempfile, zlib
from concurrent.futures import ThreadPoolExecutor

LLVM = "/opt/llvm-23.1.5/bin"
REPO = os.path.abspath(os.path.join(os.path.dirname(__file__), "../../.."))
JAI = os.path.join(REPO, "impl/jai/bin/opt")
PROFDATA = subprocess.run([os.path.join(REPO, "scripts/ensure-llvm-profdata.sh")], capture_output=True, text=True).stdout.strip()
SCRATCH = "/tmp/jai_sample_profile2/fuzz"
FLAGS = [
    [],
    ["-profile-sample-accurate"],
    ["-sample-profile-inline-size", "-sample-profile-prioritized-inline", "-sample-profile-cold-inline-threshold=200"],
    ["-salvage-stale-profile", "-salvage-unused-profile", "-report-profile-staleness", "-persist-profile-staleness"],
    ["-sample-profile-merge-inlinee=0", "-sample-profile-top-down-load=0", "-sample-profile-use-profi"],
    ["-sample-profile-check-record-coverage=50", "-sample-profile-check-sample-coverage=50", "-no-warn-sample-unused=0"],
]
PIPELINES = [
    ["PIPELINE", "-passes=default<O2>", "-pgo-kind=pgo-sample-use-pipeline"],
    ["PIPELINE", "-passes=thinlto-pre-link<O2>", "-pgo-kind=pgo-sample-use-pipeline"],
    ["PIPELINE", "-passes=thinlto<O2>", "-pgo-kind=pgo-sample-use-pipeline"],
]
MD_LINE = re.compile(r"^!(\d+) = (distinct )?!(DILocation|DISubprogram|DILexicalBlock|DILexicalBlockFile)\((.*)\)$", re.M)
DEFINE = re.compile(r'^define [^@]*@("(?:[^"\\]|\\.)*"|[-\w.$]+)\(.*\{$', re.M)
SAFE_NAME = re.compile(r"^[A-Za-z_.$][\w.$]*$")


def fields(body):
    out = {}
    for m in re.finditer(r'(\w+): ("(?:[^"\\]|\\.)*"|![0-9]+|[\w.-]+)', body):
        out[m.group(1)] = m.group(2).strip('"')
    return out


def base_disc(d):
    # DILocation::getBaseDiscriminatorFromDiscriminator for non-probe discriminators (prefix encoding), roughly
    if d & 1:
        return 0
    d >>= 1
    return (d >> 7) & 0xfff if d & 0x40 else d & 0x3f


def frames_of(md, n, probe):
    """[(name, line offset, discriminator)] for the DILocation !n and its inlinedAt chain, leaf first."""
    out = []
    while n is not None:
        kind, f = md.get(n, (None, None))
        if kind != "DILocation":
            return []
        s = f.get("scope", "!")[1:]
        while s and md.get(s) and md[s][0] in ("DILexicalBlock", "DILexicalBlockFile"):
            s = md[s][1].get("scope", "!")[1:]
        if not s or s not in md or md[s][0] != "DISubprogram":
            return []
        sp = md[s][1]
        name = sp.get("linkageName") or sp.get("name", "")
        d = int(f.get("discriminator", "0"), 0)
        if probe:
            # FunctionSamples::getCallSiteIdentifier with probes: the probe index of the discriminator, no line
            out.append((name, ((d >> 3) & 0x1FFF) if d & 0x10000000 else ((d >> 3) & 0xFFFF), 0))
        else:
            out.append((name, (int(f.get("line", 0)) - int(sp.get("line", 0))) & 0xffff, base_disc(d)))
        ia = f.get("inlinedAt")
        n = ia[1:] if ia else None
    return out


def node():
    return {"total": 0, "head": 0, "body": {}, "calls": {}, "hash": 0}


def unquote(tok):
    if tok.startswith('"'):
        return re.sub(r"\\([0-9A-Fa-f]{2})", lambda m: chr(int(m.group(1), 16)), tok[1:-1])
    return tok


def parse_module(text, probe):
    md = {m.group(1): (m.group(3), fields(m.group(4))) for m in MD_LINE.finditer(text)}
    funcs = {}    # name -> {"insts": [(frames, callee or None or "", is_call)], "probes": [ids]}
    cur = None
    for line in text.split("\n"):
        m = DEFINE.match(line)
        if m:
            cur = unquote(m.group(1))
            funcs[cur] = {"insts": [], "probes": []}
            continue
        if cur is None:
            continue
        if line == "}":
            cur = None
            continue
        if probe:
            pm = re.search(r"@llvm\.pseudoprobe\(i64 -?\d+, i64 (\d+),", line)
            if pm:
                funcs[cur]["probes"].append(int(pm.group(1)))
                continue
        dm = re.search(r"!dbg !(\d+)", line)
        if not dm:
            continue
        callee = None
        cm = re.search(r"\b(?:call|invoke)\b[^@%]*?(@\"(?:[^\"\\]|\\.)*\"|@[-\w.$]+|%[-\w.$]+)\(", line)
        if cm:
            callee = unquote(cm.group(1)[1:]) if cm.group(1)[0] == "@" else ""
            if callee.startswith("llvm."):
                continue
        if probe and callee is None:
            continue   # with probes only calls carry an identifier (their probe id); blocks have llvm.pseudoprobe
        fr = frames_of(md, dm.group(1), probe)
        if not fr:
            continue
        funcs[cur]["insts"].append((fr, callee))
    descs = {}
    for m in re.finditer(r"^!\d+ = !\{i64 (-?\d+), i64 (-?\d+), !\"([^\"]*)\"\}$", text, re.M):
        descs[m.group(3)] = int(m.group(2)) & 0xFFFFFFFFFFFFFFFF
    return funcs, descs


def rand_count(R):
    return R.choice([0, 1, 2, 3, 5, 10, 20, 50, 100, 300, 1000, 5000, 20000, 123456])


def make_profile(funcs, descs, R, mode):
    names = [n for n in funcs if SAFE_NAME.match(n)]
    if not names:
        return None, []
    drift = R.random() < 0.25
    roots = {}
    for fname in names:
        f = funcs[fname]
        if R.random() < 0.12:
            continue
        zero = R.random() < 0.08
        root = roots.setdefault(fname, node())
        for frames, callee in f["insts"]:
            # walk from the outermost frame down to the leaf
            if frames[-1][0] != fname and not (frames[-1][0] and fname.startswith(frames[-1][0])):
                pass
            n = root
            ok = True
            for k in range(len(frames) - 1, 0, -1):
                _, off, disc = frames[k]
                cname = frames[k - 1][0]
                if not SAFE_NAME.match(cname):
                    ok = False
                    break
                n = n["calls"].setdefault((off, disc), {}).setdefault(cname, node())
            if not ok:
                continue
            _, off, disc = frames[0]
            if drift and R.random() < 0.3:
                off = (off + R.choice([1, 2, -1])) & 0xffff
            if R.random() < 0.15:
                continue
            c = 0 if zero else rand_count(R)
            ent = n["body"].setdefault((off, disc), [0, {}])
            ent[0] += c
            if callee is not None:
                if callee and SAFE_NAME.match(callee) and R.random() < 0.6:
                    ent[1][callee] = ent[1].get(callee, 0) + max(c, 1)
                elif callee == "" and R.random() < 0.8:
                    for t in R.sample(names, min(len(names), R.randint(1, 3))):
                        ent[1][t] = R.randint(1, 3000)
                # an inlined callsite record (sample loader inlining); for indirect calls a random target
                target = callee if callee else (R.choice(names) if R.random() < 0.5 else None)
                if target and SAFE_NAME.match(target) and R.random() < 0.45:
                    sub = n["calls"].setdefault((off, disc), {}).setdefault(target, node())
                    tf = funcs.get(target)
                    if tf:
                        for fr2, _ in tf["insts"][:40]:
                            if len(fr2) == 1 and R.random() < 0.7:
                                e2 = sub["body"].setdefault((fr2[0][1], fr2[0][2]), [0, {}])
                                e2[0] += 0 if zero else rand_count(R)
                    else:
                        sub["body"][(R.randint(0, 5), 0)] = [rand_count(R), {}]
        root["head"] = 0 if zero else rand_count(R)
        if mode == "probe":
            for p in f["probes"]:
                if R.random() < 0.85:
                    ent = root["body"].setdefault((p, 0), [0, {}])
                    ent[0] += 0 if zero else rand_count(R)
            h = descs.get(fname, 0)
            root["hash"] = h if R.random() < 0.8 or not h else (h ^ R.randint(1, 1 << 40))
    # profiles of names not in the module (unused profiles, call-graph matching)
    for _ in range(R.choice([0, 0, 1, 2])):
        n = roots.setdefault(R.choice(names) + R.choice(["_old", ".llvm.123", "2"]), node())
        n["head"] = rand_count(R)
        n["body"][(R.randint(0, 4), 0)] = [rand_count(R) + 1, {}]

    def total(n):
        t = sum(c for c, _ in n["body"].values())
        for cs in n["calls"].values():
            for sub in cs.values():
                t += total(sub)
        n["total"] = t + (R.randint(0, 3) if R.random() < 0.2 else 0)
        if mode == "probe" and not n["hash"]:
            n["hash"] = R.randint(1, 1 << 60)
        return n["total"]

    out = []

    def emit(n, depth):
        ind = " " * depth
        for (off, disc), (c, tg) in sorted(n["body"].items()):
            loc = f"{off}.{disc}" if disc else f"{off}"
            out.append(f"{ind}{loc}: {c}" + "".join(f" {t}:{v}" for t, v in sorted(tg.items())))
        for (off, disc), cs in sorted(n["calls"].items()):
            loc = f"{off}.{disc}" if disc else f"{off}"
            for cname, sub in sorted(cs.items()):
                out.append(f"{ind}{loc}: {cname}:{sub['total']}")
                emit(sub, depth + 1)
        if mode == "probe":
            out.append(f"{ind}!CFGChecksum: {n['hash']}")

    if mode == "cs":
        # contexts: every root as a base context, plus [caller:off @ callee] for its inlined callsite records
        def flatten(ctx, n):
            out.append(f"[{ctx}]:{n['total']}:{n['head'] or 1}")
            emit({**n, "calls": {}}, 1)
            for (off, disc), cs in sorted(n["calls"].items()):
                loc = f"{off}.{disc}" if disc else f"{off}"
                for cname, sub in sorted(cs.items()):
                    parts = ctx.split(" @ ")
                    flatten(" @ ".join(parts[:-1] + [f"{parts[-1]}:{loc}", cname]), sub)
        for fname, n in sorted(roots.items()):
            total(n)
            if n["total"] == 0:
                continue
            flatten(fname, n)
    else:
        for fname, n in sorted(roots.items()):
            total(n)
            if n["total"] == 0 and R.random() < 0.7:
                continue
            out.append(f"{fname}:{n['total']}:{n['head']}")
            emit(n, 1)
    return "\n".join(out) + "\n", names


def canon(ir):
    r = subprocess.run([f"{LLVM}/opt", "-S", "-o", "-"], input=ir, capture_output=True)
    return r.stdout if r.returncode == 0 else b"INVALID:" + r.stderr


def prepare(path, mode, pre, d):
    text = open(path, encoding="latin-1").read()
    names = [unquote(m.group(1)) for m in DEFINE.finditer(text)]
    names = [n for n in names if "," not in n and "\n" not in n]
    if not names:
        return None
    with open(f"{d}/attrs.csv", "w", encoding="latin-1") as f:
        f.write("".join(f"{n},use-sample-profile=true\n" for n in names))
    passes = ["forceattrs"]
    if "!dbg !" not in text or not re.search(r"^\s+[^;\n]*, !dbg !\d+$", text, re.M):
        passes.append("debugify")
    if mode == "probe":
        passes.append("pseudo-probe")
    cmd = [f"{LLVM}/opt", *(pre.split() if pre else []), f"-passes={','.join(passes)}", f"-forceattrs-csv-path={d}/attrs.csv", "-S", path, "-o", "-"]
    if pre:
        # a pipeline first (e.g. -O2: inlined calls give inline chains), then the preparation
        r = subprocess.run([f"{LLVM}/opt", *pre.split(), "-S", path, "-o", f"{d}/pre.ll"], capture_output=True, timeout=300)
        if r.returncode != 0:
            return None
        cmd = [f"{LLVM}/opt", f"-passes={','.join(passes)}", f"-forceattrs-csv-path={d}/attrs.csv", "-S", f"{d}/pre.ll", "-o", "-"]
    r = subprocess.run(cmd, capture_output=True, timeout=300)
    if r.returncode != 0:
        return None
    return r.stdout.decode("latin-1")


FORMATS = ["text", "binary", "extbinary", "extbinary-md5", "extbinary-compress", "extbinary-symlist", "extbinary-split", "extbinary-partial"]


def convert(d, fmt, names, R):
    if fmt == "text":
        return f"{d}/p.prof", []
    args = [PROFDATA, "merge", "--sample", f"{d}/p.prof", "-o", f"{d}/p.afdo"]
    extra = []
    if fmt == "binary":
        args.append("--binary")
    else:
        args.append("--extbinary")
        if fmt == "extbinary-md5":
            args.append("--use-md5")
        if fmt == "extbinary-split":
            args.append("--split-layout")
        if fmt == "extbinary-partial":
            args.append("--gen-partial-profile")
        if fmt == "extbinary-compress":
            args.append("--compress-all-sections")
        if fmt == "extbinary-symlist":
            with open(f"{d}/syms.txt", "w") as f:
                f.write("\n".join(R.sample(names, max(1, len(names) // 2))) + "\n")
            args.append(f"--prof-sym-list={d}/syms.txt")
            extra = ["-profile-accurate-for-symsinlist"]
    r = subprocess.run(args, capture_output=True)
    if r.returncode != 0:
        return None, r.stderr.decode(errors="replace")[:300]
    return f"{d}/p.afdo", extra


def one(path, seed, a):
    mode = a.mode
    with tempfile.TemporaryDirectory(dir=SCRATCH) as d:
        try:
            text = prepare(path, mode, a.pre, d)
        except subprocess.TimeoutExpired:
            return [("prep-timeout", path, seed, "")]
        if text is None:
            return []
        R = random.Random(zlib.crc32(f"{path}/{seed}/{mode}".encode()))
        funcs, descs = parse_module(text, mode == "probe")
        prof, names = make_profile(funcs, descs, R, mode)
        if prof is None or prof.strip() == "":
            return []
        open(f"{d}/in.ll", "w", encoding="latin-1").write(text)
        open(f"{d}/p.prof", "w").write(prof)
        fmt = a.format or R.choice(FORMATS if mode == "plain" else ["text", "extbinary", "extbinary-md5", "extbinary-compress"])
        pfile, extra = convert(d, fmt, names, R)
        if pfile is None:
            return [("profdata-failed", path, seed, f"{fmt}: {extra}")]
        res = []
        flagsets = list(FLAGS)
        if a.pipelines:
            flagsets += PIPELINES
        for flags in flagsets:
            if flags and flags[0] == "PIPELINE":
                args = [*flags[1:], f"-profile-file={pfile}", *extra, "-S", f"{d}/in.ll", "-o", "-"]
            else:
                args = ["-passes=sample-profile", f"-sample-profile-file={pfile}", *flags, *extra, "-S", f"{d}/in.ll", "-o", "-"]
            label = f"{fmt} " + " ".join(flags + extra)
            try:
                x = subprocess.run([f"{LLVM}/opt", *args], capture_output=True, timeout=300)
            except subprocess.TimeoutExpired:
                res.append(("llvm-failed", path, seed, label))
                continue
            if x.returncode != 0:
                res.append(("llvm-failed", path, seed, label))
                continue
            try:
                y = subprocess.run([JAI, *args], capture_output=True, timeout=600)
            except subprocess.TimeoutExpired:
                res.append(("failed", path, seed, label + ": timeout"))
                continue
            if y.returncode != 0:
                err = y.stderr.decode(errors="replace")
                lines = [l for l in err.strip().splitlines() if "error" in l.lower() or "panic" in l.lower() or "fail" in l.lower()] or err.strip().splitlines()
                res.append(("failed", path, seed, label + ": " + (lines[0][:200] if lines else f"rc {y.returncode}")))
                if a.keep and not "hash order" in err:
                    save(a.keep, path, seed, len(res), d, x, y, args)
                continue
            same_out = x.stdout == y.stdout or canon(x.stdout) == canon(y.stdout)
            same_err = x.stderr.replace(d.encode(), b"D") == y.stderr.replace(d.encode(), b"D")
            if same_out and same_err:
                res.append(("identical", path, seed, label))
            else:
                res.append(("differs" if not same_out else "stderr-differs", path, seed, label))
                if a.keep:
                    save(a.keep, path, seed, len(res), d, x, y, args)
        return res


def save(keep, path, seed, n, d, x, y, args):
    k = os.path.join(keep, f"{os.path.basename(path)}.{seed}.{n}")
    os.makedirs(k, exist_ok=True)
    for f in os.listdir(d):
        if os.path.isfile(os.path.join(d, f)):
            shutil.copy(os.path.join(d, f), k)
    for name, c in (("llvm.ll", x.stdout), ("jai.ll", y.stdout), ("llvm.err", x.stderr), ("jai.err", y.stderr),
                    ("cmd", (" ".join(args)).replace(d, k).encode())):
        open(os.path.join(k, name), "wb").write(c)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("files", nargs="+")
    ap.add_argument("-j", type=int, default=4)
    ap.add_argument("--seeds", type=int, default=1)
    ap.add_argument("--mode", default="plain", choices=["plain", "cs", "probe"])
    ap.add_argument("--format", default="", choices=[""] + FORMATS)
    ap.add_argument("--keep", default="")
    ap.add_argument("--pre", default="", help="LLVM opt arguments applied to each input first (e.g. -O2)")
    ap.add_argument("--pipelines", action="store_true", help="also the SampleUse default / thinlto pipelines")
    a = ap.parse_args()
    os.makedirs(SCRATCH, exist_ok=True)
    jobs = [(f, s) for f in a.files for s in range(a.seeds)]
    with ThreadPoolExecutor(a.j) as ex:
        results = [r for rs in ex.map(lambda j: one(j[0], j[1], a), jobs) for r in rs]
    counts = {}
    for st, *_ in results:
        counts[st] = counts.get(st, 0) + 1
    print(counts)
    for st, path, seed, info in results:
        if st not in ("identical", "llvm-failed"):
            print(st, path, seed, info)


if __name__ == "__main__":
    main()
