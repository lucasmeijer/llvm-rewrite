#!/usr/bin/env python3
"""Differential fuzzer for the backend's SSE2 vector lowering (jai_l4): random straight-line vector IR
(add/sub/mul/logic, splat shifts, shuffles, insert/extract, compares + selects, fneg over v4i32 v2i64 v8i16 v16i8
v4f32 v2f64 and the illegal v2i32 v2f32 v8i32 v8f32 v4i16), compiled by llc -O2 (LLVM) and impl/jai/bin/llc -O2,
linked with clang and run; prints OK / WRONG / the first error line per seed.
usage: impl/jai/gen/fuzz_llc_vectors.py FIRST LAST [--keep DIR]"""
import io, os, random, subprocess, sys, tempfile, contextlib

def generate(seed):
    R = random.Random(seed)
    buf = io.StringIO()
    with contextlib.redirect_stdout(buf):

        TYPES=[('i32',4),('i64',2),('i16',8),('i8',16),('float',4),('double',2),('i32',2),('float',2),('i32',8),('float',8),('i16',4)]
        def vt(t): return f"<{t[1]} x {t[0]}>"
        def isfp(t): return t[0] in ('float','double')
        lines=[]; vals={}  # type -> list of names
        cnt=[0]
        def new(): cnt[0]+=1; return f"%v{cnt[0]}"
        def const(t):
            if isfp(t): return "<"+", ".join(f"{t[0]} {R.choice([0.5,-1.0,2.0,3.25,-0.0,100.0,7.0])}" for _ in range(t[1]))+">"
            bits={'i8':8,'i16':16,'i32':32,'i64':64}[t[0]]
            return "<"+", ".join(f"{t[0]} {R.randint(-(1<<(bits-1)), (1<<(bits-1))-1)}" for _ in range(t[1]))+">"
        def pick(t):
            l=vals.get(t,[])
            if not l or R.random()<0.15: return const(t)
            return R.choice(l)
        def add(t,n): vals.setdefault(t,[]).append(n)
        used=R.sample(TYPES,3)
        for t in used:
            n=new(); lines.append(f"  {n} = load {vt(t)}, ptr @g_{t[0]}_{t[1]}, align 1"); add(t,n)
        for _ in range(R.randint(8,25)):
            t=R.choice(used); k=R.random(); n=new()
            if k<0.35:
                ops=['fadd','fsub','fmul'] if isfp(t) else ['add','sub','mul','and','or','xor']
                lines.append(f"  {n} = {R.choice(ops)} {vt(t)} {pick(t)}, {pick(t)}")
            elif k<0.45 and not isfp(t):
                bits={'i8':8,'i16':16,'i32':32,'i64':64}[t[0]]
                op=R.choice(['shl','lshr','ashr']); a=R.randint(0,bits-1)
                lines.append(f"  {n} = {op} {vt(t)} {pick(t)}, splat ({t[0]} {a})")
            elif k<0.65:
                m=", ".join(f"i32 {R.randint(0,2*t[1]-1)}" for _ in range(t[1]))
                lines.append(f"  {n} = shufflevector {vt(t)} {pick(t)}, {vt(t)} {pick(t)}, <{t[1]} x i32> <{m}>")
            elif k<0.75:
                e=new(); lines.append(f"  {e} = extractelement {vt(t)} {pick(t)}, i64 {R.randint(0,t[1]-1)}")
                lines.append(f"  {n} = insertelement {vt(t)} {pick(t)}, {t[0]} {e}, i64 {R.randint(0,t[1]-1)}")
            elif k<0.9:
                c=new()
                if isfp(t): lines.append(f"  {c} = fcmp {R.choice(['olt','ogt','oeq','une','ole','uge'])} {vt(t)} {pick(t)}, {pick(t)}")
                else: lines.append(f"  {c} = icmp {R.choice(['eq','ne','slt','sgt','sle','sge','ult','ugt','ule','uge'])} {vt(t)} {pick(t)}, {pick(t)}")
                lines.append(f"  {n} = select <{t[1]} x i1> {c}, {vt(t)} {pick(t)}, {vt(t)} {pick(t)}")
            else:
                if isfp(t): lines.append(f"  {n} = fneg {vt(t)} {pick(t)}")
                else: lines.append(f"  {n} = sub {vt(t)} zeroinitializer, {pick(t)}")
            add(t,n)
        # checksum: store every value to buffer then print bytes hash
        out=[]
        for t in used:
            for nm in vals[t][-3:]:
                lines.append(f"  store {vt(t)} {nm}, ptr @out, align 1")
                lines.append(f"  call void @dump(ptr @out, i64 {t[1]*{'i8':1,'i16':2,'i32':4,'i64':8,'float':4,'double':8}[t[0]]})")
        glob=[]
        for t in TYPES:
            sz=t[1]*{'i8':1,'i16':2,'i32':4,'i64':8,'float':4,'double':8}[t[0]]
            by=", ".join(f"i8 {R.randint(-128,127)}" for _ in range(sz))
            if isfp(t):
                import struct
                vals_=[R.choice([1.5,-2.25,3.0,0.0,1e3,-7.5]) for _ in range(t[1])]
                b=b"".join(struct.pack('<f' if t[0]=='float' else '<d',x) for x in vals_)
                by=", ".join(f"i8 {x if x<128 else x-256}" for x in b)
            glob.append(f"@g_{t[0]}_{t[1]} = global [{sz} x i8] [{by}]")
        print('target triple = "x86_64-unknown-linux-gnu"')
        print("\n".join(glob))
        print("@out = global [64 x i8] zeroinitializer, align 16")
        print('@fmt = private constant [4 x i8] c"%x\\0A\\00"')
        print('''declare i32 @printf(ptr, ...)
        define void @dump(ptr %p, i64 %n) noinline {
        entry:
          br label %l
        l:
          %i = phi i64 [0, %entry], [%i2, %l]
          %h = phi i32 [0, %entry], [%h2, %l]
          %q = getelementptr i8, ptr %p, i64 %i
          %b = load i8, ptr %q
          %bz = zext i8 %b to i32
          %hm = mul i32 %h, 31
          %h2 = add i32 %hm, %bz
          %i2 = add i64 %i, 1
          %c = icmp eq i64 %i2, %n
          br i1 %c, label %e, label %l
        e:
          call i32 (ptr, ...) @printf(ptr @fmt, i32 %h2)
          ret void
        }
        define i32 @main() {''')
        print("\n".join(lines))
        print("  ret i32 0\n}")

    return buf.getvalue()

def main():
    first, last = int(sys.argv[1]), int(sys.argv[2])
    root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
    ours = os.path.join(root, "bin", "llc")
    llvm = "/opt/llvm-23.1.5/bin"
    d = sys.argv[sys.argv.index("--keep") + 1] if "--keep" in sys.argv else tempfile.mkdtemp(prefix="fuzzvec-")
    os.makedirs(d, exist_ok=True)
    def run(cmd): return subprocess.run(cmd, capture_output=True, text=True, timeout=60)
    for s in range(first, last + 1):
        ll = os.path.join(d, f"t{s}.ll"); open(ll, "w").write(generate(s))
        outs = []
        for tag, llc in (("ref", os.path.join(llvm, "llc")), ("our", ours)):
            asm = os.path.join(d, f"{tag}{s}.s"); exe = os.path.join(d, f"{tag}{s}")
            r = run([llc, "-O2", ll, "-o", asm])
            if r.returncode: outs.append("ERR " + (r.stderr.strip().splitlines() or ["?"])[0]); break
            run([os.path.join(llvm, "clang"), "-w", "-no-pie", asm, "-o", exe])
            outs.append(run([exe]).stdout)
        if outs[0].startswith("ERR"): print(f"{s}: reference {outs[0]}")
        elif outs[-1].startswith("ERR"): print(f"{s}: {outs[-1][4:]}")
        else: print(f"{s}: " + ("OK" if outs[0] == outs[1] else "WRONG"))

if __name__ == "__main__": main()
