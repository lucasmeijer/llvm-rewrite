#!/usr/bin/env python3
# Random modules for memprof-context-disambiguation: functions calling each other through calls with !callsite
# stack ids (sometimes several: inlined frames; sometimes duplicated: matching calls; some `tail call`s), and
# allocations with !memprof contexts that walk random caller chains (cold / notcold / hot, sometimes with
# context size info, sometimes with an unmatched frame). With --tail-frames, a context skips the frame of a tail
# call 60% of the time (as profiles do), which exercises the tail call search.
# usage: memprof_ccd_fuzz.py [--tail-frames] <seed>  > module.ll; compare `opt -passes=memprof-context-disambiguation
# -supports-hot-cold-new` of LLVM and impl/jai on it (canonicalize both outputs with LLVM's opt -S).
import random, sys
TAIL_FRAMES = '--tail-frames' in sys.argv
def gen(seed):
    R=random.Random(seed)
    nf=R.randint(3,9)
    funcs=[f"f{i}" for i in range(nf)]
    # call sites: (caller, callee, ids, tail)
    sites=[]
    nid=[1000]
    def newid():
        nid[0]+=R.randint(1,50); return nid[0]*7919 % (1<<62) + R.choice([0,1<<63])
    for ci,caller in enumerate(funcs):
        for _ in range(R.randint(0,3)):
            callee=R.choice(funcs)
            k=R.choice([1,1,1,2,3])
            ids=[newid() for _ in range(k)]
            sites.append([caller,callee,ids,R.random()<(0.35 if TAIL_FRAMES else 0.15)])
    # duplicate callsite ids occasionally (matching calls)
    for s in list(sites):
        if R.random()<0.1:
            sites.append([s[0],s[1] if R.random()<0.7 else R.choice(funcs),list(s[2]),False])
    allocs=[]
    for f in funcs:
        if R.random()<0.5:
            k=R.choice([1,1,2])
            allocs.append([f,[newid() for _ in range(k)],[]])
    callers_of={f:[s for s in sites if s[1]==f] for f in funcs}
    for a in allocs:
        nm=R.randint(1,6)
        for _ in range(nm):
            stack=list(a[1]); cur=a[0]
            for depth in range(R.randint(0,6)):
                cs=callers_of[cur]
                if not cs: break
                s=R.choice(cs)
                if not (TAIL_FRAMES and s[3] and R.random()<0.6): stack+=s[2]
                cur=s[0]
                if R.random()<0.05: stack.append(newid())  # unmatched frame
            a[2].append((stack, R.choice(["cold","notcold","cold","notcold","hot"]), R.random()<0.3))
    # emit
    out=['target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-i128:128-f80:128-n8:16:32:64-S128"','target triple = "x86_64-unknown-linux-gnu"','']
    md=[]; mdn=[0]
    def M(s):
        md.append(s); mdn[0]+=1; return f"!{mdn[0]-1}"
    body={f:[] for f in funcs}
    for s in sites:
        cs=M("!{"+", ".join(f"i64 {x if x<(1<<63) else x-(1<<64)}" for x in s[2])+"}")
        t="tail " if s[3] else ""
        body[s[0]].append(f"  {t}call void @{s[1]}(), !callsite {cs}")
    for a in allocs:
        mibs=[]
        for st,ty,sz in a[2]:
            stn=M("!{"+", ".join(f"i64 {x if x<(1<<63) else x-(1<<64)}" for x in st)+"}")
            if sz:
                szn=M(f"!{{i64 {R.randint(1,1<<40)}, i64 {R.randint(1,1000)}}}")
                mibs.append(M(f'!{{{stn}, !"{ty}", {szn}}}'))
            else:
                mibs.append(M(f'!{{{stn}, !"{ty}"}}'))
        mp=M("!{"+", ".join(mibs)+"}")
        cs=M("!{"+", ".join(f"i64 {x if x<(1<<63) else x-(1<<64)}" for x in a[1])+"}")
        body[a[0]].insert(0,f"  %a{len(body[a[0]])} = call ptr @_Znam(i64 10), !memprof {mp}, !callsite {cs}")
    for f in funcs:
        out.append(f"define void @{f}() {{")
        R.shuffle(body[f])
        out+=body[f]
        out.append("  ret void"); out.append("}"); out.append("")
    out.append("declare ptr @_Znam(i64)"); out.append("")
    out+=[f"!{i} = {s}" for i,s in enumerate(md)]
    return "\n".join(out)+"\n"
seed=int([a for a in sys.argv[1:] if not a.startswith('--')][0]); print(gen(seed),end="")
