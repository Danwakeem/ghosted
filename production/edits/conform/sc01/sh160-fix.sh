#!/usr/bin/env bash
# 1.16: an edit over the take sc01-sh160 t004 (UNAPPROVED, under review), frames 0-95, timing A as before. Editor, 2026-12-06.
# Replacement mouths for the whole line (the art director's 1.14 sculpts fitted to every pose, mouths-sh160/, SHA256SUMS) and a
# small stop-motion shake of the screen-right closet door after the slam. Method and exposure sheet: sh160-fix.py. Outside the patches the picture is
# the take's, byte for byte, before encoding. Output: sh160-t004-fix.mp4 (git-ignored, left untouched if it exists).
# Needs ffmpeg and uv with numpy and opencv already in its cache (--offline: nothing is downloaded).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; S=production/scenes/sc01/shots/sh160; T=$S/takes/t004; F=$C/sh160-t004-fix.mp4
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
[ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$T/take.yaml")" = "$(shasum -a 256 "$T/output-1.mp4" | awk '{print $1}')" ] \
  || { echo "sc01-sh160/t004: output-1.mp4 differs from take.yaml" >&2; exit 1; }
(cd "$C/mouths-sh160" && shasum -a 256 -c --quiet SHA256SUMS)
if [ ! -e "$F" ]; then
  ffmpeg -nostdin -v error -i "$T/output-1.mp4" -an -frames:v 96 -f rawvideo -pix_fmt yuv420p "$TMP/take.yuv"
  uv run --offline --no-project --with numpy --with opencv-python-headless python "$C/sh160-fix.py" "$TMP" "$C/mouths-sh160"
  ffmpeg -nostdin -v error -f rawvideo -pix_fmt yuv420p -s 1280x720 -r 24 -i "$TMP/out.yuv" -c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an \
    -map_metadata -1 -fflags +bitexact -flags:v +bitexact "$F"
fi
echo "$F $(shasum -a 256 "$F" | awk '{print $1}')"
