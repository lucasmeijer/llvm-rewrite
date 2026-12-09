#!/usr/bin/env python3
"""Generate the project status page: a tree of every roadmap unit, coloured by state, with details per node.

Data sources (nothing is run against the tools; this only reads):
  docs/roadmap.md (units, layers, deps, exit selectors) via harness/lrh/roadmap.py
  impl/<lang>/passing.txt + the test corpus (what each unit's exit tests are, how many pass) via harness/lrh/corpus.py
  scripts/port-progress.py (share of LLVM code ported), impl/jai/NOTES.md ("Remaining work by size")
  agents.json next to the output (which agent works on what; maintained by the orchestrator)
  git log of origin/main (recent activity)

usage: scripts/status-page/gen.py [--out DIR]   (default /persistent/llvm-rewrite/status)
"""
import argparse
import datetime
import html
import json
import re
import subprocess
import sys
from pathlib import Path

REPO = Path(__file__).resolve().parents[2]
sys.path.insert(0, str(REPO / "harness"))
from lrh import config, corpus, roadmap  # noqa: E402

IMPLS = ["jai", "goose"]          # the two implementations being worked on (others have no progress)
ACTIVE_IMPL = "jai"               # goose is paused
GOOSE_PAUSED = True


def read_passing(impl):
    p = config.IMPLS / impl / "passing.txt"
    return set(p.read_text().split()) if p.exists() else set()


def layer_sections():
    """Map unit id -> (section heading) from docs/roadmap.md's '## ' headings, plus section intros."""
    sec, intro, out, intros = None, [], {}, {}
    for line in config.ROADMAP.read_text().splitlines():
        if line.startswith("## "):
            if sec:
                intros[sec] = " ".join(intro).strip()
            sec, intro = line[3:].strip(), []
            continue
        m = roadmap.HEAD.match(line.strip())
        if m:
            if sec and sec not in intros:
                intros[sec] = " ".join(intro).strip()
            out[m.group(1)] = sec
        elif sec and sec not in intros and line.strip() and not line.startswith("#"):
            intro.append(line.strip())
    return out, intros


def port_progress():
    try:
        out = subprocess.run([sys.executable, str(REPO / "scripts/port-progress.py"), "--impl", "jai,goose"],
                             capture_output=True, text=True, timeout=300).stdout
    except Exception:
        return {}
    res = {}
    for line in out.splitlines():
        parts = line.split()
        if parts and parts[0] in ("passes", "ir-core") and len(parts) >= 6:
            res[parts[0]] = {"llvm": int(parts[1]), "jai": float(parts[3].rstrip("%")), "goose": float(parts[5].rstrip("%"))}
    return res


def remaining_work():
    notes = (REPO / "impl/jai/NOTES.md").read_text(errors="replace")
    m = re.search(r"^#+ .*Remaining work by size.*?$(.*?)(?=^#+ |\Z)", notes, re.M | re.S)
    if not m:
        return []
    rows = []
    for line in m.group(1).splitlines():
        cells = [c.strip() for c in line.strip().strip("|").split("|")]
        if len(cells) >= 4 and cells[0].isdigit():
            rows.append({"rank": int(cells[0]), "lines": cells[1], "file": cells[2], "tested": cells[3]})
    return rows


def git_log(n=25):
    try:
        out = subprocess.run(["git", "-C", str(REPO), "log", "origin/main", f"-{n}", "--format=%h%x09%ad%x09%s",
                              "--date=format:%m-%d %H:%M"], capture_output=True, text=True).stdout
    except Exception:
        return []
    return [dict(zip(("hash", "date", "subject"), l.split("\t", 2))) for l in out.splitlines() if l.count("\t") >= 2]


def build(out_dir: Path):
    tests = corpus.discover()
    ids = [f"{t.path}::{ch}" for t in tests for ch in t.checks()]
    passing = {i: read_passing(i) for i in IMPLS}
    sections, intros = layer_sections()
    agents_file = out_dir / "agents.json"
    agents = json.loads(agents_file.read_text()) if agents_file.exists() else []
    units = roadmap.units()
    unit_ids = {u.id for u in units}
    nodes = []
    for u in units:
        sel = [i for i in ids if corpus.match(i, u.exit)] if u.exit else []
        per = {}
        for impl in IMPLS:
            files_ok = all((config.IMPLS / impl / f).exists() for f in u.exit_files)
            n = sum(1 for i in sel if i in passing[impl])
            bych = {}
            for i in sel:
                ch = i.rsplit("::", 1)[1]
                b = bych.setdefault(ch, [0, 0])
                b[1] += 1
                b[0] += i in passing[impl]
            failing = [i for i in sel if i not in passing[impl]]
            if not u.exit:
                state = "done" if (u.exit_files and files_ok) else "todo"
            elif not sel:
                state = "notests"
            elif n == len(sel) and files_ok:
                state = "done"
            else:
                state = "partial"
            per[impl] = {"pass": n, "total": len(sel), "state": state, "bycheck": bych,
                         "failing": failing[:60], "nfailing": len(failing)}
        owners = [a for a in agents if u.id in a.get("units", []) and a.get("state") == "running"]
        # parent = longest other unit id that is a dotted prefix (sub-units nest under their unit)
        parent = None
        parts = u.id.split(".")
        for k in range(len(parts) - 1, 1, -1):
            cand = ".".join(parts[:k])
            if cand in unit_ids:
                parent = cand
                break
        nodes.append({"id": u.id, "title": u.title, "section": sections.get(u.id, "Other"), "deps": u.deps,
                      "exit": u.exit, "exit_files": u.exit_files, "parent": parent, "impl": per,
                      "agents": [a["name"] for a in owners]})
    data = {
        "generated": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%d %H:%M UTC"),
        "head": git_log(1)[0] if git_log(1) else {},
        "sections": list(dict.fromkeys(n["section"] for n in nodes)),
        "intros": intros,
        "nodes": nodes,
        "agents": agents,
        "progress": port_progress(),
        "remaining": remaining_work(),
        "log": git_log(30),
        "totals": {ch: {"total": sum(1 for i in ids if i.endswith("::" + ch)),
                        **{impl: sum(1 for i in passing[impl] if i.endswith("::" + ch)) for impl in IMPLS}}
                   for ch in corpus.CHECKS},
        "active_impl": ACTIVE_IMPL,
        "goose_paused": GOOSE_PAUSED,
    }
    out_dir.mkdir(parents=True, exist_ok=True)
    tmpl = (Path(__file__).parent / "template.html").read_text()
    page = tmpl.replace("/*__DATA__*/null", json.dumps(data).replace("</", "<\\/"))
    tmp = out_dir / "index.html.tmp"
    tmp.write_text(page)
    tmp.replace(out_dir / "index.html")
    print(f"status page: {out_dir / 'index.html'} ({len(nodes)} units, generated {data['generated']})")


if __name__ == "__main__":
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="/persistent/llvm-rewrite/status")
    build(Path(ap.parse_args().out))
