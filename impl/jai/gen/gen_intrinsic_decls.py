"""Synthesizes a declaration for every intrinsic from its IIT descriptors (gen_iit.py), for gen_intrinsics.py.

Overloaded intrinsics get one declaration per candidate overload type (up to 40 combinations: i32 / float / ptr /
<4 x i32> / <4 x float>, filtered by the AnyKind constraints), named with Intrinsic::getName's mangling. The oracle
attaches Intrinsic::getAttributes to each declaration it parses; dependent types it can't derive are skipped.
"""
import itertools, re

def choices(packed):
    vc=(packed>>8)>>4; ec=(packed>>8)&0xf
    sc={0:['i32','float','ptr'],1:['i32'],2:['float'],3:['ptr']}[ec]
    vec={0:['<4 x i32>','<4 x float>'],1:['<4 x i32>'],2:['<4 x float>'],3:['<4 x ptr>']}[ec]
    return {0:sc+vec,1:vec,2:sc}[vc]

def elt(t):
    m=re.match(r'<(vscale x )?(\d+) x (.*)>$',t); return m.group(3) if m else t
def nel(t):
    m=re.match(r'<(vscale x )?(\d+) x (.*)>$',t); return int(m.group(2)) if m else None
def mkv(n,e): return e if n is None else f'<{n} x {e}>'
def wid(e):
    return {'i':None}.get(e)
def ext(t):
    e=elt(t)
    ne={'half':'float','float':'double'}.get(e) or (f'i{int(e[1:])*2}' if e.startswith('i') else None)
    if ne is None: raise ValueError
    return mkv(nel(t),ne)
def trunc(t):
    e=elt(t)
    ne={'float':'half','double':'float'}.get(e) or (f'i{int(e[1:])//2}' if e.startswith('i') and int(e[1:])>1 else None)
    if ne is None: raise ValueError
    return mkv(nel(t),ne)
BITS={'half':16,'bfloat':16,'float':32,'double':64}
def toint(t):
    e=elt(t); b=BITS.get(e) or (int(e[1:]) if e.startswith('i') else None)
    if b is None: raise ValueError
    return mkv(nel(t),f'i{b}')
def subdiv(t,k):
    n=nel(t); e=elt(t)
    if n is None or n%k or not e.startswith('i'): raise ValueError
    return mkv(n*k, f'i{int(e[1:])//k}')

def decode(descs, ov):
    pos=[0]
    def one():
        k,a,b=descs[pos[0]]; pos[0]+=1
        simple={'Void':'void','MMX':'<1 x i64>','Token':'token','Metadata':'metadata','Half':'half','BFloat':'bfloat','Float':'float','Double':'double','Quad':'fp128','PPCQuad':'ppc_fp128','AMX':'x86_amx'}
        if k in simple: return simple[k]
        if k=='VarArg': return '...'
        if k=='Integer': return f'i{a}'
        if k=='Vector':
            e=one(); return f'<vscale x {a} x {e}>' if b else f'<{a} x {e}>'
        if k=='Pointer': return 'ptr' if a==0 else f'ptr addrspace({a})'
        if k=='Struct': return '{ '+', '.join(one() for _ in range(a))+' }'
        if k=='Overloaded': return ov[a&0xff]
        if k=='Match': return ov[a]
        if k=='Extend': return ext(ov[a])
        if k=='Trunc': return trunc(ov[a])
        if k=='VecElement': return elt(ov[a])
        if k=='SameVecWidth':
            e=one(); return mkv(nel(ov[a]),e)
        if k=='VecOfBitcastsToInt': return toint(ov[a])
        if k=='Subdivide2': return subdiv(ov[a],2)
        if k=='Subdivide4': return subdiv(ov[a],4)
        if k=='VecOfAnyPtrsToElt': return ov[a]
        raise ValueError(k)
    ret=one(); ps=[]
    while pos[0]<len(descs): ps.append(one())
    return ret,ps

def mangle(t):
    t=t.strip()
    m=re.match(r'<(vscale x )?(\d+) x (.*)>$',t)
    if m: return ('nx' if m.group(1) else '')+'v'+m.group(2)+mangle(m.group(3))
    if t=='ptr': return 'p0'
    m=re.match(r'ptr addrspace\((\d+)\)',t)
    if m: return 'p'+m.group(1)
    return {'float':'f32','double':'f64','half':'f16','bfloat':'bf16','fp128':'f128'}.get(t,t)

def decls(name,descs,ovl):
    slots=[d for d in descs if d[0]=='Overloaded']
    n=len(slots)
    # VecOfAnyPtrsToElt occupies its own overload index
    nslots=max([ (d[1]&0xff)+1 for d in slots]+[d[1]+1 for d in descs if d[0]=='VecOfAnyPtrsToElt']+[0])
    if not ovl:
        try: r,ps=decode(descs,[])
        except Exception: return []
        return [(name,r,ps)]
    out=[]
    per=[]
    for i in range(nslots):
        s=[d for d in slots if d[1]&0xff==i]
        per.append(choices(s[0][1]) if s else ['<4 x ptr>'])
    for combo in itertools.islice(itertools.product(*per),40):
        try: r,ps=decode(descs,list(combo))
        except Exception: continue
        out.append((name+''.join('.'+mangle(c) for c in combo),r,ps))
    return out


def declarations(rows):
    out = []
    for name, descs, ovl in rows:
        for nm, r, ps in decls(name, descs, ovl):
            out.append('declare %s @%s(%s)' % (r, nm, ', '.join(ps)))
    return out
