"""Which programs llvm-test-suite builds, and with which flags: a small CMake interpreter.

Only what the test-suite's CMakeLists.txt files use: if/elseif/else/endif with NOT/AND/OR/STREQUAL/MATCHES/DEFINED/
IN_LIST, set, unset, list(APPEND|REMOVE_ITEM|PREPEND), file(GLOB), add_subdirectory, add_definitions,
include_directories, llvm_multisource, llvm_singlesource, and the gcc-c-torture directories (every *.c is a
program). The configuration is x86-64 Linux, clang, little endian, default problem size. Anything else (custom
commands, functions, foreach) is ignored. It does not have to be exact: the programs are inputs for differential
testing, and a program built with slightly different flags is still real code. Programs clang cannot compile are
dropped by the builder.

    programs() -> list of dicts {name, dir, sources: [paths relative to dir], lang, cflags, cxxflags}
"""
import fnmatch
import re
from pathlib import Path

SRC = Path("/opt/llvm-test-suite-23.1.5")
CONFIG = {
    "ARCH": "x86", "TARGET_OS": "Linux", "ENDIAN": "little", "CMAKE_C_COMPILER_ID": "Clang",
    "CMAKE_CXX_COMPILER_ID": "Clang", "CMAKE_SYSTEM_NAME": "Linux", "CMAKE_SYSTEM_PROCESSOR": "x86_64",
    "X86CPU_ARCH": "",
}
SOURCE_EXT = (".c", ".cpp", ".cc", ".cxx")


def tokenize(text: str):
    """CMake commands as (name, [args]) with quoted arguments unquoted; comments dropped."""
    out = []
    i, n = 0, len(text)
    while i < n:
        c = text[i]
        if c == "#":
            if text.startswith("#[[", i):
                j = text.find("]]", i)
                i = n if j < 0 else j + 2
            else:
                j = text.find("\n", i)
                i = n if j < 0 else j
            continue
        if c.isalpha() or c == "_":
            m = re.match(r"[A-Za-z_][A-Za-z0-9_]*", text[i:])
            name = m.group(0).lower()
            i += len(name)
            while i < n and text[i] in " \t":
                i += 1
            if i >= n or text[i] != "(":
                continue
            i += 1
            args, depth, cur, quoted = [], 0, "", False
            while i < n:
                c = text[i]
                if c == '"' and not cur:
                    j = i + 1
                    s = ""
                    while j < n and text[j] != '"':
                        if text[j] == "\\" and j + 1 < n:
                            s += text[j + 1]
                            j += 2
                            continue
                        s += text[j]
                        j += 1
                    cur += s
                    quoted = True
                    i = j + 1
                    continue
                if c == "#" and not cur:
                    j = text.find("\n", i)
                    i = n if j < 0 else j
                    continue
                if c == "(":
                    depth += 1
                    cur += c
                elif c == ")":
                    if depth == 0:
                        if cur or quoted:
                            args.append((cur, quoted))
                        i += 1
                        break
                    depth -= 1
                    cur += c
                elif c in " \t\r\n":
                    if cur or quoted:
                        args.append((cur, quoted))
                    cur, quoted = "", False
                else:
                    cur += c
                i += 1
            out.append((name, args))
            continue
        i += 1
    return out


class Scope:
    def __init__(self, vars, d: Path):
        self.vars = dict(vars)
        self.dir = d
        self.vars["CMAKE_CURRENT_SOURCE_DIR"] = str(d)
        self.vars["CMAKE_CURRENT_BINARY_DIR"] = str(d)
        self.vars["CMAKE_SOURCE_DIR"] = str(SRC)
        self.defs = list(vars.get("__defs", []))

    def expand(self, s: str) -> str:
        for _ in range(5):
            t = re.sub(r"\$\{([A-Za-z0-9_]+)\}", lambda m: self.vars.get(m.group(1), ""), s)
            if t == s:
                break
            s = t
        return s

    def args(self, raw):
        """Expand; an unquoted argument that expands to a ;-list becomes several."""
        out = []
        for a, quoted in raw:
            e = self.expand(a)
            if quoted:
                out.append(e)
            else:
                out += [x for x in e.split(";") if x != ""]
        return out

    def get_list(self, k):
        v = self.vars.get(k, "")
        return [x for x in v.split(";") if x != ""]

    def set_list(self, k, xs):
        self.vars[k] = ";".join(xs)


def truthy(scope, tok):
    if tok in scope.vars:
        v = scope.vars[tok]
    elif tok.upper() in ("1", "ON", "YES", "TRUE", "Y") or re.fullmatch(r"[1-9][0-9]*", tok):
        return True
    else:
        return False
    return v.upper() not in ("", "0", "OFF", "NO", "FALSE", "N", "IGNORE", "NOTFOUND") and not v.endswith("-NOTFOUND")


def eval_cond(scope: Scope, raw) -> bool:
    toks = []
    for a, quoted in raw:
        if quoted:
            toks.append(a)
        else:
            toks += [t for t in re.split(r"([()])", a) if t]

    def val(t):
        t = scope.expand(t)
        return scope.vars.get(t, t)

    # OR of ANDs of (NOT)* atoms
    def atom(i):
        if toks[i] == "NOT":
            r, j = atom(i + 1)
            return not r, j
        if toks[i] == "(":
            r, j = disj(i + 1)
            return r, j + 1
        if toks[i] == "DEFINED":
            return toks[i + 1] in scope.vars, i + 2
        if i + 2 < len(toks) + 0 and i + 1 < len(toks) and toks[i + 1] in ("STREQUAL", "MATCHES", "IN_LIST", "EQUAL",
                                                                              "VERSION_LESS", "VERSION_GREATER"):
            a, op, b = val(toks[i]), toks[i + 1], scope.expand(toks[i + 2])
            if op == "STREQUAL" or op == "EQUAL":
                return a == b, i + 3
            if op == "MATCHES":
                try:
                    return re.search(b, a) is not None, i + 3
                except re.error:
                    return False, i + 3
            if op == "IN_LIST":
                return a in scope.get_list(toks[i + 2]), i + 3
            return False, i + 3
        return truthy(scope, scope.expand(toks[i])), i + 1

    def conj(i):
        r, i = atom(i)
        while i < len(toks) and toks[i] == "AND":
            r2, i = atom(i + 1)
            r = r and r2
        return r, i

    def disj(i):
        r, i = conj(i)
        while i < len(toks) and toks[i] == "OR":
            r2, i = conj(i + 1)
            r = r or r2
        return r, i

    try:
        return disj(0)[0] if toks else False
    except IndexError:
        return False


def glob(d: Path, pats):
    out = []
    for p in pats:
        for f in sorted(d.glob(p)):
            if f.is_file():
                out.append(str(f.relative_to(d)))
    return out


def run_dir(d: Path, vars, progs: list):
    cm = d / "CMakeLists.txt"
    if not cm.exists():
        return
    scope = Scope(vars, d)
    cmds = tokenize(cm.read_text(errors="replace"))
    # stack of (active, taken-any-branch, parent-active)
    stack = []
    active = True
    skip_depth = 0  # inside function()/macro()/foreach() bodies
    for name, raw in cmds:
        if name in ("function", "macro", "foreach", "while"):
            skip_depth += 1
            continue
        if name in ("endfunction", "endmacro", "endforeach", "endwhile"):
            skip_depth -= 1
            continue
        if skip_depth:
            continue
        if name == "if":
            c = active and eval_cond(scope, raw)
            stack.append((active, c))
            active = c
            continue
        if name == "elseif":
            parent, taken = stack[-1]
            c = parent and not taken and eval_cond(scope, raw)
            stack[-1] = (parent, taken or c)
            active = c
            continue
        if name == "else":
            parent, taken = stack[-1]
            active = parent and not taken
            stack[-1] = (parent, True)
            continue
        if name == "endif":
            active = stack.pop()[0] if stack else True
            continue
        if not active:
            continue
        args = scope.args(raw)
        if name == "set" and args:
            k = args[0]
            vals = [a for a in args[1:] if a not in ("PARENT_SCOPE", "CACHE")]
            scope.set_list(k, vals)
        elif name == "unset" and args:
            scope.vars.pop(args[0], None)
        elif name == "list" and len(args) >= 2:
            op, k, rest = args[0], args[1], args[2:]
            if op == "APPEND":
                scope.set_list(k, scope.get_list(k) + rest)
            elif op == "PREPEND":
                scope.set_list(k, rest + scope.get_list(k))
            elif op == "REMOVE_ITEM":
                rm = set(rest) | {str(d / r) for r in rest}
                scope.set_list(k, [x for x in scope.get_list(k) if x not in rm and Path(x).name not in set(rest)])
        elif name == "file" and args and args[0] == "GLOB":
            k = args[1]
            rest = [a for a in args[2:] if a != "CONFIGURE_DEPENDS"]
            rel = False
            if rest and rest[0] == "RELATIVE":
                rel, rest = True, rest[2:]
            fs = glob(d, rest)
            scope.set_list(k, fs if rel else [str(d / f) for f in fs])
        elif name == "add_definitions":
            scope.set_list("CPPFLAGS", scope.get_list("CPPFLAGS") + args)
        elif name == "include_directories":
            scope.set_list("CPPFLAGS", scope.get_list("CPPFLAGS") +
                           ["-I" + (a if a.startswith("/") else str(d / a)) for a in args if a not in ("BEFORE", "AFTER", "SYSTEM")])
        elif name == "add_subdirectory" and args:
            sub = d / args[0]
            if sub.is_dir():
                run_dir(sub, scope.vars, progs)
        elif name == "llvm_multisource" and args:
            srcs = args[1:] or scope.get_list("Source") or glob(d, [f"*{e}" for e in SOURCE_EXT])
            srcs = [str(Path(s).relative_to(d)) if s.startswith("/") else s for s in srcs]
            srcs = [s for s in srcs if s.endswith(SOURCE_EXT)]
            if srcs:
                progs.append(mk(scope, d, args[0], srcs))
        elif name == "set_property" and len(args) >= 5 and args[0] == "TARGET" and args[2] == "PROPERTY" \
                and args[3] in ("C_STANDARD", "CXX_STANDARD"):
            std = ("-std=gnu" if args[3] == "C_STANDARD" else "-std=gnu++") + args[4]
            for p in progs:
                if p["dir"] == d and p["name"].rsplit("/", 1)[1] == args[1]:
                    p["cflags" if args[3] == "C_STANDARD" else "cxxflags"].append(std)
        elif name == "llvm_singlesource":
            srcs = scope.get_list("Source") or glob(d, [f"*{e}" for e in SOURCE_EXT])
            srcs = [str(Path(s).relative_to(d)) if s.startswith("/") else s for s in srcs]
            for s in srcs:
                if s.endswith(SOURCE_EXT):
                    progs.append(mk(scope, d, Path(s).stem, [s]))
    if "gcc-c-torture" in str(d) and not any(p["dir"] == d for p in progs):
        for s in glob(d, ["*.c"]):
            progs.append(mk(scope, d, Path(s).stem, [s]))


def clean_flags(fl):
    out = []
    for f in fl:
        f = f.replace("$<$<COMPILE_LANGUAGE:C>:", "").rstrip(">") if f.startswith("$<") else f
        if not f or f.startswith("$<"):
            continue
        out.append(f)
    return out


def mk(scope: Scope, d: Path, name: str, srcs):
    cpp = clean_flags(scope.get_list("CPPFLAGS"))
    return {
        "name": str(d.relative_to(SRC)) + "/" + name,
        "dir": d,
        "sources": srcs,
        "lang": "c++" if any(s.endswith((".cpp", ".cc", ".cxx")) for s in srcs) else "c",
        "cflags": cpp + clean_flags(scope.get_list("CFLAGS")),
        "cxxflags": cpp + clean_flags(scope.get_list("CXXFLAGS")),
    }


def programs():
    progs = []
    for top in ["SingleSource", "MultiSource"]:
        run_dir(SRC / top, CONFIG, progs)
    # names must be unique (a directory can define a program per source and also a multisource one)
    seen = {}
    for p in progs:
        if p["name"] in seen:
            seen[p["name"]] += 1
            p["name"] += f".{seen[p['name']]}"
        else:
            seen[p["name"]] = 0
    return progs


if __name__ == "__main__":
    ps = programs()
    for p in ps:
        print(f"{p['name']}\t{len(p['sources'])}\t{p['lang']}\t{' '.join(p['cflags'] if p['lang'] == 'c' else p['cxxflags'])}")
    print(f"{len(ps)} programs, {sum(len(p['sources']) for p in ps)} TUs, "
          f"{sum(1 for p in ps if len(p['sources']) > 1)} multi-TU")
