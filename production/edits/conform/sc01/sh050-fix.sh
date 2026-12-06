#!/usr/bin/env bash
# 1.5a: an edit over the APPROVED take sc01-sh050 t010, frames 0-77. Editor, 2026-12-06.
# Swapped mouths (AH and N by the art director, mouths-sh050/, SHA256SUMS), the marks on Kathy's trousers painted out, and
# the smudge on the wall above the couch removed. Method and exposure sheet: sh050-fix.py. Outside the patches the picture is
# the take's, byte for byte, before encoding. Output: sh050-t010-fix.mp4 (git-ignored, left untouched if it exists).
# Needs ffmpeg and uv with numpy and opencv already in its cache (--offline: nothing is downloaded).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; S=production/scenes/sc01/shots/sh050; T=$S/takes/t010; F=$C/sh050-t010-fix.mp4
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
[ "$(awk '/^  approved_take:/{print $2}' "$S/shot.yaml")" = t010 ] || { echo "t010 is not the approved take" >&2; exit 1; }
[ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$T/take.yaml")" = "$(shasum -a 256 "$T/output-1.mp4" | awk '{print $1}')" ] \
  || { echo "sc01-sh050/t010: output-1.mp4 differs from take.yaml" >&2; exit 1; }
(cd "$C/mouths-sh050" && shasum -a 256 -c --quiet SHA256SUMS)
if [ ! -e "$F" ]; then
  ffmpeg -nostdin -v error -i "$T/output-1.mp4" -an -frames:v 78 -f rawvideo -pix_fmt yuv420p "$TMP/take.yuv"
  for m in ah n; do ffmpeg -nostdin -v error -i "$C/mouths-sh050/$m.png" -f rawvideo -pix_fmt yuv444p "$TMP/$m.444"; done
  uv run --offline --no-project --with numpy --with opencv-python-headless python "$C/sh050-fix.py" "$TMP" "$C/mouths-sh050"
  ffmpeg -nostdin -v error -f rawvideo -pix_fmt yuv420p -s 1280x720 -r 24 -i "$TMP/out.yuv" -c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an \
    -map_metadata -1 -fflags +bitexact -flags:v +bitexact "$F"
fi
echo "$F $(shasum -a 256 "$F" | awk '{print $1}')"
