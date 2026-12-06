#!/usr/bin/env bash
# The 1.9 to 1.14 stretch of main-DRAFT-v5d on its own, with the scratch dialogue, for review.
# Editor, 2026-12-06. Cuts frames 609-913 (1.9 in, 1.14 out) from the clean render. The output is
# git-ignored media; an existing file is left untouched.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
SRC=production/exports/main/main-DRAFT-v5d/main-DRAFT-v5d.mp4
F=production/edits/conform/sc01/preview/sc01-scare-to-joke.mp4
A=609; B=914
[ -e "$F" ] && { echo "exists $F"; exit 0; }
ffmpeg -nostdin -v error -i "$SRC" -filter_complex \
  "[0:v]trim=start_frame=$A:end_frame=$B,setpts=PTS-STARTPTS[v];[0:a]atrim=start=$(python3 -c "print($A/24)"):end=$(python3 -c "print($B/24)"),asetpts=PTS-STARTPTS[a]" \
  -map '[v]' -map '[a]' -c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -r 24 -c:a aac -b:a 128k -movflags +faststart -map_metadata -1 "$F"
echo "built $F"
