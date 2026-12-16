#!/usr/bin/env python3
"""Generate impl/jai/src/cgt_x86_sched_model.jai: the X86 machine scheduling model tables the machine scheduler
(TargetSchedModel) reads, from llvm-tblgen -gen-subtarget's X86GenSubtargetInfo.inc, for SandyBridgeModel (the model
of the default CPUs "generic" and "x86-64", X86.td). Keeps LLVM's numbering (sched class ids = MCInstrDesc
SchedClass, processor resource indices, X86WriteProcResTable / X86WriteLatencyTable / X86ReadAdvanceTable indices).

The MachineInstr variant resolution (X86GenSubtargetInfo::resolveSchedClass, the `getProcessorID() == 13` cases) is
translated predicate by predicate; an unknown predicate shape makes the script fail.

Usage: python3 impl/jai/gen/gen_x86_sched_model.py [--tblgen PATH] > impl/jai/src/cgt_x86_sched_model.jai
"""
import os, re, subprocess, sys, tempfile

LLVM = '/opt/llvm-project-23.1.5/llvm'
TBLGEN = '/persistent/llvm-rewrite/llvm-assert-src/build/bin/llvm-tblgen'
MODEL = 'SandyBridgeModel'
CPUID = None

args = sys.argv[1:]
while args:
    a = args.pop(0)
    if a == '--tblgen': TBLGEN = args.pop(0)
    elif a == '--inc': INC = args.pop(0)

def gen_inc():
    out = os.path.join(tempfile.mkdtemp(), 'X86GenSubtargetInfo.inc')
    subprocess.check_call([TBLGEN, '-gen-subtarget', '-I', os.path.join(LLVM, 'include'), '-I',
                           os.path.join(LLVM, 'lib/Target/X86'), os.path.join(LLVM, 'lib/Target/X86/X86.td'),
                           '-o', out])
    return open(out).read()

src = gen_inc()

def block(start_pat, end_pat='\n};'):
    i = src.index(start_pat)
    j = src.index(end_pat, i)
    return src[i:j]

# ---- model parameters
m = re.search(r'\{ // ' + MODEL + r'\n(.*?)\n  \},', src, re.S)
params = m.group(1).split('\n')
def pval(k):
    for l in params:
        if '// ' + k in l:
            v = l.strip().split(',')[0]
            return v
    raise Exception(k)
issue_width = int(pval('IssueWidth'))
micro_op_buffer = int(pval('MicroOpBufferSize'))
loop_micro_op_buffer = int(pval('LoopMicroOpBufferSize'))
load_latency = int(pval('LoadLatency'))
mispredict = int(pval('MispredictPenalty'))
cpuid = int(pval('Processor ID'))
post_ra = pval('PostRAScheduler') == 'true'
complete = pval('CompleteModel') == 'true'
high_latency = 10  # MCSchedModel::DefaultHighLatency
for l in params:
    if 'HighLatency' in l and 'Default' not in l:
        high_latency = int(l.strip().split(',')[0])

# ---- processor resources
b = block('static const unsigned ' + MODEL + 'ProcResourceSubUnits[] = {')
subunits = [int(x) for x in re.findall(r'(\d+),', re.sub(r'//[^\n]*', '', b.split('{', 1)[1]))]
b = block('static const llvm::MCProcResourceDesc ' + MODEL + 'ProcResources[] = {')
res = []
for mm in re.finditer(r'\{"(\w+)",\s*(\d+),\s*(\d+),\s*(-?\d+),\s*(nullptr|0|' + MODEL + r'ProcResourceSubUnits \+ (\d+))\}', b):
    name, nunits, sup, buf, sub, subidx = mm.groups()
    res.append((name, int(nunits), int(sup), int(buf), int(subidx) if subidx else -1))

# ---- sched classes
b = block('static const llvm::MCSchedClassDesc ' + MODEL + 'SchedClasses[] = {')
classes = []
for l in b.split('\n')[1:]:
    mm = re.match(r'\s*\{DBGFIELD\([^)]*\)\s*(\d+), (true|false), (true|false), (true|false),\s*(\d+), (\d+),\s*(\d+), (\d+),\s*(\d+), (\d+)\}', l)
    if not mm: continue
    g = mm.groups()
    classes.append((int(g[0]), g[1] == 'true', g[2] == 'true', g[3] == 'true') + tuple(int(x) for x in g[4:]))

def table(name, n):
    b = block('extern const llvm::' + name)
    rows = []
    for l in b.split('\n')[1:]:
        mm = re.match(r'\s*\{\s*(-?\d+),\s*(-?\d+)(?:,\s*(-?\d+))?\s*\}', l)
        if mm: rows.append(tuple(int(x) for x in mm.groups() if x is not None))
    return rows
wpr = table('MCWriteProcResEntry X86WriteProcResTable[]', 3)
wlat = table('MCWriteLatencyEntry X86WriteLatencyTable[]', 2)
radv = table('MCReadAdvanceEntry X86ReadAdvanceTable[]', 3)

# ---- MachineInstr variant resolution for this model
i = src.index('::resolveSchedClass(unsigned SchedClass, const MachineInstr *MI, const TargetSchedModel *SchedModel)')
j = src.index('} // X86GenSubtargetInfo::resolveSchedClass', i)
body = src[i:j]
cases = []
for mm in re.finditer(r'  case (\d+): // (\S+)\n(.*?)(?=\n  case \d+:|\n  \};|\n  default)', body, re.S):
    num, name, cb = mm.groups()
    k = cb.find('getProcessorID() == %d)' % cpuid)
    if k < 0: continue
    sub = cb[k:]
    end = sub.index('\n    }')
    sub = sub[:end]
    rules = []
    for r in re.finditer(r'if \((.*?)\)\n\s*return (\d+); // (\S+)', sub, re.S):
        cond, ret, rname = r.groups()
        c = ' '.join(cond.split())
        c = c.strip()
        def balanced(t):
            d = 0
            for k, ch in enumerate(t):
                d += (ch == '(') - (ch == ')')
                if d == 0 and k < len(t) - 1: return False
            return True
        while c.startswith('(') and c.endswith(')') and balanced(c): c = c[1:-1].strip()
        mm2 = re.fullmatch(r'MI->getOperand\((\d+)\)\.getReg\(\) == MI->getOperand\((\d+)\)\.getReg\(\)', c)
        if mm2:
            rules.append(('regeq', int(mm2.group(1)), int(mm2.group(2)), int(ret), rname)); continue
        mm2 = re.fullmatch(r'MI->getOperand\((\d+)\)\.getImm\(\) == X86::(COND_\w+) \|\| MI->getOperand\((\d+)\)\.getImm\(\) == X86::(COND_\w+)', c)
        if mm2:
            rules.append(('immin', int(mm2.group(1)), [mm2.group(2), mm2.group(4)], int(ret), rname)); continue
        raise Exception('unknown predicate in case %s: %s' % (num, c))
    dflt = re.search(r'\n\s*return (\d+); // (\S+)\s*$', sub)
    cases.append((int(num), name, rules, int(dflt.group(1)), dflt.group(2)))

o = []
o.append('// Generated by impl/jai/gen/gen_x86_sched_model.py from llvm-tblgen -gen-subtarget (X86GenSubtargetInfo.inc);')
o.append('// do not edit. %s (processor id %d): MCSchedModel fields, processor resources, sched classes, the' % (MODEL, cpuid))
o.append('// X86 write-proc-res / write-latency / read-advance tables, and the MachineInstr variant resolution.')
o.append('')
o.append('X86_SCHED_MODEL :: struct {')
o.append('    ISSUE_WIDTH :: %d;' % issue_width)
o.append('    MICRO_OP_BUFFER_SIZE :: %d;' % micro_op_buffer)
o.append('    LOOP_MICRO_OP_BUFFER_SIZE :: %d;' % loop_micro_op_buffer)
o.append('    LOAD_LATENCY :: %d;' % load_latency)
o.append('    HIGH_LATENCY :: %d;' % high_latency)
o.append('    MISPREDICT_PENALTY :: %d;' % mispredict)
o.append('    POST_RA_SCHEDULER :: %s;' % ('true' if post_ra else 'false'))
o.append('    COMPLETE_MODEL :: %s;' % ('true' if complete else 'false'))
o.append('    PROCESSOR_ID :: %d;' % cpuid)
o.append('    NUM_PROC_RESOURCES :: %d;' % len(res))
o.append('    NUM_SCHED_CLASSES :: %d;' % len(classes))
o.append('    INVALID_NUM_MICRO_OPS :: 8191;')
o.append('    VARIANT_NUM_MICRO_OPS :: 8190;')
o.append('}')
o.append('X86_SCHED_NUM_PROC_RESOURCES :: %d;' % len(res))
o.append('')
o.append('Mc_Proc_Resource_Desc :: struct { name: string; num_units: u32; super_idx: u32; buffer_size: s32; sub_units_idx: s32; }')
o.append('// SubUnitsIdxBegin: index into X86_SCHED_SUB_UNITS (-1 = nullptr)')
o.append('X86_SCHED_SUB_UNITS :: u32.[%s];' % ', '.join(str(x) for x in subunits))
o.append('X86_SCHED_PROC_RESOURCES :: Mc_Proc_Resource_Desc.[')
for r in res:
    o.append('    .{"%s", %d, %d, %d, %d},' % r)
o.append('];')
o.append('')
o.append('Mc_Sched_Class_Desc :: struct { num_micro_ops: u16; begin_group: bool; end_group: bool; retire_ooo: bool;')
o.append('    write_proc_res_idx: u16; num_write_proc_res_entries: u16; write_latency_idx: u16; num_write_latency_entries: u16;')
o.append('    read_advance_idx: u16; num_read_advance_entries: u16; }')
o.append('X86_SCHED_CLASSES :: Mc_Sched_Class_Desc.[')
line = []
for c in classes:
    line.append('.{%d,%s,%s,%s,%d,%d,%d,%d,%d,%d}' % (c[0], 'true' if c[1] else 'false', 'true' if c[2] else 'false',
                                                  'true' if c[3] else 'false', c[4], c[5], c[6], c[7], c[8], c[9]))
    if len(line) == 6:
        o.append('    ' + ', '.join(line) + ','); line = []
if line: o.append('    ' + ', '.join(line) + ',')
o.append('];')
o.append('')
def flat(name, typ, rows):
    o.append('%s :: %s.[' % (name, typ))
    vals = [str(v) for r in rows for v in r]
    for k in range(0, len(vals), 24):
        o.append('    ' + ', '.join(vals[k:k+24]) + ',')
    o.append('];')
o.append('// MCWriteProcResEntry {ProcResourceIdx, ReleaseAtCycle, AcquireAtCycle}, flattened by 3')
flat('X86_WRITE_PROC_RES', 's32', wpr)
o.append('// MCWriteLatencyEntry {Cycles, WriteResourceID}, flattened by 2')
flat('X86_WRITE_LATENCY', 's32', wlat)
o.append('// MCReadAdvanceEntry {UseIdx, WriteResourceID, Cycles}, flattened by 3')
flat('X86_READ_ADVANCE', 's32', radv)
o.append('')
o.append('// X86GenSubtargetInfo::resolveSchedClass for this model: the variant class `sc` of `m` -> a concrete class')
o.append('x86_resolve_sched_class :: (sc: u32, m: Mi) -> u32 {')
o.append('    if sc == {')
for num, name, rules, dflt, dname in cases:
    o.append('        case %d; // %s' % (num, name))
    for r in rules:
        if r[0] == 'regeq':
            o.append('            if mi_op(m, %d).reg == mi_op(m, %d).reg return %d; // %s' % (r[1], r[2], r[3], r[4]))
        else:
            o.append('            { imm := mi_op(m, %d).imm; if %s return %d; } // %s' % (
                r[1], ' || '.join('imm == X86.%s' % cc for cc in r[2]), r[3], r[4]))
    o.append('            return %d; // %s' % (dflt, dname))
o.append('    }')
o.append('    return 0;   // no variant for this model: invalid')
o.append('}')
print('\n'.join(o))
