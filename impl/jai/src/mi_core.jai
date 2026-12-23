// Machine IR core: MachineFunction, MachineBasicBlock, MachineInstr, MachineOperand, MachineMemOperand,
// MachineRegisterInfo (vregs, use/def lists), MachineFrameInfo, MachineConstantPool, MachineJumpTableInfo and
// X86MachineFunctionInfo, as flat tables (DESIGN.md "Backend / Machine IR").
// Ported from llvm/include/llvm/CodeGen/{MachineFunction,MachineBasicBlock,MachineInstr,MachineOperand,
// MachineMemOperand,MachineRegisterInfo,MachineFrameInfo}.h and llvm/lib/CodeGen/{MachineFunction,
// MachineBasicBlock,MachineInstr,MachineOperand,MachineRegisterInfo,MachineFrameInfo}.cpp.
//
// One machine function exists at a time: the global `mfn` (codegen runs function by function, as llc does).
// Ids are u32 indices into mfn's tables; MI_NONE marks "none". Erased instructions/blocks keep their rows (flag
// `erased`) so ids stay stable.

Mbb :: u32;   // index into mfn.blocks
Mi  :: u32;   // index into mfn.instrs
Mo  :: u32;   // index into mfn.operands
MI_NONE :: cast(u32) 0xFFFF_FFFF;

// llvm::Register: 0 = no register, physical registers 1..2^30-1 (the target's enum, cgt_*), stack slots
// 2^30.., virtual registers 2^31 | index.
Mreg :: u32;
MREG_NONE :: cast(Mreg) 0;
MREG_VIRTUAL_FLAG :: cast(u32) 0x8000_0000;
mreg_is_virtual  :: inline (r: Mreg) -> bool { return (r & MREG_VIRTUAL_FLAG) != 0; }
mreg_is_physical :: inline (r: Mreg) -> bool { return r != 0 && r < 0x4000_0000; }
mreg_virt_index  :: inline (r: Mreg) -> u32  { return r & ~MREG_VIRTUAL_FLAG; }
mreg_from_virt_index :: inline (i: u32) -> Mreg { return i | MREG_VIRTUAL_FLAG; }

// ---------------------------------------------------------------- operands

// MachineOperand::MachineOperandType, same order
Mo_Kind :: enum u8 {
    REGISTER; IMMEDIATE; CIMMEDIATE; FP_IMMEDIATE; MBB; FRAME_INDEX; CONSTANT_POOL_INDEX; TARGET_INDEX;
    JUMP_TABLE_INDEX; EXTERNAL_SYMBOL; GLOBAL_ADDRESS; BLOCK_ADDRESS; REGISTER_MASK; REGISTER_LIVE_OUT; METADATA;
    MC_SYMBOL; CFI_INDEX; INTRINSIC_ID; PREDICATE; SHUFFLE_MASK; DBG_INSTR_REF; LANE_MASK;
}

// register operand flags (MachineOperand's IsDef, IsImp, IsDeadOrKill, IsUndef, ... bits; RegState in
// MachineInstrBuilder.h uses the same meanings)
MO_DEF            :: cast(u16) 0x0001;
MO_IMPLICIT       :: cast(u16) 0x0002;
MO_KILL           :: cast(u16) 0x0004;
MO_DEAD           :: cast(u16) 0x0008;
MO_UNDEF          :: cast(u16) 0x0010;
MO_EARLY_CLOBBER  :: cast(u16) 0x0020;
MO_INTERNAL_READ  :: cast(u16) 0x0040;
MO_DEBUG          :: cast(u16) 0x0080;
MO_RENAMABLE      :: cast(u16) 0x0100;
MO_IMPLICIT_DEF   :: MO_IMPLICIT | MO_DEF;

Mach_Operand :: struct {
    // (field order: 72 bytes with no padding holes; was 80)
    kind:         Mo_Kind;
    tied_to:      u8;       // REGISTER: index of the tied operand + 1, 0 = not tied
    flags:        u16;
    sub_reg:      u16;      // REGISTER: subregister index (target enum), 0 = none
    target_flags: u32;      // MO_* target flags (X86II::MO_GOTPCREL, ...)
    parent:       Mi = MI_NONE;
    reg:          Mreg;     // REGISTER, REGISTER_LIVE_OUT n/a
    value:        u32 = NONE;   // GLOBAL_ADDRESS / BLOCK_ADDRESS / CIMMEDIATE / FP_IMMEDIATE: IR Value_Id;
                                // BLOCK_ADDRESS: the blockaddress constant; METADATA: Md_Id
    // MachineRegisterInfo use/def list (REGISTER only): LLVM's order (defs at the front, uses at the back).
    reg_prev:     Mo = MI_NONE;
    reg_next:     Mo = MI_NONE;
    imm:          s64;      // IMMEDIATE value; offset of GLOBAL_ADDRESS/EXTERNAL_SYMBOL/CONSTANT_POOL_INDEX/
                            // TARGET_INDEX/BLOCK_ADDRESS
    index:        s64;      // FRAME_INDEX, CONSTANT_POOL_INDEX, JUMP_TABLE_INDEX, TARGET_INDEX, CFI_INDEX,
                            // INTRINSIC_ID, PREDICATE, DBG_INSTR_REF (instr number), MBB (block id),
                            // REGISTER_MASK (index into mfn.reg_masks)
    index2:       s64;      // DBG_INSTR_REF operand number
    sym:          string;   // EXTERNAL_SYMBOL / MC_SYMBOL name
}

// ---------------------------------------------------------------- memory operands

MMO_LOAD             :: cast(u16) 1;
MMO_STORE            :: cast(u16) 2;
MMO_VOLATILE         :: cast(u16) 4;
MMO_NON_TEMPORAL     :: cast(u16) 8;
MMO_DEREFERENCEABLE  :: cast(u16) 16;
MMO_INVARIANT        :: cast(u16) 32;
MMO_TARGET_FLAG1     :: cast(u16) 64;
MMO_TARGET_FLAG2     :: cast(u16) 128;
MMO_TARGET_FLAG3     :: cast(u16) 256;
MMO_TARGET_FLAG4     :: cast(u16) 512;

// PseudoSourceValue kinds (PseudoSourceValue::PSVKind) plus IR_VALUE / NONE
Mmo_Ptr_Kind :: enum u8 {
    NONE; IR_VALUE; STACK; GOT; JUMP_TABLE; CONSTANT_POOL; FIXED_STACK; GLOBAL_VALUE_CALL_ENTRY;
    EXTERNAL_SYMBOL_CALL_ENTRY;
}

// LLT (the memory type MIR prints: s32, p0, <4 x s32>)
Llt_Kind :: enum u8 { INVALID; SCALAR; POINTER; VECTOR_SCALAR; VECTOR_POINTER; }
Llt :: struct {
    kind:      Llt_Kind;
    bits:      u32;   // scalar / element size in bits
    elems:     u32;   // vectors
    scalable:  bool;
    addrspace: u32;   // pointers
}
llt_scalar :: (bits: u32) -> Llt { r: Llt; r.kind = .SCALAR; r.bits = bits; return r; }
llt_pointer :: (addrspace: u32, bits: u32) -> Llt { r: Llt; r.kind = .POINTER; r.bits = bits; r.addrspace = addrspace; return r; }

Mach_Mem_Operand :: struct {
    flags:       u16;
    ptr_kind:    Mmo_Ptr_Kind;
    ptr_value:   Value_Id = NONE;   // IR_VALUE / GLOBAL_VALUE_CALL_ENTRY
    ptr_fi:      s32;               // FIXED_STACK
    ptr_sym:     string;            // EXTERNAL_SYMBOL_CALL_ENTRY
    offset:      s64;
    addrspace:   u32;
    mem_ty:      Llt;               // invalid = unknown size
    size_unknown: bool;
    base_align_log2: u8;
    // AAMDNodes and !range
    tbaa, tbaa_struct, scope, noalias: Md_Id = NONE;
    ranges:      Md_Id = NONE;
    sync_scope:  u8;                // 0 = singlethread, 1 = system (SyncScope::ID)
    ordering:    u8;                // AtomicOrdering (0 = NotAtomic)
    failure_ordering: u8;
}

// ---------------------------------------------------------------- instructions

// MachineInstr::MIFlag
MIF_FRAME_SETUP     :: cast(u32) 1 << 0;
MIF_FRAME_DESTROY   :: cast(u32) 1 << 1;
MIF_BUNDLED_PRED    :: cast(u32) 1 << 2;
MIF_BUNDLED_SUCC    :: cast(u32) 1 << 3;
MIF_FM_NO_NANS      :: cast(u32) 1 << 4;
MIF_FM_NO_INFS      :: cast(u32) 1 << 5;
MIF_FM_NSZ          :: cast(u32) 1 << 6;
MIF_FM_ARCP         :: cast(u32) 1 << 7;
MIF_FM_CONTRACT     :: cast(u32) 1 << 8;
MIF_FM_AFN          :: cast(u32) 1 << 9;
MIF_FM_REASSOC      :: cast(u32) 1 << 10;
MIF_NO_UWRAP        :: cast(u32) 1 << 11;
MIF_NO_SWRAP        :: cast(u32) 1 << 12;
MIF_IS_EXACT        :: cast(u32) 1 << 13;
MIF_NO_FP_EXCEPT    :: cast(u32) 1 << 14;
MIF_NO_MERGE        :: cast(u32) 1 << 15;
MIF_UNPREDICTABLE   :: cast(u32) 1 << 16;
MIF_NO_CONVERGENT   :: cast(u32) 1 << 17;
MIF_NON_NEG         :: cast(u32) 1 << 18;
MIF_DISJOINT        :: cast(u32) 1 << 19;
MIF_NO_USWRAP       :: cast(u32) 1 << 20;
MIF_SAME_SIGN       :: cast(u32) 1 << 21;
MIF_IN_BOUNDS       :: cast(u32) 1 << 22;
MIF_LRSPLIT         :: cast(u32) 1 << 23;

Mach_Instr :: struct {
    opcode:    u32;              // target opcode (cgt_* enum; TargetOpcode values first)
    parent:    Mbb = MI_NONE;
    prev:      Mi = MI_NONE;
    next:      Mi = MI_NONE;
    ops_start: u32;              // operands live in mfn.operands[ops_start .. ops_start+num_ops)
    num_ops:   u32;
    ops_cap:   u32;
    flags:     u32;              // MIF_*
    debug_loc: Md_Id = NONE;     // DILocation
    mem_ops:   [..] u32;         // indices into mfn.mem_operands, in order
    pre_sym, post_sym: string;   // pre-/post-instr symbols
    instr_num: u32;              // debug-instr-number (0 = none)
    erased:    bool;
}

// ---------------------------------------------------------------- blocks

Mbb_Live_In :: struct { reg: Mreg; lane_mask: u64 = 0xFFFF_FFFF_FFFF_FFFF; }

Mach_Block :: struct {
    number:      s32 = -1;
    ir_block:    Value_Id = NONE;
    first:       Mi = MI_NONE;
    last:        Mi = MI_NONE;
    prev:        Mbb = MI_NONE;    // layout order
    next:        Mbb = MI_NONE;
    succs:       [..] Mbb;
    succ_probs:  [..] u32;         // BranchProbability numerators over 1<<31; empty when unknown (LLVM's Probs)
    preds:       [..] Mbb;
    live_ins:    [..] Mbb_Live_In;
    align_log2:  u8;
    max_bytes_for_alignment: u32;
    is_eh_pad:   bool;
    is_eh_scope_entry: bool;
    is_eh_funclet_entry: bool;
    is_cleanup_funclet_entry: bool;
    is_landing_pad: bool;
    machine_block_address_taken: bool;
    address_taken_ir_block: Value_Id = NONE;   // blockaddress target
    is_inline_asm_br_indirect_target: bool;
    label_must_be_emitted: bool;
    is_begin_section, is_end_section: bool;
    call_frame_size: u32;
    erased:      bool;
}

// ---------------------------------------------------------------- MachineRegisterInfo

Vreg_Info :: struct {
    rc:          u32 = NONE;     // register class id (cgt_*); NONE = generic/no class
    name:        string;         // named vregs (%name)
    hint_type:   u32;
    hint_reg:    Mreg;           // preferred register (first allocation hint)
    hints:       [..] Mreg;      // MRI RegAllocHints' whole vector (when non-empty, hints[0] == hint_reg;
                                 // ra_greedy_base.jai mri_add_reg_allocation_hint & co.)
    head:        Mo = MI_NONE;   // use/def list head
    tail:        Mo = MI_NONE;
}

// ---------------------------------------------------------------- MachineFrameInfo

Mach_Frame_Object :: struct {
    sp_offset:     s64;
    size:          s64;          // -1 = variable sized (LLVM's ~0ULL)
    align_log2:    u8;
    is_immutable:  bool;
    is_spill_slot: bool;
    is_stat_sp:    bool;
    is_aliased:    bool;
    is_preallocated: bool;
    is_variable_sized: bool;
    is_dead:       bool;
    stack_id:      u8;
    ssp_layout:    u8;
    alloca:        Value_Id = NONE;
    callee_saved_frame: bool;    // isCalleeSavedObjectIndex bookkeeping (CSI)
}

Callee_Saved_Info :: struct {
    reg:              Mreg;
    frame_idx:        s32;
    dst_reg:          Mreg;
    spilled_to_reg:   bool;
    restored:         bool = true;
}

Mach_Frame_Info :: struct {
    objects:              [..] Mach_Frame_Object;   // fixed objects first: FI = index - num_fixed_objects
    num_fixed_objects:    s32;
    stack_size:           u64;
    offset_adjustment:    s64;
    max_align_log2:       u8;
    adjusts_stack:        bool;
    has_calls:            bool;
    stack_protector_idx:  s32 = -1;
    function_context_idx: s32 = -1;
    max_call_frame_size:  u32 = 0xFFFF_FFFF;
    cv_bytes_of_callee_saved_registers: u32;
    has_opaque_sp_adjustment: bool;
    has_va_start:         bool;
    has_must_tail_in_var_arg_func: bool;
    has_tail_call:        bool;
    frame_address_taken:  bool;
    return_address_taken: bool;
    has_stack_map:        bool;
    has_patch_point:      bool;
    has_copy_implicit_def: bool;
    csi:                  [..] Callee_Saved_Info;
    csi_valid:            bool;
    local_frame_size:     s64;
    save_point:           Mbb = MI_NONE;    // shrink-wrapping: MachineFrameInfo save / restore points (one each)
    restore_point:        Mbb = MI_NONE;
    local_frame_max_align_log2: u8;
    use_local_stack_allocation_block: bool;
    stack_realignable:    bool = true;
    force_realign:        bool;
    savepoints, restorepoints: [..] Mbb;
}

// ---------------------------------------------------------------- constant pool / jump tables

Mach_Constant_Pool_Entry :: struct { value: Value_Id; align_log2: u8; }

// MachineJumpTableInfo::JTEntryKind
Jt_Entry_Kind :: enum u8 { BLOCK_ADDRESS; GP_REL64_BLOCK_ADDRESS; GP_REL32_BLOCK_ADDRESS; LABEL_DIFFERENCE32; LABEL_DIFFERENCE64; INLINE; CUSTOM32; }
Mach_Jump_Table :: struct { blocks: [..] Mbb; }

// ---------------------------------------------------------------- X86MachineFunctionInfo (the fields MIR prints
// and the backend reads; X86MachineFunctionInfo.h)

X86_Mf_Info :: struct {
    callee_saved_frame_size:      u32;
    bytes_to_pop_on_return:       u32;
    return_addr_index:            s32;
    frame_addr_index:             s32;
    tc_return_addr_delta:         s32;
    sret_return_reg:              Mreg;
    varargs_frame_index:          s32;
    reg_save_frame_index:         s32;
    varargs_gp_offset:            u32;
    varargs_fp_offset:            u32;
    arg_area_size:                u32;
    force_frame_pointer:          bool;
    has_push_sequences:           bool;
    restore_bp:                   bool;
    has_dynamic_alloca:           bool;
    has_preallocated_call:        bool;
    has_win_alloca:               bool;
    uses_red_zone:                bool;
    amx_prog_model:               u8;    // 0 = None
}

// ---------------------------------------------------------------- the function

// MachineFunctionProperties::Property
MFP_IS_SSA                :: cast(u32) 1 << 0;
MFP_NO_PHIS               :: cast(u32) 1 << 1;
MFP_TRACKS_LIVENESS       :: cast(u32) 1 << 2;
MFP_NO_VREGS              :: cast(u32) 1 << 3;
MFP_FAILED_ISEL           :: cast(u32) 1 << 4;
MFP_LEGALIZED             :: cast(u32) 1 << 5;
MFP_REG_BANK_SELECTED     :: cast(u32) 1 << 6;
MFP_SELECTED              :: cast(u32) 1 << 7;
MFP_TIED_OPS_REWRITTEN    :: cast(u32) 1 << 8;
MFP_FAILS_VERIFICATION    :: cast(u32) 1 << 9;
MFP_FAILED_REG_ALLOC      :: cast(u32) 1 << 10;
MFP_TRACKS_DEBUG_USER_VALUES :: cast(u32) 1 << 11;

Machine_Function :: struct {
    ir_func:        Value_Id = NONE;
    name:           string;
    function_number: s32;
    properties:     u32;
    align_log2:     u8;
    exposes_returns_twice: bool;
    has_inline_asm: bool;
    has_win_cfi:    bool;
    has_fake_uses:  bool;
    calls_eh_return: bool;
    calls_unwind_init: bool;
    has_eh_cont_target: bool;
    has_eh_scopes:  bool;
    has_eh_funclets: bool;
    is_outlined:    bool;
    use_debug_instr_ref: bool;
    debug_instr_number_counter: u32 = 1;

    blocks:         [..] Mach_Block;
    first_block:    Mbb = MI_NONE;    // layout list
    last_block:     Mbb = MI_NONE;
    numbering:      [..] Mbb;         // MBBNumbering: number -> block (MI_NONE for holes)

    instrs:         [..] Mach_Instr;
    operands:       [..] Mach_Operand;
    mem_operands:   [..] Mach_Mem_Operand;
    reg_masks:      [..] [] u32;      // REGISTER_MASK operands point here (index)

    // MachineRegisterInfo
    vregs:          [..] Vreg_Info;   // %N = vregs[N]
    phys_heads:     [..] Mo;          // use/def list head per physical register (grown on demand)
    phys_tails:     [..] Mo;
    live_ins:       [..] struct { phys: Mreg; virt: Mreg; };   // MRI LiveIns (function arguments)
    reserved_regs_frozen: bool;

    frame:          Mach_Frame_Info;
    constant_pool:  [..] Mach_Constant_Pool_Entry;
    jt_entry_kind:  Jt_Entry_Kind;
    jump_tables:    [..] Mach_Jump_Table;
    x86:            X86_Mf_Info;
    frame_insts:    [..] Mc_Cfi;      // MachineFunction::getFrameInstructions (CFI_INDEX operands)
}

mfn: Machine_Function;   // the current machine function ("mf" is taken by MergeFunctions)
// The current machine function's small per-row arrays (block succs/preds/live-ins, instruction memoperand lists,
// vreg hint lists): a bump arena emptied by mf_reset, instead of a malloc and a free per row and function.
mf_arena: Arena;

// MachineFunction::init for a new function (the previous one's tables are dropped).
mf_reset :: (ir_func: Value_Id, name: string, function_number: s32) {
    // The rows' small arrays live in mf_arena (set by mbb_create, mi_create, mri_create_vreg) and go with it; one
    // that got another allocator (array_reset keeps it; a [..] assigned whole) is freed here as before.
    for * mfn.blocks {
        if it.succs.allocator.proc != arena_proc array_free(it.succs);
        if it.succ_probs.allocator.proc != arena_proc array_free(it.succ_probs);
        if it.preds.allocator.proc != arena_proc array_free(it.preds);
        if it.live_ins.allocator.proc != arena_proc array_free(it.live_ins);
    }
    for * mfn.instrs if it.mem_ops.allocator.proc != arena_proc array_free(it.mem_ops);
    for * mfn.vregs if it.hints.allocator.proc != arena_proc array_free(it.hints);
    for * mfn.jump_tables array_free(it.blocks);
    arena_reset_keep(*mf_arena);
    // The function-sized tables keep their memory for the next function (count = 0): growing them again from 8
    // rows, with a realloc copy per doubling, was ~1.5% of llc. The rows' own arrays were freed above.
    Kept :: struct {
        blocks: type_of(mfn.blocks); numbering: type_of(mfn.numbering); instrs: type_of(mfn.instrs);
        operands: type_of(mfn.operands); mem_operands: type_of(mfn.mem_operands); reg_masks: type_of(mfn.reg_masks);
        vregs: type_of(mfn.vregs); phys_heads: type_of(mfn.phys_heads); phys_tails: type_of(mfn.phys_tails);
        live_ins: type_of(mfn.live_ins); objects: type_of(mfn.frame.objects); csi: type_of(mfn.frame.csi);
        savepoints: type_of(mfn.frame.savepoints); restorepoints: type_of(mfn.frame.restorepoints);
        constant_pool: type_of(mfn.constant_pool); jump_tables: type_of(mfn.jump_tables);
        frame_insts: type_of(mfn.frame_insts);
    }
    k: Kept = ---;
    k.blocks = mfn.blocks; k.numbering = mfn.numbering; k.instrs = mfn.instrs; k.operands = mfn.operands;
    k.mem_operands = mfn.mem_operands; k.reg_masks = mfn.reg_masks; k.vregs = mfn.vregs;
    k.phys_heads = mfn.phys_heads; k.phys_tails = mfn.phys_tails; k.live_ins = mfn.live_ins;
    k.objects = mfn.frame.objects; k.csi = mfn.frame.csi; k.savepoints = mfn.frame.savepoints;
    k.restorepoints = mfn.frame.restorepoints; k.constant_pool = mfn.constant_pool; k.jump_tables = mfn.jump_tables;
    k.frame_insts = mfn.frame_insts;
    new_mf: Machine_Function;
    mfn = new_mf;
    mfn.blocks = k.blocks; mfn.numbering = k.numbering; mfn.instrs = k.instrs; mfn.operands = k.operands;
    mfn.mem_operands = k.mem_operands; mfn.reg_masks = k.reg_masks; mfn.vregs = k.vregs;
    mfn.phys_heads = k.phys_heads; mfn.phys_tails = k.phys_tails; mfn.live_ins = k.live_ins;
    mfn.frame.objects = k.objects; mfn.frame.csi = k.csi; mfn.frame.savepoints = k.savepoints;
    mfn.frame.restorepoints = k.restorepoints; mfn.constant_pool = k.constant_pool; mfn.jump_tables = k.jump_tables;
    mfn.frame_insts = k.frame_insts;
    mfn.blocks.count = 0; mfn.numbering.count = 0; mfn.instrs.count = 0; mfn.operands.count = 0;
    mfn.mem_operands.count = 0; mfn.reg_masks.count = 0; mfn.vregs.count = 0; mfn.live_ins.count = 0;
    mfn.frame.objects.count = 0; mfn.frame.csi.count = 0; mfn.frame.savepoints.count = 0;
    mfn.frame.restorepoints.count = 0; mfn.constant_pool.count = 0; mfn.jump_tables.count = 0;
    mfn.frame_insts.count = 0;
    // the physical registers' use lists: same rows as before (grown on demand by mri_list_ends), all empty
    if mfn.phys_heads.count memset(mfn.phys_heads.data, 0xFF, mfn.phys_heads.count * size_of(Mo));
    if mfn.phys_tails.count memset(mfn.phys_tails.data, 0xFF, mfn.phys_tails.count * size_of(Mo));
    mfn.ir_func = ir_func;
    mfn.name = name;
    mfn.function_number = function_number;
    // MachineFunction::init: IsSSA, TracksLiveness (MachineRegisterInfo ctor), and MachineFunctionProperties
    // reset by the passes later
    mfn.properties = MFP_IS_SSA | MFP_TRACKS_LIVENESS;
}

// ---------------------------------------------------------------- blocks

// MachineFunction::CreateMachineBasicBlock (not inserted in the layout yet; number assigned on insertion)
mbb_create :: (ir_block: Value_Id = NONE) -> Mbb {
    b: Mach_Block;
    b.ir_block = ir_block;
    a := arena_allocator(*mf_arena);
    b.succs.allocator = a; b.succ_probs.allocator = a; b.preds.allocator = a; b.live_ins.allocator = a;
    array_add(*mfn.blocks, b);
    return cast(Mbb) (mfn.blocks.count - 1);
}

mbb :: inline (b: Mbb) -> *Mach_Block { return *mfn.blocks[b]; }

// MachineFunction::push_back (+ addNodeToList: the block gets the next number)
mf_push_block :: (b: Mbb) { mf_insert_block(MI_NONE, b); }

// MachineFunction::insert(before, b); before = MI_NONE appends
mf_insert_block :: (before: Mbb, b: Mbb) {
    bb := mbb(b);
    if before == MI_NONE {
        bb.prev = mfn.last_block;
        bb.next = MI_NONE;
        if mfn.last_block != MI_NONE mbb(mfn.last_block).next = b; else mfn.first_block = b;
        mfn.last_block = b;
    } else {
        p := mbb(before).prev;
        bb.prev = p;
        bb.next = before;
        mbb(before).prev = b;
        if p != MI_NONE mbb(p).next = b; else mfn.first_block = b;
    }
    // MachineFunction::addToMBBNumbering
    bb.number = cast(s32) mfn.numbering.count;
    array_add(*mfn.numbering, b);
}

// MachineFunction::remove/erase(b): unlinks it from the layout and its number (removeFromMBBNumbering).
mf_remove_block :: (b: Mbb) {
    bb := mbb(b);
    if bb.prev != MI_NONE mbb(bb.prev).next = bb.next; else mfn.first_block = bb.next;
    if bb.next != MI_NONE mbb(bb.next).prev = bb.prev; else mfn.last_block = bb.prev;
    if bb.number >= 0 && bb.number < mfn.numbering.count mfn.numbering[bb.number] = MI_NONE;
    bb.number = -1;
    bb.prev = MI_NONE; bb.next = MI_NONE;
}

mf_erase_block :: (b: Mbb) {
    i := mbb(b).first;
    while i != MI_NONE { n := mfn.instrs[i].next; mi_erase(i); i = n; }
    mf_remove_block(b);
    mbb(b).erased = true;
}

// MachineFunction::RenumberBlocks(): numbers in layout order, numbering trimmed
mf_renumber_blocks :: () {
    n: s32 = 0;
    b := mfn.first_block;
    while b != MI_NONE {
        if n >= mfn.numbering.count array_add(*mfn.numbering, b);
        else mfn.numbering[n] = b;
        mbb(b).number = n;
        n += 1;
        b = mbb(b).next;
    }
    mfn.numbering.count = n;
}

// iteration over the layout: for_blocks(b) { ... } with `b: Mbb`
mf_blocks :: () -> [..] Mbb {
    r: [..] Mbb;
    r.allocator = temp;
    b := mfn.first_block;
    while b != MI_NONE { array_add(*r, b); b = mbb(b).next; }
    return r;
}

// MachineBasicBlock::addSuccessor(Succ, Prob = unknown): the probability list is either empty (if the successor
// list isn't, probabilities are disabled) or has the same size as the successor list.
MBB_PROB_UNKNOWN :: cast(u32) 0xFFFF_FFFF;
MBB_PROB_DENOMINATOR :: cast(u32) 1 << 31;
mbb_add_successor :: (b: Mbb, succ: Mbb, prob: u32 = MBB_PROB_UNKNOWN) {
    bb := mbb(b);
    if !(bb.succ_probs.count == 0 && bb.succs.count != 0) array_add(*bb.succ_probs, prob);
    array_add(*bb.succs, succ);
    array_add(*mbb(succ).preds, b);
}
// MachineBasicBlock::addSuccessorWithoutProb: drops every probability of the block
mbb_add_successor_without_prob :: (b: Mbb, succ: Mbb) {
    bb := mbb(b);
    bb.succ_probs.count = 0;
    array_add(*bb.succs, succ);
    array_add(*mbb(succ).preds, b);
}
// MachineBasicBlock::getSuccProbability
mbb_get_succ_probability :: (b: Mbb, idx: s64) -> u32 {
    bb := mbb(b);
    if bb.succ_probs.count == 0 return bp_make(1, cast(u64) bb.succs.count);
    p := bb.succ_probs[idx];
    if p != MBB_PROB_UNKNOWN return p;
    // For unknown probabilities, collect the sum of all known ones, and evenly distribute the complement of the sum
    // to each unknown probability.
    known := 0;
    sum: u32 = 0;
    for bb.succ_probs if it != MBB_PROB_UNKNOWN { sum = bp_add(sum, it); known += 1; }
    return bp_compl(sum) / cast(u32) (bb.succ_probs.count - known);
}
// MachineBasicBlock::setSuccProbability
mbb_set_succ_probability :: (b: Mbb, idx: s64, prob: u32) {
    bb := mbb(b);
    if bb.succ_probs.count == 0 return;
    bb.succ_probs[idx] = prob;
}
// transferSuccessors' per-successor step: addSuccessor(Succ, FromMBB's first probability), or WithoutProb
mbb_add_successor_from :: (to: Mbb, succ: Mbb, from: Mbb) {
    if mbb(from).succ_probs.count mbb_add_successor(to, succ, mbb(from).succ_probs[0]);
    else mbb_add_successor_without_prob(to, succ);
}

mbb_remove_successor :: (b: Mbb, succ: Mbb) {
    bb := mbb(b);
    for bb.succs if it == succ {
        array_ordered_remove_by_index(*bb.succs, it_index);
        if bb.succ_probs.count > it_index array_ordered_remove_by_index(*bb.succ_probs, it_index);
        break;
    }
    sb := mbb(succ);
    for sb.preds if it == b { array_ordered_remove_by_index(*sb.preds, it_index); break; }
}

mbb_is_successor :: (b: Mbb, succ: Mbb) -> bool {
    for mbb(b).succs if it == succ return true;
    return false;
}

// MachineBasicBlock::normalizeSuccProbs (BranchProbability::normalizeProbabilities)
mbb_normalize_succ_probs :: (b: Mbb) { bp_normalize(mbb(b).succ_probs); }

mbb_add_live_in :: (b: Mbb, reg: Mreg, lane_mask: u64 = 0xFFFF_FFFF_FFFF_FFFF) {
    li: Mbb_Live_In;
    li.reg = reg; li.lane_mask = lane_mask;
    array_add(*mbb(b).live_ins, li);
}

// MachineBasicBlock::sortUniqueLiveIns: by register, lane masks OR-ed
mbb_sort_unique_live_ins :: (b: Mbb) {
    bb := mbb(b);
    li := bb.live_ins;
    for i: 1..li.count-1 {   // insertion sort (lists are short)
        j := i;
        while j > 0 && li[j-1].reg > li[j].reg { t := li[j]; li[j] = li[j-1]; li[j-1] = t; j -= 1; }
    }
    out := 0;
    for i: 0..li.count-1 {
        if out > 0 && li[out-1].reg == li[i].reg { li[out-1].lane_mask |= li[i].lane_mask; continue; }
        li[out] = li[i];
        out += 1;
    }
    bb.live_ins.count = out;
}

mbb_is_live_in :: (b: Mbb, reg: Mreg) -> bool {
    for mbb(b).live_ins if it.reg == reg return true;
    return false;
}

// MachineBasicBlock::getFirstTerminator: first instruction of the trailing run of terminators (MI_NONE = end).
// is_terminator comes from the instruction description (cgt_*), passed by the caller's table.
mbb_first_terminator :: (b: Mbb) -> Mi {
    i := mbb(b).last;
    first := MI_NONE;
    while i != MI_NONE {
        if !mi_target_is_terminator(mfn.instrs[i].opcode) && !mi_is_debug_instr(i) break;
        if !mi_is_debug_instr(i) first = i;
        i = mfn.instrs[i].prev;
    }
    return first;
}

// ---------------------------------------------------------------- instructions

mi :: inline (i: Mi) -> *Mach_Instr { return *mfn.instrs[i]; }

// MachineFunction::CreateMachineInstr: a new, unlinked instruction with no operands
mi_create :: (opcode: u32, debug_loc: Md_Id = NONE) -> Mi {
    m: Mach_Instr;
    m.opcode = opcode;
    m.debug_loc = debug_loc;
    m.ops_start = cast(u32) mfn.operands.count;
    m.mem_ops.allocator = arena_allocator(*mf_arena);
    array_add(*mfn.instrs, m);
    return cast(Mi) (mfn.instrs.count - 1);
}

// MachineBasicBlock::insert(before, mi); before = MI_NONE appends. Registers the operands in the use lists
// (MachineInstr::addRegOperandsToUseLists).
mbb_insert :: (b: Mbb, before: Mi, i: Mi) {
    m := mi(i);
    assert(m.parent == MI_NONE, "mbb_insert: instruction already in a block");
    bb := mbb(b);
    m.parent = b;
    if before == MI_NONE {
        m.prev = bb.last; m.next = MI_NONE;
        if bb.last != MI_NONE mi(bb.last).next = i; else bb.first = i;
        bb.last = i;
    } else {
        p := mi(before).prev;
        m.prev = p; m.next = before;
        mi(before).prev = i;
        if p != MI_NONE mi(p).next = i; else bb.first = i;
    }
    for k: 0..cast(s64)m.num_ops-1 {
        o := m.ops_start + cast(u32) k;
        if mfn.operands[o].kind == .REGISTER mri_add_to_use_list(o);
    }
}

mbb_push_back :: (b: Mbb, i: Mi) { mbb_insert(b, MI_NONE, i); }
mi_insert_before :: (pos: Mi, i: Mi) { mbb_insert(mi(pos).parent, pos, i); }
mi_insert_after :: (pos: Mi, i: Mi) { mbb_insert(mi(pos).parent, mi(pos).next, i); }

// BuildMI(MBB, I, DL, MCID): creates and inserts before `before` (MI_NONE = at the end); operands added later
// with mi_add_* go straight into the use lists.
mi_build :: (b: Mbb, before: Mi, opcode: u32, debug_loc: Md_Id = NONE) -> Mi {
    i := mi_create(opcode, debug_loc);
    mbb_insert(b, before, i);
    return i;
}

// MachineInstr::removeFromParent: unlinks (operands leave the use lists)
mi_remove_from_parent :: (i: Mi) {
    m := mi(i);
    if m.parent == MI_NONE return;
    for k: 0..cast(s64)m.num_ops-1 {
        o := m.ops_start + cast(u32) k;
        if mfn.operands[o].kind == .REGISTER mri_remove_from_use_list(o);
    }
    bb := mbb(m.parent);
    if m.prev != MI_NONE mi(m.prev).next = m.next; else bb.first = m.next;
    if m.next != MI_NONE mi(m.next).prev = m.prev; else bb.last = m.prev;
    m.prev = MI_NONE; m.next = MI_NONE; m.parent = MI_NONE;
}

mi_erase :: (i: Mi) {
    mi_remove_from_parent(i);
    mi(i).erased = true;
}

// move `i` before `before` in block b (splice)
mi_move_before :: (i: Mi, b: Mbb, before: Mi) {
    mi_remove_from_parent(i);
    mbb_insert(b, before, i);
}

mi_op :: inline (i: Mi, k: s64) -> *Mach_Operand { return *mfn.operands[mfn.instrs[i].ops_start + cast(u32) k]; }
mi_op_id :: inline (i: Mi, k: s64) -> Mo { return mfn.instrs[i].ops_start + cast(u32) k; }
mi_num_operands :: inline (i: Mi) -> s64 { return mfn.instrs[i].num_ops; }
mo_index_in_parent :: (o: Mo) -> s64 { return o - mfn.instrs[mfn.operands[o].parent].ops_start; }

// relocate the operand array so it has room for one more (MachineInstr::addOperand's reallocation via
// moveOperands, which keeps use lists consistent)
mi_grow_operands :: (i: Mi) {
    m := mi(i);
    if m.num_ops < m.ops_cap return;
    if m.ops_start + m.num_ops == cast(u32) mfn.operands.count {
        // last array in the table: just extend (the new row is written whole before it is read: by the caller's
        // store or by the shift's mo_move)
        if mfn.operands.count >= mfn.operands.allocated
            array_grow_for_add(cast(*Resizable_Array) *mfn.operands, size_of(Mach_Operand));
        mfn.operands.count += 1;
        m.ops_cap = m.num_ops + 1;
        return;
    }
    new_cap := ifx m.ops_cap < 4 then cast(u32) 4 else m.ops_cap * 2;
    new_start := cast(u32) mfn.operands.count;
    array_resize(*mfn.operands, mfn.operands.count + new_cap, initialize = true);
    for k: 0..cast(s64)m.num_ops-1 mo_move(m.ops_start + cast(u32) k, new_start + cast(u32) k);
    m.ops_start = new_start;
    m.ops_cap = new_cap;
}

// move one operand row (MachineRegisterInfo::moveOperands for a single operand): fixes its use-list neighbours
mo_move :: (from: Mo, to: Mo) {
    mfn.operands[to] = mfn.operands[from];
    o := *mfn.operands[to];
    if o.kind == .REGISTER && o.parent != MI_NONE && mi(o.parent).parent != MI_NONE && o.reg != 0 {
        if o.reg_prev != MI_NONE && mfn.operands[o.reg_prev].reg_next == from mfn.operands[o.reg_prev].reg_next = to;
        if o.reg_next != MI_NONE mfn.operands[o.reg_next].reg_prev = to;
        head, tail := mri_list_ends(o.reg);
        if head.* == from head.* = to;
        if tail.* == from tail.* = to;
        // a single-element list: prev pointed at itself in LLVM; we keep MI_NONE instead
    }
}

// MachineInstr::addOperand: explicit operands go before implicit register operands (LLVM keeps implicit operands
// at the end; a new explicit operand is inserted before them).
mi_add_operand :: (i: Mi, op: Mach_Operand) -> Mo {
    if mfn.instrs[i].num_ops >= mfn.instrs[i].ops_cap  mi_grow_operands(i);
    m := mi(i);
    ops := mfn.operands.data;
    pos := m.num_ops;
    is_implicit := op.kind == .REGISTER && (op.flags & MO_IMPLICIT) != 0;
    // inline asm keeps its operands in order (its clobbers are implicit defs among the flag words)
    if !is_implicit && pos > 0 && m.opcode != X86.INLINEASM && m.opcode != X86.INLINEASM_BR {
        while pos > 0 {
            p := *ops[m.ops_start + pos - 1];
            if !(p.kind == .REGISTER && (p.flags & MO_IMPLICIT) != 0) break;
            pos -= 1;
        }
    }
    if pos < m.num_ops  mi_add_operand_shift(m, pos);
    o := m.ops_start + pos;
    d := *ops[o];
    d.* = op;
    d.parent = i;
    d.reg_prev = MI_NONE;
    d.reg_next = MI_NONE;
    m.num_ops += 1;
    if op.kind == .REGISTER {
        d.tied_to = 0;   // existing ties are not copied
        if m.parent != MI_NONE mri_add_to_use_list(o);
        // The MCInstrDesc ties uses to defs (TIED_TO) and marks early-clobber defs, for explicit operands.
        if !is_implicit {
            if !(op.flags & MO_DEF) {
                def_idx := mcid_tied_to(m.opcode, cast(u32) pos);
                if def_idx != -1 && def_idx < cast(s64) pos mi_tie_operands(i, def_idx, cast(s64) pos);
            }
            if pos < mcid_num_operands(m.opcode) && mcoi_early_clobber(mcid_operands(m.opcode)[pos]) d.flags |= MO_EARLY_CLOBBER;
        }
        if !(op.flags & MO_DEF) && mi_is_debug_instr(i) d.flags |= MO_DEBUG;
    }
    return o;
}
// mi_add_operand inserting at pos < num_ops: shift the tail up by one (moveOperands) and renumber the ties
// (tied_to holds 1-based operand numbers). Row num_ops (free capacity) receives the last operand.
mi_add_operand_shift :: (m: *Mach_Instr, pos: u32) {
    k := cast(s64) m.num_ops - 1;
    any_tied := false;
    while k >= pos {
        o := m.ops_start + cast(u32) k;
        any_tied |= mfn.operands[o].kind == .REGISTER && mfn.operands[o].tied_to != 0;
        mo_move(o, o + 1);
        k -= 1;
    }
    // Ties are recorded on both operands, so when no moved operand is tied no tie points at a moved one (LLVM
    // asserts that the implicit operands moved here are never tied)
    if !any_tied return;
    for kk: 0..cast(s64)m.num_ops {
        if kk == pos continue;
        t := *mfn.operands[m.ops_start + cast(u32) kk];
        if t.kind == .REGISTER && t.tied_to != 0 && cast(s64) t.tied_to - 1 >= pos t.tied_to += 1;
    }
}

// MachineInstr::removeOperand
mi_remove_operand :: (i: Mi, k: s64) {
    m := mi(i);
    o := m.ops_start + cast(u32) k;
    if mfn.operands[o].kind == .REGISTER && m.parent != MI_NONE mri_remove_from_use_list(o);
    for j: k+1..cast(s64)m.num_ops-1 mo_move(m.ops_start + cast(u32) j, m.ops_start + cast(u32) j - 1);
    m.num_ops -= 1;
    for j: 0..cast(s64)m.num_ops-1 {
        t := *mfn.operands[m.ops_start + cast(u32) j];
        if t.kind == .REGISTER && t.tied_to != 0 {
            if cast(s64) t.tied_to - 1 == k t.tied_to = 0;
            else if cast(s64) t.tied_to - 1 > k t.tied_to -= 1;
        }
    }
}

mi_add_reg :: (i: Mi, reg: Mreg, flags: u16 = 0, sub_reg: u16 = 0) -> Mo {
    op: Mach_Operand;
    op.kind = .REGISTER; op.reg = reg; op.flags = flags; op.sub_reg = sub_reg;
    return mi_add_operand(i, op);
}
mi_add_imm :: (i: Mi, v: s64) -> Mo { op: Mach_Operand; op.kind = .IMMEDIATE; op.imm = v; return mi_add_operand(i, op); }
mi_add_cimm :: (i: Mi, c: Value_Id) -> Mo { op: Mach_Operand; op.kind = .CIMMEDIATE; op.value = c; return mi_add_operand(i, op); }
mi_add_fpimm :: (i: Mi, c: Value_Id) -> Mo { op: Mach_Operand; op.kind = .FP_IMMEDIATE; op.value = c; return mi_add_operand(i, op); }
mi_add_mbb :: (i: Mi, b: Mbb, target_flags: u32 = 0) -> Mo {
    op: Mach_Operand; op.kind = .MBB; op.index = b; op.target_flags = target_flags; return mi_add_operand(i, op);
}
mi_add_fi :: (i: Mi, fi: s32, target_flags: u32 = 0) -> Mo {
    op: Mach_Operand; op.kind = .FRAME_INDEX; op.index = fi; op.target_flags = target_flags; return mi_add_operand(i, op);
}
mi_add_cpi :: (i: Mi, idx: s32, offset: s64 = 0, target_flags: u32 = 0) -> Mo {
    op: Mach_Operand; op.kind = .CONSTANT_POOL_INDEX; op.index = idx; op.imm = offset; op.target_flags = target_flags;
    return mi_add_operand(i, op);
}
mi_add_jti :: (i: Mi, idx: s32, target_flags: u32 = 0) -> Mo {
    op: Mach_Operand; op.kind = .JUMP_TABLE_INDEX; op.index = idx; op.target_flags = target_flags; return mi_add_operand(i, op);
}
mi_add_global :: (i: Mi, gv: Value_Id, offset: s64 = 0, target_flags: u32 = 0) -> Mo {
    op: Mach_Operand; op.kind = .GLOBAL_ADDRESS; op.value = gv; op.imm = offset; op.target_flags = target_flags;
    return mi_add_operand(i, op);
}
mi_add_es :: (i: Mi, sym: string, offset: s64 = 0, target_flags: u32 = 0) -> Mo {
    op: Mach_Operand; op.kind = .EXTERNAL_SYMBOL; op.sym = sym; op.imm = offset; op.target_flags = target_flags;
    return mi_add_operand(i, op);
}
mi_add_block_address :: (i: Mi, ba: Value_Id, offset: s64 = 0, target_flags: u32 = 0) -> Mo {
    op: Mach_Operand; op.kind = .BLOCK_ADDRESS; op.value = ba; op.imm = offset; op.target_flags = target_flags;
    return mi_add_operand(i, op);
}
mi_add_regmask :: (i: Mi, mask_index: s64) -> Mo {
    op: Mach_Operand; op.kind = .REGISTER_MASK; op.index = mask_index; return mi_add_operand(i, op);
}
mi_add_mcsym :: (i: Mi, sym: string, target_flags: u32 = 0) -> Mo {
    op: Mach_Operand; op.kind = .MC_SYMBOL; op.sym = sym; op.target_flags = target_flags; return mi_add_operand(i, op);
}
mi_add_metadata :: (i: Mi, md: Md_Id) -> Mo { op: Mach_Operand; op.kind = .METADATA; op.value = md; return mi_add_operand(i, op); }
mi_add_target_index :: (i: Mi, idx: s32, offset: s64 = 0, target_flags: u32 = 0) -> Mo {
    op: Mach_Operand; op.kind = .TARGET_INDEX; op.index = idx; op.imm = offset; op.target_flags = target_flags;
    return mi_add_operand(i, op);
}
mi_add_cfi_index :: (i: Mi, idx: s32) -> Mo { op: Mach_Operand; op.kind = .CFI_INDEX; op.index = idx; return mi_add_operand(i, op); }

// register a call-preserved mask (a copy is kept in mfn.reg_masks); returns its index for mi_add_regmask.
// Masks are immutable and a function has only a few distinct ones: equal masks share one entry, as LLVM's calls
// share the target's static mask arrays (so MachineOperand::isIdenticalTo's pointer-equality fast path applies
// instead of a word-by-word compare, and no copy is made per call).
mf_add_reg_mask :: (mask: [] u32) -> s64 {
    for m, k: mfn.reg_masks {
        if m.count == mask.count && memcmp(m.data, mask.data, mask.count * size_of(u32)) == 0 return k;
    }
    c := array_copy(mask);
    array_add(*mfn.reg_masks, c);
    return mfn.reg_masks.count - 1;
}

mi_add_mem_operand :: (i: Mi, mmo: Mach_Mem_Operand) -> u32 {
    array_add(*mfn.mem_operands, mmo);
    id := cast(u32) (mfn.mem_operands.count - 1);
    array_add(*mi(i).mem_ops, id);
    return id;
}

// MachineInstr::tieOperands
mi_tie_operands :: (i: Mi, def_idx: s64, use_idx: s64) {
    mi_op(i, def_idx).tied_to = cast(u8) (use_idx + 1);
    mi_op(i, use_idx).tied_to = cast(u8) (def_idx + 1);
}

// MachineInstr::findTiedOperandIdx; -1 when not tied
mi_find_tied_operand_idx :: (i: Mi, k: s64) -> s64 {
    t := mi_op(i, k).tied_to;
    if t == 0 return -1;
    return cast(s64) t - 1;
}

mi_is_debug_instr :: (i: Mi) -> bool {
    op := mfn.instrs[i].opcode;
    return op == MI_TARGET_DBG_VALUE || op == MI_TARGET_DBG_VALUE_LIST || op == MI_TARGET_DBG_INSTR_REF ||
           op == MI_TARGET_DBG_PHI || op == MI_TARGET_DBG_LABEL;
}

// ---------------------------------------------------------------- MachineRegisterInfo

mri_create_vreg :: (rc: u32, name := "") -> Mreg {
    v: Vreg_Info;
    v.rc = rc; v.name = name;
    v.hints.allocator = arena_allocator(*mf_arena);
    array_add(*mfn.vregs, v);
    return mreg_from_virt_index(cast(u32) (mfn.vregs.count - 1));
}

mri_num_vregs :: inline () -> s64 { return mfn.vregs.count; }
mri_vreg :: inline (r: Mreg) -> *Vreg_Info { return *mfn.vregs[mreg_virt_index(r)]; }
mri_reg_class :: inline (r: Mreg) -> u32 { return mfn.vregs[mreg_virt_index(r)].rc; }
mri_set_reg_class :: inline (r: Mreg, rc: u32) { mfn.vregs[mreg_virt_index(r)].rc = rc; }
mri_set_hint :: (r: Mreg, hint_type: u32, hint: Mreg) {   // setRegAllocationHint: the vector becomes {hint}
    v := mri_vreg(r); v.hint_type = hint_type; v.hint_reg = hint;
    v.hints.count = 0;
    if hint array_add(*v.hints, hint);
}

// MachineRegisterInfo::addLiveIn
mri_add_live_in :: (phys: Mreg, virt: Mreg = 0) { array_add(*mfn.live_ins, .{phys, virt}); }
mri_live_in_virt_reg :: (phys: Mreg) -> Mreg { for mfn.live_ins if it.phys == phys return it.virt; return 0; }

mri_list_ends :: inline (reg: Mreg) -> head: *Mo, tail: *Mo {
    if mreg_is_virtual(reg) { v := mri_vreg(reg); return *v.head, *v.tail; }
    if mfn.phys_heads.count <= reg  mri_grow_phys_lists(reg);
    return *mfn.phys_heads[reg], *mfn.phys_tails[reg];
}
mri_grow_phys_lists :: (reg: Mreg) {
    while mfn.phys_heads.count <= reg { array_add(*mfn.phys_heads, MI_NONE); array_add(*mfn.phys_tails, MI_NONE); }
}

// MachineRegisterInfo::addRegOperandToUseList: defs go to the front, uses to the back
mri_add_to_use_list :: (o: Mo) {
    op := *mfn.operands[o];
    if op.reg == 0 return;
    head, tail := mri_list_ends(op.reg);
    op.reg_prev = MI_NONE; op.reg_next = MI_NONE;
    if head.* == MI_NONE { head.* = o; tail.* = o; return; }
    if op.flags & MO_DEF {
        op.reg_next = head.*;
        mfn.operands[head.*].reg_prev = o;
        head.* = o;
    } else {
        op.reg_prev = tail.*;
        mfn.operands[tail.*].reg_next = o;
        tail.* = o;
    }
}

mri_remove_from_use_list :: (o: Mo) {
    op := *mfn.operands[o];
    if op.reg == 0 return;
    head, tail := mri_list_ends(op.reg);
    if op.reg_prev != MI_NONE mfn.operands[op.reg_prev].reg_next = op.reg_next; else if head.* == o head.* = op.reg_next;
    if op.reg_next != MI_NONE mfn.operands[op.reg_next].reg_prev = op.reg_prev; else if tail.* == o tail.* = op.reg_prev;
    op.reg_prev = MI_NONE; op.reg_next = MI_NONE;
}

// MachineOperand::setReg: moves the operand between use lists when it is in a block
mo_set_reg :: (o: Mo, reg: Mreg) {
    op := *mfn.operands[o];
    if op.reg == reg return;
    in_list := op.parent != MI_NONE && mi(op.parent).parent != MI_NONE;
    if in_list mri_remove_from_use_list(o);
    op.reg = reg;
    if in_list mri_add_to_use_list(o);
}

// MachineOperand::setIsDef (defs and uses live at different ends of the use list)
mo_set_is_def :: (o: Mo, is_def: bool) {
    op := *mfn.operands[o];
    in_list := op.parent != MI_NONE && mi(op.parent).parent != MI_NONE;
    if in_list mri_remove_from_use_list(o);
    if is_def op.flags |= MO_DEF; else op.flags &= ~MO_DEF;
    if in_list mri_add_to_use_list(o);
}

// first operand of reg's use/def list (MI_NONE if empty); walk with mfn.operands[o].reg_next
mri_reg_list_head :: (reg: Mreg) -> Mo { head, tail := mri_list_ends(reg); return head.*; }

// MachineRegisterInfo::getVRegDef / getUniqueVRegDef (the first def in the list)
mri_vreg_def :: (reg: Mreg) -> Mi {
    o := mri_reg_list_head(reg);
    if o != MI_NONE && (mfn.operands[o].flags & MO_DEF) return mfn.operands[o].parent;
    return MI_NONE;
}

mri_use_empty :: (reg: Mreg) -> bool {
    o := mri_reg_list_head(reg);
    while o != MI_NONE { if !(mfn.operands[o].flags & MO_DEF) return false; o = mfn.operands[o].reg_next; }
    return true;
}

mri_has_one_non_dbg_use :: (reg: Mreg) -> bool {
    n := 0;
    o := mri_reg_list_head(reg);
    while o != MI_NONE {
        op := *mfn.operands[o];
        if !(op.flags & MO_DEF) && !(op.flags & MO_DEBUG) { n += 1; if n > 1 return false; }   // (stop at the second)
        o = op.reg_next;
    }
    return n == 1;
}

// MachineRegisterInfo::replaceRegWith
mri_replace_reg_with :: (from: Mreg, to: Mreg) {
    o := mri_reg_list_head(from);
    while o != MI_NONE {
        n := mfn.operands[o].reg_next;
        mo_set_reg(o, to);
        o = n;
    }
}

// ---------------------------------------------------------------- MachineFrameInfo

mfi_object :: inline (fi: s64) -> *Mach_Frame_Object { return *mfn.frame.objects[fi + mfn.frame.num_fixed_objects]; }
mfi_num_objects :: inline () -> s64 { return mfn.frame.objects.count - mfn.frame.num_fixed_objects; }
mfi_object_index_begin :: inline () -> s64 { return -cast(s64) mfn.frame.num_fixed_objects; }
mfi_object_index_end :: inline () -> s64 { return mfi_num_objects(); }
mfi_is_fixed :: inline (fi: s64) -> bool { return fi < 0; }

log2_of_align :: (align: u64) -> u8 { r: u8 = 0; while (cast(u64) 1 << r) < align r += 1; return r; }

// MachineFrameInfo::ensureMaxAlignment
mfi_ensure_max_alignment :: (align_log2: u8) {
    // (the target's stack realignability clamp, clampStackAlignment, applies in CreateStackObject)
    if align_log2 > mfn.frame.max_align_log2 mfn.frame.max_align_log2 = align_log2;
}

// MachineFrameInfo::CreateStackObject. stack_align_log2 is the target's stack alignment (x86-64: 4); when the
// stack is not realignable the alignment is clamped to it (clampStackAlignment).
mfi_create_stack_object :: (size: s64, align_log2: u8, is_spill_slot := false, alloca: Value_Id = NONE, stack_id: u8 = 0, stack_align_log2: u8 = 4) -> s32 {
    a := align_log2;
    if !mfn.frame.stack_realignable && a > stack_align_log2 a = stack_align_log2;
    o: Mach_Frame_Object;
    o.size = size; o.align_log2 = a; o.is_spill_slot = is_spill_slot; o.alloca = alloca; o.stack_id = stack_id;
    o.is_aliased = !is_spill_slot;
    array_add(*mfn.frame.objects, o);
    idx := cast(s32) (mfn.frame.objects.count - mfn.frame.num_fixed_objects - 1);
    if stack_id == 0 mfi_ensure_max_alignment(a);
    return idx;
}

mfi_create_spill_stack_object :: (size: s64, align_log2: u8) -> s32 {
    return mfi_create_stack_object(size, align_log2, is_spill_slot = true);
}

mfi_create_variable_sized_object :: (align_log2: u8, alloca: Value_Id) -> s32 {
    mfn.frame.has_va_start = mfn.frame.has_va_start;   // (no-op; keeps field order obvious)
    o: Mach_Frame_Object;
    o.size = -1; o.align_log2 = align_log2; o.alloca = alloca; o.is_variable_sized = true; o.is_aliased = true;
    array_add(*mfn.frame.objects, o);
    mfi_ensure_max_alignment(align_log2);
    return cast(s32) (mfn.frame.objects.count - mfn.frame.num_fixed_objects - 1);
}

// MachineFrameInfo::CreateFixedObject: alignment = commonAlignment(StackAlignment, SPOffset)
mfi_create_fixed_object :: (size: s64, sp_offset: s64, is_immutable: bool, is_aliased := false, stack_align_log2: u8 = 4) -> s32 {
    a := stack_align_log2;
    if sp_offset != 0 {
        // commonAlignment: largest power of two dividing both
        tz: u8 = 0;
        v := cast,no_check(u64) sp_offset;
        while tz < a && ((v >> tz) & 1) == 0 tz += 1;
        a = tz;
    }
    o: Mach_Frame_Object;
    o.size = size; o.sp_offset = sp_offset; o.align_log2 = a; o.is_immutable = is_immutable; o.is_aliased = is_aliased;
    array_insert_at(*mfn.frame.objects, o, 0);
    mfn.frame.num_fixed_objects += 1;
    return -mfn.frame.num_fixed_objects;
}

// MachineFrameInfo::CreateFixedSpillStackObject
mfi_create_fixed_spill_stack_object :: (size: s64, sp_offset: s64, is_immutable := false, stack_align_log2: u8 = 4) -> s32 {
    fi := mfi_create_fixed_object(size, sp_offset, is_immutable, false, stack_align_log2);
    mfi_object(fi).is_spill_slot = true;
    return fi;
}

mfi_remove_stack_object :: (fi: s64) { mfi_object(fi).is_dead = true; mfi_object(fi).size = -1; }
mfi_is_dead_object :: (fi: s64) -> bool { return mfi_object(fi).is_dead; }

// ---------------------------------------------------------------- constant pool / jump tables

// MachineConstantPool::getConstantPoolIndex: reuses an equal constant whose alignment is at least as large
mf_constant_pool_index :: (c: Value_Id, align_log2: u8) -> s32 {
    for * mfn.constant_pool {
        if it.value == c {
            if align_log2 > it.align_log2 it.align_log2 = align_log2;
            return cast(s32) it_index;
        }
    }
    e: Mach_Constant_Pool_Entry;
    e.value = c; e.align_log2 = align_log2;
    array_add(*mfn.constant_pool, e);
    return cast(s32) (mfn.constant_pool.count - 1);
}

mf_create_jump_table :: (blocks: [] Mbb) -> s32 {
    jt: Mach_Jump_Table;
    for blocks array_add(*jt.blocks, it);
    array_add(*mfn.jump_tables, jt);
    return cast(s32) (mfn.jump_tables.count - 1);
}

// ---------------------------------------------------------------- CFI (MachineFunction::addFrameInst; MCDwarf.h)

// MCCFIInstruction::OpType, same order
Cfi_Op :: enum u8 {
    SAME_VALUE; REMEMBER_STATE; RESTORE_STATE; OFFSET; LLVM_DEF_ASPACE_CFA; DEF_CFA_REGISTER; DEF_CFA_OFFSET;
    DEF_CFA; REL_OFFSET; ADJUST_CFA_OFFSET; ESCAPE; RESTORE; UNDEFINED; REGISTER; WINDOW_SAVE; NEGATE_RA_STATE;
    NEGATE_RA_STATE_WITH_PC; GNU_ARGS_SIZE; LABEL; VAL_OFFSET; LLVM_REGISTER_PAIR; LLVM_VECTOR_REGISTERS;
    LLVM_VECTOR_OFFSET; LLVM_VECTOR_REGISTER_MASK;
}

Mc_Cfi :: struct {
    op:      Cfi_Op;
    reg:     u32;      // DWARF register number
    reg2:    u32;
    offset:  s64;
    address_space: u32;
    values:  string;   // ESCAPE bytes
    label:   string;
}

// MachineFunction::addFrameInst: the CFI_INSTRUCTION operand index
mf_add_frame_inst :: (c: Mc_Cfi) -> s32 {
    array_add(*mfn.frame_insts, c);
    return cast(s32) (mfn.frame_insts.count - 1);
}
