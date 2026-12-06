#!/usr/bin/env bash
# Previews of the 1.3 slip and the 1.5a retime, with the scratch dialogue. Editor, 2026-12-06.
#   preview/sc01-1.5-retimed.mp4  1.4 through 1.5b from main.yaml (preview-range.py)
#   preview/sc01-1.3-slip.mp4     1.3 from main-DRAFT-v5d (old timing), then from main.yaml (new), labeled
# Outputs are git-ignored media, left untouched if they exist. Needs ffmpeg, python3 and swift (labels).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; PRE=$C/preview; OLD=production/exports/main/main-DRAFT-v5d/main-DRAFT-v5d.mp4
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
[ -e "$PRE/sc01-1.5-retimed.mp4" ] || python3 -I "$C/preview-range.py" 1.4 1.5b "$PRE/sc01-1.5-retimed.mp4"
if [ ! -e "$PRE/sc01-1.3-slip.mp4" ]; then
  python3 -I "$C/preview-range.py" 1.3 1.3 "$TMP/new.mp4"
  swift "$C/caption.swift" "$TMP/a.png" 230 52 30 0.6 "A: old timing"
  swift "$C/caption.swift" "$TMP/b.png" 470 52 30 0.6 "B: new, 2nd phrase earlier"
  ffmpeg -nostdin -v error -i "$OLD" -i "$TMP/new.mp4" -i "$TMP/a.png" -i "$TMP/b.png" -filter_complex \
    "[0:v]trim=start_frame=153:end_frame=225,setpts=PTS-STARTPTS,setsar=1[o];[o][2:v]overlay=W-w-24:24,format=yuv420p[ov];[1:v]setsar=1[n];[n][3:v]overlay=W-w-24:24,format=yuv420p[nv];\
[0:a]atrim=start=6.375:end=9.375,asetpts=PTS-STARTPTS[oa];[1:a]atrim=end=3,asetpts=PTS-STARTPTS[na];[ov][oa][nv][na]concat=n=2:v=1:a=1[v][a]" \
    -map '[v]' -map '[a]' -c:v libx264 -crf 16 -preset medium -pix_fmt yuv420p -r 24 -c:a aac -b:a 160k -movflags +faststart -map_metadata -1 "$PRE/sc01-1.3-slip.mp4"
  echo "built $PRE/sc01-1.3-slip.mp4"
fi
