"""Runtime performance: how fast the programs our tools generate run, vs the same program built by LLVM (report only).

`./harness/run perf --runtime --impl <lang> [globs]`. For every selected ::run test (single-module; LTO tests are
skipped) whose ::run the implementation passes (impl/<lang>/passing.txt), the program is built twice exactly like the
::run check builds it (opt with the test's @opt if any, llc with its @llc, clang -O1 links the .s with the @driver):
once with LLVM's opt+llc and once with the implementation's. Both binaries are run with stdin and stdout on /dev/null
and timed with perf.timed() (user+sys CPU via the fork+wait4 helper; each run holds perf.PERF_SLOTS job slots); the
minimum over the runs counts. Each program repeats until it has about a second of samples (at least 3, at most
perf.MAX_REPS runs; --reps fixes the count).

LLVM's side is cached in the oracle cache: the binary (by test text, @opt, @llc, driver), and its timing (by binary,
CPU model, core count and repetition policy), so after the first run only the implementation's programs are built
and timed. --retime-llvm ignores the cached timing (use it if the machine was loaded when the cache was filled).

Programs whose LLVM build runs under SHORT seconds are mostly process startup; they're reported as a separate count
and geomean, not in the main numbers. Results: .harness-out/perf/<impl>-runtime.json, and a history line in
<perf history>/<impl>-runtime.jsonl.
"""

import datetime
import json
import math
import os
import shutil
import time
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

from . import checks, config, corpus, perf, proc
from .perf import c, fmt_delta, fmt_ratio, pad, progress, ratio

SHORT = 0.02  # LLVM-built program CPU seconds below which a ratio is mostly startup noise
MIN_REPS = 3
DEFAULT_GLOBS = ["tests/e2e/O0/*", "tests/e2e/O2/*", "tests/e2e/pipeline/*",
                 "tests/function/O0/*", "tests/function/O2/*", "tests/function/pipeline/*"]
CACHE_VERSION = "runtime-v1"


def cpu_model() -> str:
    try:
        for line in open("/proc/cpuinfo"):
            if line.startswith("model name"):
                return line.split(":", 1)[1].strip()
    except OSError:
        pass
    return "unknown"


def group_of(t: corpus.TestFile) -> str:
    return f"opt {t.opt[0] if t.opt else '-'} | llc {t.llc or '(default)'}"


def build_prog(opt_bin: str, llc_bin: str, t: corpus.TestFile, wd: Path, exe: Path) -> str:
    """opt (if @opt) -> llc -> clang link, as checks.build_and_run does. Returns an error message or ""."""
    ir = config.REPO / t.path
    if t.opt:
        r = checks.tool_opt(opt_bin, t.opt[0], ir, wd / "opt.ll", config.REPO)
        if not r.ok:
            return "opt: " + checks.stage_msg(r)
        ir = wd / "opt.ll"
    r = checks.run_tool([llc_bin, *checks.shlex.split(t.llc), str(ir), "-o", str(wd / "out.s")])
    if not r.ok:
        return "llc: " + checks.stage_msg(r)
    link = [config.llvm("clang"), "-no-pie", "-w", "-O1", str(wd / "out.s")]
    if t.driver:
        link.append(str(config.REPO / t.driver))
    r = proc.run(link + ["-lm", "-o", str(exe)])
    return "" if r.ok else "link: " + r.err_tail()


def llvm_bin_key(t: corpus.TestFile) -> str:
    return proc.sha(CACHE_VERSION, config.LLVM_VERSION, t.path, checks.read(t.path), t.opt[:1], t.llc,
                    checks.read(t.driver) if t.driver else "")


def llvm_binary(t: corpus.TestFile) -> tuple[Path | None, str]:
    """LLVM's build of the program, cached as a file next to the oracle cache."""
    key = llvm_bin_key(t)
    d = config.cache_dir() / "runtime-bin" / key[:2]
    exe = d / key
    if exe.exists():
        return exe, ""
    with proc.Workdir() as wd:
        msg = build_prog(config.llvm("opt"), config.llvm("llc"), t, wd, wd / "prog")
        if msg:
            return None, msg
        d.mkdir(parents=True, exist_ok=True)
        tmp = d / f".tmp-{key}-{os.getpid()}"
        shutil.copy2(wd / "prog", tmp)
        os.replace(tmp, exe)
    return exe, ""


def timing_key(exe: Path, fixed_reps: int) -> list:
    return [CACHE_VERSION, "timing", proc.sha(exe.read_bytes()), cpu_model(), os.cpu_count(), fixed_reps,
            perf.SAMPLE_TARGET, MIN_REPS, perf.MAX_REPS, proc.sha(perf.RSS_HELPER_C)]


def reps_for(cpu: float, fixed: int) -> int:
    if fixed:
        return fixed
    return min(perf.MAX_REPS, max(MIN_REPS, math.ceil(perf.SAMPLE_TARGET / max(cpu, 1e-3))))


def cmd_runtime(a):
    from .cli import build, check_llvm_version, read_passing  # avoid an import cycle

    t_start = time.perf_counter()
    check_llvm_version()
    impls = [i.strip() for i in a.impl.split(",") if i.strip()]
    if not a.no_build:
        for i in impls:
            build(i, perf.perf_env(i))
    globs = a.globs or DEFAULT_GLOBS
    tests = [t for t in corpus.discover() if not t.is_lto and "run" in t.checks()
             and corpus.match(f"{t.path}::run", globs)]
    tests.sort(key=lambda t: t.path)
    passing = {i: read_passing(i) for i in impls}
    elig = {i: [t for t in tests if i == config.REFERENCE_IMPL or f"{t.path}::run" in passing[i]] for i in impls}
    need = sorted({t.path for i in impls for t in elig[i]})
    by_path = {t.path: t for t in tests}
    if not need:
        raise SystemExit("perf --runtime: no selected ::run test is passing for " + ", ".join(impls))
    jobs = a.jobs or max(1, (os.cpu_count() or 2) // 2)
    print(c("1", f"perf --runtime: {len(need)} programs ({len(tests)} selected ::run tests), "
                 f"{', '.join(impls)} vs LLVM, {jobs} parallel timed runs"))

    with proc.Workdir() as wd:
        # ---- build: LLVM (cached) and every impl
        exes: dict = {}
        errors: dict = {}
        build_jobs = [(config.REFERENCE_IMPL, p) for p in need] + [(i, t.path) for i in impls
                                                                   if i != config.REFERENCE_IMPL for t in elig[i]]
        done = [0]

        def do_build(job):
            who, p = job
            t = by_path[p]
            if who == config.REFERENCE_IMPL:
                exe, msg = llvm_binary(t)
            else:
                n = need.index(p)
                bd = wd / who / str(n)
                bd.mkdir(parents=True)
                exe = bd / "prog"
                msg = build_prog(config.impl_bin(who, "opt"), config.impl_bin(who, "llc"), t, bd, exe)
            done[0] += 1
            progress(f"building {done[0]}/{len(build_jobs)}")
            return job, exe, msg

        with ThreadPoolExecutor(max_workers=os.cpu_count() or 2) as ex:
            for job, exe, msg in ex.map(do_build, build_jobs):
                if msg:
                    errors[job] = msg
                else:
                    exes[job] = exe
        progress("")

        # ---- timing
        samples: dict = {}
        cached_llvm: dict = {}
        for p in need:
            job = (config.REFERENCE_IMPL, p)
            if job in exes and not a.retime_llvm:
                key = proc.sha(config.LLVM_VERSION, *timing_key(exes[job], a.reps))  # as proc.cached() stores it
                f = config.cache_dir() / key[:2] / f"{key}.json"
                if f.exists():
                    cached_llvm[p] = json.loads(f.read_text())
        envs = {w: perf.perf_env(w) for w in impls}
        envs[config.REFERENCE_IMPL] = {}

        def run(job):
            r = perf.timed([str(exes[job])], wd, envs[job[0]])
            return job, r

        def batch(job_list, label):
            n = 0
            with ThreadPoolExecutor(max_workers=jobs) as ex:
                for job, r in ex.map(run, job_list):
                    samples.setdefault(job, []).append(r)
                    n += 1
                    progress(f"{label} {n}/{len(job_list)}")

        to_time = [j for j in exes if not (j[0] == config.REFERENCE_IMPL and j[1] in cached_llvm)]
        hint = {p: cached_llvm[p]["cpu"] for p in cached_llvm}
        to_time.sort(key=lambda j: -hint.get(j[1], 1.0))
        batch(to_time, "timing")
        extra = []
        for job, rs in samples.items():
            if "cpu" not in rs[0]:
                continue
            extra += [job] * (reps_for(rs[0]["cpu"], a.reps) - 1)
        extra.sort(key=lambda j: -samples[j][0]["cpu"])
        if extra:
            batch(extra, "repeats")
        progress("")

    res: dict = {}
    for job, rs in samples.items():
        bad = [r for r in rs if "cpu" not in r]
        if bad:
            res[job] = {"ok": False, "msg": bad[0]["msg"]}
        else:
            res[job] = {"ok": True, "cpu": min(r["cpu"] for r in rs), "wall": min(r["wall"] for r in rs),
                        "rss_kib": max(r["rss"] for r in rs), "reps": len(rs), "rc": rs[0]["rc"]}
            if job[0] == config.REFERENCE_IMPL:
                proc.cached(timing_key(exes[job], a.reps), lambda: res[job])
    for p, v in cached_llvm.items():
        res[(config.REFERENCE_IMPL, p)] = {**v, "cached": True}
    for job, msg in errors.items():
        res[job] = {"ok": False, "msg": msg}

    stamp = datetime.datetime.now(datetime.timezone.utc).isoformat(timespec="seconds")
    out = config.OUT / "perf"
    out.mkdir(parents=True, exist_ok=True)
    for i in impls:
        rows = []
        for t in elig[i]:
            L = res.get((config.REFERENCE_IMPL, t.path), {"ok": False, "msg": "not built"})
            T = L if i == config.REFERENCE_IMPL else res.get((i, t.path), {"ok": False, "msg": "not built"})
            rows.append({"test": t.path, "group": group_of(t), "llvm": L, "impl": T})
        prev = perf.last_history(f"{i}-runtime")
        report(i, rows, len(tests), prev, a.all)
        rec = {"time": stamp, **perf.git_state(i), "cpus": os.cpu_count(), "cpu_model": cpu_model(), "jobs": jobs,
               "globs": globs, "summary": summarize(rows), "rows": rows}
        (out / f"{i}-runtime.json").write_text(json.dumps(rec, indent=1))
        if not a.no_history and i != config.REFERENCE_IMPL:
            h = perf.history_dir()
            h.mkdir(parents=True, exist_ok=True)
            with open(h / f"{i}-runtime.jsonl", "a") as f:
                f.write(json.dumps(rec) + "\n")
    print(c("2", f"\nresults: {out.relative_to(config.REPO)}/<impl>-runtime.json; history: "
                 f"{perf.history_dir()}/<impl>-runtime.jsonl; took {time.perf_counter() - t_start:.0f}s"))


def row_ratio(r) -> float | None:
    if not (r["llvm"].get("ok") and r["impl"].get("ok")):
        return None
    return ratio(r["impl"]["cpu"], r["llvm"]["cpu"])


def geomean(xs):
    xs = [x for x in xs if x]
    return math.exp(sum(map(math.log, xs)) / len(xs)) if xs else None


def summarize(rows) -> dict:
    """{group: {"n", "geomean", "short_n", "short_geomean", "failed"}}"""
    out = {}
    for r in rows:
        g = out.setdefault(r["group"], {"ratios": [], "short": [], "failed": 0})
        x = row_ratio(r)
        if x is None:
            g["failed"] += 1
        elif r["llvm"]["cpu"] < SHORT:
            g["short"].append(x)
        else:
            g["ratios"].append(x)
    return {k: {"n": len(v["ratios"]), "geomean": geomean(v["ratios"]), "short_n": len(v["short"]),
                "short_geomean": geomean(v["short"]), "failed": v["failed"]} for k, v in sorted(out.items())}


def report(impl, rows, n_selected, prev, show_all):
    prev_ratio = {r["test"]: row_ratio(r) for r in prev.get("rows", [])}
    groups: dict = {}
    for r in rows:
        groups.setdefault(r["group"], []).append(r)
    summ = summarize(rows)
    for g, rs in sorted(groups.items()):
        s = summ[g]
        print("\n" + c("1", f"{impl}: {g}") + c("2", f"   ({len(rs)} programs passing ::run)"))
        timed_rows = [r for r in rs if row_ratio(r) is not None and r["llvm"]["cpu"] >= SHORT]
        timed_rows.sort(key=lambda r: -row_ratio(r))
        shown = timed_rows if show_all else timed_rows[:10]
        if shown:
            w = max(len(r["test"]) for r in shown) + 2
            print(c("1", pad("program" + ("" if show_all else " (worst 10)"), w, False) + pad("llvm cpu s", 11)
                    + pad(f"{impl}: cpu", 12) + pad("rss", 7) + pad("Δprev", 8)))
            for r in shown:
                x = row_ratio(r)
                print(pad(r["test"], w, False) + pad(f"{r['llvm']['cpu']:.3f}", 11) + pad(fmt_ratio(x), 12)
                      + pad(fmt_ratio(ratio(r["impl"]["rss_kib"], r["llvm"]["rss_kib"])), 7)
                      + pad(fmt_delta(x, prev_ratio.get(r["test"]), 10), 8))
        for r in rs:
            if row_ratio(r) is None:
                bad = r["llvm"] if not r["llvm"].get("ok") else r["impl"]
                who = "llvm" if bad is r["llvm"] else impl
                print(c("31", f"  {r['test']}: {who}: " + ((bad.get('msg') or '').strip().splitlines() or [''])[-1][:120]))
        # Δprev over the programs measured both times (a run with other globs mustn't look like a change)
        common = [(row_ratio(r), prev_ratio[r["test"]]) for r in timed_rows if prev_ratio.get(r["test"])]
        line = f"{impl}: geomean runtime ratio {fmt_ratio(s['geomean'])} over {s['n']} programs (LLVM ≥ {SHORT * 1000:.0f} ms)"
        if common:
            line += f"  Δprev on {len(common)} " + (fmt_delta(geomean([x for x, _ in common]),
                                                             geomean([y for _, y in common]), 3) or "-")
        print(line)
        if s["short_n"]:
            print(c("2", f"  + {s['short_n']} short programs (LLVM < {SHORT * 1000:.0f} ms, mostly startup): "
                         f"geomean {fmt_ratio(s['short_geomean'])}"))
        if s["failed"]:
            print(c("31", f"  {s['failed']} programs could not be built or timed"))
    print(c("2", f"\n{n_selected} ::run tests selected; {len(rows)} pass ::run for {impl} and were measured."))
