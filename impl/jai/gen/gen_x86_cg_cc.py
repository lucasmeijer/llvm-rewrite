"""Calling-convention part of gen_x86_cg.py: X86GenCallingConv.inc -> src/cgt_x86_cc.jai.

Each CCAssignFn of the .inc becomes a Jai procedure with the same name, translated statement by statement (the
generated C++ only uses a handful of statement shapes; anything else stops the generator)."""
import re
from gen_x86_cg import rd, LLVM, HEADER, jn, parse_enum, enum_body, write

CC_SUBTARGET = {'hasAVX': 'has_avx', 'hasAVX512': 'has_avx512', 'hasSSE1': 'has_sse1', 'hasSSE2': 'has_sse2',
                'hasX87': 'has_x87', 'is32Bit': 'is_32bit', 'is64Bit': 'is_64bit',
                'isTarget64BitILP32': 'is_target_64bit_ilp32', 'isTargetCygMing': 'is_target_cyg_ming',
                'isTargetDarwin': 'is_target_darwin', 'isTargetMCU': 'is_target_mcu',
                'isTargetUEFI64': 'is_target_uefi64', 'isTargetWin32': 'is_target_win32',
                'isTargetWin64': 'is_target_win64'}

def snake(n):
    return re.sub(r'(?<=[a-z0-9])([A-Z])', r'_\1', n).lower()

def cc_expr(e, generated):
    e = e.replace('State.getMachineFunction().getFunction().getParent()->getModuleFlag("RegCallv4")!=nullptr',
                  'cc_module_has_flag(State, "RegCallv4")')
    e = re.sub(r'State\.getMachineFunction\(\)\.getSubtarget<X86Subtarget>\(\)\.(\w+)\(\)',
               lambda m: 'cc_subtarget_%s(State)' % CC_SUBTARGET[m.group(1)], e)
    e = re.sub(r'State\.getMachineFunction\(\)\.getDataLayout\(\)\.getTypeAllocSize\(EVT\(LocVT\)\.getTypeForEVT\(State\.getContext\(\)\)\)',
               'cc_type_alloc_size(State, LocVT)', e)
    e = re.sub(r'State\.getMachineFunction\(\)\.getDataLayout\(\)\.getABITypeAlign\(EVT\(LocVT\)\.getTypeForEVT\(State\.getContext\(\)\)\)',
               'cc_abi_type_align(State, LocVT)', e)
    e = e.replace('State.getMachineFunction().getSubtarget().getTargetTriple().isWindowsMSVCEnvironment()',
                  'cc_subtarget_is_windows_msvc_environment(State)')
    e = re.sub(r'ArgFlags\.(\w+)\(\)', lambda m: 'isd_arg_flags_%s(ArgFlags)' % snake(m.group(1)), e)
    e = e.replace('State.getCallingConv()', 'cc_calling_conv(State)').replace('State.isVarArg()', 'cc_is_var_arg(State)')
    e = re.sub(r'State\.HandleByVal\(ValNo, ValVT, LocVT, LocInfo, (\d+), Align\((\d+)\), ArgFlags\)',
               r'cc_handle_byval(State, ValNo, ValVT, LocVT, LocInfo, \1, \2, ArgFlags)', e)
    e = re.sub(r'State\.AllocateStack\(\s*([^,]+), Align\((\d+)\), (RegList\d+)\)', r'cc_allocate_stack_shadow(State, \1, \2, \3)', e)
    e = re.sub(r'State\.AllocateStack\(\s*(\d+|cc_type_alloc_size\(State, LocVT\)), Align\((\d+)\)\)', r'cc_allocate_stack(State, \1, \2)', e)
    e = re.sub(r'State\.AllocateStack\(\s*(cc_type_alloc_size\(State, LocVT\)),\s*(cc_abi_type_align\(State, LocVT\))\)',
               r'cc_allocate_stack(State, \1, \2)', e)
    e = re.sub(r'State\.AllocateReg\((\w+(?:::\w+)?), (\w+(?:::\w+)?)\)', r'cc_allocate_reg_shadow(State, \1, \2)', e)
    e = re.sub(r'State\.AllocateReg\(', r'cc_allocate_reg(State, ', e)
    e = re.sub(r'State\.addLoc\(CCValAssign::getReg\(', r'cc_add_loc(State, cc_val_assign_reg(', e)
    e = re.sub(r'State\.addLoc\(CCValAssign::getMem\(', r'cc_add_loc(State, cc_val_assign_mem(', e)
    e = re.sub(r'CCValAssign::(\w+)', r'.\1', e)
    e = re.sub(r'CallingConv::(\w+)', r'CallingConv.\1', e)
    e = re.sub(r'MVT::(\w+)', lambda m: 'MVT.' + jn(m.group(1)), e)
    e = re.sub(r'X86::(\w+)', r'X86.\1', e)
    # calls of CCCustom functions (X86CallingConv.cpp, implemented in xl_cc.jai) take their arguments by reference
    def call(m):
        name = m.group(1)
        if name in generated: return m.group(0)
        return '%s(*ValNo, *ValVT, *LocVT, *LocInfo, *ArgFlags, State)' % name
    e = re.sub(r'\b((?:Ret)?CC_\w+)\(ValNo, ValVT, LocVT, LocInfo, ArgFlags, State\)', call, e)
    if re.search(r'State\.|::|->|nullptr|Align\(|static_cast|getTypeForEVT', e):
        raise Exception('gen_cc: untranslated: ' + e)
    return e

def gen_cc():
    t = rd('X86GenCallingConv.inc')
    cch = open(LLVM + '/include/llvm/IR/CallingConv.h').read()
    ccs = parse_enum(enum_body(cch, r'\n  enum \{'))
    funcs = []
    for m in re.finditer(r'^(?:static )?bool (?:llvm::)?(\w+)\(unsigned ValNo, MVT ValVT,\s*MVT LocVT, CCValAssign::LocInfo LocInfo,\s*ISD::ArgFlagsTy ArgFlags, Type \*OrigTy, CCState &State\) \{\n(.*?)\n\}\n', t, re.M | re.S):
        funcs.append((m.group(1), m.group(2)))
    generated = {f for f, _ in funcs}
    o = [HEADER % 'X86GenCallingConv.inc; include/llvm/IR/CallingConv.h']
    o.append("""// The X86 calling-convention functions (X86CallingConv.td through TableGen), translated statement by statement.
// Each returns true when it could NOT assign the value (LLVM's CCAssignFn). The CCState they work on (Cc_State,
// cc_allocate_reg, cc_add_loc, ...), the ArgFlags accessors and the CCCustom functions of X86CallingConv.cpp
// (CC_X86_64_Pointer, CC_X86_64_I128, ...: arguments by pointer, as LLVM passes them by reference) are in xl_cc.jai.
// The subtarget queries are cc_subtarget_<snake name>(State).

// namespace CallingConv (include/llvm/IR/CallingConv.h)
CallingConv :: struct {
""")
    for n, v in ccs: o.append('    %s :: %d;\n' % (n, v))
    o.append('}\n\n')
    for name, body in funcs:
        o.append('%s :: (ValNo_: u32, ValVT_: MVT, LocVT_: MVT, LocInfo_: CC_Loc_Info, ArgFlags_: Isd_Arg_Flags, OrigTy: Type_Id, State: *Cc_State) -> bool {\n' % name)
        o.append('    ValNo := ValNo_; ValVT := ValVT_; LocVT := LocVT_; LocInfo := LocInfo_; ArgFlags := ArgFlags_;\n')
        o.append('    Reg: u32;\n')
        lines = body.split('\n')
        k = 0
        pend_close = []   # indentation of single-statement ifs / elses awaiting a closing brace
        while k < len(lines):
            ln = lines[k].rstrip()
            k += 1
            if not ln.strip():
                continue
            ind = ln[:len(ln) - len(ln.lstrip())]
            st = ln.strip()
            while re.match(r'(\} )?(else )?if \(', st) and st.count('(') > st.count(')'):
                st += ' ' + lines[k].strip(); k += 1
            while st.startswith('int64_t') and not st.endswith(';'):
                st += ' ' + lines[k].strip(); k += 1
            m = re.match(r'static const MCPhysReg (\w+)\[\] = \{$', st)
            if m:
                regs = []
                while not lines[k].strip().startswith('};'):
                    regs.append(lines[k].strip()); k += 1
                k += 1
                o.append('%s%s :: u16.[%s];\n' % (ind, m.group(1), cc_expr(' '.join(regs), generated)))
                continue
            m = re.match(r'if \(MCRegister Reg = (.*)\) \{$', st)
            if m:
                o.append('%sReg = %s;\n%sif Reg {\n' % (ind, cc_expr(m.group(1), generated), ind)); continue
            m = re.match(r'int64_t (\w+) = (.*);$', st)
            if m:
                o.append('%s%s := %s;\n' % (ind, m.group(1), cc_expr(m.group(2), generated))); continue
            m = re.match(r'(\}?\s*(?:else )?if) \((.*)\)( \{)?$', st)
            if m:
                o.append('%s%s %s {\n' % (ind, m.group(1), cc_expr(m.group(2), generated)))
                if not m.group(3): pend_close.append(ind)
                continue
            if st == 'else':
                o.append('%selse {\n' % ind); pend_close.append(ind); continue
            if st.startswith('return true; // CC didn'): st = 'return true;'
            o.append('%s%s\n' % (ind, cc_expr(st, generated)))
            if pend_close and st.endswith(';'):
                o.append('%s}\n' % pend_close.pop())
        o.append('}\n\n')
    write('cgt_x86_cc.jai', ''.join(o))
