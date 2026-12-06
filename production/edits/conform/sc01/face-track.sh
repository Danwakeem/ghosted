#!/usr/bin/env bash
# Base frames and head tracking for the replacement mouths planned in mouths-plan.md. Editor, 2026-12-06.
# For each shot: mouths-<shot>/base.png (the base frame, lossless) and mouths-<shot>/drift.txt
# (face-track.py). Takes are checked against take.yaml. Existing files are replaced only by rerunning
# with the same result; delete a folder to rebuild it. Needs ffmpeg and python3.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production; OUT=$P/edits/conform/sc01
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
track() { # track <shot> <take> <base frame>
  local d=$P/scenes/sc01/shots/$1/takes/$2 o=$OUT/mouths-$1
  [ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$d/take.yaml")" = "$(shasum -a 256 "$d/output-1.mp4" | awk '{print $1}')" ] \
    || { echo "sc01-$1/$2: output-1.mp4 differs from take.yaml" >&2; exit 1; }
  mkdir -p "$o"
  ffmpeg -nostdin -y -v error -i "$d/output-1.mp4" -vf "select='eq(n,$3)'" -frames:v 1 -pix_fmt rgb24 -map_metadata -1 -fflags +bitexact "$o/base.png"
  ffmpeg -nostdin -y -v error -i "$d/output-1.mp4" -an -frames:v 97 -vf gblur=sigma=0.8 -f rawvideo -pix_fmt gray "$TMP/$1.gray"
  python3 -I "$OUT/face-track.py" "$TMP/$1.gray" "$1" "$o/drift.txt"
}
track sh050 t010 30 &
track sh030 t008 36 &
track sh170 t004 10 &
wait %1; wait %2; wait %3
# 1.5a's mouth is only about 27 px wide: the same base enlarged 4x round it (native x131-450, y89-268), to draw on.
ffmpeg -nostdin -y -v error -i "$OUT/mouths-sh050/base.png" -vf "crop=320:180:131:89,scale=1280:720:flags=lanczos" -pix_fmt rgb24 -map_metadata -1 -fflags +bitexact "$OUT/mouths-sh050/base-4x.png"
