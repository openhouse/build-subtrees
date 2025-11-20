#!/usr/bin/env bash
# Simple smoke test for build-subtrees
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SCRIPT="${ROOT_DIR}/bin/build-subtrees"

tmp="$(mktemp -d)"
cleanup() { rm -rf "$tmp"; }
trap cleanup EXIT

# Build a tiny source tree
mkdir -p "$tmp/src/a/b" "$tmp/src/images" "$tmp/src/audio"
printf 'alpha\n' > "$tmp/src/a/readme.txt"
printf 'beta\n'  > "$tmp/src/a/b/config.json"
printf 'gamma\n' > "$tmp/src/a/b/config.local.json"
: > "$tmp/src/images/pic.jpg"
: > "$tmp/src/audio/foo.m4a"

# Create TSV
cat > "$tmp/freq.tsv" <<'TSV'
count	path
3	a/b/config.json
2	a/b/config*.json
1	images/*.jpg
1	".m4a"
TSV

# Dry-run shouldn't create buckets
"$SCRIPT" -s "$tmp/src" -i "$tmp/freq.tsv" --dry-run >"$tmp/out.txt" 2>&1 || true
test ! -d "$tmp/gte01"

# Real run
"$SCRIPT" -s "$tmp/src" -i "$tmp/freq.tsv" -o "$tmp/dest"

# Buckets should exist
test -d "$tmp/dest/gte01"
test -d "$tmp/dest/gte02"
test -d "$tmp/dest/gte03"

# Mirror should preserve relative paths
test -f "$tmp/dest/gte01/a/b/config.json"
test -f "$tmp/dest/gte02/a/b/config.json"
test -f "$tmp/dest/gte03/a/b/config.json"

# Wildcards and extension-only
test -f "$tmp/dest/gte01/images/pic.jpg"
test -f "$tmp/dest/gte01/audio/foo.m4a"

echo "OK: smoke test passed."