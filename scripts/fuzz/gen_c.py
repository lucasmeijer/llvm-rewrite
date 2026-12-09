#!/usr/bin/env python3
"""A small csmith-like random C program generator, UB-free by construction.

    gen_c.py SEED [--rich] [--kernels] [--lto OUTDIR]   one program on stdout (or two translation units in OUTDIR)

--rich adds bit-manipulation builtins (popcount, clz/ctz, bswap), rotate idioms, min/max/abs and saturating
idioms on leaves, floating point converted back through a clamp, and struct copies (a seed gives another program
with and without it). --kernels (implies --rich) adds array kernels over the global arrays, the loops the
vectorizers, LoopIdiom and IndVars look for: sum/xor/min/max reductions, element-wise updates from another array,
conditional updates, fills and copies (memset/memcpy idioms), reverse, strided and early-exit search loops, and
loops with a runtime trip count.

What it generates: global scalars, arrays and structs; functions over the fixed-width integer types with locals,
pointers to locals and globals, if/else, switch, bounded `for`/`while` loops with break/continue, calls to earlier
functions (an acyclic call graph, so no recursion), and a `main` that calls every function and prints a checksum
of all results and globals. Why it is UB-free:
- unsigned arithmetic is done in at least `unsigned int` (narrow operands are cast up first, so `uint16 * uint16`
  can't overflow a promoted `int`); signed arithmetic goes through csmith-style `safe_*` helpers that check for
  overflow (or division by zero / INT_MIN / -1) and return the left operand instead;
- shift amounts are masked to the width; signed left shifts are done on the unsigned type;
- array indices are `(unsigned expr) % N`; pointers point only at live locals or globals;
- loops have constant or masked bounds, and a call inside a loop only goes to a function without loops or calls,
  so the run time is bounded;
- every variable is initialized at its declaration.
The output depends only on SEED (Python's random.Random), so a seed reproduces an input.
"""
import random
import sys
from pathlib import Path

TYPES = ["uint8_t", "uint16_t", "uint32_t", "uint64_t", "int8_t", "int16_t", "int32_t", "int64_t"]
BITS = {t: int("".join(c for c in t if c.isdigit())) for t in TYPES}


def signed(t):
    return not t.startswith("u")


def utype(t):
    return t if not signed(t) else "u" + t


def wide_u(t):
    """the unsigned type arithmetic on t is done in (at least unsigned int)"""
    return "uint64_t" if BITS[t] == 64 else "uint32_t"


PRELUDE = r"""#include <stdint.h>
#include <stdio.h>
#include <string.h>

struct S0 { uint32_t a; int16_t b; uint8_t c[4]; int64_t d; uint16_t e; };
struct S1 { int32_t x; struct S0 s; uint64_t y[3]; };

#define SAFE_SIGNED(T, N, MIN, MAX) \
static inline T safe_add_##N(T a, T b) { T r; return __builtin_add_overflow(a, b, &r) ? a : r; } \
static inline T safe_sub_##N(T a, T b) { return ((b > 0 && a < MIN + b) || (b < 0 && a > MAX + b)) ? a : (T)(a - b); } \
static inline T safe_mul_##N(T a, T b) { T r; return __builtin_mul_overflow(a, b, &r) ? a : r; } \
static inline T safe_div_##N(T a, T b) { return (b == 0 || (a == MIN && b == -1)) ? a : (T)(a / b); } \
static inline T safe_mod_##N(T a, T b) { return (b == 0 || (a == MIN && b == -1)) ? a : (T)(a % b); } \
static inline T safe_neg_##N(T a) { return a == MIN ? a : (T)-a; }
SAFE_SIGNED(int8_t, i8, INT8_MIN, INT8_MAX)
SAFE_SIGNED(int16_t, i16, INT16_MIN, INT16_MAX)
SAFE_SIGNED(int32_t, i32, INT32_MIN, INT32_MAX)
SAFE_SIGNED(int64_t, i64, INT64_MIN, INT64_MAX)

static inline uint32_t safe_udiv_32(uint32_t a, uint32_t b) { return b == 0 ? a : a / b; }
static inline uint32_t safe_umod_32(uint32_t a, uint32_t b) { return b == 0 ? a : a % b; }
static inline uint64_t safe_udiv_64(uint64_t a, uint64_t b) { return b == 0 ? a : a / b; }
static inline uint64_t safe_umod_64(uint64_t a, uint64_t b) { return b == 0 ? a : a % b; }

static uint64_t crc;
static void mix(uint64_t v) { crc = crc * 1099511628211ull + (v ^ (crc >> 29)); }
"""

F2I = "static inline int64_t f2i(double d) { return (d != d || d > 1e15 || d < -1e15) ? 0 : (int64_t)d; }\n"

SUFFIX = {"int8_t": "i8", "int16_t": "i16", "int32_t": "i32", "int64_t": "i64"}


class Gen:
    def __init__(self, seed, lto=False, rich=False, kernels=False):
        self.r = random.Random(seed)
        self.lto = lto
        self.rich = rich or kernels
        self.kernels = kernels
        self.globals = []   # (name, type) scalars
        self.arrays = []    # (name, elemtype, n) 1-D, or (name, elemtype, (n, m)) 2-D
        self.funcs = []     # dicts: name, ret, params, cheap, static, unit
        self.tmp = 0

    # ---------- helpers
    def ch(self, xs):
        return self.r.choice(xs)

    def p(self, x):
        return self.r.random() < x

    def const(self, t):
        b = BITS[t]
        r = self.r.random()
        if r < 0.3:
            v = self.ch([0, 1, 2, 3, 7, 8, 15, 16, 31, 32, 63, 64, 100, 127, 128, 255, 256, 1000])
        elif r < 0.45:
            v = self.ch([(1 << (b - 1)) - 1, (1 << b) - 1, 1 << (b - 1), (1 << b) - 2])
        else:
            v = self.r.getrandbits(self.ch([4, 8, b, b]))
        v &= (1 << b) - 1
        if signed(t):
            if v >= 1 << (b - 1):
                v -= 1 << b
            if v == -(1 << (b - 1)):
                return f"({t})({v + 1} - 1)"
            s = str(v)
        else:
            s = str(v) + ("u" if b <= 32 else "ull")
        if b == 64 and signed(t):
            s += "ll"
        return f"({t}){s}" if b < 32 else s

    def fresh(self, p="l"):
        self.tmp += 1
        return f"{p}{self.tmp}"

    # ---------- expressions: return a C expression of type t (cast where needed)
    def expr(self, sc, t, d):
        r = self.r.random()
        if d <= 0 or r < 0.18:
            return self.leaf(sc, t)
        if r < 0.55:
            return self.binop(sc, t, d)
        if r < 0.63:
            return self.unop(sc, t, d)
        if r < 0.72:
            c = self.cond(sc, d - 1)
            return f"({c} ? {self.expr(sc, t, d - 1)} : {self.expr(sc, t, d - 1)})"
        if r < 0.80:
            st = self.ch(TYPES)
            return f"(({t}){self.expr(sc, st, d - 1)})"
        if r < 0.88:
            return f"(({t}){self.cond(sc, d - 1)})"
        if r < 0.95 and sc["calls_ok"]:
            c = self.call(sc, d)
            if c:
                return f"(({t}){c})"
        if self.rich and r >= 0.95:
            return self.special(sc, t, d)
        return self.leaf(sc, t)

    def special(self, sc, t, d):
        """--rich: bit-manipulation builtins, rotates, min/max/abs, saturation, floating point"""
        k = self.r.randrange(9)
        e = self.expr(sc, t, d - 1)
        u = "uint64_t" if BITS[t] == 64 else "uint32_t"
        b = 64 if BITS[t] == 64 else 32
        if k == 0:
            return f"(({t})__builtin_popcountll((uint64_t){e}))"
        if k == 1:
            f = self.ch(["__builtin_clzll((uint64_t){e} | 1ull)", "__builtin_ctzll((uint64_t){e} | 0x8000000000000000ull)",
                         "__builtin_clz((uint32_t){e} | 1u)", "__builtin_ctz((uint32_t){e} | 0x80000000u)"])
            return f"(({t}){f.format(e=e)})"
        if k == 2:
            f = self.ch(["__builtin_bswap16((uint16_t){e})", "__builtin_bswap32((uint32_t){e})", "__builtin_bswap64((uint64_t){e})"])
            return f"(({t}){f.format(e=e)})"
        if k == 3:   # rotate (UB-free idiom)
            n = f"((uint32_t){self.leaf(sc, 'uint32_t')} & {b - 1}u)"
            return (f"(({t})((({u}){e} << {n}) | (({u}){e} >> ((({b}u - {n})) & {b - 1}u))))"
                    if self.p(0.5) else f"(({t})((({u}){e} >> {n}) | (({u}){e} << ((({b}u - {n})) & {b - 1}u))))")
        if k == 4:   # min / max on leaves (no duplicated side effects)
            a, c = self.leaf(sc, t), self.leaf(sc, t)
            return f"(({a}) {self.ch(['<', '>', '<=', '>='])} ({c}) ? ({a}) : ({c}))"
        if k == 5 and signed(t):
            a = self.leaf(sc, t)
            return f"(({a}) < 0 ? safe_neg_{SUFFIX[t]}({a}) : ({a}))"
        if k == 5 or k == 6:   # unsigned saturating add / sub
            a, c = self.leaf(sc, utype(t)), self.leaf(sc, utype(t))
            ut = utype(t)
            if self.p(0.5):
                return f"(({t})(({ut})({a} + {c}) < ({a}) ? ({ut})~({ut})0 : ({ut})({a} + {c})))"
            return f"(({t})(({a}) > ({c}) ? ({ut})(({a}) - ({c})) : ({ut})0))"
        # floating point, converted back through a clamp
        ft = self.ch(["double", "float"])
        c1 = self.ch(["0.5", "1.5", "-2.25", "3.0", "1e-3", "100.0"])
        op = self.ch(["*", "+", "-", "/"])
        if op == "/":
            c1 = self.ch(["2.0", "0.25", "-8.0"])
        return f"(({t})f2i(({ft})({ft})({e}) {op} ({ft}){c1}))"

    def leaf(self, sc, t):
        r = self.r.random()
        if r < 0.2:
            return self.const(t)
        cands = [v for v in sc["vars"]]
        if r < 0.75 and cands:
            name, vt = self.ch(cands)
            return name if vt == t else f"(({t}){name})"
        return f"(({t}){self.lvalue_read(sc)})"

    def lvalue_read(self, sc):
        k = self.r.random()
        if k < 0.3 and self.globals:
            return self.ch(self.globals)[0]
        if k < 0.6 and self.arrays:
            return self.array_ref(sc)
        if k < 0.75:
            return self.struct_ref(sc)
        if k < 0.9 and sc["ptrs"]:
            return "(*" + self.ch(sc["ptrs"])[0] + ")"
        if sc["vars"]:
            return self.ch(sc["vars"])[0]
        return "g_s0.a"

    def index(self, sc, n):
        if self.p(0.3) and sc["ivars"]:
            i = self.ch(sc["ivars"])
            return f"({i} % {n}u)" if self.p(0.5) else f"(({i} + {self.r.randint(0, 3)}u) % {n}u)"
        if self.p(0.3):
            return str(self.r.randrange(n))
        return f"((uint32_t){self.expr(sc, 'uint32_t', 1)} % {n}u)"

    def array_ref(self, sc):
        name, et, n = self.ch(self.arrays)
        if isinstance(n, tuple):
            return f"{name}[{self.index(sc, n[0])}][{self.index(sc, n[1])}]"
        return f"{name}[{self.index(sc, n)}]"

    def struct_ref(self, sc):
        base = self.ch(["g_s0", "g_s1.s", f"g_sa[{self.index(sc, 4)}]"] + (["(*" + sc["sp"] + ")"] if sc.get("sp") else []))
        f = self.ch(["a", "b", "c[%s]" % self.index(sc, 4), "d", "e"])
        if self.p(0.15):
            return self.ch(["g_s1.x", f"g_s1.y[{self.index(sc, 3)}]"])
        return f"{base}.{f}" if not base.startswith("(*") else f"{base}.{f}"

    def binop(self, sc, t, d):
        a = self.expr(sc, t, d - 1)
        b = self.expr(sc, t, d - 1)
        if not signed(t):
            w = wide_u(t)
            op = self.ch(["+", "-", "*", "&", "|", "^", "<<", ">>", "/", "%", "+", "-", "&", "^"])
            if op in ("<<", ">>"):
                m = BITS[w] - 1 if self.p(0.3) else BITS[t] - 1
                return f"(({t})(({w}){a} {op} (({w}){b} & {m}u)))"
            if op in ("/", "%"):
                return f"(({t})safe_u{'div' if op == '/' else 'mod'}_{BITS[w]}({a}, {b}))"
            return f"(({t})(({w}){a} {op} ({w}){b}))"
        s = SUFFIX[t]
        op = self.ch(["add", "sub", "mul", "div", "mod", "and", "or", "xor", "shl", "shr", "add", "sub"])
        if op in ("and", "or", "xor"):
            return f"(({t})({a} {dict(and_='&', or_='|', xor_='^')[op + '_']} {b}))"
        if op == "shl":
            u = wide_u(t)
            return f"(({t})(({u})({utype(t)}){a} << (({u}){b} & {BITS[t] - 1}u)))"
        if op == "shr":
            return f"(({t})({a} >> ((uint32_t){b} & {BITS[t] - 1}u)))"
        return f"safe_{op}_{s}({a}, {b})"

    def unop(self, sc, t, d):
        a = self.expr(sc, t, d - 1)
        if signed(t):
            return self.ch([f"safe_neg_{SUFFIX[t]}({a})", f"(({t})~{a})", f"(({t})!{a})"])
        w = wide_u(t)
        return self.ch([f"(({t})~({w}){a})", f"(({t})(0u - ({w}){a}))", f"(({t})!{a})"])

    def cond(self, sc, d):
        t = self.ch(TYPES)
        a = self.expr(sc, t, max(d, 0))
        b = self.expr(sc, t, max(d - 1, 0)) if self.p(0.6) else self.const(t)
        c = f"({a} {self.ch(['<', '>', '<=', '>=', '==', '!='])} {b})"
        if d > 0 and self.p(0.25):
            c = f"({c} {self.ch(['&&', '||'])} {self.cond(sc, d - 1)})"
        return c

    def call(self, sc, d):
        cands = [f for f in self.funcs if (f["cheap"] or not sc["in_loop"]) and f["unit"] <= sc["unit"]]
        if not cands:
            return None
        if sc["ncalls"] >= 3:
            return None
        sc["ncalls"] += 1
        f = self.ch(cands)
        args = []
        for pt in f["params"]:
            if pt == "ptr":
                args.append(self.ch(["&g_s0", "&g_s1.s", f"&g_sa[{self.r.randrange(4)}]"]))
            else:
                args.append(self.expr(sc, pt, min(d - 1, 1)))
        return f"{f['name']}({', '.join(args)})"

    # ---------- statements
    def lhs(self, sc):
        k = self.r.random()
        assignable = [v for v in sc["vars"] if v[0] not in sc["ivars"]]
        if k < 0.35 and assignable:
            return self.ch(assignable)
        if k < 0.5 and self.globals:
            return self.ch(self.globals)
        if k < 0.7 and self.arrays:
            name, et, n = self.ch(self.arrays)
            if isinstance(n, tuple):
                return f"{name}[{self.index(sc, n[0])}][{self.index(sc, n[1])}]", et
            return f"{name}[{self.index(sc, n)}]", et
        if k < 0.85 and sc["ptrs"]:
            p, pt = self.ch(sc["ptrs"])
            return f"(*{p})", pt
        f = self.ch([("a", "uint32_t"), ("b", "int16_t"), ("d", "int64_t"), ("e", "uint16_t")])
        return f"g_s0.{f[0]}", f[1]

    def block(self, sc, depth, n, ind):
        out = []
        for _ in range(n):
            out += self.stmt(sc, depth, ind)
        return out

    def stmt(self, sc, depth, ind):
        I = "    " * ind
        r = self.r.random()
        if r < 0.38 or depth <= 0:
            lv, t = self.lhs(sc)
            e = self.expr(sc, t, self.r.randint(1, 3))
            if not signed(t) and self.p(0.3):
                return [f"{I}{lv} {self.ch(['+=', '^=', '|=', '&=', '-='])} {e};"]
            return [f"{I}{lv} = {e};"]
        if r < 0.48:
            t = self.ch(TYPES)
            v = self.fresh()
            line = f"{I}{t} {v} = {self.expr(sc, t, 2)};"
            sc["vars"].append((v, t))
            sc["addr_ok"].append((v, t))
            return [line]
        if r < 0.53 and sc["addr_ok"]:
            v, t = self.ch(sc["addr_ok"])
            p = self.fresh("q")
            sc["ptrs"].append((p, t))
            return [f"{I}{t} *{p} = &{v};"]
        if r < 0.65:
            c = self.cond(sc, 2)
            out = [f"{I}if ({c}) {{"]
            out += self.subblock(sc, depth - 1, self.r.randint(1, 3), ind + 1)
            if self.p(0.5):
                out += [f"{I}}} else {{"] + self.subblock(sc, depth - 1, self.r.randint(1, 3), ind + 1)
            return out + [f"{I}}}"]
        if r < 0.78 and sc["loops"] < 3:
            return self.loop(sc, depth, ind)
        if r < 0.84:
            t = self.ch(["uint32_t", "int32_t", "uint8_t", "uint64_t"])
            out = [f"{I}switch ({self.expr(sc, t, 2)} % {self.r.randint(3, 9)}) {{"]
            for k in sorted(self.r.sample(range(9), self.r.randint(1, 4))):
                out.append(f"{I}case {k}:")
                out += self.subblock(sc, depth - 1, self.r.randint(1, 2), ind + 1)
                if self.p(0.7):
                    out.append(f"{I}    break;")
            if self.p(0.5):
                out.append(f"{I}default:")
                out += self.subblock(sc, depth - 1, 1, ind + 1)
            return out + [f"{I}}}"]
        if r < 0.88 and sc["in_loop"]:
            return [f"{I}if ({self.cond(sc, 1)}) {self.ch(['break', 'continue'])};"]
        if r < 0.91 and sc["ret"]:
            return [f"{I}if ({self.cond(sc, 1)}) return {self.expr(sc, sc['ret'], 2)};"]
        if self.kernels and r >= 0.88 and self.p(0.5):
            k = self.kernel(sc, ind)
            if k:
                return k
        if self.rich and r < 0.93 and self.p(0.4):
            v = self.fresh("s")
            src = self.ch(["g_s0", "g_s1.s", f"g_sa[{self.index(sc, 4)}]"])
            dst = self.ch(["g_s0", "g_s1.s", f"g_sa[{self.index(sc, 4)}]"])
            f = self.ch([("a", "uint32_t"), ("b", "int16_t"), ("d", "int64_t"), ("e", "uint16_t")])
            return [f"{I}{{ struct S0 {v} = {src};", f"{I}  {v}.{f[0]} = ({f[1]}){self.expr(sc, f[1], 2)};",
                    f"{I}  {dst} = {v}; }}"]
        if r < 0.95:
            # a local array, filled and read through computed indices
            t = self.ch(["uint32_t", "int16_t", "uint8_t", "int64_t"])
            n = self.ch([4, 8, 16])
            a = self.fresh("a")
            init = ", ".join(self.const(t) for _ in range(min(n, self.r.randint(1, n))))
            out = [f"{I}{t} {a}[{n}] = {{{init}}};"]
            i = self.fresh("i")
            out.append(f"{I}for (uint32_t {i} = 0; {i} < {n}u; {i}++) {a}[{i}] = ({t})(({wide_u(t)}){a}[{i}] + ({wide_u(t)}){self.leaf(sc, t)});")
            lv, lt = self.lhs(sc)
            out.append(f"{I}{lv} = ({lt}){a}[{self.index(sc, n)}];")
            return out
        lv, t = self.lhs(sc)
        if sc["calls_ok"]:
            c = self.call(sc, 2)
            if c:
                return [f"{I}{lv} = ({t}){c};"]
        return [f"{I}{lv} = {self.expr(sc, t, 2)};"]

    def kernel(self, sc, ind):
        """--kernels: one loop over a global 1-D array (see the module docstring)"""
        arrs = [a for a in self.arrays if not isinstance(a[2], tuple)]
        if not arrs:
            return None
        I = "    " * ind
        name, et, n = self.ch(arrs)
        wu = wide_u(et)
        i = self.fresh("i")
        k = self.r.random()
        if self.p(0.25):
            bound = f"((uint32_t){self.leaf(sc, 'uint32_t')} % {n + 1}u)"   # runtime trip count <= n
        else:
            bound = f"{n}u"
        head = f"{I}for (uint32_t {i} = 0; {i} < {bound}; {i}++)"
        red_lv, red_lt = self.lhs(sc)   # the reduction's destination and start value, outside the loop
        red_init = self.leaf(sc, et)
        sc["ivars"].append(i)
        try:
            if k < 0.25:   # reduction
                acc = self.fresh("r")
                op = self.r.random()
                lv, lt = red_lv, red_lt
                if op < 0.5:
                    o = self.ch(["+", "^", "|", "&", "*"])
                    body = f"{acc} = {acc} {o} ({wu}){name}[{i}];"
                    init = f"{wu} {acc} = ({wu}){red_init};"
                else:
                    c = self.ch(["<", ">", "<=", ">="])
                    body = f"{acc} = ({name}[{i}] {c} {acc}) ? {name}[{i}] : {acc};"
                    init = f"{et} {acc} = {red_init};"
                return [f"{I}{{ {init}", f"{head} {body}", f"{I}  {lv} = ({lt}){acc}; }}"]
            if k < 0.45:   # element-wise update from another (or the same) array
                name2, et2, n2 = self.ch(arrs)
                o = self.ch(["+", "-", "^", "|", "&", "*", "<<"])
                rhs = f"({wu}){name2}[{i} % {n2}u]"
                if o == "<<":
                    rhs = f"(({wu}){name2}[{i} % {n2}u] & {BITS[et] - 1}u)"
                lhs = f"({wu}){name}[{i}]" if self.p(0.6) else f"({wu}){self.leaf(sc, et)}"
                return [f"{head} {name}[{i}] = ({et})({lhs} {o} {rhs});"]
            if k < 0.6:   # conditional update
                c = self.ch(["<", ">", "==", "!="])
                v = self.const(et)
                return [f"{head} {{", f"{I}    if ({name}[{i}] {c} {v}) {name}[{i}] = ({et})(({wu}){name}[{i}] + ({wu}){self.leaf(sc, et)});",
                        f"{I}    else {name}[{i}] = ({et})(({wu}){name}[{i}] ^ {self.r.randint(1, 255)}u);", f"{I}}}"]
            if k < 0.72:   # fill / copy (memset, memcpy idioms)
                if self.p(0.5):
                    return [f"{head} {name}[{i}] = {self.ch([self.const(et), '0', self.leaf(sc, et)])};"]
                same = [a for a in arrs if a[1] == et and a[0] != name]
                if same:
                    name2, _, n2 = self.ch(same)
                    m = min(n, n2)
                    return [f"{I}for (uint32_t {i} = 0; {i} < {m}u; {i}++) {name}[{i}] = {name2}[{i}];"]
                return [f"{I}for (uint32_t {i} = 0; {i} < {n}u; {i}++) {name}[{i}] = ({et}){i};"]
            if k < 0.82:   # reverse loop with a neighbour read
                return [f"{I}for (uint32_t {i} = {n}u; {i}-- > 0;) {name}[{i}] = ({et})(({wu}){name}[{i}] + ({wu}){name}[({i} + 1u) % {n}u]);"]
            if k < 0.9:   # strided
                st = self.ch([2, 3, 4])
                return [f"{I}for (uint32_t {i} = {self.r.randint(0, st - 1)}; {i} < {n}u; {i} += {st}u) {name}[{i}] = ({et})(({wu}){name}[{i}] * {self.r.randint(2, 9)}u);"]
            # early-exit search
            lv, lt = self.lhs(sc)
            c = self.ch(["==", ">", "<"])
            return [f"{head} {{", f"{I}    if ({name}[{i}] {c} {self.leaf(sc, et)}) {{ {lv} = ({lt}){i}; break; }}", f"{I}}}"]
        finally:
            sc["ivars"].pop()

    def subblock(self, sc, depth, n, ind):
        saved = (len(sc["vars"]), len(sc["ptrs"]), len(sc["addr_ok"]))
        out = self.block(sc, depth, n, ind)
        del sc["vars"][saved[0]:]
        del sc["ptrs"][saved[1]:]
        del sc["addr_ok"][saved[2]:]
        return out

    def loop(self, sc, depth, ind):
        I = "    " * ind
        i = self.fresh("i")
        k = self.r.random()
        sc["loops"] += 1
        old = sc["in_loop"]
        sc["in_loop"] = True
        sc["ivars"].append(i)
        sc["vars"].append((i, "uint32_t"))
        if k < 0.5:
            n = self.r.randint(1, 24)
            step = self.ch([1, 1, 1, 2, 3])
            head = f"{I}for (uint32_t {i} = {self.r.randint(0, 2)}; {i} < {n}u; {i} += {step}) {{"
        elif k < 0.8:
            head = f"{I}for (uint32_t {i} = 0; {i} < ((uint32_t){self.expr(sc, 'uint32_t', 1)} & {self.ch([7, 15, 31])}u); {i}++) {{"
        else:
            n = self.r.randint(1, 20)
            out = [f"{I}uint32_t {i} = {n}u;", f"{I}while ({i}-- > 0) {{"]
            out += self.subblock(sc, depth - 1, self.r.randint(1, 4), ind + 1)
            sc["ivars"].pop()
            sc["vars"].remove((i, "uint32_t"))
            sc["in_loop"] = old
            return out + [f"{I}}}"]
        body = self.subblock(sc, depth - 1, self.r.randint(1, 4), ind + 1)
        sc["ivars"].pop()
        sc["vars"].remove((i, "uint32_t"))
        sc["in_loop"] = old
        return [head] + body + [f"{I}}}"]

    # ---------- top level
    def gen_globals(self):
        for k in range(self.r.randint(2, 6)):
            self.globals.append((f"g_{k}", self.ch(TYPES)))
        for k in range(self.r.randint(1, 3)):
            et = self.ch(TYPES)
            n = (self.r.randint(2, 6), self.r.randint(2, 6)) if self.p(0.25) else self.ch([3, 4, 8, 10, 16, 32])
            self.arrays.append((f"g_arr{k}", et, n))

    def global_defs(self, extern=False):
        out = []
        for name, t in self.globals:
            out.append(f"extern {t} {name};" if extern else f"{t} {name} = {self.const(t)};")
        for name, et, n in self.arrays:
            dims = f"[{n[0]}][{n[1]}]" if isinstance(n, tuple) else f"[{n}]"
            if extern:
                out.append(f"extern {et} {name}{dims};")
            elif isinstance(n, tuple):
                rows = ", ".join("{" + ", ".join(self.const(et) for _ in range(n[1])) + "}" for _ in range(n[0]))
                out.append(f"{et} {name}{dims} = {{{rows}}};")
            else:
                out.append(f"{et} {name}{dims} = {{{', '.join(self.const(et) for _ in range(self.r.randint(1, n)))}}};")
        if extern:
            out += ["extern struct S0 g_s0;", "extern struct S1 g_s1;", "extern struct S0 g_sa[4];"]
        else:
            out += ["struct S0 g_s0 = {1u, -2, {3, 4, 5, 6}, 7ll, 8};",
                    "struct S1 g_s1 = {9, {10u, 11, {12, 13, 14, 15}, -16ll, 17}, {18ull, 19ull, 20ull}};",
                    "struct S0 g_sa[4] = {{21u, 22, {1, 2, 3, 4}, 23ll, 24}, {25u, -26, {5}, 27ll, 28}};"]
        return out

    def gen_func(self, k, unit):
        ret = self.ch(TYPES)
        params = [self.ch(TYPES) for _ in range(self.r.randint(0, 4))]
        if self.p(0.3):
            params.append("ptr")
        cheap = self.p(0.35)
        name = f"func_{k}"
        static = self.p(0.6) and not (self.lto and unit == 0)
        sc = {"vars": [], "ptrs": [], "addr_ok": [], "ivars": [], "loops": 3 if cheap else 0,
              "in_loop": False, "calls_ok": not cheap, "ret": ret, "unit": unit, "sp": None, "ncalls": 0}
        ps = []
        for j, pt in enumerate(params):
            if pt == "ptr":
                ps.append(f"struct S0 *sp{j}")
                sc["sp"] = f"sp{j}"
            else:
                ps.append(f"{pt} p{j}")
                sc["vars"].append((f"p{j}", pt))
                sc["addr_ok"].append((f"p{j}", pt))
        body = self.block(sc, 3 if not cheap else 2, self.r.randint(3, 9) if not cheap else self.r.randint(1, 4), 1)
        body.append(f"    return {self.expr(sc, ret, 3)};")
        sig = f"{'static ' if static else ''}{ret} {name}({', '.join(ps) or 'void'})"
        self.funcs.append({"name": name, "ret": ret, "params": params, "cheap": cheap, "static": static, "unit": unit,
                           "proto": sig.replace("static ", "") + ";"})
        return [sig + " {"] + body + ["}", ""]

    def gen_main(self):
        out = ["int main(void) {"]
        sc = {"vars": [], "ptrs": [], "addr_ok": [], "ivars": [], "loops": 0, "in_loop": False, "calls_ok": True,
              "ret": None, "unit": 9, "sp": None, "ncalls": 0}
        for f in self.funcs:
            for _ in range(self.r.randint(1, 2)):
                args = []
                for pt in f["params"]:
                    args.append(self.ch(["&g_s0", "&g_sa[1]"]) if pt == "ptr" else self.const(pt))
                out.append(f"    mix((uint64_t){f['name']}({', '.join(args)}));")
        for name, t in self.globals:
            out.append(f"    mix((uint64_t){name});")
        for name, et, n in self.arrays:
            tot = n[0] * n[1] if isinstance(n, tuple) else n
            flat = f"(&{name}[0][0])" if isinstance(n, tuple) else name
            out.append(f"    for (int i = 0; i < {tot}; i++) mix((uint64_t){flat}[i]);")
        out += ["    mix(g_s0.a); mix((uint64_t)g_s0.b); mix((uint64_t)g_s0.d); mix(g_s0.e); mix(g_s0.c[2]);",
                "    for (int i = 0; i < 4; i++) mix((uint64_t)g_sa[i].a + (uint64_t)g_sa[i].d + g_sa[i].c[i]);",
                "    mix((uint64_t)g_s1.x); mix(g_s1.s.a); mix(g_s1.y[0] + g_s1.y[2]);",
                '    printf("checksum = %016llx\\n", (unsigned long long)crc);', "    return 0;", "}"]
        return out

    def program(self):
        self.gen_globals()
        nf = self.r.randint(2, 7)
        if not self.lto:
            fs = []
            for k in range(nf):
                fs += self.gen_func(k, 0)
            return "\n".join([PRELUDE + (F2I if self.rich else "")] + self.global_defs() + [""] + fs + self.gen_main()) + "\n"
        # two translation units: b.c defines the globals and func_0..func_m-1 (all external), a.c the rest and main
        m = max(1, nf // 2)
        fb = []
        for k in range(m):
            fb += self.gen_func(k, 0)
        fa = []
        for k in range(m, nf):
            fa += self.gen_func(k, 1)
        protos = [f["proto"] for f in self.funcs if f["unit"] == 0]
        b = "\n".join([PRELUDE + (F2I if self.rich else "")] + self.global_defs() + [""] + fb) + "\n"
        a = "\n".join([PRELUDE + (F2I if self.rich else "")] + self.global_defs(extern=True) + protos + [""] + fa + self.gen_main()) + "\n"
        return a, b


def main():
    seed = int(sys.argv[1])
    rich = "--rich" in sys.argv
    kernels = "--kernels" in sys.argv
    args = [x for x in sys.argv if x not in ("--rich", "--kernels")]
    if len(args) > 3 and args[2] == "--lto":
        a, b = Gen(seed, lto=True, rich=rich, kernels=kernels).program()
        d = Path(args[3])
        d.mkdir(parents=True, exist_ok=True)
        (d / "a.c").write_text(a)
        (d / "b.c").write_text(b)
    else:
        sys.stdout.write(Gen(seed, rich=rich, kernels=kernels).program())


if __name__ == "__main__":
    main()
