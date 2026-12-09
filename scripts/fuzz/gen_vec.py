#!/usr/bin/env python3
"""Random vector- and floating-point-heavy C kernels for the vectorizers (scripts/fuzz/run.py's `cvec`).

    gen_vec.py SEED      one program on stdout

Each program has a few global arrays and kernels of the shapes LoopVectorize/SLP/VectorCombine care about:
element-wise loops over float/double/_Float16/integer arrays (pointer parameters with or without `restrict`,
constant or runtime trip counts, strides, reversed and indirect accesses), reductions (sum, product, min/max, dot
products, integer and/or/xor/min/max, conditional reductions, ordered and unordered), early-exit searches,
interleaved struct-of-floats updates, straight-line SLP groups, and GCC vector-extension code with shuffles.
The expressions use libm calls (sqrt, fabs, fmin/fmax, floor, fma, copysign, ...), int<->fp conversions (clamped
first, so they are defined), compares and selects. Fast-math variants come from clang's command line (run.py).
`main` calls every kernel and prints a checksum, so the program is runnable; the output depends only on SEED.
"""
import random
import sys

FTYPES = ["float", "double", "float", "double", "_Float16"]
ITYPES = ["int32_t", "uint32_t", "int16_t", "uint8_t", "int64_t", "uint64_t", "int8_t"]
N = 256

PRELUDE = """#include <stdint.h>
#include <stdio.h>
#include <math.h>
typedef float v4f __attribute__((vector_size(16)));
typedef float v8f __attribute__((vector_size(32)));
typedef double v2d __attribute__((vector_size(16)));
typedef double v4d __attribute__((vector_size(32)));
typedef int32_t v4i __attribute__((vector_size(16)));
typedef int32_t v8i __attribute__((vector_size(32)));
typedef int16_t v8s __attribute__((vector_size(16)));
typedef uint8_t v16u8 __attribute__((vector_size(16)));
"""


class Gen:
    def __init__(self, seed):
        self.r = random.Random(seed)
        self.arrays = []     # (name, type)
        self.funcs = []      # (name, call expr in main, result type)
        self.uid = 0

    def p(self, x):
        return self.r.random() < x

    def name(self, pre):
        self.uid += 1
        return f"{pre}{self.uid}"

    def fconst(self, t):
        v = self.r.choice(["0.5", "1.0", "2.0", "3.25", "-1.5", "0.125", "10.0", "1e-3", "-0.0", "0.0", "7.0"])
        return v + ("f" if t == "float" else "f16" if t == "_Float16" else "")

    def fcall(self, t, x, y):
        s = "f" if t == "float" else ""
        if t == "_Float16":
            return self.r.choice([f"({x} * {y})", f"({x} + {y})", f"({x} - {y})", f"(_Float16)fabsf((float){x})",
                                  f"({x} > {y} ? {x} : {y})"])
        return self.r.choice([
            f"sqrt{s}(fabs{s}({x}))", f"fabs{s}({x})", f"fmin{s}({x}, {y})", f"fmax{s}({x}, {y})",
            f"floor{s}({x})", f"ceil{s}({x})", f"trunc{s}({x})", f"rint{s}({x})", f"round{s}({x})",
            f"fma{s}({x}, {y}, {self.fconst(t)})", f"copysign{s}({x}, {y})", f"__builtin_fmax{s}({x}, {y})",
            f"nearbyint{s}({x})"])

    def fexpr(self, t, leaves, d=0):
        if d > 2 or self.p(0.3):
            return self.r.choice(leaves) if self.p(0.8) else self.fconst(t)
        a = self.fexpr(t, leaves, d + 1)
        b = self.fexpr(t, leaves, d + 1)
        c = self.r.random()
        if c < 0.55:
            return f"({a} {self.r.choice(['+', '-', '*', '*', '+'])} {b})"
        if c < 0.62:
            return f"({a} / ({b} + {self.fconst(t)}))" if self.p(0.3) else f"({a} / {self.r.choice(['2.0', '4.0', '3.0'])})"
        if c < 0.8:
            return self.fcall(t, a, b)
        if c < 0.92:
            op = self.r.choice(["<", ">", "<=", ">=", "==", "!="])
            return f"({a} {op} {b} ? {a} : {b})"
        return f"(-{a})"

    def iexpr(self, t, leaves, d=0):
        if d > 2 or self.p(0.3):
            return self.r.choice(leaves) if self.p(0.8) else str(self.r.randint(0, 9))
        a = self.iexpr(t, leaves, d + 1)
        b = self.iexpr(t, leaves, d + 1)
        c = self.r.random()
        if c < 0.5:
            return f"({t})({a} {self.r.choice(['+', '-', '*', '&', '|', '^'])} {b})"
        if c < 0.65:
            return f"({t})((uint64_t){a} >> {self.r.randint(0, 7)})"
        if c < 0.85:
            op = self.r.choice(["<", ">", "<=", ">=", "==", "!="])
            return f"({a} {op} {b} ? {a} : {b})"
        return f"({t})({a} + {self.r.randint(1, 5)})"

    def array(self, t):
        n = self.name("g")
        self.arrays.append((n, t))
        return n

    def isfp(self, t):
        return t in ("float", "double", "_Float16")

    def kernel_elementwise(self):
        t = self.r.choice(FTYPES + ITYPES[:3])
        fp = self.isfp(t)
        restrict = "restrict " if self.p(0.5) else ""
        nparam = self.p(0.5)
        fn = self.name("ew")
        ins = self.r.randint(1, 3)
        args = [f"{t} *{restrict}out"] + [f"const {t} *{restrict}in{i}" for i in range(ins)]
        if nparam:
            args.append("int n")
        bound = "n" if nparam else str(self.r.choice([N, N - 1, 16, 7, 100, 3]))
        stride = self.r.choice([1, 1, 1, 2, 3])
        rev = self.p(0.15)
        idx = f"({bound} - 1 - i)" if rev else "i"
        leaves = [f"in{k}[{idx}]" for k in range(ins)] + [f"in0[i * {stride} % {N}]" if stride > 1 else "in0[i]"]
        if self.p(0.3):
            leaves.append(f"({t})i" if fp else f"({t})i")
        e = self.fexpr(t, leaves) if fp else self.iexpr(t, leaves)
        lines = [f"void {fn}({', '.join(args)}) {{"]
        if self.p(0.2) and fp:
            lines.append(f"  #pragma clang loop vectorize_width({self.r.choice([2, 4, 8])}) interleave_count({self.r.choice([1, 2, 4])})")
        cond = self.p(0.25)
        body = f"out[{idx}] = {e};"
        if cond:
            body = f"if (in0[i] > ({t}){self.r.randint(0, 3)}) {body}"
        if self.p(0.15):
            body = f"out[i] {self.r.choice(['+=', '*=', '-='])} {e};"
        lines.append(f"  for (int i = 0; i < {bound}; i++) {body}")
        lines.append("}")
        outs = self.array(t)
        inn = [self.array(t) for _ in range(ins)]
        call = f"{fn}({outs}, {', '.join(inn)}{', ' + str(self.r.choice([N, N - 3, 17, 0, 1])) if nparam else ''})"
        if not nparam and bound.isdigit() and int(bound) > N:
            return None
        self.funcs.append((fn, call, None, outs))
        return "\n".join(lines)

    def kernel_reduction(self):
        t = self.r.choice(FTYPES + ITYPES)
        fp = self.isfp(t)
        fn = self.name("red")
        nparam = self.p(0.5)
        two = self.p(0.4)
        args = [f"const {t} *a"] + ([f"const {t} *b"] if two else []) + (["int n"] if nparam else [])
        bound = "n" if nparam else str(self.r.choice([N, 64, 31, 8, 200]))
        x = "a[i]" if not two else self.r.choice(["a[i] * b[i]", "(a[i] - b[i])", "a[i] + b[i]", "a[i]"])
        if fp:
            kind = self.r.choice(["sum", "sum", "prod", "min", "max", "fminf", "dot", "cond", "absmax", "sumsq"])
        else:
            kind = self.r.choice(["sum", "xor", "and", "or", "min", "max", "cond", "prod", "umaxcmp"])
        acc_t = t if self.p(0.7) else ("double" if fp else "int64_t")
        init = {"prod": "1", "and": "-1", "min": "1000", "fminf": "1000", "max": "-1000"}.get(kind, "0")
        if not fp and t.startswith("u") and init.startswith("-"):
            init = "0"
        upd = {
            "sum": f"acc += {x};", "dot": f"acc += {x};", "prod": f"acc *= ({x}) * ({acc_t})0.5 + ({acc_t})1;" if fp
            else f"acc *= ({x}) | 1;", "xor": f"acc ^= {x};", "and": f"acc &= {x};", "or": f"acc |= {x};",
            "min": f"acc = {x} < acc ? {x} : acc;", "max": f"acc = {x} > acc ? {x} : acc;",
            "fminf": f"acc = {'fmin' + ('f' if t == 'float' else '') if t != '_Float16' else ''}(acc, {x});"
            if t != "_Float16" else f"acc = acc < {x} ? acc : {x};",
            "cond": f"if (a[i] > ({t})2) acc += {x};", "absmax": f"acc = fmax(acc, fabs((double){x}));",
            "sumsq": f"acc += ({x}) * ({x});", "umaxcmp": f"if ({x} > acc) acc = {x};",
        }[kind]
        lines = [f"{acc_t} {fn}({', '.join(args)}) {{", f"  {acc_t} acc = {init};"]
        if self.p(0.2):
            lines.append(f"  #pragma clang loop vectorize(enable) interleave_count({self.r.choice([1, 2, 4])})")
        lines.append(f"  for (int i = 0; i < {bound}; i++) {upd}")
        lines.append("  return acc;")
        lines.append("}")
        aa = self.array(t)
        bb = self.array(t) if two else None
        call = f"{fn}({aa}{', ' + bb if two else ''}{', ' + str(self.r.choice([N, 100, 5, 0])) if nparam else ''})"
        self.funcs.append((fn, call, acc_t, None))
        return "\n".join(lines)

    def kernel_search(self):
        t = self.r.choice(FTYPES[:2] + ITYPES[:3])
        fn = self.name("find")
        lines = [f"int {fn}(const {t} *a, {t} key) {{",
                 f"  for (int i = 0; i < {N}; i++)",
                 f"    if (a[i] {self.r.choice(['==', '>', '<=', '!='])} key) return i;",
                 "  return -1;", "}"]
        aa = self.array(t)
        self.funcs.append((fn, f"{fn}({aa}, ({t}){self.r.randint(0, 9)})", "int", None))
        return "\n".join(lines)

    def kernel_struct(self):
        t = self.r.choice(["float", "double"])
        fn = self.name("st")
        k = self.r.choice([2, 3, 4])
        fields = "xyzw"[:k]
        sname = self.name("S")
        decl = f"struct {sname} {{ {' '.join(f'{t} {f};' for f in fields)} }};"
        g = self.name("gs")
        body = []
        for f in fields:
            other = self.r.choice(fields)
            body.append(f"    p[i].{f} = " + self.fexpr(t, [f"p[i].{f}", f"p[i].{other}", f"s"]) + ";")
        lines = [decl, f"struct {sname} {g}[{N // 2}];",
                 f"void {fn}(struct {sname} *p, {t} s, int n) {{", "  for (int i = 0; i < n; i++) {", *body, "  }",
                 "}"]
        self.funcs.append((fn, f"{fn}({g}, ({t})1.5, {N // 2})", None, None))
        self.structs.append((g, fields, N // 2))
        return "\n".join(lines)

    def kernel_slp(self):
        t = self.r.choice(["float", "double", "int32_t", "int16_t", "uint8_t"])
        fp = self.isfp(t)
        fn = self.name("slp")
        w = self.r.choice([2, 4, 8])
        lines = [f"void {fn}({t} *restrict o, const {t} *restrict a, const {t} *restrict b) {{"]
        op = self.r.choice(["+", "-", "*"])
        alt = self.p(0.3)
        for j in range(w):
            o = op if not alt or j % 2 == 0 else ("-" if op == "+" else "+")
            src = f"a[{j}] {o} b[{j if not self.p(0.15) else (w - 1 - j)}]"
            if fp and self.p(0.3):
                src = self.fcall(t, f"a[{j}]", f"b[{j}]")
            lines.append(f"  o[{j}] = {src};")
        lines.append("}")
        o, a, b = self.array(t), self.array(t), self.array(t)
        self.funcs.append((fn, f"{fn}({o}, {a}, {b})", None, None))
        return "\n".join(lines)

    def kernel_vecext(self):
        vt, et, n = self.r.choice([("v4f", "float", 4), ("v8f", "float", 8), ("v2d", "double", 2),
                                   ("v4d", "double", 4), ("v4i", "int32_t", 4), ("v8i", "int32_t", 8),
                                   ("v8s", "int16_t", 8), ("v16u8", "uint8_t", 16)])
        fn = self.name("ve")
        perm = ", ".join(str(self.r.randrange(2 * n)) for _ in range(n))
        perm1 = ", ".join(str(self.r.randrange(n)) for _ in range(n))
        ops = ["+", "-", "*"] + (["&", "^", "|"] if et.startswith(("int", "uint")) else [])
        stmts = [f"  {vt} c = a {self.r.choice(ops)} b;",
                 f"  {vt} d = __builtin_shufflevector(c, a, {perm});",
                 f"  {vt} e = __builtin_shufflevector(d, d, {perm1});",
                 f"  {vt} f = e {self.r.choice(ops)} ({vt}){{{', '.join(str(self.r.randint(0, 3)) for _ in range(n))}}};"]
        if self.p(0.5):
            stmts.append(f"  f = f * a - b;")
        red = self.r.choice(["f[0] + f[1]", f"f[{n - 1}] * f[0]", " + ".join(f"f[{i}]" for i in range(n))])
        lines = [f"{et} {fn}({vt} a, {vt} b) {{", *stmts, f"  return ({et})({red});", "}"]
        mk = lambda off: f"({vt}){{{', '.join(str(off + i) for i in range(n))}}}"
        self.funcs.append((fn, f"{fn}({mk(1)}, {mk(3)})", et, None))
        return "\n".join(lines)

    def kernel_conv(self):
        ft = self.r.choice(["float", "double", "_Float16"])
        it = self.r.choice(["int32_t", "int16_t", "uint8_t", "int64_t", "uint32_t"])
        fn = self.name("cv")
        to_int = self.p(0.5)
        if to_int:
            body = f"o[i] = ({it})(fmin(fmax((double)a[i], 0.0), 100.0));"
            o, a = self.array(it), self.array(ft)
            sig = f"{it} *restrict o, const {ft} *restrict a"
        else:
            body = f"o[i] = ({ft})a[i] * ({ft})0.5 + ({ft})(a[i] >> 1);"
            o, a = self.array(ft), self.array(it)
            sig = f"{ft} *restrict o, const {it} *restrict a"
        lines = [f"void {fn}({sig}) {{", f"  for (int i = 0; i < {N}; i++) {body}", "}"]
        self.funcs.append((fn, f"{fn}({o}, {a})", None, None))
        return "\n".join(lines)

    def kernel_widen(self):
        """Widening integer idioms: sum of absolute differences, dot products, averages, saturation."""
        nt, wt = self.r.choice([("uint8_t", "int32_t"), ("int8_t", "int32_t"), ("int16_t", "int32_t"),
                                ("uint16_t", "uint32_t"), ("int32_t", "int64_t"), ("uint8_t", "uint16_t")])
        fn = self.name("wd")
        kind = self.r.choice(["sad", "dot", "avg", "sat", "mulhi", "shrnarrow"])
        a, b = self.array(nt), self.array(nt)
        if kind in ("sad", "dot"):
            e = f"({wt})a[i] - ({wt})b[i]" if kind == "sad" else f"({wt})a[i] * ({wt})b[i]"
            upd = f"acc += {e} < 0 ? -({e}) : ({e});" if kind == "sad" else f"acc += {e};"
            lines = [f"{wt} {fn}(const {nt} *restrict a, const {nt} *restrict b) {{", f"  {wt} acc = 0;",
                     f"  for (int i = 0; i < {self.r.choice([N, 64, 16])}; i++) {upd}", "  return acc;", "}"]
            self.funcs.append((fn, f"{fn}({a}, {b})", wt, None))
        else:
            o = self.array(nt)
            e = {"avg": f"({nt})((({wt})a[i] + ({wt})b[i] + 1) >> 1)",
                 "sat": f"({nt})(({wt})a[i] + ({wt})b[i] > ({wt})100 ? ({wt})100 : ({wt})a[i] + ({wt})b[i])",
                 "mulhi": f"({nt})((({wt})a[i] * ({wt})b[i]) >> {self.r.choice([4, 8])})",
                 "shrnarrow": f"({nt})(({wt})a[i] >> {self.r.randint(1, 3)} | ({wt})b[i] << 1)"}[kind]
            lines = [f"void {fn}({nt} *restrict o, const {nt} *restrict a, const {nt} *restrict b) {{",
                     f"  for (int i = 0; i < {N}; i++) o[i] = {e};", "}"]
            self.funcs.append((fn, f"{fn}({o}, {a}, {b})", None, None))
        return "\n".join(lines)

    def kernel_complex(self):
        t = self.r.choice(["float", "double", "_Float16"])
        fn = self.name("cx")
        o, a, b = self.array(t), self.array(t), self.array(t)
        conj = self.p(0.3)
        s = "-" if conj else "+"
        lines = [f"void {fn}({t} *restrict o, const {t} *restrict a, const {t} *restrict b) {{",
                 f"  for (int i = 0; i < {N // 2}; i++) {{",
                 f"    {t} ar = a[2*i], ai = a[2*i+1], br = b[2*i], bi = b[2*i+1];",
                 f"    o[2*i] = ar * br {'+' if conj else '-'} ai * bi;",
                 f"    o[2*i+1] = ar * bi {s} ai * br;" if not self.p(0.3) else f"    o[2*i+1] += ar * bi {s} ai * br;",
                 "  }", "}"]
        self.funcs.append((fn, f"{fn}({o}, {a}, {b})", None, None))
        return "\n".join(lines)

    def kernel_predicated(self):
        t = self.r.choice(FTYPES[:2] + ITYPES[:3])
        fn = self.name("pr")
        o, a = self.array(t), self.array(t)
        fp = self.isfp(t)
        e = self.fexpr(t, ["a[i]", "o[i]"]) if fp else self.iexpr(t, ["a[i]", "o[i]"])
        cond = self.r.choice([f"a[i] > ({t})1", f"(i & {self.r.choice([1, 3])}) == 0", f"a[i] != o[i]"])
        els = f" else o[i] = ({t})0;" if self.p(0.4) else ""
        rev = self.p(0.25)
        loop = f"for (int i = {N - 1}; i >= 0; i--)" if rev else f"for (int i = 0; i < {N}; i++)"
        lines = [f"void {fn}({t} *restrict o, const {t} *restrict a) {{", f"  {loop}",
                 f"    if ({cond}) o[i] = {e};{els}", "}"]
        self.funcs.append((fn, f"{fn}({o}, {a})", None, None))
        return "\n".join(lines)

    def kernel_fpiv(self):
        t = self.r.choice(["float", "double"])
        fn = self.name("fi")
        o = self.array(t)
        lines = [f"void {fn}({t} *restrict o, {t} start, {t} step) {{", f"  {t} x = start;",
                 f"  for (int i = 0; i < {N}; i++) {{ o[i] = x {self.r.choice(['*', '+'])} o[i]; x += step; }}", "}"]
        self.funcs.append((fn, f"{fn}({o}, ({t})0.5, ({t})0.25)", None, None))
        return "\n".join(lines)

    def kernel_nest(self):
        t = self.r.choice(["float", "double", "int32_t"])
        fn = self.name("ns")
        m = 16
        o, a = self.array(t), self.array(t)
        swap = self.p(0.5)
        idx = "[j * 16 + i]" if swap else "[i * 16 + j]"
        lines = [f"void {fn}({t} *restrict o, const {t} *restrict a) {{",
                 f"  for (int i = 0; i < {m}; i++)", f"    for (int j = 0; j < {m}; j++)",
                 f"      o{idx} {self.r.choice(['=', '+='])} a[i * 16 + j] * ({t})2 + a[j * 16 + i];", "}"]
        self.funcs.append((fn, f"{fn}({o}, {a})", None, None))
        return "\n".join(lines)

    def kernel_recur(self):
        """First-order recurrences, find-last / any-of / arg-min reductions, gathers, division by constants."""
        t = self.r.choice(["float", "double", "int32_t", "int16_t", "uint8_t", "int64_t"])
        fp = self.isfp(t)
        fn = self.name("rc")
        a, o = self.array(t), self.array(t)
        kind = self.r.choice(["recur", "findlast", "anyof", "argmin", "gather", "divc", "recur2"])
        if kind in ("recur", "recur2"):
            body = [f"  {t} prev = ({t})1;", f"  {t} prev2 = ({t})2;" if kind == "recur2" else "",
                    f"  for (int i = 0; i < {N}; i++) {{",
                    f"    o[i] = a[i] {self.r.choice(['+', '-', '*'])} prev;" if kind == "recur" else
                    "    o[i] = a[i] + prev - prev2;",
                    "    prev2 = prev;" if kind == "recur2" else "", "    prev = a[i];", "  }", "  return prev;"]
            rt = t
        elif kind == "findlast":
            body = [f"  {t} r = ({t})-1;", f"  for (int i = 0; i < {N}; i++) if (a[i] > o[i]) r = a[i];", "  return r;"]
            rt = t
        elif kind == "anyof":
            body = ["  int r = 3;", f"  for (int i = 0; i < {N}; i++) if (a[i] {self.r.choice(['>', '==', '<'])} ({t})4) r = 7;",
                    "  return r;"]
            rt = "int"
        elif kind == "argmin":
            body = [f"  {t} m = a[0]; int idx = 0;",
                    f"  for (int i = 1; i < {N}; i++) if (a[i] {self.r.choice(['<', '<='])} m) {{ m = a[i]; idx = i; }}",
                    "  return idx;"]
            rt = "int"
        elif kind == "gather":
            ix = self.array("uint8_t")
            body = [f"  for (int i = 0; i < {N}; i++) o[i] = a[{ix}[i]] {self.r.choice(['+', '*'])} ({t})3;",
                    "  return o[1];"]
            rt = t
        else:
            d = self.r.choice([3, 7, 10, -5, 16]) if not fp else self.r.choice([3, 10, 0.5])
            if not fp and t.startswith("u") and d < 0:
                d = 5
            body = [f"  for (int i = 0; i < {N}; i++) o[i] = a[i] {self.r.choice(['/', '%']) if not fp else '/'} ({t}){d};",
                    "  return o[2];"]
            rt = t
        lines = [f"{rt} {fn}({t} *restrict o, const {t} *restrict a) {{"] + [b for b in body if b] + ["}"]
        self.funcs.append((fn, f"{fn}({o}, {a})", rt, None))
        return "\n".join(lines)

    def kernel_bf16(self):
        fn = self.name("bf")
        o, a = self.array("float"), self.array("float")
        lines = [f"void {fn}(float *restrict o, const float *restrict a) {{",
                 f"  for (int i = 0; i < {N}; i++) {{ __bf16 x = (__bf16)a[i]; __bf16 y = x * x + x; o[i] = (float)y; }}",
                 "}"]
        self.funcs.append((fn, f"{fn}({o}, {a})", None, None))
        return "\n".join(lines)

    def program(self):
        self.structs = []
        ks = []
        kinds = [self.kernel_elementwise] * 4 + [self.kernel_reduction] * 4 + [self.kernel_search, self.kernel_struct,
                                                                                   self.kernel_slp, self.kernel_slp,
                                                                                   self.kernel_vecext, self.kernel_conv,
                                                                                   self.kernel_widen, self.kernel_widen,
                                                                                   self.kernel_complex, self.kernel_predicated,
                                                                                   self.kernel_predicated, self.kernel_fpiv,
                                                                                   self.kernel_nest, self.kernel_recur,
                                                                                   self.kernel_recur, self.kernel_bf16]
        for _ in range(self.r.randint(3, 7)):
            k = self.r.choice(kinds)()
            if k:
                ks.append(k)
        out = [PRELUDE]
        for n, t in self.arrays:
            out.append(f"{t} {n}[{N}];")
        out += ks
        main = ["int main(void) {", "  double sum = 0;"]
        for n, t in self.arrays:
            init = f"(i * {self.r.randint(1, 7)} + {self.r.randint(0, 5)}) % {self.r.choice([7, 11, 13, 64])}"
            if self.isfp(t):
                init = f"({init}) * 0.25 - 1.0"
            main.append(f"  for (int i = 0; i < {N}; i++) {n}[i] = ({t})({init});")
        for g, fields, cnt in self.structs:
            for f in fields:
                main.append(f"  for (int i = 0; i < {cnt}; i++) {g}[i].{f} = (i % 5) * 0.5;")
        for fn, call, rt, _ in self.funcs:
            main.append(f"  sum += (double)({call});" if rt else f"  {call};")
        for n, t in self.arrays:
            main.append(f"  for (int i = 0; i < {N}; i++) sum += (double){n}[i];")
        for g, fields, cnt in self.structs:
            for f in fields:
                main.append(f"  for (int i = 0; i < {cnt}; i++) sum += {g}[i].{f};")
        main += ['  printf("%.6g\\n", sum);', "  return 0;", "}"]
        return "\n".join(out + main) + "\n"


if __name__ == "__main__":
    sys.stdout.write(Gen(int(sys.argv[1])).program())
