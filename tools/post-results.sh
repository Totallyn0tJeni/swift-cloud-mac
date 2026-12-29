#!/bin/bash
# Keeps the newest results of each project on a separate branch named "results".
set -euo pipefail
P="${1:-}"
[[ "$P" =~ ^[A-Za-z][A-Za-z0-9]*$ ]] && [ -f out/README.md ] || exit 0
URL="${RESULTS_URL:-https://x-access-token:${TOKEN}@github.com/${GITHUB_REPOSITORY}.git}"
post() {
  PUB="$(mktemp -d)/pub"
  git clone -q --depth 1 --branch results "$URL" "$PUB" 2>/dev/null || { git init -q "$PUB"; git -C "$PUB" remote add origin "$URL"; }
  mkdir -p "$PUB/$P"
  for part in mac iphone; do [ ! -f "out/steps-$part.tsv" ] || rm -f "$PUB/$P/tour-$part"*; done
  cp out/README.md "$PUB/$P/"
  cp out/*.png "$PUB/$P/" 2>/dev/null || true
  cd "$PUB"
  SEEN=$(git rev-parse -q --verify refs/remotes/origin/results || true)
  { echo "# Newest results"; echo; for d in */; do echo "- [${d%/}](${d%/}/README.md)"; done; } > README.md
  git checkout -q --orphan fresh
  git add -A
  git -c user.name="Cloud Mac" -c user.email="41898282+github-actions[bot]@users.noreply.github.com" commit -qm "Results for $P"
  # Refuses to overwrite results that another run posted in the meantime
  git push -q --force-with-lease="results:$SEEN" origin fresh:results
}

for try in 1 2 3 4 5; do
  if (post); then exit 0; fi
  echo "Another run posted first. Trying again."
  sleep $((try * 3))
done
exit 1
