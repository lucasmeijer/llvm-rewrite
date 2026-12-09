#!/usr/bin/env bash
# Makes sure LLVM 23.1.5's llvm-profdata is installed at /persistent/toolchains/llvm-23.1.5-tools/bin and prints its
# path. /opt/llvm-23.1.5 has no llvm-profdata; `import-llvm` needs it to turn the text / raw profiles of LLVM's tests
# into the indexed profiles opt reads (`llvm-profdata merge`, see "import-llvm" in docs/testing.md).
# It comes from the official release tarball, whose bin/opt is byte-identical to /opt/llvm-23.1.5/bin/opt (checked
# with sha256sum). Streams the 1.2 GB archive once and keeps only the 10 MB binary.
set -euo pipefail

root=/persistent/toolchains/llvm-23.1.5-tools
tool="$root/bin/llvm-profdata"
url=https://github.com/llvm/llvm-project/releases/download/llvmorg-23.1.5/LLVM-23.1.5-Linux-X64.tar.zst

if [ ! -x "$tool" ]; then
  mkdir -p "$root/bin"
  exec 9>"$root/.install.lock"
  flock 9
  if [ ! -x "$tool" ]; then
    tmp="$(mktemp -d "$root/.download.XXXXXX")"
    trap 'rm -rf "$tmp"' EXIT
    echo "ensure-llvm-profdata: extracting llvm-profdata from the LLVM 23.1.5 release (once per template)..." >&2
    curl -fsSL "$url" | zstd -d --long=31 | tar x -C "$tmp" --wildcards '*/bin/llvm-profdata'
    mv "$tmp"/*/bin/llvm-profdata "$tool"
  fi
fi
echo "$tool"
