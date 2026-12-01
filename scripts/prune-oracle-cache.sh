#!/usr/bin/env bash
# Keep the shared oracle cache (/persistent/llvm-rewrite/oracle-cache) under a size cap by deleting the least
# recently used entries (by atime; the filesystem updates atime at most daily, which is fine for this).
# Safe at any time: entries are re-created on demand. usage: scripts/prune-oracle-cache.sh [max-GB, default 20]
set -euo pipefail
max=$(( ${1:-20} * 1000000000 ))
dir=/persistent/llvm-rewrite/oracle-cache
[ -d "$dir" ] || exit 0
total=$(du -sb "$dir" | cut -f1)
[ "$total" -le "$max" ] && { echo "oracle cache: $((total/1000000)) MB, under the cap"; exit 0; }
find "$dir" -type f -printf '%A@ %s %p\n' | sort -n | awk -v over=$((total-max)) '{ if (freed >= over) exit; print $3; freed += $2 }' | xargs -r rm -f
echo "oracle cache: pruned to $(du -sh "$dir" | cut -f1)"
