#!/bin/bash
# Keeps the newest results of each project on a separate branch named "results".
set -euo pipefail
P="${1:-}"
[[ "$P" =~ ^[A-Za-z][A-Za-z0-9]*$ ]] && [ -f out/README.md ] || exit 0
URL="https://x-access-token:${TOKEN}@github.com/${GITHUB_REPOSITORY}.git"
PUB="$(mktemp -d)/pub"
git clone -q --depth 1 --branch results "$URL" "$PUB" 2>/dev/null || { git init -q "$PUB"; git -C "$PUB" remote add origin "$URL"; }
mkdir -p "$PUB/$P"
for part in mac iphone; do [ ! -f "out/steps-$part.tsv" ] || rm -f "$PUB/$P/tour-$part"*; done
cp out/README.md "$PUB/$P/"
cp out/*.png "$PUB/$P/" 2>/dev/null || true
cd "$PUB"
{ echo "# Newest results"; echo; for d in */; do echo "- [${d%/}](${d%/}/README.md)"; done; } > README.md
git checkout -q --orphan fresh
git add -A
git -c user.name="Cloud Mac" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" commit -qm "Results for $P"
git push -q --force origin fresh:results
