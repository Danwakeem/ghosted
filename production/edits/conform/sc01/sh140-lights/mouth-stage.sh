#!/usr/bin/env bash
# The lossless picture behind sh140-t004-mouths.mp4: t004 frames 0-65 with the swapped mouths, before
# encoding. Usage: mouth-stage.sh OUT.yuv (1280x720 yuv420p, raw). Inputs are sha256-checked. Editor, 2026-12-06.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; T=production/scenes/sc01/shots/sh140/takes/t004
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
(cd "$C/mouths-sh140" && shasum -a 256 -c --quiet SHA256SUMS)
[ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$T/take.yaml")" = "$(shasum -a 256 "$T/output-1.mp4" | awk '{print $1}')" ] \
  || { echo "sc01-sh140/t004: output-1.mp4 differs from take.yaml" >&2; exit 1; }
ffmpeg -nostdin -v error -i "$T/output-1.mp4" -an -frames:v 66 -f rawvideo -pix_fmt yuv420p "$TMP/take.yuv"
for m in rest m oh ah n oo; do ffmpeg -nostdin -v error -i "$C/mouths-sh140/$m.png" -f rawvideo -pix_fmt yuv444p "$TMP/$m.444"; done
ffmpeg -nostdin -v error -i "$C/mouths-sh140/patch-mask.png" -f rawvideo -pix_fmt gray "$TMP/mask.gray"
cp "$C/mouths-sh140/drift.txt" "$TMP/"
python3 -I "$C/mouths-sh140.py" "$TMP" | tail -1
mv "$TMP/out.yuv" "$1"
