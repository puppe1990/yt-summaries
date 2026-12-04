#!/usr/bin/env bash
# Self-hosted Fraunces, Source Serif 4 and IBM Plex Mono for the darkroom reader.
# Usage: bash scripts/vendor_fonts.sh
set -euo pipefail

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="$ROOT/web/static/fonts"
mkdir -p "$DEST"

TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cd "$TMP"

npm pack @fontsource-variable/fraunces @fontsource-variable/source-serif-4 @fontsource/ibm-plex-mono

extract_woff2() {
  local tarball="$1" file="$2" dest_name="$3"
  tar -xzf "$tarball"
  cp "package/files/$file" "$DEST/$dest_name"
  rm -rf package
}

extract_woff2 fontsource-variable-fraunces-*.tgz fraunces-latin-wght-normal.woff2 fraunces-latin-wght-normal.woff2
extract_woff2 fontsource-variable-source-serif-4-*.tgz source-serif-4-latin-wght-normal.woff2 source-serif-4-latin-wght-normal.woff2
extract_woff2 fontsource-ibm-plex-mono-*.tgz ibm-plex-mono-latin-400-normal.woff2 ibm-plex-mono-latin-400-normal.woff2
extract_woff2 fontsource-ibm-plex-mono-*.tgz ibm-plex-mono-latin-500-normal.woff2 ibm-plex-mono-latin-500-normal.woff2

python3 - <<PY
import os
dest = "$DEST"
want = [
    "fraunces-latin-wght-normal.woff2",
    "source-serif-4-latin-wght-normal.woff2",
    "ibm-plex-mono-latin-400-normal.woff2",
    "ibm-plex-mono-latin-500-normal.woff2",
]
for name in want:
    path = os.path.join(dest, name)
    with open(path, "rb") as f:
        magic = f.read(4)
    if magic != b"wOF2":
        raise SystemExit(f"{path} não é woff2 (magic {magic!r})")
    print(f"{os.path.getsize(path):10}  {name}")
PY
