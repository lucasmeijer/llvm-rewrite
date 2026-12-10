#!/usr/bin/env python3
"""Inventory of impl/jai's fail-loudly sites (NOTES.md "Fail-loudly inventory"; /root/jai_loud_audit, 2026-12).

Finds every `fatal(...)` / `unsupported(...)` / `*_fatal(...)` call in src/ whose message says that something is not
supported / ported / implemented / reproducible (address order), plus the calls of the per-pass helpers that wrap such a
message (pb_unsupported, vp_unported, slp_fail, x86_np, ae_fail), and classifies each by its message:

  a-target  unreachable for x86-64 Linux IR: other targets, scalable vectors / VP / EVL, GPU address spaces, bitcode
  a-flag    reachable only with a non-default option, a printer / debug output, stdin/stdout, profiles we cannot read
  a-llvm    the error LLVM itself reports (report_fatal_error / llvm_unreachable / invalid IR), or an internal assert
  b         heap / pointer address order (NOTES.md "Heap/pointer address order": keep loud)
  c-M / c-L reachable by realistic x86 IR, medium / low likelihood (judged; see OV)

The keyword classes are a first cut; OV (message substrings, first match wins) holds the judgements.

usage: loud_inventory.py [--list CLASS-PREFIX] [--markdown]
"""
import os, re, sys, collections

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src')
KW = re.compile(r'not (yet )?(supported|ported|implemented|handled)|unsupported|unimplemented|not modeled|not reproduced|guess|address order|address-order|todo|not reproducible|Unimplemented', re.I)
HELPERS = {'pb_unsupported': 'default pipeline: {}', 'vp_unported': 'loop-vectorize: {}', 'slp_fail': 'slp-vectorizer: {}',
           'x86_np': 'x86 TTI: {}', 'ae_fail': 'atomic-expand: {}'}
B = r'address order|address-order|pointer order|pointer-order|SmallPtrSet|DenseMap|DenseSet|heap|std::set|std::map|introsort|std::sort|guess|pointer-hash|Type pointer|its output varies|iteration order|pointer address|libstdc\+\+ std::sort'
A_T = r'GPU|AArch64|ARM|Android|XCOFF|AIX|MSVC|Windows|WebAssembly|NVPTX|SystemZ|DXIL|scalable|vscale|EVL|VP intrinsic|VPInterleaveEVL|vp\.|llvm\.vp|bitcode|target triple|only x86|x86-64 only|architecture|operating system|this target|ptrauth|funclet|Scoped EH|cleanupret|catchswitch|target extension|TargetExtType|TTI::instCombineIntrinsic for|RISC-V|ifunc shadow|winehstate|_setjmp3|toc-data|SEH|cfguard|NVVM|hwasan|DirectX|partial reduction|partial sub-reduction|wide-lane|active lane mask|GPU|device code|amdgcn|\.symver|Triple|i128 atomic libcall on Windows|absolute_symbol|wider indices|index widths above|index width differs|address space|addrspace|AAAddressSpace|AANoAliasAddrSpace|struct-typed values|vector function variants|MDNodeMapper|histogram|uncountable early exits|-unified-lto|module asm|ThinLTO|summar|SystemZ|lane % of a non-vector|isTargetIntrinsic'
A_F = r'\(-|^-| -[a-z]|option|stdin|stdout|\'-\'|dot graph|dump|view-|YAML|yaml|remarks|regex|Regex|regular expression|special case list|profile|sample-profile|ext-binary|vtable type|memprof|CS\) context|context-sensitive|PGO|indexed|~|module inliner|InlinerThreshold|FatLTO|pass managers are not|unknown pass name|print<|printing|-print|cost divisor|relocation-model|getIRPGOFuncName|LTO mode'
A_L = r'llvm_unreachable|LLVM reads|LLVM builds invalid|division by zero in LLVM|LLVM writes past|reads freed memory|Unsupported value!|Unimplemented support|Landing Pad is unimplemented|repeat safepoint|gcroot|unsupported GC|Unsupported GC|Unsupported triple for JMC|ModuleAddressSanitizer not implemented|Unsupported terminator for Reg2Mem|fix-irreducible only supports|handling for other EHPads|ControlFlowHub: unsupported terminator|unify-loop-exits: unsupported block terminator|^internal|Unsupported opcode|Unsupported sample profile format|unsupported instruction type during rematerialization|unsupported addrspacecast|Unexpected|unsupported architecture|unsupported operating system|Intrinsic has|65534|more than 6[23] loop levels|Unsupported binary op|unsupported cast in expansion|not supported as a constant expression|unsupported binary op|unsupported block terminator|datalayout: unsupported pointer'
# OVERRIDES: message-substring -> class override (a-target / a-flag / a-llvm / b / c-H / c-M / c-L)
OV = [
 ('LLVM crashes', 'a-llvm'),
 ('GPU', 'a-target'),
 ('AAAddressSpace', 'a-target'), ('AANoAliasAddrSpace', 'a-target'),
 ('attributor: -attributor-', 'a-flag'),
 ('rewriting a call to', 'a-target'),
 ('nan() for this floating-point type', 'a-target'),
 ('x86 TTI: getIntrinsicInstrCost of %', 'a-target'),
 ('getMemIntrinsicInstrCost', 'a-target'),
 ('getTypeBasedIntrinsicInstrCost', 'a-target'),
 ('loop-vectorize: executing', 'c-L'), ('loop-vectorize: widening', 'c-L'),
 ('default pipeline: attributor', 'a-flag'),
 ('Unsupported asm: input constraint', 'a-llvm'),
 ('merging debug locations that need a cloned lexical block', 'c-L'),
 ('call promotion: a callee of another pointer type', 'a-target'),
 ('pre-isel-intrinsic-lowering: % is not supported yet', 'a-target'),
 ("constant folding 'and' of a global's address with a function pointer alignment", 'a-target'),
 ('getMostGenericNoaliasAddrspace', 'a-target'),
 ('convergence control tokens', 'a-target'),
 ('expand-variadics: targets with a VariadicABIInfo', 'a-target'),
 ('msan: the vararg helper for target', 'a-target'),
 ('structurizecfg: skip-uniform-regions', 'a-target'),
 ('expandvp:', 'a-target'),
 ('strided', 'a-target'),
 ('interleaved load costs', 'a-target'), ('interleaved store costs', 'a-target'),
 ('rewrite-statepoints-for-gc: a scalar', 'c-L'),
 ('ValueMapper: mapping metadata with module-level changes', 'c-L'),
 ('known bits of an !absolute_symbol', 'c-L'),
 ('module summary: module asm directive', 'c-L'),
 ('summary YAML: a string', 'a-flag'),
 ('lv_cost.jai:229', 'c-L'),
 ('expand-reductions: profiled functions', 'c-L'),
 ('renaming a uniqued DISubprogram', 'c-L'),
 ('asan: byte-offset memory operands', 'c-L'),
 ('ee-instrument', 'a-flag'),
 ('normalize: printAsOperand', 'a-flag'),
 ('sandbox-vectorizer', 'c-L'),
 ('attributor', 'c-L'),
 ('mergefunc', 'c-L'),
 ('forceattrs', 'a-flag'),
 # medium: -g, C++ EH, default-pipeline passes on plausible shapes
 ('debug record', 'c-M'), ('debug records', 'c-M'), ('#dbg_assign', 'c-M'),
 ('cloneAndReplaceParentScope', 'c-M'),
 ('replacing the type of a uniqued DISubprogram', 'c-M'),
 ('SplitLandingPadPredecessors', 'c-M'), ('splitting landing pad predecessors', 'c-M'),
 ('simple-loop-unswitch: SplitEdge', 'c-M'),
 ('jump-threading: SplitEdge', 'c-M'), ('loop-deletion: SplitEdge', 'c-M'),
 ('foldBranchToCommonDest', 'c-M'),
 ('loop-rotate: remapping a metadata-as-value', 'c-M'),
 ('x86 TTI: getIntrinsicInstrCost of %', 'c-M'), ('getTypeBasedIntrinsicInstrCost', 'c-M'), ('getMemIntrinsicInstrCost', 'c-M'),
 ('loop-vectorize: executing', 'c-M'), ('loop-vectorize: widening', 'c-M'),
 ('getInsertionPointAfterDef of an invoke', 'c-M'),
 ('tryEnforceAlignment of a thread-local', 'c-M'),
 ('combineMetadata: merging two different', 'c-M'),
 ('splitMergedValStore', 'c-M'),
 ('stack-protector: tail-call position', 'c-M'),
 ('LibCallSimplifier: rewriting a call', 'c-M'),
 ('nan() for this floating-point type', 'c-M'),
 ('SCEVExpander: expansion at the end of a block', 'c-M'),
]

AREA = [('pass_builder_pipelines|passes.jai|codegen_pipeline|opt_remarks|scalar_misc_cl|profile_cl|linker|sys_path|regex|llvm_regex|special_case','driver, options, pipelines, remarks'),
 ('^ic_|inst_simplify|inst_props','InstCombine / InstSimplify'),
 ('^slp_','SLPVectorizer'),('^lv_|^vplan','LoopVectorize'),('^tti','X86 TTI cost model'),
 ('^cgp_|atomic_expand|cg_lowering|cg_misc|expand_reductions|pass_stack_protector|hardening_target|pass_dwarf_eh|vp_expand|pass_x86_winehstate|registry_small_passes|pass_safe_stack','llc IR passes (CGP, AtomicExpand, ...)'),
 ('sroa|mem2reg|value_utils|assignment_tracking','SROA / mem2reg / assignment tracking'),
 ('attributor','Attributor'),
 ('^lsr_|scev_expander|loop_|pass_loop|pass_simple_loop|pass_licm|simplify_indvar','loop passes / SCEVExpander / LSR'),
 ('sample_prof|pass_sample|pgo|instrprof|memprof|memory_profile|pass_gcov|pass_instrumentor','profiling / PGO / memprof'),
 ('pass_asan|pass_msan|pass_hwasan|pass_tsan|pass_dfsan|pass_nsan|msan_','sanitizers'),
 ('dbg_records|debuginfo|salvage_debug|coro_debug|pass_strip','debug info utilities'),
 ('^coro|pass_coro','coroutines'),
 ('lower_type_tests|pass_wpd|pass_cfi|module_summary|summary_|pass_function_import|pass_lto_misc','LTO / CFI / WPD / summaries'),
 ('inline_function|pass_partial_inliner|ipo_utils|pass_arg_promotion|function_specialization|call_promotion|pass_merge_functions|module_utils|pass_global_merge|code_extractor|pass_inject|pass_misc_module|pass_utility_module|pass_elim','IPO / inliner / cloning'),
 ('pass_rs4gc|objcarc|pass_objcarc|pass_openmp','GC statepoints / ObjC ARC / OpenMP'),
 ('pass_gvn|pass_newgvn|pass_early_cse|pass_jump_threading|pass_cvp|pass_reassociate|pass_simplifycfg|pass_bdce|pass_div_rem|pass_dfa|pass_mergeicmps|pass_constraint|pass_lower_atomic|pass_lower_matrix|pass_scalarizer|pass_structurizecfg|pass_fix_irreducible|pass_unify|control_flow_utils|pass_load_store|pass_vector_combine|pass_normalize|pass_remark_only|pass_infer|pass_jmc|pass_ee|pass_declare|pass_jump_table|pass_lower_','scalar / vector function passes'),
 ('sandbox','SandboxVectorizer'),
 ('.*','IR core, analyses, utilities')]

STR = re.compile(r'"((?:[^"\\]|\\.)*)"')


def area(f):
    for rx, n in AREA:
        if re.search(rx, f):
            return n


def sites():
    out = []
    for f in sorted(os.listdir(SRC)):
        if not f.endswith('.jai'):
            continue
        txt = open(os.path.join(SRC, f)).read()
        for m in re.finditer(r'\b(fatal\w*|unsupported|\w+_fatal)\s*\(', txt):
            if txt[max(0, m.start() - 3):m.start()].endswith('::'):
                continue
            rest = txt[m.end():m.end() + 400]
            s = STR.search(rest)
            msg = s.group(1) if s else rest.split('\n')[0]
            if not KW.search(msg):
                continue
            if re.match(r'^(loop-vectorize|slp-vectorizer|x86 TTI|default pipeline|atomic-expand): % is not|^simplifycfg: % is', msg):
                continue
            out.append((f, txt.count('\n', 0, m.start()) + 1, msg))
        for h, fmt in HELPERS.items():
            for m in re.finditer(r'\b' + h + r'\(', txt):
                ls = txt.rfind('\n', 0, m.start()) + 1
                if ':: (' in txt[ls:txt.find('\n', m.start())]:
                    continue
                s = STR.search(txt[m.end():m.end() + 300])
                out.append((f, txt.count('\n', 0, m.start()) + 1, fmt.format(s.group(1) if s else '?')))
    return sorted(set(out))


def classify(m):
    if re.search(B, m):
        return 'b'
    c = 'c-L'
    if re.search(A_L, m):
        c = 'a-llvm'
    elif re.search(A_T, m):
        c = 'a-target'
    elif re.search(A_F, m):
        c = 'a-flag'
    for k, v in OV:
        if k in m:
            return v
    return c


def main():
    rows = [(f, l, classify(m), m, area(f)) for f, l, m in sites()]
    cnt = collections.Counter(r[2] for r in rows)
    order = ['a-target', 'a-flag', 'a-llvm', 'b', 'c-M', 'c-L']
    if '--list' in sys.argv:
        p = sys.argv[sys.argv.index('--list') + 1]
        for r in rows:
            if r[2].startswith(p):
                print('%s:%d [%s] %s' % (r[0], r[1], r[2], r[3]))
        return
    if '--markdown' in sys.argv:
        print('| Area | sites | ' + ' | '.join(order) + ' |')
        print('| --- | ---: | ' + ' | '.join('---:' for _ in order) + ' |')
        ar = collections.defaultdict(collections.Counter)
        for r in rows:
            ar[r[4]][r[2]] += 1
        for a, c in sorted(ar.items(), key=lambda t: -sum(t[1].values())):
            print('| %s | %d | %s |' % (a, sum(c.values()), ' | '.join(str(c.get(k, 0)) for k in order)))
        print('| **total** | **%d** | %s |' % (len(rows), ' | '.join('**%d**' % cnt.get(k, 0) for k in order)))
        return
    print(len(rows), dict(sorted(cnt.items())))


if __name__ == '__main__':
    main()
