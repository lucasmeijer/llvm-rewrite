#!/usr/bin/env python3
"""Generates src/msan_switch.goose: the intrinsic dispatch switches of MemorySanitizerVisitor
(maybeHandleCrossPlatformIntrinsic and maybeHandleX86SIMDIntrinsic in
llvm/lib/Transforms/Instrumentation/MemorySanitizer.cpp) as `if id == IID_a || ... { handler; return true; }`
chains. Handler calls are translated by HANDLERS; an unknown statement or intrinsic stops the script, so a new
LLVM handler shows up here rather than as a missing case. (Adapted from impl/jai/gen/gen_msan_switch.py.)

Run: python3 impl/goose/tools/gen_msan_switch.py > impl/goose/src/msan_switch.goose
"""
import re, sys, os
SRC = '/opt/llvm-project-23.1.5/llvm/lib/Transforms/Instrumentation/MemorySanitizer.cpp'
IIDS = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src', 'gen_iids.goose')
known = set(re.findall(r'^let IID_(\w+) =', open(IIDS).read(), re.M))

def iname(enum, optional=False):
    if enum not in known:
        if optional and (enum.startswith('aarch64_') or enum.startswith('arm_')): return None
        sys.exit('unknown intrinsic enum %s' % enum)
    return 'IID_' + enum

src = open(SRC).read()
src = re.sub(r'//[^\n]*', '', src)
src = re.sub(r'/\*.*?\*/', '', src, flags=re.S)

H = ['ArithmeticWithOverflow', 'AbsIntrinsic', 'IntrinsicByApplyingToShadow', 'IsFpClass', 'LifetimeStart',
     'InvariantGroup', 'Bswap', 'CountLeadingTrailingZeros', 'MaskedCompressStore', 'MaskedExpandLoad',
     'MaskedGather', 'MaskedScatter', 'MaskedStore', 'MaskedLoad', 'VectorReduceAndIntrinsic',
     'VectorReduceOrIntrinsic', 'VectorReduceIntrinsic', 'VectorReduceWithStarterIntrinsic', 'ShadowOr',
     'FunnelShift', 'GenericBitManipulation', 'GenericVectorConvertIntrinsic', 'Stmxcsr', 'Ldmxcsr',
     'SSEVectorConvertIntrinsic', 'SSEVectorConvertIntrinsicByProp', 'AVX512VectorConvertFPToInt',
     'VectorShiftIntrinsic', 'VectorPackIntrinsic', 'BlendvIntrinsic', 'DppIntrinsic', 'VectorSadIntrinsic',
     'VectorDotProductIntrinsic', 'VectorCompareScalarIntrinsic', 'VectorComparePackedIntrinsic',
     'PclmulIntrinsic', 'RoundPdPsIntrinsic', 'UnarySdSsIntrinsic', 'BinarySdSsIntrinsic', 'VtestIntrinsic',
     'PairwiseShadowOrIntrinsic', 'AVXMaskedStore', 'AVXMaskedLoad', 'AVXVpermilvar', 'AVXVpermi2var',
     'AVX512VectorDownConvert', 'AVX512VectorGenericMaskedFP', 'AVXGF2P8Affine']
def snake(s):
    s = s.replace('AVX512', 'Avx512').replace('AVX', 'Avx').replace('SSE', 'Sse').replace('GF2P8', 'Gf2p8')
    s = s.replace('FPToInt', 'FpToInt').replace('FP', 'Fp').replace('SdSs', 'SdSs')
    return re.sub(r'(?<!^)(?=[A-Z])', '_', s).lower()
HANDLERS = {'handle' + h: 'msn_h_' + snake(h) for h in H}
HANDLERS['visitGenericScalarHalfwordInst'] = 'msn_h_generic_scalar_halfword'

def arg(a):
    a = a.strip()
    if a == 'I.getIntrinsicID()': return 'id'
    m = re.fullmatch(r'Intrinsic::(\w+)', a)
    if m: return iname(m.group(1))
    if a in ('true', 'false'): return a
    if re.fullmatch(r'-?\d+', a): return a
    m = re.fullmatch(r'\{([\d, ]+)\}', a)
    if m: return '[%s]' % m.group(1)
    if a in ('kBothLanes', 'kEvenLanes', 'kOddLanes'): return {'kBothLanes': 'MSN_LANES_BOTH', 'kEvenLanes': 'MSN_LANES_EVEN', 'kOddLanes': 'MSN_LANES_ODD'}[a]
    sys.exit('unknown argument %r' % a)

def stmt(s):
    s = ' '.join(s.split())
    if s == 'setShadow(&I, getCleanShadow(&I)); setOrigin(&I, getCleanOrigin());':
        return 'msn_set_clean(i);'
    m = re.fullmatch(r'\[\[maybe_unused\]\] bool Success = maybeHandleSimpleNomemIntrinsic\(I, (\d+)\); assert\(Success\);', s)
    if m: return 'if !msn_maybe_handle_simple_nomem(i, %s) { fatal("internal: msan: simple nomem intrinsic"); }' % m.group(1)
    m = re.fullmatch(r'(\w+)\(I(.*)\);', s)
    if m and m.group(1) in HANDLERS:
        rest = m.group(2)
        args = []
        if rest.strip():
            rest = rest.strip()[1:]
            depth = 0; cur = ''
            for ch in rest:
                if ch in '({': depth += 1
                if ch in ')}': depth -= 1
                if ch == ',' and depth == 0: args.append(cur); cur = ''
                else: cur += ch
            if cur.strip(): args.append(cur)
        return '%s(i%s);' % (HANDLERS[m.group(1)], ''.join(', ' + arg(x) for x in args))
    sys.exit('unknown statement %r' % s)

def convert(fn, gname):
    a = src.index('bool %s(IntrinsicInst &I) {' % fn)
    body = src[a:]
    sw = body.index('switch (I.getIntrinsicID()) {')
    i = sw + len('switch (I.getIntrinsicID()) {')
    depth = 1; j = i
    while depth:
        if body[j] == '{': depth += 1
        elif body[j] == '}': depth -= 1
        j += 1
    text = body[i:j-1]
    out = ['fn %s(i: i32) -> bool {' % gname, '    let id = call_iid(i) as i64;']
    toks = re.split(r'(case Intrinsic::\w+:|default:|break;)', text)
    cases = []; stmts = ''
    for t in toks:
        t2 = t.strip()
        if not t2: continue
        m = re.fullmatch(r'case Intrinsic::(\w+):', t2)
        if m:
            if stmts.strip().strip('{}').strip(): sys.exit('statements before break: %r' % stmts)
            stmts = ''
            cases.append(iname(m.group(1), True)); continue
        if t2 == 'default:':
            stmts = ''; cases.append('DEFAULT'); continue
        if t2 == 'break;':
            body2 = stmts.strip()
            if body2.startswith('{'): body2 = body2[1:].strip()
            if cases == ['DEFAULT']: sys.exit('default with statements')
            parts = [p.strip() + ';' for p in body2.split(';') if p.strip() and p.strip() != '}']
            code = stmt(' '.join(parts)) if len(parts) <= 2 else None
            if code is None: sys.exit('unexpected body %r' % body2)
            cases = [c for c in cases if c is not None]
            if cases:
                conds = [('id == %s' % c) for c in cases]
                lines = []
                cur = '    if '
                for k, c in enumerate(conds):
                    piece = c + (' ||' if k < len(conds) - 1 else ' {')
                    if len(cur) + len(piece) > 116:
                        lines.append(cur.rstrip())
                        cur = '       ' + piece + ' '
                    else:
                        cur += piece + ' '
                lines.append(cur.rstrip())
                out.extend(lines)
                out.append('        %s' % code)
                out.append('        return true;')
                out.append('    }')
            cases = []; stmts = ''; continue
        if cases == ['DEFAULT'] and t2.startswith('return false;'):
            cases = []; stmts = ''; continue
        stmts += ' ' + t2
    out.append('    return false;')
    out.append('}')
    return '\n'.join(out)

print('// GENERATED by impl/goose/tools/gen_msan_switch.py from llvm/lib/Transforms/Instrumentation/MemorySanitizer.cpp')
print('// (maybeHandleCrossPlatformIntrinsic / maybeHandleX86SIMDIntrinsic): do not edit, rerun the script.')
print('// The handlers are in msan_intr.goose and msan_x86.goose.')
print('import ir;')
print('import instinfo;')
print('import gen_iids;')
print('import msan_core;')
print('import msan_intr;')
print('import msan_x86;')
print()
print(convert('maybeHandleCrossPlatformIntrinsic', 'msn_maybe_handle_cross_platform'))
print()
print(convert('maybeHandleX86SIMDIntrinsic', 'msn_maybe_handle_x86_simd'))
