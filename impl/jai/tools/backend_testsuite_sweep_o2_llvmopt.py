#!/usr/bin/env python3
# usage: OUT=/tmp/<task>/o2 J=4 impl/jai/tools/backend_testsuite_sweep_o2_llvmopt.py <dir>/llc <program list file>
#   Backend-only -O2 check: LLVM opt -O2 on the test-suite pipeline IR (single TU), then our llc -O2 vs LLVM llc -O2,
#   linked, run and compared. Isolates the backend from our opt (jai_l3_calls has an opt+llc variant).
# O2 backend check on given programs: LLVM opt -O2 on pipeline IR (single TU), then our llc -O2 vs LLVM llc -O2.
import os, subprocess, sys, concurrent.futures as cf
ROOT='/persistent/llvm-rewrite/test-suite-ir'; OUT=os.environ.get('OUT','/tmp/jai_l3_mem/o2s'); JAI=sys.argv[1]; B='/opt/llvm-23.1.5/bin'
progs=open(sys.argv[2]).read().split()
def run(cmd, t, **kw):
    try:
        r=subprocess.run(cmd,capture_output=True,timeout=t,stdin=subprocess.DEVNULL,**kw); return r.returncode,r.stdout,r.stderr
    except subprocess.TimeoutExpired: return 'timeout',b'',b''
def one(p):
    d=f'{ROOT}/pipeline/{p}'
    lls=[x for x in os.listdir(d) if x.endswith('.ll')] if os.path.isdir(d) else []
    if len(lls)!=1: return p,'skip',''
    w=f'{OUT}/{p.replace("/","~")}'; os.makedirs(w,exist_ok=True); ll=f'{w}/in.ll'
    if run([f'{B}/opt','-O2','-S',f'{d}/{lls[0]}','-o',ll],120)[0]!=0: return p,'prep-fail',''
    cxx = lls[0].endswith('.cpp.ll') or lls[0].endswith('.cc.ll')
    drv=f'{B}/clang++' if cxx else f'{B}/clang'
    if run([f'{B}/llc','-O2',ll,'-o',f'{w}/ref.s'],120)[0]!=0: return p,'ref-llc-fail',''
    if run([drv,'-no-pie',f'{w}/ref.s','-o',f'{w}/ref','-lm'],60)[0]!=0: return p,'ref-link-fail',''
    rc,_,e=run(['bash','-c',f'ulimit -t 120; exec {JAI} -O2 {ll} -o {w}/jai.s'],150)
    if rc!=0:
        m=[l for l in e.decode(errors='replace').splitlines() if 'unsupported' in l or 'rror' in l]
        return p,'jai-llc-fail',(m[0] if m else str(rc))[:300]
    rc,_,e=run([drv,'-no-pie',f'{w}/jai.s','-o',f'{w}/jai','-lm'],60)
    if rc!=0: return p,'jai-link-fail',e.decode()[:300]
    r1=run([f'{w}/ref'],20,cwd=w); r2=run([f'{w}/jai'],20,cwd=w)
    if r1[0]=='timeout': return p,'ref-timeout',''
    if r1[0]!=r2[0] or r1[1]!=r2[1]: return p,'DIFF',f'exit {r1[0]} vs {r2[0]}'
    return p,'ok',''
res={}
with cf.ThreadPoolExecutor(int(os.environ.get('J','4'))) as ex:
    for p,st,m in ex.map(one,progs):
        res.setdefault(st,[]).append(p); print(f'{st}\t{p}\t{m}',flush=True)
print('SUMMARY',{k:len(v) for k,v in res.items()})
