#!/usr/bin/env bash
# 1.9: an edit over the APPROVED take sc01-sh090 t004, frames 15-86, normal speed (D-0031). Editor, 2026-12-06.
#   sh090-t004-drawer.mp4        the sweater rides with the drawer (used in main.yaml)
#   sh090-t004-drawer-empty.mp4  the alternative: the inside plain, dark and empty
# Method: sh090-drawer.py. Outside the drawer opening the picture is the take's, byte for byte, before encoding. Outputs are
# git-ignored and left untouched if they exist. Needs ffmpeg and uv with numpy and opencv already in its cache (--offline).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; S=production/scenes/sc01/shots/sh090; T=$S/takes/t004
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
[ "$(awk '/^  approved_take:/{print $2}' "$S/shot.yaml")" = t004 ] || { echo "t004 is not the approved take" >&2; exit 1; }
[ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$T/take.yaml")" = "$(shasum -a 256 "$T/output-1.mp4" | awk '{print $1}')" ] \
  || { echo "sc01-sh090/t004: output-1.mp4 differs from take.yaml" >&2; exit 1; }
for m in ride empty; do
  F=$C/sh090-t004-drawer.mp4; [ $m = empty ] && F=$C/sh090-t004-drawer-empty.mp4
  if [ ! -e "$F" ]; then
    [ -e "$TMP/take.yuv" ] || ffmpeg -nostdin -v error -i "$T/output-1.mp4" -an -f rawvideo -pix_fmt yuv420p "$TMP/take.yuv"
    uv run --offline --no-project --with numpy --with opencv-python-headless python "$C/sh090-drawer.py" "$TMP" $m
    ffmpeg -nostdin -v error -f rawvideo -pix_fmt yuv420p -s 1280x720 -r 24 -i "$TMP/out.yuv" -c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an \
      -map_metadata -1 -fflags +bitexact -flags:v +bitexact "$F"
  fi
  echo "$F $(shasum -a 256 "$F" | awk '{print $1}')"
done
