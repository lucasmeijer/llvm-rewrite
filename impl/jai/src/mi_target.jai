// The target queries the machine IR layer (mi_*) needs, in one place. STUB until jai_cg_tables' cgt_x86_*.jai
// land: these wrappers will forward to x86_opcode_name, x86_desc/mcid_has, X86_REG_CLASSES, ... Keep every
// target-table access of mi_*.jai behind these procedures.

// TargetOpcode values (llvm/Support/TargetOpcodes.def order; X86's opcode enum starts with them)
MI_TARGET_PHI              :: cast(u32) 0;
MI_TARGET_INLINEASM        :: cast(u32) 1;
MI_TARGET_INLINEASM_BR     :: cast(u32) 2;
MI_TARGET_CFI_INSTRUCTION  :: cast(u32) 3;
MI_TARGET_EH_LABEL         :: cast(u32) 4;
MI_TARGET_GC_LABEL         :: cast(u32) 5;
MI_TARGET_ANNOTATION_LABEL :: cast(u32) 6;
MI_TARGET_KILL             :: cast(u32) 7;
MI_TARGET_EXTRACT_SUBREG   :: cast(u32) 8;
MI_TARGET_INSERT_SUBREG    :: cast(u32) 9;
MI_TARGET_IMPLICIT_DEF     :: cast(u32) 10;
MI_TARGET_INIT_UNDEF       :: cast(u32) 11;
MI_TARGET_SUBREG_TO_REG    :: cast(u32) 12;
MI_TARGET_COPY_TO_REGCLASS :: cast(u32) 13;
MI_TARGET_DBG_VALUE        :: cast(u32) 14;
MI_TARGET_DBG_VALUE_LIST   :: cast(u32) 15;
MI_TARGET_DBG_INSTR_REF    :: cast(u32) 16;
MI_TARGET_DBG_PHI          :: cast(u32) 17;
MI_TARGET_DBG_LABEL        :: cast(u32) 18;
MI_TARGET_REG_SEQUENCE     :: cast(u32) 19;
MI_TARGET_COPY             :: cast(u32) 20;

// STUB: instruction names (TII->getName)
mi_target_opcode_name :: (opcode: u32) -> string {
    if opcode == {
        case MI_TARGET_PHI; return "PHI";
        case MI_TARGET_KILL; return "KILL";
        case MI_TARGET_IMPLICIT_DEF; return "IMPLICIT_DEF";
        case MI_TARGET_COPY; return "COPY";
        case MI_TARGET_SUBREG_TO_REG; return "SUBREG_TO_REG";
        case MI_TARGET_INSERT_SUBREG; return "INSERT_SUBREG";
        case MI_TARGET_REG_SEQUENCE; return "REG_SEQUENCE";
        case MI_TARGET_COPY_TO_REGCLASS; return "COPY_TO_REGCLASS";
    }
    return tprint("OPCODE%", opcode);
}

// STUB: MCID::Terminator
mi_target_is_terminator :: (opcode: u32) -> bool { return false; }

// STUB: TRI->getName(reg) (LLVM's register name, e.g. "EFLAGS"); MIR prints it lower-cased
mi_target_reg_name :: (reg: Mreg) -> string { return tprint("R%", reg); }

// STUB: TRI->getRegClassName(rc) lower-cased ("gr32")
mi_target_reg_class_name :: (rc: u32) -> string { return tprint("rc%", rc); }

// STUB: TRI->getSubRegIndexName(idx) ("sub_32bit")
mi_target_sub_reg_index_name :: (idx: u16) -> string { return tprint("subreg%", idx); }

// STUB: TRI->getNumRegs()
mi_target_num_regs :: () -> s64 { return 300; }

// STUB: TRI->getRegMasks()/getRegMaskNames(): the named call-preserved masks ("csr_64"); -1 when custom
mi_target_reg_mask_name :: (mask: [] u32) -> string { return ""; }

// X86 operand target flags (X86BaseInfo.h X86II::MO_*) and their MIR names (X86InstrInfo::
// getSerializableDirectMachineOperandTargetFlags)
X86II_MO_NO_FLAG :: 0; X86II_MO_GOT_ABSOLUTE_ADDRESS :: 1; X86II_MO_PIC_BASE_OFFSET :: 2; X86II_MO_GOT :: 3;
X86II_MO_GOTOFF :: 4; X86II_MO_GOTPCREL :: 5; X86II_MO_GOTPCREL_NORELAX :: 6; X86II_MO_PLT :: 7;
X86II_MO_TLSGD :: 8; X86II_MO_TLSLD :: 9; X86II_MO_TLSLDM :: 10; X86II_MO_GOTTPOFF :: 11; X86II_MO_INDNTPOFF :: 12;
X86II_MO_TPOFF :: 13; X86II_MO_DTPOFF :: 14; X86II_MO_NTPOFF :: 15; X86II_MO_GOTNTPOFF :: 16;
X86II_MO_DLLIMPORT :: 17; X86II_MO_DARWIN_NONLAZY :: 18; X86II_MO_DARWIN_NONLAZY_PIC_BASE :: 19;
X86II_MO_TLVP :: 20; X86II_MO_TLVP_PIC_BASE :: 21; X86II_MO_SECREL :: 22; X86II_MO_ABS8 :: 23;
X86II_MO_COFFSTUB :: 24;

mi_target_flag_name :: (tf: u32) -> string {
    if tf == {
        case 1; return "x86-got-absolute-address";
        case 2; return "x86-pic-base-offset";
        case 3; return "x86-got";
        case 4; return "x86-gotoff";
        case 5; return "x86-gotpcrel";
        case 6; return "x86-gotpcrel-norelax";
        case 7; return "x86-plt";
        case 8; return "x86-tlsgd";
        case 9; return "x86-tlsld";
        case 10; return "x86-tlsldm";
        case 11; return "x86-gottpoff";
        case 12; return "x86-indntpoff";
        case 13; return "x86-tpoff";
        case 14; return "x86-dtpoff";
        case 15; return "x86-ntpoff";
        case 16; return "x86-gotntpoff";
        case 17; return "x86-dllimport";
        case 18; return "x86-darwin-nonlazy";
        case 19; return "x86-darwin-nonlazy-pic-base";
        case 20; return "x86-tlvp";
        case 21; return "x86-tlvp-pic-base";
        case 22; return "x86-secrel";
        case 23; return "x86-abs8";
        case 24; return "x86-coffstub";
    }
    return "";
}
