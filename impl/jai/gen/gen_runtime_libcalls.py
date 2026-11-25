#!/usr/bin/env python3
"""Generates src/gen_runtime_libcalls.jai: the x86 part of RTLIB::RuntimeLibcallsInfo (llvm/IR/RuntimeLibcalls.inc).

LLVM generates RuntimeLibcalls.inc from llvm/include/llvm/IR/RuntimeLibcalls.td with
`llvm-min-tblgen -gen-runtime-libcalls` (llvm/utils/TableGen/Basic/RuntimeLibcallsEmitter.cpp). This script runs
that same TableGen backend (the min-tblgen that impl/goose/tools/build_min_tblgen.sh builds into
/persistent/llvm-rewrite/min-tblgen/) on the .td and turns the parts an x86 triple can reach into Jai tables:

- `RTL_IMPLS`: every RTLIB::LibcallImpl the x86 / x86-64 system libraries or a -vector-library set can make
  available, in LibcallImpl enum order (= RTLIB::libcall_impls() order: sorted by function name, then by def name),
  with the function name and the def name.
- per library (`RTL_X86_32_*`, `RTL_X86_64_*`): the groups of setTargetRuntimeLibcallSets in emission order. Group 0
  is the SystemAvailableImpls bitset (always available); every other group is one `if (<predicate>) { for (Impl :
  LibraryCalls_<pred>) { setAvailable(Impl); [setLibcallImplCallingConv(Impl, CC);] } }` block. The predicate's C++
  condition must be one of PREDICATES below (the generator fails on an unknown condition, so an LLVM bump that
  changes a predicate is noticed); `rtl_pred_holds` in pass_declare_runtime_libcalls.jai implements them.
- the -vector-library sets of the RuntimeLibcallsInfo constructor (llvm/lib/IR/RuntimeLibcalls.cpp), parsed from
  that file.

Usage: python3 impl/jai/gen/gen_runtime_libcalls.py > impl/jai/src/gen_runtime_libcalls.jai
"""
import os
import re
import subprocess
import sys
import tempfile

L = '/opt/llvm-project-23.1.5/llvm'
TBLGEN = '/persistent/llvm-rewrite/min-tblgen/min-tblgen'

# C++ condition (whitespace collapsed) -> Rtl_Pred member
PREDICATES = {
    'ExceptionModel != ExceptionHandling::None && ExceptionModel != ExceptionHandling::SjLj': 'EXCEPTION_MODEL_HAS_UNWIND_RESUME',
    'ExceptionModel != ExceptionHandling::None': 'EXCEPTION_MODEL_IS_NOT_NONE',
    'ExceptionModel == ExceptionHandling::SjLj': 'EXCEPTION_MODEL_IS_SJLJ',
    'TT.isWindowsMSVCEnvironment() || TT.isWindowsItaniumEnvironment()': 'WINDOWS_MSVC_OR_ITANIUM',
    '!TT.isWindowsMSVCEnvironment() && !TT.isWindowsItaniumEnvironment()': 'NOT_WINDOWS_MSVC_OR_ITANIUM',
    'darwinHasExp10(TT)': 'DARWIN_HAS_EXP10',
    'darwinHasMemsetPattern(TT)': 'DARWIN_HAS_MEMSET_PATTERN',
    'darwinHasSinCosStret(TT)': 'DARWIN_HAS_SINCOS_STRET',
    'TT.isMacOSX() && !TT.isMacOSXVersionLT(10, 6)': 'DARWIN_HAS___BZERO',
    '!TT.isOSDarwin()': 'HAS_EXP10',
    '(!TT.isOSWindows() || TT.isOSCygMing()) && !TT.isGNUEnvironment()': 'HAS_EXP_FREXPL_LDEXPL_F128',
    'hasSinCos(TT)': 'HAS_SINCOS',
    'hasSinCos_f32_f64(TT)': 'HAS_SINCOS_F32_F64',
    '!TT.isOSOpenBSD() && !TT.isWindowsMSVCEnvironment() && !TT.isWindowsItaniumEnvironment()': 'HAS_STACK_CHK_FAIL',
    'TT.isAndroid()': 'IS_ANDROID',
    'TT.isOSCygMing() && TT.getArch() == Triple::x86': 'IS_CYGWIN_MINGW32',
    'TT.isOSCygMing() && TT.getArch() == Triple::x86_64': 'IS_CYGWIN_MINGW64',
    'TT.isGNUEnvironment()': 'IS_GNU_ENVIRONMENT',
    'TT.isMacOSX()': 'IS_MACOSX',
    '!TT.isOSMSVCRT()': 'IS_NOT_OS_MSVCRT',
    '!TT.isOSWindows() || TT.isOSCygMing()': 'IS_NOT_OS_WINDOWS_OR_IS_CYGWIN_MINGW',
    '!TT.isPS()': 'IS_NOT_PS',
    'TT.isOSOpenBSD()': 'IS_OS_OPENBSD',
    'TT.getArch() == Triple::x86 && TT.isOSWindowsOrUEFI() && !TT.isOSCygMing()': 'IS_WIN32_NOT_CYGMING',
    'TT.getArch() == Triple::x86_64 && TT.isOSWindowsOrUEFI() && !TT.isOSCygMing()': 'IS_WIN64_NOT_CYGMING',
}
# CallingConv::ID values (llvm/include/llvm/IR/CallingConv.h)
CALLING_CONVS = {'CallingConv::X86_StdCall': 64, 'CallingConv::AArch64_VectorCall': 97}
LIBRARIES = {'TT.getArch() == Triple::x86': 'X86_32', 'TT.getArch() == Triple::x86_64': 'X86_64'}
VECLIBS = ['SLEEFGNUABI', 'ArmPL', 'AMDLIBM']


def collapse(s):
    return ' '.join(s.split())


def run_tblgen():
    if not os.access(TBLGEN, os.X_OK):
        sys.exit(f'{TBLGEN} is missing: build it with impl/goose/tools/build_min_tblgen.sh')
    with tempfile.TemporaryDirectory() as d:
        out = os.path.join(d, 'RuntimeLibcalls.inc')
        subprocess.run([TBLGEN, '-gen-runtime-libcalls', '-I', L + '/include',
                        L + '/include/llvm/IR/RuntimeLibcalls.td', '-o', out], check=True)
        return open(out).read()


def main():
    inc = run_tblgen()
    # enum LibcallImpl
    m = re.search(r'enum LibcallImpl : unsigned short \{\n  Unsupported = 0,\n(.*?)\n\};', inc, re.S)
    impls = {}   # enum value -> (def name, function name)
    by_def = {}
    for line in m.group(1).splitlines():
        mm = re.match(r'  impl_(\S+) = (\d+), // (.*)$', line)
        assert mm, line
        impls[int(mm.group(2))] = (mm.group(1), mm.group(3))
        by_def[mm.group(1)] = int(mm.group(2))
    vals = sorted(impls)
    assert vals == list(range(1, len(vals) + 1))
    # the names must be in RTLIB::libcall_impls() order: sorted by (function name, def name)
    assert [(impls[v][1], impls[v][0]) for v in vals] == sorted((impls[v][1], impls[v][0]) for v in vals)

    body = inc[inc.index('void llvm::RTLIB::RuntimeLibcallsInfo::setTargetRuntimeLibcallSets('):]
    lines = body.splitlines()
    libs = {}
    order = []
    i = 0
    while i < len(lines):
        line = lines[i]
        mm = re.match(r'^  if \((.*)\) \{$', line)
        if not mm:
            i += 1
            continue
        cond = collapse(mm.group(1))
        order.append(cond)
        # the library block ends at the next line '  }' at indent 2
        j = i + 1
        while lines[j] != '  }':
            j += 1
        if cond in LIBRARIES:
            libs[LIBRARIES[cond]] = parse_library(lines[i + 1:j], by_def)
        i = j + 1
    for c in LIBRARIES:
        assert c in order, c

    # -vector-library sets (RuntimeLibcallsInfo::RuntimeLibcallsInfo)
    cpp = open(L + '/lib/IR/RuntimeLibcalls.cpp').read()
    sw = cpp[cpp.index('switch (VecLib) {'):]
    sw = sw[:sw.index('  default:')]
    veclibs = {}
    for name in VECLIBS:
        part = sw[sw.index(f'case VectorLibrary::{name}:'):]
        part = part[:part.index('break;')]
        groups = []
        for blk in re.finditer(r'for \(RTLIB::LibcallImpl Impl :\s*\{(.*?)\}\)\s*(setAvailable\(Impl\)|setLibcallImplCallingConv\(Impl, ([^)]*)\));', part, re.S):
            names = re.findall(r'RTLIB::impl_(\w+)', blk.group(1))
            ids = [by_def[n] for n in names]
            if blk.group(2) == 'setAvailable(Impl)':
                groups.append(('AVAILABLE', 0, ids))
            else:
                groups.append(('CC', CALLING_CONVS[blk.group(3).strip()], ids))
        assert groups, name
        veclibs[name] = groups

    used = set()
    for lib in libs.values():
        for g in lib:
            used.update(g[2])
    for groups in veclibs.values():
        for g in groups:
            used.update(g[2])
    # the impls RuntimeLibcallsInfo::getFunctionTy gives a type (RTL_I_<def> constants)
    special = ['__sincos_stret', '__sincosf_stret', 'malloc', 'calloc', 'free', 'sqrtf', 'sqrt']
    special += sorted(set(re.findall(r'case RTLIB::impl_(\w+):', cpp[cpp.index('RuntimeLibcallsInfo::getFunctionTy'):cpp.index('bool RuntimeLibcallsInfo::hasVectorMaskArgument')])) - set(special))
    mask = re.findall(r'case RTLIB::impl_(\w+):', cpp[cpp.index('bool RuntimeLibcallsInfo::hasVectorMaskArgument'):])
    for s in special + mask:
        used.add(by_def[s])
    used = sorted(used)
    local = {v: k for k, v in enumerate(used)}

    out = []
    w = out.append
    w('// Generated by impl/jai/gen/gen_runtime_libcalls.py from llvm/include/llvm/IR/RuntimeLibcalls.td (through')
    w('// `min-tblgen -gen-runtime-libcalls`, llvm/utils/TableGen/Basic/RuntimeLibcallsEmitter.cpp) and the -vector-library')
    w('// sets of llvm/lib/IR/RuntimeLibcalls.cpp. Do not edit.')
    w('')
    w('// Every LibcallImpl an x86 triple or a vector library can make available, in RTLIB::LibcallImpl enum order.')
    w('// The index into this table is a local id; `enum_value` is the LLVM enum value.')
    w('Rtl_Impl_Info :: struct { enum_value: u16; name: string; def: string; }')
    w('RTL_IMPLS :: Rtl_Impl_Info.[')
    for v in used:
        d, n = impls[v]
        w(f'    .{{{v}, "{n}", "{d}"}},')
    w('];')
    w('')
    for s in dict.fromkeys(special + mask):
        w(f'RTL_I_{s} :: {local[by_def[s]]};')
    w('')
    w('// hasVectorMaskArgument')
    w('RTL_VECTOR_MASK_ARG :: u16.[' + ', '.join(str(local[by_def[s]]) for s in mask) + '];')
    w('')
    w('Rtl_Pred :: enum u8 {')
    w('    ALWAYS;')
    for p in sorted(set(PREDICATES.values())):
        w(f'    {p};')
    w('}')
    w('')
    w('// One `if (pred) { for (Impl : LibraryCalls_...) { setAvailable(Impl); setLibcallImplCallingConv(Impl, cc) } }`')
    w('// block of setTargetRuntimeLibcallSets (cc 0: none set): impls[start .. start + count - 1].')
    w('Rtl_Group :: struct { pred: Rtl_Pred; cc: u32; start: u32; count: u32; }')
    for name, groups in sorted(libs.items()):
        flat = []
        rows = []
        for pred, cc, ids in groups:
            rows.append(f'    .{{.{pred}, {cc}, {len(flat)}, {len(ids)}}},')
            flat += [local[x] for x in ids]
        w(f'RTL_{name}_GROUPS :: Rtl_Group.[')
        out.extend(rows)
        w('];')
        w(f'RTL_{name}_IMPLS :: u16.[')
        for k in range(0, len(flat), 20):
            w('    ' + ', '.join(str(x) for x in flat[k:k + 20]) + ',')
        w('];')
        w('')
    w('// RuntimeLibcallsInfo::RuntimeLibcallsInfo: switch (VecLib). cc 0: setAvailable, else setLibcallImplCallingConv.')
    for name, groups in veclibs.items():
        flat = []
        rows = []
        for kind, cc, ids in groups:
            rows.append(f'    .{{.ALWAYS, {cc}, {len(flat)}, {len(ids)}}},')
            flat += [local[x] for x in ids]
        w(f'RTL_VECLIB_{name.upper()}_GROUPS :: Rtl_Group.[')
        out.extend(rows)
        w('];')
        w(f'RTL_VECLIB_{name.upper()}_IMPLS :: u16.[' + ', '.join(str(x) for x in flat) + '];')
    print('\n'.join(out))


def parse_library(block, by_def):
    """The groups of one SystemRuntimeLibrary block: [(pred, cc, [enum values])]; group 0 = SystemAvailableImpls."""
    text = '\n'.join(block)
    assert 'DefaultCC' not in text, 'a default calling convention for x86 libcalls'
    bits = re.search(r'SystemAvailableImpls\(\{(.*?)\}\);', text, re.S).group(1)
    words = [int(x, 16) for x in re.findall(r'0x[0-9a-f]+', bits)]
    always = [k for k in range(len(words) * 64) if words[k // 64] >> (k % 64) & 1]
    groups = [('ALWAYS', 0, always)]
    i = 0
    cur_pred = None
    while i < len(block):
        line = block[i]
        if re.match(r'^    if \(', line):
            cond = line.strip()[4:]
            while not cond.endswith(') {'):
                i += 1
                cond += ' ' + block[i].strip()
            cur_pred = collapse(cond[:-3])
            if cur_pred not in PREDICATES:
                sys.exit(f'unknown libcall predicate: {cur_pred}')
        mm = re.match(r'^\s+static const RTLIB::LibcallImpl LibraryCalls(\w*)\[\] = \{$', line)
        if mm:
            ids = []
            i += 1
            while block[i].strip() != '};':
                ids.append(by_def[re.match(r'\s*RTLIB::impl_(\w+),', block[i]).group(1)])
                i += 1
            # the for loop that follows
            cc = 0
            k = i + 1
            while '}' not in block[k] or 'for (' in block[k]:
                c = re.search(r'setLibcallImplCallingConv\(Impl, ([^)]*)\)', block[k])
                if c:
                    cc = CALLING_CONVS[c.group(1).strip()]
                k += 1
            if mm.group(1) == '':
                # the always-available table: its entries are in the bitset already
                assert set(ids) <= set(always)
            else:
                assert cur_pred is not None
                groups.append((PREDICATES[cur_pred], cc, ids))
            cur_pred = None
            i = k
        i += 1
    return groups


main()
