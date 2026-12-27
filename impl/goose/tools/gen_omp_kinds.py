#!/usr/bin/env python3
"""Generates src/gen_omp_kinds.goose from llvm/include/llvm/Frontend/OpenMP/OMPKinds.def (the parts OpenMPOpt and the
OpenMPIRBuilder pieces it uses read). Adapted from impl/jai/gen/gen_omp_kinds.py.

- `OMPRTL_<name>`: the RuntimeFunction enum (OMP_RTL entries in input order; the last one is `__last`).
- `OMP_RTL_NAMES`, `OMP_RTL_VARARG`, `OMP_RTL_SIG_OFFSET` / `OMP_RTL_SIG`: name, IsVarArg and the signature (return
  type, then argument types, terminated by OTY_END) of every runtime function. All OpenMP pointer types are OTY_PTR
  (address space 0); OTY_SIZE is the DataLayout's intptr type.
- `OMPA_*`: the attributes the attribute sets contain; `OMP_ATTR_SET_OFFSET` / `OMP_ATTR_ATOMS`: every attribute set,
  twice: index 2k is the set with OptimisticAttributes = false, 2k+1 with true, each terminated by OMPA_END.
- `OMP_RTL_ATTRS_OFFSET` (-1: no OMP_RTL_ATTRS entry) / `OMP_RTL_ATTRS`: per runtime function the attribute set ids of
  the function, the return value and the parameters (`fn, ret, nparams, p0, p1, ...`).
- `ICV_*` and the ICV_DATA_ENV / ICV_RT_SET / ICV_RT_GET tables.

Usage: python3 impl/goose/tools/gen_omp_kinds.py > impl/goose/src/gen_omp_kinds.goose
"""
import re

DEF = '/opt/llvm-project-23.1.5/llvm/include/llvm/Frontend/OpenMP/OMPKinds.def'

src = open(DEF).read()
src = re.sub(r'/\*.*?\*/', '', src, flags=re.S)
src = re.sub(r'//[^\n]*', '', src)
src = re.sub(r'#if 0.*?#endif', '', src, flags=re.S)
src = re.sub(r'\\\n', ' ', src)
lines = [l for l in src.split('\n') if not l.strip().startswith('#')]
src = '\n'.join(lines)


def calls(name):
    out = []
    for m in re.finditer(r'(?<![A-Za-z0-9_])' + re.escape(name) + r'\s*\(', src):
        i = m.end()
        depth = 1
        j = i
        while depth:
            c = src[j]
            if c == '(':
                depth += 1
            elif c == ')':
                depth -= 1
            j += 1
        out.append(src[i:j - 1])
    return out


def split_args(s):
    args, depth, cur = [], 0, ''
    for c in s:
        if c in '(':
            depth += 1
        elif c == ')':
            depth -= 1
        if c == ',' and depth == 0:
            args.append(cur.strip())
            cur = ''
        else:
            cur += c
    args.append(cur.strip())
    return [' '.join(a.split()) for a in args]


TYS = ['END', 'VOID', 'I1', 'I8', 'I16', 'I32', 'I63', 'I64', 'DOUBLE', 'SIZE', 'PTR']
TYPES = {'Void': 'VOID', 'Int1': 'I1', 'Int8': 'I8', 'Int16': 'I16', 'Int32': 'I32', 'Int63': 'I63', 'Int64': 'I64',
         'Double': 'DOUBLE', 'SizeTy': 'SIZE'}


def ty(t):
    if t in TYPES:
        return TYPES[t]
    assert t.endswith('Ptr') or t.endswith('PtrTy'), t
    return 'PTR'


rtls = []
for a in calls('__OMP_RTL'):
    args = split_args(a)
    name, vararg, ret = args[0], args[1], args[2]
    params = [x for x in args[3:] if x]
    assert vararg in ('true', 'false'), a
    rtls.append((name, vararg == 'true', ty(ret), [ty(p) for p in params]))
rtl_index = {r[0]: i for i, r in enumerate(rtls)}
assert len(rtl_index) == len(rtls)

ATOMS = []


def atom(a):
    if a not in ATOMS:
        ATOMS.append(a)
    return a


MEM = {
    'MemoryEffects::inaccessibleMemOnly(ModRefInfo::Ref)': 'MEM_INACC_REF',
    'MemoryEffects::inaccessibleOrArgMemOnly(ModRefInfo::Ref)': 'MEM_INACC_OR_ARG_REF',
    'MemoryEffects::argMemOnly() | MemoryEffects::inaccessibleMemOnly(ModRefInfo::Ref)': 'MEM_ARG_OR_INACC_REF',
    'MemoryEffects::inaccessibleMemOnly(ModRefInfo::Mod)': 'MEM_INACC_MOD',
    'MemoryEffects::inaccessibleOrArgMemOnly()': 'MEM_INACC_OR_ARG',
}
named_sets = {}


def eval_set(e, optimistic):
    e = e.strip()
    m = re.match(r'^OptimisticAttributes\s*\?(.*)$', e, re.S)
    if m:
        rest = m.group(1)
        depth = 0
        for k, c in enumerate(rest):
            if c == '(':
                depth += 1
            elif c == ')':
                depth -= 1
            elif c == ':' and depth == 0 and rest[k - 1] != ':' and rest[k + 1] != ':':
                return eval_set(rest[:k] if optimistic else rest[k + 1:], optimistic)
        raise Exception(e)
    if e.startswith('M.getDataLayout().getIntPtrType(Ctx)->getBitWidth() < 64'):
        return [atom('SIZE_TY_EXT')]
    if e in named_sets:
        return named_sets[e][1 if optimistic else 0]
    m = re.match(r'^AttributeSet\s*\((.*)\)$', e, re.S)
    assert m, e
    out = []
    for x in split_args(m.group(1)):
        if not x:
            continue
        mm = re.match(r'^EnumAttr\((\w+)\)$', x)
        if mm:
            out.append(atom(mm.group(1)))
            continue
        mm = re.match(r'^MemoryAttr\((.*)\)$', x)
        if mm:
            out.append(atom(MEM[' '.join(mm.group(1).split())]))
            continue
        if x == 'NoCaptureAttr':
            out.append(atom('NOCAPTURE'))
            continue
        if x == 'AllocSizeAttr(0, std::nullopt)':
            out.append(atom('ALLOCSIZE_0'))
            continue
        if x == 'AllocKindAttr(AllocFnKind::Alloc | AllocFnKind::Uninitialized)':
            out.append(atom('ALLOCKIND_ALLOC_UNINIT'))
            continue
        if x == 'AllocKindAttr(AllocFnKind::Free)':
            out.append(atom('ALLOCKIND_FREE'))
            continue
        if x == 'AllocFamilyAttr("__kmpc_alloc_shared")':
            out.append(atom('ALLOC_FAMILY_SHARED'))
            continue
        raise Exception('unknown attribute ' + x)
    return out


for a in calls('__OMP_ATTRS_SET'):
    args = split_args(a)
    assert len(args) == 2, a
    named_sets[args[0]] = (eval_set(args[1], False), eval_set(args[1], True))

SETS = []


def set_id(e):
    v = (tuple(eval_set(e, False)), tuple(eval_set(e, True)))
    if v not in SETS:
        SETS.append(v)
    return SETS.index(v)


set_id('AttributeSet()')
rtl_attrs = {}
for a in calls('__OMP_RTL_ATTRS'):
    args = split_args(a)
    assert len(args) == 4, a
    name, fn, ret, params = args
    m = re.match(r'^ParamAttrs\s*\((.*)\)$', params, re.S)
    assert m, params
    ps = [x for x in split_args(m.group(1)) if x]
    assert name in rtl_index, name
    rtl_attrs[name] = (set_id(fn), set_id(ret), [set_id(p) for p in ps])

icv_init = [split_args(a)[0] for a in calls('__ICV_INIT_VALUE')]
icvs = [split_args(a) for a in calls('__ICV_DATA_ENV')]
icv_set = {split_args(a)[0]: split_args(a)[1] for a in calls('__ICV_RT_SET')}
icv_get = {split_args(a)[0]: split_args(a)[1] for a in calls('__ICV_RT_GET')}


def ints(name, ty, xs, per=16):
    o.append('let %s: %s[] = [' % (name, ty))
    for k in range(0, len(xs), per):
        o.append('    ' + ', '.join(str(x) for x in xs[k:k + per]) + ',')
    o.append('];')


o = []
o.append('// Generated by tools/gen_omp_kinds.py from llvm/include/llvm/Frontend/OpenMP/OMPKinds.def. Do not edit.')
o.append('')
for i, r in enumerate(rtls):
    o.append('let OMPRTL_%s: i64 = %d;' % (r[0], i))
assert rtls[-1][0] == '__last'
o.append('// the entries of EnumeratedArray<RuntimeFunctionInfo, RuntimeFunction, OMPRTL___last> (__last included)')
o.append('let OMP_RTL_COUNT: i64 = %d;' % len(rtls))
o.append('')
for i, t in enumerate(TYS):
    o.append('let OTY_%s: u8 = %d;' % (t, i))
o.append('let OMP_RTL_NAMES: const u8[:][] = [' + ', '.join('"%s"' % r[0] for r in rtls) + '];')
ints('OMP_RTL_VARARG', 'u8', [1 if r[1] else 0 for r in rtls], 32)
offs, sig = [], []
for r in rtls:
    offs.append(len(sig))
    sig += [r[2]] + r[3] + ['END']
ints('OMP_RTL_SIG_OFFSET', 'i64', offs)
ints('OMP_RTL_SIG', 'u8', [TYS.index(x) for x in sig], 32)
o.append('')
o.append('let OMPA_END: u8 = 0;')
for i, a in enumerate(ATOMS):
    o.append('let OMPA_%s: u8 = %d;' % (a, i + 1))
aoffs, atoms = [], []
for pess, opt in SETS:
    for variant in (pess, opt):
        aoffs.append(len(atoms))
        atoms += [ATOMS.index(a) + 1 for a in variant] + [0]
o.append('let OMP_ATTR_SET_COUNT: i64 = %d;' % len(SETS))
ints('OMP_ATTR_SET_OFFSET', 'i64', aoffs)
ints('OMP_ATTR_ATOMS', 'u8', atoms, 32)
roffs, rattrs = [], []
for r in rtls:
    if r[0] not in rtl_attrs:
        roffs.append(-1)
        continue
    fn, ret, ps = rtl_attrs[r[0]]
    roffs.append(len(rattrs))
    rattrs += [fn, ret, len(ps)] + ps
ints('OMP_RTL_ATTRS_OFFSET', 'i64', roffs)
ints('OMP_RTL_ATTRS', 'i64', rattrs)
o.append('')
for i, n in enumerate(icv_init):
    o.append('let ICV_INIT_%s: u8 = %d;' % (n, i))
for i, a in enumerate(icvs):
    o.append('let ICV_%s: i64 = %d;' % (a[0], i))
o.append('let ICV_COUNT: i64 = %d;   // EnumeratedArray<..., ICV___last>: __last included' % len(icvs))
o.append('let ICV_NAMES: const u8[:][] = [' + ', '.join('"%s"' % a[0] for a in icvs) + '];')
o.append('let ICV_ENV_NAMES: const u8[:][] = [' + ', '.join('"%s"' % a[1] for a in icvs) + '];')
ints('ICV_INIT_KINDS', 'u8', [icv_init.index(a[2][4:]) for a in icvs])
ints('ICV_SETTERS', 'i64', [rtl_index[icv_set[a[0]]] if a[0] in icv_set else -1 for a in icvs])
ints('ICV_GETTERS', 'i64', [rtl_index[icv_get[a[0]]] if a[0] in icv_get else -1 for a in icvs])
print('\n'.join(o))
