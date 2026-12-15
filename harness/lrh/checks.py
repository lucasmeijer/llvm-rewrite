"""The five checks. Each compares an implementation against LLVM (the oracle).

  roundtrip  `opt -S in.ll` with no passes; the printed text must be byte-identical (printer fidelity).
  opt        `opt <args> -S`; both outputs are canonicalized via `llvm-as | llvm-dis` and must be identical.
  analysis   `opt <args> -disable-output` (analysis printers such as `print<domtree>`); exit status, stdout and
             stderr must be identical (for @analysis-unordered: identical after sorting their lines). LLVM is run
             twice; output that differs between the two runs (after sorting, if unordered) is `invalid`.
  isel-ir    the IR that reaches instruction selection: `llc <args> -stop-before=x86-isel`. The input is
             LLVM's opt output (if the test has @opt), so this check is isolated from the opt check.
             Canonicalized and compared exactly.
  run        the full pipeline with the implementation's own tools (opt if @opt, then llc), linked by clang,
             executed; stdout and exit code must match the LLVM-built program.

Multi-module (LTO) tests (corpus.TestFile.is_lto; a directory with a test.lto manifest):
  link       `llvm-link <args> -S <modules>`: the inputs are LLVM's output of each module's own @opt line (the
             pre-link pipeline, e.g. lto-pre-link<O2>), or the module itself if it has none. Canonicalized, identical.
  opt        `opt <args> -S` on LLVM's linked module (isolated from ::link). Canonicalized, identical.
  run        everything with the implementation's tools: pre-link opt per module, llvm-link, opt, llc; clang links,
             runs; stdout and exit code must match the LLVM-built program.
"""

import base64
import difflib
import os
import re
import secrets
import shlex
import shutil
import threading
from dataclasses import dataclass, field
from pathlib import Path

from . import config, proc
from .corpus import TestFile

PASS, FAIL, INVALID = "pass", "fail", "invalid"


@dataclass
class Outcome:
    test_id: str
    status: str
    message: str = ""
    # filename -> text, written for failures. Every check passes it as the 4th positional argument, so it must stay
    # before `cpu` (c6e862bd put `cpu` first, and from then on every failure's artifacts were silently dropped).
    artifacts: dict = field(default_factory=dict)
    cpu: float = 0.0  # the most CPU seconds any one of the implementation's tool runs took in this check


def diff(expected: str, actual: str, limit: int = 60) -> str:
    lines = list(difflib.unified_diff(expected.splitlines(), actual.splitlines(), "expected (llvm)", "actual", lineterm="", n=2))
    if len(lines) > limit:
        lines = lines[:limit] + [f"... ({len(lines) - limit} more diff lines, see diff.txt)"]
    return "\n".join(lines)


def full_diff(expected: str, actual: str) -> str:
    return "\n".join(difflib.unified_diff(expected.splitlines(), actual.splitlines(), "expected (llvm)", "actual", lineterm="", n=3))


def read(path: str) -> str:
    return (config.REPO / path).read_text(encoding="utf-8", errors="replace")


# ---------------------------------------------------------------- LLVM helpers (pure functions of content, cached)

def canon(text: str) -> tuple[bool, str]:
    """Round-trip IR through LLVM's assembler/disassembler; also runs the verifier."""

    def compute():
        a = proc.run([config.llvm("llvm-as"), "-", "-o", "-"], stdin=text.encode())
        if not a.ok:
            return {"ok": False, "text": a.err_tail()}
        d = proc.run([config.llvm("llvm-dis"), "-", "-o", "-"], stdin=a.out)
        if not d.ok:
            return {"ok": False, "text": d.err_tail()}
        return {"ok": True, "text": d.out.decode(errors="replace")}

    r = proc.cached(["canon", text], compute)
    return r["ok"], r["text"]


def extract_ir(text: str) -> str:
    """llc -stop-before writes MIR; the IR module is the YAML block between `--- |` and `...`."""
    if not text.startswith("--- |"):
        return text
    out = []
    for line in text.splitlines()[1:]:
        if line == "..." or line.startswith("---"):
            break
        out.append(line[2:] if line.startswith("  ") else line.lstrip())
    return "\n".join(out) + "\n"


def run_tool(cmd: list[str], cwd=None) -> proc.Res:
    """LLVM's tools (the oracle, and impl "llvm") get the plain wall-clock limit; an implementation's tools get the
    load-independent CPU-time limit (proc.run_limited)."""
    if Path(cmd[0]).parent == config.LLVM_BIN:
        return proc.run(cmd, cwd=cwd)
    r = proc.run_limited(cmd, cwd=cwd)
    _cpu.max = max(getattr(_cpu, "max", 0.0), r.cpu or 0.0)
    return r


_cpu = threading.local()  # per check (run_one_check resets it): the largest Res.cpu of run_tool


def run_check(ch: str, impl: str, t: TestFile) -> Outcome:
    _cpu.max = 0.0
    o = CHECK_FNS[ch](impl, t)
    o.cpu = _cpu.max
    return o


def stage_msg(r: proc.Res) -> str:
    return (r.timeout_msg + "\n" if r.timed_out else "") + r.err_tail()


def is_timeout(o: "Outcome") -> bool:
    """Did the implementation's tool hit its CPU limit or the wall-clock backstop (as opposed to failing)?"""
    return o.status == FAIL and bool(re.search(r"\btimeout \((cpu|wall) ", o.message))


def tool_opt(opt_bin: str, args: str, in_path: Path, out_path: Path, cwd) -> proc.Res:
    return run_tool([opt_bin, *shlex.split(args), "-S", str(in_path), "-o", str(out_path)], cwd=cwd)


def tool_analysis(opt_bin: str, args: str, in_path: Path, cwd) -> proc.Res:
    return run_tool([opt_bin, *shlex.split(args), "-disable-output", str(in_path)], cwd=cwd)


def tool_isel(llc_bin: str, args: str, in_path: Path, out_path: Path) -> proc.Res:
    return run_tool([llc_bin, *shlex.split(args), f"-stop-before={config.ISEL_PASS}", str(in_path), "-o", str(out_path)])


def build_and_run(opt_bin, llc_bin, t: TestFile, wd: Path) -> dict:
    """opt (if any) -> llc -> clang link -> run. Returns {stage, ok, rc, stdout, msg}."""
    ir = config.REPO / t.path
    if t.opt:
        r = tool_opt(opt_bin, t.opt[0], ir, wd / "opt.ll", config.REPO)
        if not r.ok:
            return {"ok": False, "stage": "opt", "msg": stage_msg(r)}
        ir = wd / "opt.ll"
    return llc_link_run(llc_bin, t, ir, wd)


def llc_link_run(llc_bin, t: TestFile, ir: Path, wd: Path) -> dict:
    r = run_tool([llc_bin, *shlex.split(t.llc), str(ir), "-o", str(wd / "out.s")])
    if not r.ok:
        return {"ok": False, "stage": "llc", "msg": stage_msg(r)}
    link = [config.llvm("clang"), "-no-pie", "-w", "-O1", str(wd / "out.s")]
    if t.driver:
        link.append(str(config.REPO / t.driver))
    r = proc.run(link + ["-lm", "-o", str(wd / "prog")])
    if not r.ok:
        return {"ok": False, "stage": "link", "msg": r.err_tail()}
    r = proc.run([str(wd / "prog")], cwd=wd, timeout=config.RUN_CHECK_TIMEOUT)
    if r.timed_out:
        return {"ok": False, "stage": "run", "msg": f"timed out after {config.RUN_CHECK_TIMEOUT}s"}
    return {"ok": True, "stage": "run", "rc": r.rc, "stdout": r.out.decode(errors="replace"), "msg": ""}


def lto_name(t: TestFile, mt: TestFile) -> str:
    """A module's name for llvm-link: its path relative to the test directory (e.g. a.ll, Inputs/a.ll)."""
    return str(Path(mt.path).relative_to(t.path))


def lto_modules(t: TestFile) -> list[TestFile]:
    from .corpus import parse
    return [parse(config.REPO / m) for m in t.modules]


def tool_link(link_bin: str, args: str, names: list[str], out_path: Path, cwd) -> proc.Res:
    return run_tool([link_bin, *shlex.split(args), "-S", *names, "-o", str(out_path)], cwd=cwd)


def link_files(link_bin: str, t: TestFile, inputs: list[tuple[str, str]], wd: Path) -> proc.Res:
    """Writes the (name, text) inputs to wd/in/ and links them there (relative names, so no paths leak into IR)."""
    for name, text in inputs:
        (wd / "in" / name).parent.mkdir(parents=True, exist_ok=True)
        (wd / "in" / name).write_text(text)
    return tool_link(link_bin, t.link, [n for n, _ in inputs], wd / "linked.ll", wd / "in")


def oracle_lto_inputs(t: TestFile) -> dict:
    """The modules as llvm-link gets them: LLVM's output of each module's first @opt (its pre-link pipeline)."""
    inputs = []
    for mt in lto_modules(t):
        name = lto_name(t, mt)
        if mt.opt:
            o = oracle_opt(mt, mt.opt[0])
            if not o["ok"]:
                return {"ok": False, "text": f"llvm opt {mt.opt[0]} fails on {mt.path}:\n" + o["text"]}
            inputs.append((name, o["text"]))
        else:
            inputs.append((name, read(mt.path)))
    return {"ok": True, "inputs": inputs}


def oracle_link(t: TestFile) -> dict:
    inp = oracle_lto_inputs(t)
    if not inp["ok"]:
        return inp

    def compute():
        with proc.Workdir() as wd:
            r = link_files(config.llvm("llvm-link"), t, inp["inputs"], wd)
            if not r.ok:
                return {"ok": False, "text": r.err_tail()}
            return {"ok": True, "text": (wd / "linked.ll").read_text(errors="replace")}

    return {**proc.cached(["link", inp["inputs"], t.link], compute), "inputs": inp["inputs"]}


def oracle_lto_opt(linked: str, args: str) -> dict:
    def compute():
        with proc.Workdir() as wd:
            (wd / "linked.ll").write_text(linked)
            r = tool_opt(config.llvm("opt"), args, Path("linked.ll"), wd / "out.ll", wd)
            if not r.ok:
                return {"ok": False, "text": r.err_tail()}
            return {"ok": True, "text": (wd / "out.ll").read_text(errors="replace")}

    return proc.cached(["lto-opt", linked, args], compute)


def build_and_run_lto(opt_bin, llc_bin, link_bin, t: TestFile, wd: Path) -> dict:
    """Pre-link opt per module -> llvm-link -> opt -> llc -> clang -> run, all with one toolchain."""
    names = []
    for mt in lto_modules(t):
        name = lto_name(t, mt)
        names.append(name)
        (wd / "in" / name).parent.mkdir(parents=True, exist_ok=True)
        if mt.opt:
            r = tool_opt(opt_bin, mt.opt[0], Path(mt.path), wd / "in" / name, config.REPO)
            if not r.ok:
                return {"ok": False, "stage": f"opt ({mt.path})", "msg": stage_msg(r)}
        else:
            (wd / "in" / name).write_text(read(mt.path))
    r = tool_link(link_bin, t.link, names, wd / "linked.ll", wd / "in")
    if not r.ok:
        return {"ok": False, "stage": "llvm-link", "msg": stage_msg(r)}
    ir = Path("linked.ll")
    if t.opt:
        r = tool_opt(opt_bin, t.opt[0], ir, wd / "opt.ll", wd)
        if not r.ok:
            return {"ok": False, "stage": "opt", "msg": stage_msg(r)}
        ir = Path("opt.ll")
    return llc_link_run(llc_bin, t, wd / ir, wd)


def oracle_opt(t: TestFile, args: str) -> dict:
    def compute():
        with proc.Workdir() as wd:
            r = tool_opt(config.llvm("opt"), args, Path(t.path), wd / "out.ll", config.REPO)
            if not r.ok:
                return {"ok": False, "text": r.err_tail()}
            return {"ok": True, "text": (wd / "out.ll").read_text(errors="replace")}

    return proc.cached(["opt", t.path, read(t.path), args], compute)


# ---------------------------------------------------------------- tool runs that write files (@opt-files)
#
# Some passes write files into opt's working directory (GCOVProfiling's <cu>.gcno; the Instrumentor's runtime stubs).
# Such a run gets a fresh scratch directory as its cwd, SCRATCH_ROOT/<16 hex digits> (one fixed root, so every scratch
# path has the same length), holding only a symlink `tests` -> <repo>/tests: the input and any repo-relative flag
# files (`-flag=tests/imported/.../Inputs/x`) resolve exactly as in the repository. The output IR goes outside it.
# Afterwards every file in the directory (except the symlink) is collected; in those files and in the IR, the
# scratch path is replaced by the same-length CWD_PLACEHOLDER (LLVM embeds the cwd, e.g. GCOV's gcda path
# "<cwd>/x.gcda"), so LLVM's results can be cached and compared byte for byte.

SCRATCH_ROOT = Path("/tmp/lrh-cwd")
CWD_PLACEHOLDER = str(SCRATCH_ROOT / ("0" * 16))


class ScratchCwd:
    def __enter__(self) -> Path:
        SCRATCH_ROOT.mkdir(parents=True, exist_ok=True)
        self.path = SCRATCH_ROOT / secrets.token_hex(8)
        self.path.mkdir()
        (self.path / "tests").symlink_to(config.TESTS)
        return self.path

    def __exit__(self, *exc):
        shutil.rmtree(self.path, ignore_errors=True)


def cwd_normalize(data: bytes, cwd: Path) -> bytes:
    real = os.path.realpath(cwd).encode()
    data = data.replace(real, CWD_PLACEHOLDER.encode()) if len(real) == len(CWD_PLACEHOLDER) else data
    return data.replace(str(cwd).encode(), CWD_PLACEHOLDER.encode())


def written_files(cwd: Path) -> dict[str, bytes]:
    """name (relative to cwd) -> content (cwd-normalized) of everything the tool left in its working directory."""
    out = {}
    for root, dirs, files in os.walk(cwd):
        rel = Path(root).relative_to(cwd)
        if rel == Path("."):
            dirs[:] = [d for d in dirs if d != "tests"]
            files = [f for f in files if f != "tests"]
        for f in files:
            p = Path(root) / f
            if p.is_symlink():
                out[str(rel / f)] = b"<symlink> " + os.readlink(p).encode()
            else:
                out[str(rel / f)] = cwd_normalize(p.read_bytes(), cwd)
    return dict(sorted(out.items()))


def tool_opt_files(opt_bin: str, args: str, in_path: str, wd: Path) -> tuple[proc.Res, str, dict[str, bytes]]:
    """`opt <args> -S <in_path> -o wd/out.ll` in a scratch cwd. -> (result, normalized IR text, written files)."""
    with ScratchCwd() as cwd:
        r = tool_opt(opt_bin, args, Path(in_path), wd / "out.ll", cwd)
        files = written_files(cwd)
        text = ""
        if r.ok and (wd / "out.ll").exists():
            text = cwd_normalize((wd / "out.ll").read_bytes(), cwd).decode(errors="replace")
    return r, text, files


def oracle_opt_files(t: TestFile, args: str) -> dict:
    """LLVM's output for an @opt-files line: {ok, text, files: {name: bytes}}."""

    def compute():
        with proc.Workdir() as wd:
            r, text, files = tool_opt_files(config.llvm("opt"), args, t.path, wd)
            if not r.ok:
                return {"ok": False, "text": r.err_tail()}
            return {"ok": True, "text": text, "files": {k: base64.b64encode(v).decode() for k, v in files.items()}}

    r = proc.cached(["opt-files", t.path, read(t.path), args], compute)
    return {**r, "files": {k: base64.b64decode(v) for k, v in r["files"].items()}} if r["ok"] else r


def hexdump(data: bytes) -> str:
    """16 bytes per line, offset, hex, printable ASCII: a diffable view of a binary file."""
    lines = []
    for o in range(0, len(data), 16):
        chunk = data[o:o + 16]
        lines.append(f"{o:08x}  {chunk.hex(' '):<47}  " + "".join(chr(b) if 32 <= b < 127 else "." for b in chunk))
    return "\n".join(lines) + "\n"


def file_view(data: bytes) -> tuple[str, str]:
    """(artifact suffix, diffable text): text files as they are, binary files (NUL bytes, not UTF-8) as a hexdump."""
    if b"\0" not in data:
        try:
            return "", data.decode()
        except UnicodeDecodeError:
            pass
    return ".hex", hexdump(data)


def compare_files(exp: dict[str, bytes], act: dict[str, bytes]) -> tuple[list[str], dict]:
    """-> (problems, artifacts) for the files written by LLVM's and the implementation's tool run."""
    problems, arts = [], {}
    for name in sorted(set(exp) | set(act)):
        safe = name.replace("/", "_")
        if name not in act:
            problems.append(f"file {name}: written by LLVM, not by the implementation")
            sfx, txt = file_view(exp[name])
            arts[f"expected.file.{safe}{sfx}"] = txt
        elif name not in exp:
            problems.append(f"file {name}: written by the implementation, not by LLVM")
            sfx, txt = file_view(act[name])
            arts[f"actual.file.{safe}{sfx}"] = txt
        elif exp[name] != act[name]:
            (se, e), (sa, a) = file_view(exp[name]), file_view(act[name])
            if se != sa:
                (se, e), (sa, a) = (".hex", hexdump(exp[name])), (".hex", hexdump(act[name]))
            first = next((i for i in range(min(len(exp[name]), len(act[name]))) if exp[name][i] != act[name][i]),
                         min(len(exp[name]), len(act[name])))
            problems.append(f"file {name} differs ({len(exp[name])} vs {len(act[name])} bytes; first difference at "
                            f"offset {first:#x}):\n" + diff(e, a, 20))
            arts.update({f"expected.file.{safe}{se}": e, f"actual.file.{safe}{se}": a,
                         f"diff.file.{safe}.txt": full_diff(e, a)})
    return problems, arts


def sort_lines(text: str) -> str:
    return "".join(sorted(text.splitlines(keepends=True)))


def analysis_canon(text: str, unordered: bool) -> str:
    """The only canonicalization of printer output: line order, and only for @analysis-unordered."""
    if not unordered:
        return text
    return sort_lines(text if text.endswith("\n") or not text else text + "\n")


def oracle_analysis(t: TestFile, args: str, unordered: bool) -> dict:
    """LLVM's analysis-printer output, canonicalized. Runs twice to catch printers that iterate in pointer order."""

    def compute():
        runs = [tool_analysis(config.llvm("opt"), args, Path(t.path), config.REPO) for _ in range(2)]
        r = runs[0]
        if not r.ok:
            return {"ok": False, "text": r.err_tail()}
        outs = [(analysis_canon(x.out.decode(errors="replace"), unordered), analysis_canon(x.err.decode(errors="replace"), unordered))
                for x in runs]
        if outs[0] != outs[1]:
            return {"ok": False, "text": "output is nondeterministic (differs between two runs of LLVM's opt"
                    + (")" if unordered else "; if only the line order changes, use @analysis-unordered)")
                    + ":\n" + diff(outs[0][1], outs[1][1], 20)}
        return {"ok": True, "stdout": outs[0][0], "stderr": outs[0][1]}

    return proc.cached(["analysis", t.path, read(t.path), args, unordered], compute)


# ::error: LLVM's tools name themselves by argv[0] ("/opt/llvm-23.1.5/bin/opt: x.ll: error: input module is broken!"),
# an implementation by its own path or plain "opt"; and report_fatal_error ends in abort() with a backtrace whose
# addresses change from run to run. Both sides are compared after these two normalizations only.
TOOL_PREFIX = re.compile(r"(?<![\w/])(?:[\w./-]*/)?opt: ")  # also mid-line (after a type printed without '\n')
CRASH_TAIL = re.compile(r"^(PLEASE submit a bug report|Stack dump:)", re.M)


def error_canon(text: str) -> str:
    m = CRASH_TAIL.search(text)
    if m:
        text = text[:m.start()]
    return TOOL_PREFIX.sub("opt: ", text)


def oracle_error(t: TestFile, args: str) -> dict:
    """LLVM's stderr for an @error line: must fail (nonzero exit), deterministically (two runs)."""

    def compute():
        runs = [tool_analysis(config.llvm("opt"), args, Path(t.path), config.REPO) for _ in range(2)]
        r = runs[0]
        if r.ok:
            return {"ok": False, "text": "llvm opt succeeds (an @error line must fail):\n" + r.err_tail()}
        if r.timed_out:
            return {"ok": False, "text": r.err_tail()}
        raw = [x.err.decode(errors="replace") for x in runs]
        errs = [error_canon(x) for x in raw]
        if errs[0] != errs[1]:
            return {"ok": False, "text": "stderr is nondeterministic (differs between two runs of LLVM's opt):\n"
                    + diff(errs[0], errs[1], 20)}
        return {"ok": True, "raw": raw[0]}

    r = proc.cached(["error-v2", t.path, read(t.path), args], compute)
    # the normalization is applied after the cache, so changing it needs no cache wipe
    return {**r, "stderr": error_canon(r["raw"])} if r["ok"] else r


def oracle_isel(input_text: str, llc_args: str) -> dict:
    def compute():
        with proc.Workdir() as wd:
            (wd / "input.ll").write_text(input_text)
            r = tool_isel(config.llvm("llc"), llc_args, wd / "input.ll", wd / "out.mir")
            if not r.ok:
                return {"ok": False, "text": r.err_tail()}
            return {"ok": True, "text": extract_ir((wd / "out.mir").read_text(errors="replace"))}

    return proc.cached(["isel", input_text, llc_args], compute)


def oracle_run(t: TestFile) -> dict:
    def compute():
        with proc.Workdir() as wd:
            if t.is_lto:
                return build_and_run_lto(config.llvm("opt"), config.llvm("llc"), config.llvm("llvm-link"), t, wd)
            return build_and_run(config.llvm("opt"), config.llvm("llc"), t, wd)

    if t.is_lto:
        mods = [(m.path, read(m.path), m.opt[:1]) for m in lto_modules(t)]
        return proc.cached(["run-lto", t.path, mods, t.link, t.opt[:1], t.llc], compute)

    driver = read(t.driver) if t.driver else ""
    return proc.cached(["run", t.path, read(t.path), t.opt[:1], t.llc, driver], compute)


# ---------------------------------------------------------------- the checks

def check_roundtrip(impl: str, t: TestFile) -> Outcome:
    tid = f"{t.path}::roundtrip"
    exp = oracle_opt(t, "")
    if not exp["ok"]:
        return Outcome(tid, INVALID, "llvm opt rejects this file:\n" + exp["text"])
    if impl == config.REFERENCE_IMPL:
        return Outcome(tid, PASS)
    with proc.Workdir() as wd:
        r = tool_opt(config.impl_bin(impl, "opt"), "", Path(t.path), wd / "out.ll", config.REPO)
        if not r.ok:
            return Outcome(tid, FAIL, f"{r.fail_msg('opt')}:\n{r.err_tail()}", {"stderr.txt": r.err_tail(20000)})
        act = (wd / "out.ll").read_text(errors="replace")
    if act == exp["text"]:
        return Outcome(tid, PASS)
    return Outcome(tid, FAIL, "printed IR differs:\n" + diff(exp["text"], act),
                   {"expected.ll": exp["text"], "actual.ll": act, "diff.txt": full_diff(exp["text"], act)})


def check_link(impl: str, t: TestFile) -> Outcome:
    tid = f"{t.path}::link"
    exp = oracle_link(t)
    if not exp["ok"]:
        return Outcome(tid, INVALID, "llvm-link (or a module's pre-link opt) fails:\n" + exp["text"])
    ok, exp_c = canon(exp["text"])
    if not ok:
        return Outcome(tid, INVALID, "llvm-link output does not re-assemble:\n" + exp_c)
    if impl == config.REFERENCE_IMPL:
        return Outcome(tid, PASS)
    with proc.Workdir() as wd:
        r = link_files(config.impl_bin(impl, "llvm-link"), t, exp["inputs"], wd)
        if not r.ok:
            return Outcome(tid, FAIL, f"{r.fail_msg('llvm-link')}:\n{r.err_tail()}", {"stderr.txt": r.err_tail(20000)})
        act = (wd / "linked.ll").read_text(errors="replace")
    inputs = {f"input-{n}": txt for n, txt in exp["inputs"]}
    ok, act_c = canon(act)
    if not ok:
        return Outcome(tid, FAIL, f"output is not valid IR according to llvm-as:\n{act_c}", {**inputs, "actual.ll": act})
    if act_c != exp_c:
        return Outcome(tid, FAIL, "canonicalized linked IR differs:\n" + diff(exp_c, act_c),
                       {**inputs, "expected.ll": exp_c, "actual.ll": act_c, "diff.txt": full_diff(exp_c, act_c)})
    return Outcome(tid, PASS)


def check_lto_opt(impl: str, t: TestFile) -> Outcome:
    tid = f"{t.path}::opt"
    link = oracle_link(t)
    if not link["ok"]:
        return Outcome(tid, INVALID, "llvm-link (or a module's pre-link opt) fails:\n" + link["text"])
    for args in t.opt:
        exp = oracle_lto_opt(link["text"], args)
        if not exp["ok"]:
            return Outcome(tid, INVALID, f"llvm opt {args} fails on the linked module:\n" + exp["text"])
        ok, exp_c = canon(exp["text"])
        if not ok:
            return Outcome(tid, INVALID, f"llvm opt {args} output does not re-assemble:\n" + exp_c)
        if impl == config.REFERENCE_IMPL:
            continue
        with proc.Workdir() as wd:
            (wd / "linked.ll").write_text(link["text"])
            r = tool_opt(config.impl_bin(impl, "opt"), args, Path("linked.ll"), wd / "out.ll", wd)
            if not r.ok:
                return Outcome(tid, FAIL, f"[{args}] {r.fail_msg('opt')}:\n{r.err_tail()}",
                               {"input.ll": link["text"], "stderr.txt": r.err_tail(20000)})
            act = (wd / "out.ll").read_text(errors="replace")
        ok, act_c = canon(act)
        if not ok:
            return Outcome(tid, FAIL, f"[{args}] output is not valid IR according to llvm-as:\n{act_c}",
                           {"input.ll": link["text"], "actual.ll": act})
        if act_c != exp_c:
            return Outcome(tid, FAIL, f"[{args}] canonicalized IR differs:\n" + diff(exp_c, act_c),
                           {"args.txt": args, "input.ll": link["text"], "expected.ll": exp_c, "actual.ll": act_c,
                            "diff.txt": full_diff(exp_c, act_c)})
    return Outcome(tid, PASS)


def check_opt(impl: str, t: TestFile) -> Outcome:
    if t.is_lto:
        return check_lto_opt(impl, t)
    tid = f"{t.path}::opt"
    for args in t.opt:
        if args in t.opt_files:
            o = check_opt_files(impl, t, args)
            if o is not None:
                return o
            continue
        exp = oracle_opt(t, args)
        if not exp["ok"]:
            return Outcome(tid, INVALID, f"llvm opt {args} fails:\n" + exp["text"])
        ok, exp_c = canon(exp["text"])
        if not ok:
            return Outcome(tid, INVALID, f"llvm opt {args} output does not re-assemble:\n" + exp_c)
        if impl == config.REFERENCE_IMPL:
            continue
        with proc.Workdir() as wd:
            r = tool_opt(config.impl_bin(impl, "opt"), args, Path(t.path), wd / "out.ll", config.REPO)
            if not r.ok:
                return Outcome(tid, FAIL, f"[{args}] {r.fail_msg('opt')}:\n{r.err_tail()}", {"stderr.txt": r.err_tail(20000)})
            act = (wd / "out.ll").read_text(errors="replace")
        ok, act_c = canon(act)
        if not ok:
            return Outcome(tid, FAIL, f"[{args}] output is not valid IR according to llvm-as:\n{act_c}", {"actual.ll": act})
        if act_c != exp_c:
            return Outcome(tid, FAIL, f"[{args}] canonicalized IR differs:\n" + diff(exp_c, act_c),
                           {"args.txt": args, "expected.ll": exp_c, "actual.ll": act_c, "diff.txt": full_diff(exp_c, act_c)})
    return Outcome(tid, PASS)


def check_opt_files(impl: str, t: TestFile, args: str) -> Outcome | None:
    """One @opt-files line of ::opt: the IR as for @opt, plus the written files byte for byte. None = pass."""
    tid = f"{t.path}::opt"
    exp = oracle_opt_files(t, args)
    if not exp["ok"]:
        return Outcome(tid, INVALID, f"llvm opt {args} fails (in a scratch cwd):\n" + exp["text"])
    ok, exp_c = canon(exp["text"])
    if not ok:
        return Outcome(tid, INVALID, f"llvm opt {args} output does not re-assemble:\n" + exp_c)
    if impl == config.REFERENCE_IMPL:
        return None
    with proc.Workdir() as wd:
        r, act, files = tool_opt_files(config.impl_bin(impl, "opt"), args, t.path, wd)
    if not r.ok:
        return Outcome(tid, FAIL, f"[{args}] {r.fail_msg('opt')}:\n{r.err_tail()}", {"stderr.txt": r.err_tail(20000)})
    ok, act_c = canon(act)
    if not ok:
        return Outcome(tid, FAIL, f"[{args}] output is not valid IR according to llvm-as:\n{act_c}", {"actual.ll": act})
    problems, arts = compare_files(exp["files"], files)
    if act_c != exp_c:
        problems.insert(0, "canonicalized IR differs:\n" + diff(exp_c, act_c))
        arts.update({"expected.ll": exp_c, "actual.ll": act_c, "diff.txt": full_diff(exp_c, act_c)})
    if problems:
        return Outcome(tid, FAIL, f"[{args}] (scratch cwd) " + "\n".join(problems), {"args.txt": args, **arts})
    return None


def check_analysis(impl: str, t: TestFile) -> Outcome:
    tid = f"{t.path}::analysis"
    for args, unordered in t.analysis:
        exp = oracle_analysis(t, args, unordered)
        if not exp["ok"]:
            return Outcome(tid, INVALID, f"llvm opt {args} -disable-output fails:\n" + exp["text"])
        if impl == config.REFERENCE_IMPL:
            continue
        r = tool_analysis(config.impl_bin(impl, "opt"), args, Path(t.path), config.REPO)
        act_out = analysis_canon(r.out.decode(errors="replace"), unordered)
        act_err = analysis_canon(r.err.decode(errors="replace"), unordered)
        if not r.ok:
            return Outcome(tid, FAIL, f"[{args}] {r.fail_msg('opt')}:\n{r.err_tail()}", {"args.txt": args, "stderr.txt": r.err_tail(20000)})
        problems, arts = [], {"args.txt": args + (" (unordered: lines sorted)" if unordered else "")}
        for stream, e, a in (("stderr", exp["stderr"], act_err), ("stdout", exp["stdout"], act_out)):
            if e != a:
                problems.append(f"[{args}] {stream} differs:\n" + diff(e, a))
                arts.update({f"expected.{stream}": e, f"actual.{stream}": a, f"diff.{stream}.txt": full_diff(e, a)})
        if problems:
            return Outcome(tid, FAIL, "\n".join(problems), arts)
    return Outcome(tid, PASS)


def check_error(impl: str, t: TestFile) -> Outcome:
    tid = f"{t.path}::error"
    for args in t.error:
        exp = oracle_error(t, args)
        if not exp["ok"]:
            return Outcome(tid, INVALID, f"llvm opt {args} -disable-output: " + exp["text"])
        if impl == config.REFERENCE_IMPL:
            continue
        r = tool_analysis(config.impl_bin(impl, "opt"), args, Path(t.path), config.REPO)
        if r.timed_out:
            return Outcome(tid, FAIL, f"[{args}] {r.fail_msg('opt')}:\n{r.err_tail()}", {"args.txt": args, "stderr.txt": r.err_tail(20000)})
        act = error_canon(r.err.decode(errors="replace"))
        if r.rc == 0:
            return Outcome(tid, FAIL, f"[{args}] opt succeeded, LLVM fails with:\n" + exp["stderr"][-2000:],
                           {"args.txt": args, "expected.stderr": exp["stderr"], "actual.stderr": act})
        if act != exp["stderr"]:
            return Outcome(tid, FAIL, f"[{args}] stderr differs:\n" + diff(exp["stderr"], act),
                           {"args.txt": args, "expected.stderr": exp["stderr"], "actual.stderr": act,
                            "diff.stderr.txt": full_diff(exp["stderr"], act)})
    return Outcome(tid, PASS)


def check_isel_ir(impl: str, t: TestFile) -> Outcome:
    tid = f"{t.path}::isel-ir"
    if t.opt:
        o = oracle_opt(t, t.opt[0])
        if not o["ok"]:
            return Outcome(tid, INVALID, "llvm opt fails:\n" + o["text"])
        input_text = o["text"]
    else:
        input_text = read(t.path)
    exp = oracle_isel(input_text, t.llc)
    if not exp["ok"]:
        return Outcome(tid, INVALID, "llvm llc fails:\n" + exp["text"])
    ok, exp_c = canon(exp["text"])
    if not ok:
        return Outcome(tid, INVALID, "llc's pre-isel IR does not re-assemble:\n" + exp_c)
    if impl == config.REFERENCE_IMPL:
        return Outcome(tid, PASS)
    with proc.Workdir() as wd:
        (wd / "input.ll").write_text(input_text)
        r = tool_isel(config.impl_bin(impl, "llc"), t.llc, wd / "input.ll", wd / "out.ll")
        if not r.ok:
            return Outcome(tid, FAIL, f"{r.fail_msg('llc')}:\n{r.err_tail()}", {"input.ll": input_text, "stderr.txt": r.err_tail(20000)})
        act = extract_ir((wd / "out.ll").read_text(errors="replace"))
    ok, act_c = canon(act)
    if not ok:
        return Outcome(tid, FAIL, f"output is not valid IR according to llvm-as:\n{act_c}", {"input.ll": input_text, "actual.ll": act})
    if act_c != exp_c:
        return Outcome(tid, FAIL, "pre-isel IR differs:\n" + diff(exp_c, act_c),
                       {"input.ll": input_text, "expected.ll": exp_c, "actual.ll": act_c, "diff.txt": full_diff(exp_c, act_c)})
    return Outcome(tid, PASS)


def check_run(impl: str, t: TestFile) -> Outcome:
    tid = f"{t.path}::run"
    exp = oracle_run(t)
    if not exp["ok"]:
        return Outcome(tid, INVALID, f"LLVM-built program failed at {exp['stage']}:\n{exp['msg']}")
    if impl == config.REFERENCE_IMPL:
        return Outcome(tid, PASS)
    with proc.Workdir() as wd:
        if t.is_lto:
            act = build_and_run_lto(config.impl_bin(impl, "opt"), config.impl_bin(impl, "llc"),
                                    config.impl_bin(impl, "llvm-link"), t, wd)
        else:
            act = build_and_run(config.impl_bin(impl, "opt"), config.impl_bin(impl, "llc"), t, wd)
        asm = (wd / "out.s").read_text(errors="replace") if (wd / "out.s").exists() else ""
    if not act["ok"]:
        return Outcome(tid, FAIL, f"{act['stage']} failed:\n{act['msg']}", {"out.s": asm, "error.txt": act["msg"]})
    problems = []
    if act["rc"] != exp["rc"]:
        problems.append(f"exit code {act['rc']}, expected {exp['rc']}")
    if act["stdout"] != exp["stdout"]:
        problems.append("stdout differs:\n" + diff(exp["stdout"], act["stdout"]))
    if not problems:
        return Outcome(tid, PASS)
    return Outcome(tid, FAIL, "\n".join(problems),
                   {"out.s": asm, "expected.stdout": exp["stdout"], "actual.stdout": act["stdout"],
                    "exit-codes.txt": f"expected {exp['rc']}\nactual {act['rc']}\n"})


CHECK_FNS = {"roundtrip": check_roundtrip, "link": check_link, "opt": check_opt, "analysis": check_analysis, "error": check_error, "isel-ir": check_isel_ir, "run": check_run}
