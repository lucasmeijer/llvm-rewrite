#!/usr/bin/env bash
# Serve the status page on :8090 and regenerate it every 10 minutes from the latest origin/main.
# Run in tmux: tmux new-session -d -s status /work/scripts/status-page/serve.sh
out=/persistent/llvm-rewrite/status
mkdir -p "$out"
python3 -m http.server 8090 --directory "$out" >/dev/null 2>&1 &
while true; do
  git -C /work pull -q --ff-only origin main 2>/dev/null
  python3 /work/scripts/status-page/gen.py --out "$out"
  /work/scripts/prune-oracle-cache.sh 20 >/dev/null 2>&1
  sleep 600
done
