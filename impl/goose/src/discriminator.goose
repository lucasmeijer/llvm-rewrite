// DWARF discriminators of DILocations: port of llvm/include/llvm/Support/Discriminator.h (prefix encoding of the
// components) and of the DILocation discriminator methods in llvm/include/llvm/IR/DebugInfoMetadata.h /
// llvm/lib/IR/DebugInfoMetadata.cpp (getDiscriminator, isPseudoProbeDiscriminator, encodeDiscriminator,
// decodeDiscriminator, getBaseDiscriminator / getDuplicationFactor / getCopyIdentifier, cloneWithDiscriminator,
// cloneByMultiplyingDuplicationFactor). Flow-sensitive discriminators (-enable-fs-discriminator) are not supported:
// callers fail loudly before getting here.
import std;
import ir;
import dinfo;
import mem2reg;

// getPrefixEncodingFromUnsigned: up to 13 bits; bit 6 is set when bits 7..13 are used
fn dsc_prefix_encoding(u0: u32) -> u32 {
    let u = u0 & 0xfff;
    return if u > 0x1f { ((u & 0xfe0) << 1) | (u & 0x1f) | 0x20 } else { u };
}
// getUnsignedFromPrefixEncoding
fn dsc_unsigned_from_prefix(u0: u32) -> u32 {
    if (u0 & 1) != 0 { return 0; }
    let u = u0 >> 1;
    return if (u & 0x20) != 0 { ((u >> 1) & 0xfe0) | (u & 0x1f) } else { u & 0x1f };
}
// getNextComponentInDiscriminator
fn dsc_next_component(d: u32) -> u32 {
    if (d & 1) == 0 { return d >> (if (d & 0x40) != 0 { 14 } else { 7 }); }
    return d >> 1;
}
fn dsc_encode_component(c: u32) -> u32 { if c == 0 { 1 } else { dsc_prefix_encoding(c) << 1 } }
fn dsc_encoding_bits(c: u32) -> u32 { if c == 0 { 1 } else if c > 0x1f { 14 } else { 7 } }

// isPseudoProbeDiscriminator
fn dsc_is_pseudo_probe(d: u32) -> bool { (d & 0x7) == 0x7 && (d & 0xFFFFFFF8) != 0 }

// DILocation::getDiscriminator: the discriminator of a DILexicalBlockFile scope, else 0
fn dil_discriminator(dl: i32) -> u32 {
    let sc = di_slot(dl, "scope");
    if sc >= 0 && di_kind(sc) == DIK_LEXICALBLOCKFILE { return di_int(sc, "discriminator") as! u32; }
    return 0;
}

// decodeDiscriminator(D, BD, DF, CI)
fn dsc_decode(d: u32) -> u32, u32, u32 {
    let bd = dsc_unsigned_from_prefix(d);
    let df = dsc_unsigned_from_prefix(dsc_next_component(d));
    let ci = dsc_unsigned_from_prefix(dsc_next_component(dsc_next_component(d)));
    return bd, df, ci;
}
// encodeDiscriminator(BD, DF, CI): false when a component does not fit
fn dsc_encode(bd: u32, df: u32, ci: u32) -> bool, u32 {
    let comps: u32[3] = [bd, df, ci];
    var remaining: u64 = (bd as u64) + (df as u64) + (ci as u64);
    var i: i64 = 0;
    var ret: u32 = 0;
    var next: u32 = 0;
    while remaining > 0 {
        let c = comps[i];
        i++;
        remaining -= c as u64;
        let ec = dsc_encode_component(c);
        // (a shift by 32 or more leaves nothing: the decode check below catches the overflow)
        if next < 32 { ret = ret | (ec << next); }
        next += dsc_encoding_bits(c);
    }
    let tbd, tdf, tci = dsc_decode(ret);
    if tbd == bd && tdf == df && tci == ci { return true, ret; }
    return false, 0;
}

// getBaseDiscriminator / getDuplicationFactor / getCopyIdentifier (no FS discriminators)
fn dil_base_discriminator(dl: i32) -> u32 {
    let d = dil_discriminator(dl);
    if dsc_is_pseudo_probe(d) { fatal("DILocation: base discriminators of pseudo-probe discriminators are not ported yet"); }
    return dsc_unsigned_from_prefix(d);
}
fn dil_duplication_factor(dl: i32) -> u32 {
    let r = dsc_unsigned_from_prefix(dsc_next_component(dil_discriminator(dl)));
    return if r == 0 { 1 } else { r };
}
fn dil_copy_identifier(dl: i32) -> u32 {
    return dsc_unsigned_from_prefix(dsc_next_component(dsc_next_component(dil_discriminator(dl))));
}

// cloneWithDiscriminator(D): the location in a DILexicalBlockFile(Scope, File, D), skipping enclosing
// DILexicalBlockFiles that already have a discriminator
fn dil_clone_with_discriminator(dl: i32, d: u32) -> i32 {
    var sc = di_slot(dl, "scope");
    while sc >= 0 && di_kind(sc) == DIK_LEXICALBLOCKFILE && di_int(sc, "discriminator") != 0 { sc = di_slot(sc, "scope"); }
    // DILocation::getFile: the original scope's file
    let osc = di_slot(dl, "scope");
    let file = if osc >= 0 && di_kind(osc) == DIK_FILE { osc } else if osc >= 0 { di_slot(osc, "file") } else { -1 };
    var slots: i32[3] = [-1, -1, -1];
    slots[0] = sc;
    slots[1] = file;
    slots[2] = md_int(d as i64);
    let nsc = md_get(MK_DI, DIK_LEXICALBLOCKFILE as i32, slots, false);
    let implicit = di_int(dl, "isImplicitCode") != 0;
    return di_location_get_atom(di_int(dl, "line"), di_int(dl, "column"), nsc, di_slot(dl, "inlinedAt"), implicit,
                                di_int(dl, "atomGroup"), di_int(dl, "atomRank"));
}

// cloneByMultiplyingDuplicationFactor(DF): the location with its duplication factor multiplied by DF; false when
// the discriminator cannot encode it
fn dil_clone_by_multiplying_duplication_factor(dl: i32, df0: u32) -> bool, i32 {
    if dsc_is_pseudo_probe(dil_discriminator(dl)) { return true, dl; }
    let df = df0 * dil_duplication_factor(dl);
    if df <= 1 { return true, dl; }
    let bd = dil_base_discriminator(dl);
    let ci = dil_copy_identifier(dl);
    let ok, d = dsc_encode(bd, df, ci);
    if !ok { return false, -1; }
    return true, dil_clone_with_discriminator(dl, d);
}
