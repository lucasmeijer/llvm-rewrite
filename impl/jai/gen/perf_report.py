#!/usr/bin/env python3
"""Markdown tables from a `harness/run perf` result (.harness-out/perf/<impl>.json): jai's tools vs LLVM's.

usage: impl/jai/gen/perf_report.py [.harness-out/perf/jai.json]

Prints: the whole programs (tests/perf/compile) per command plus the full pipeline (opt -O2 then llc -O2, the sum
of the two rows), the scaling shapes per command (geomean over sizes, largest size, fitted exponent k for LLVM and
jai, cost above the empty-module baseline), and geomeans per command kind. Ratios are jai / LLVM.
"""
import json, math, sys, collections

path = sys.argv[1] if len(sys.argv) > 1 else ".harness-out/perf/jai.json"
d = json.load(open(path))
rows = [r for r in d["rows"] if r["llvm"].get("ok") and r["impl"].get("ok")]
failed = [r for r in d["rows"] if not r["impl"].get("ok")]
use_instr = all(r["llvm"].get("instr") and r["impl"].get("instr") for r in rows)


def gm(xs):
    xs = [x for x in xs if x and x > 0]
    return math.exp(sum(math.log(x) for x in xs) / len(xs)) if xs else float("nan")


def ratio(r, k):
    a, b = r["impl"].get(k), r["llvm"].get(k)
    return a / b if a and b else None


def kind(cmd):
    t = cmd.split()
    if t[0] == "opt":
        return "opt (parse+print)" if len(t) == 1 else ("opt -O2" if "-O2" in t else "opt -passes=<one pass>")
    return "llc " + t[1]


def fmt(x, nd=2):
    return "-" if x is None or (isinstance(x, float) and math.isnan(x)) else f"{x:.{nd}f}"


print(f"Run: {d['time']}, commit {d['commit'][:10]}{' (dirty)' if d['dirty'] else ''}, {d['cpus']} CPUs, -j {d['jobs']}.")
print(f"Ratios are jai / LLVM 23.1.5 (CPU = user+sys, min over runs; RSS = peak){'; instr = cachegrind instructions' if use_instr else ''}.\n")

# ---- whole programs
progs = collections.defaultdict(dict)
for r in rows:
    if r["bench"].startswith("compile/"):
        progs[r["bench"][8:-3]][r["cmd"]] = r
cmds = ["opt", "opt -O2", "llc -O0", "llc -O2"]
print("### Whole programs (tests/perf/compile)\n")
hdr = "| program | " + " | ".join(f"{c}: LLVM s / cpu / rss" for c in cmds) + " | full pipeline (opt -O2 + llc -O2): LLVM s / cpu / rss |"
print(hdr)
print("| --- " * (len(cmds) + 2) + "|")
full_cpu, full_rss = [], []
for p in sorted(progs):
    cells = []
    for c in cmds:
        r = progs[p].get(c)
        cells.append(f"{r['llvm']['cpu']:.2f} / {fmt(ratio(r, 'cpu'))}x / {fmt(ratio(r, 'rss_kib'))}x" if r else "fails" if any(f['bench'] == f'compile/{p}.ll' and f['cmd'] == c for f in failed) else "-")
    a, b = progs[p].get("opt -O2"), progs[p].get("llc -O2")
    if a and b:
        lc = a["llvm"]["cpu"] + b["llvm"]["cpu"]
        jc = a["impl"]["cpu"] + b["impl"]["cpu"]
        lr = max(a["llvm"]["rss_kib"], b["llvm"]["rss_kib"])
        jr = max(a["impl"]["rss_kib"], b["impl"]["rss_kib"])
        full_cpu.append(jc / lc); full_rss.append(jr / lr)
        cells.append(f"{lc:.2f} / {jc / lc:.2f}x / {jr / lr:.2f}x")
    else:
        cells.append("-")
    print(f"| {p} | " + " | ".join(cells) + " |")
line = "| **geomean** | "
for c in cmds:
    rs = [progs[p][c] for p in progs if c in progs[p]]
    line += f"cpu {fmt(gm([ratio(r, 'cpu') for r in rs]))}x, rss {fmt(gm([ratio(r, 'rss_kib') for r in rs]))}x | "
line += f"cpu {fmt(gm(full_cpu))}x, rss {fmt(gm(full_rss))}x |"
print(line)
if use_instr:
    print("\ninstructions jai/LLVM: " + ", ".join(
        f"{c} {fmt(gm([ratio(progs[p][c], 'instr') for p in progs if c in progs[p]]))}x" for c in cmds))

# ---- scaling shapes
print("\n### Scaling shapes (tests/perf/scaling): per shape and command\n")
print("| shape | command | cpu (geomean of sizes) | rss | largest n: LLVM s / cpu | k LLVM | k jai |")
print("| --- | --- | ---: | ---: | --- | ---: | ---: |")
base = d.get("baseline", {})
shapes = collections.defaultdict(list)
for r in rows:
    if r["bench"].startswith("scaling/"):
        shapes[(r["bench"].split("/")[1], r["cmd"])].append(r)


def fit_k(rs, side):
    pts = []
    b = base.get(side, {}).get(rs[0]["cmd"], {}).get("cpu") or 0.0
    for r in rs:
        c = r[side]["cpu"] - b
        if r["size"] and c > 0.002:
            pts.append((math.log(r["size"]), math.log(c)))
    if len(pts) < 2:
        return None
    mx = sum(x for x, _ in pts) / len(pts); my = sum(y for _, y in pts) / len(pts)
    den = sum((x - mx) ** 2 for x, _ in pts)
    return sum((x - mx) * (y - my) for x, y in pts) / den if den else None


bykind = collections.defaultdict(list)
for (shape, cmd), rs in sorted(shapes.items()):
    rs.sort(key=lambda r: r["size"] or 0)
    big = rs[-1]
    impl_base = {"llvm": "llvm", "impl": "jai"}
    kl = fit_k(rs, "llvm")
    kj = fit_k(rs, "impl") if "impl" in base or True else None
    for r in rs:
        bykind[kind(cmd)].append(r)
    print(f"| {shape} | {cmd.replace(' -mtriple=x86_64-unknown-linux-gnu', '')} | {fmt(gm([ratio(r, 'cpu') for r in rs]))}x | "
          f"{fmt(gm([ratio(r, 'rss_kib') for r in rs]))}x | {big['llvm']['cpu']:.3f} / {fmt(ratio(big, 'cpu'))}x | {fmt(kl)} | {fmt(kj)} |")

print("\n### Geomeans by command kind (all rows: programs and shapes)\n")
print("| kind | rows | cpu | rss |" + (" instr |" if use_instr else ""))
print("| --- | ---: | ---: | ---: |" + (" ---: |" if use_instr else ""))
allk = collections.defaultdict(list)
for r in rows:
    allk[kind(r["cmd"])].append(r)
for k in sorted(allk):
    rs = allk[k]
    print(f"| {k} | {len(rs)} | {fmt(gm([ratio(r, 'cpu') for r in rs]))}x | {fmt(gm([ratio(r, 'rss_kib') for r in rs]))}x |"
          + (f" {fmt(gm([ratio(r, 'instr') for r in rs]))}x |" if use_instr else ""))
print(f"| **all** | {len(rows)} | {fmt(gm([ratio(r, 'cpu') for r in rows]))}x | {fmt(gm([ratio(r, 'rss_kib') for r in rows]))}x |"
      + (f" {fmt(gm([ratio(r, 'instr') for r in rows]))}x |" if use_instr else ""))
if failed:
    print("\nFailing rows (jai): " + "; ".join(f"{r['bench']} {r['cmd']}: {r['impl'].get('msg', '')[:80]}" for r in failed))
