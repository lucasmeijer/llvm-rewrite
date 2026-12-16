#!/bin/bash
# mir_pass_check.sh <pass> <file.ll>... : run one machine pass of ours on llc's MIR and diff with llc.
#
#   llc -O2 -stop-before=<pass> f.ll        -> in.mir   (llc's input to the pass)
#   llc -O2 -run-pass=<pass> in.mir         -> ref.mir  (default; STOPAFTER=1: llc -O2 -stop-after=<pass> f.ll)
#   impl/jai/bin/llc -O2 f.ll -jai-ra-mir=in.mir -jai-run-pass=<pass> -> out.mir
#
# Prints "same|DIFF|FAIL <file>" per file (bodies compared; metadata numbers and debug-instr numbers stripped).
# -run-pass is the better reference: our MIR driver rebuilds the function like MIParser (blocks numbered in layout
# order, successor probabilities normalized, unnamed allocas unlinked), which -stop-after does not. Known
# artifacts either way: inline asm operands are not parsed; llc's own stack-coloring crashes on reparsed MIR with
# unnamed allocas. Env: OUT (default /tmp/mir_pass_check), J (our llc), LLCFLAGS, STOPAFTER, JOBS (default 1).
# Sweep: impl/jai/tools/mir_pass_check.sh machine-sink tests/e2e/O2/**/*.ll | awk '{print $1}' | sort | uniq -c
p=$1; shift
root=$(cd "$(dirname "$0")/../../.." && pwd)
L=/opt/llvm-23.1.5/bin; J=${J:-$root/impl/jai/bin/llc}; OUT=${OUT:-/tmp/mir_pass_check}
mkdir -p "$OUT"
one() {
    f=$1; n=$(basename "$f" .ll); [ "$n" = in ] && n=$(basename "$(dirname "$f")"); b=$OUT/$n.$p
    $L/llc -O2 $LLCFLAGS -stop-before=$p "$f" -o $b.in.mir 2>$b.err || { echo "FAIL $f (llc -stop-before)"; return; }
    if [ -n "$STOPAFTER" ]; then $L/llc -O2 $LLCFLAGS -stop-after=$p "$f" -o $b.ref.mir 2>>$b.err
    else $L/llc -O2 $LLCFLAGS -run-pass=$p $b.in.mir -o $b.ref.mir 2>>$b.err; fi || { echo "FAIL $f (llc reference)"; return; }
    $J -O2 "$f" -jai-ra-mir=$b.in.mir -jai-run-pass=$p -o $b.out.mir 2>>$b.err || { echo "FAIL $f ($(grep -m1 error $b.err))"; return; }
    strip() { sed -n '/^body:/,/^\.\.\./p' $1 | sed -E 's/, !(tbaa|alias.scope|noalias|range) ![0-9]+//g; s/ debug-instr-number [0-9]+//; s/ (from|into) `[^`]*`//g'; }
    if diff <(strip $b.ref.mir) <(strip $b.out.mir) > $b.diff; then echo "same $f"; else echo "DIFF $f ($(grep -c '^[<>]' $b.diff) lines, $b.diff)"; fi
}
export -f one; export p L J OUT LLCFLAGS STOPAFTER
printf '%s\n' "$@" | xargs -P ${JOBS:-1} -I{} bash -c 'one "$@"' _ {}
