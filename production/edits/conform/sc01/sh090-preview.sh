#!/usr/bin/env bash
# preview/sc01-1.9-drawer.mp4: 1.9 as it was (take t004, frames 15-86), then with the sweater riding in the drawer. Silent. Editor, 2026-12-06.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; F=$C/preview/sc01-1.9-drawer.mp4; TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
[ -e "$F" ] && { echo "exists $F"; exit 0; }
swift "$C/caption.swift" "$TMP/a.png" 130 52 30 0.6 "A: old"; swift "$C/caption.swift" "$TMP/b.png" 140 52 30 0.6 "B: new"
ffmpeg -nostdin -v error -i production/scenes/sc01/shots/sh090/takes/t004/output-1.mp4 -i "$C/sh090-t004-drawer.mp4" -i "$TMP/a.png" -i "$TMP/b.png" -filter_complex \
  "[0:v]trim=start_frame=15:end_frame=87,setpts=PTS-STARTPTS,setsar=1[o];[o][2:v]overlay=24:H-h-24,format=yuv420p[x];[1:v]setsar=1[n];[n][3:v]overlay=24:H-h-24,format=yuv420p[y];[x][y]concat=n=2:v=1:a=0,setpts=N/(24*TB)[v]" \
  -map '[v]' -an -c:v libx264 -crf 14 -preset medium -pix_fmt yuv420p -r 24 -movflags +faststart -map_metadata -1 "$F"
echo "built $F"
