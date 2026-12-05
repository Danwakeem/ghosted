#!/usr/bin/env bash
# Conform clips for the scene 1 draft cut (production/edits/main.yaml). Editor tooling, 2026-12-05.
#
# The timeline schema (animation-studio/timeline@1) has trims and cuts but no speed change, so:
#   - retimed / spliced shots are built here from their APPROVED takes (source sha256 checked
#     against take.yaml first), using frame repeats or drops only, no interpolation;
#   - shots without an approved take get a PLACEHOLDER clip: the shot's spec first_frame keyframe
#     held for its script screen time, with a red PLACEHOLDER banner and frame.
# The timeline references each output by path and sha256. Outputs are git-ignored media; rerun
# this script from the repository root to rebuild them (an existing output is left untouched).
# Needs ffmpeg and, for the banners, swift (macOS; label.swift).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production
OUT=$P/edits/conform/sc01
mkdir -p "$OUT/labels"
ENC=(-c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an -map_metadata -1 -fflags +bitexact -flags:v +bitexact)

sha() { shasum -a 256 "$1" | awk '{print $1}'; }

# approved_src <shot dir> <take>: prints the take's video path after checking it against take.yaml
approved_src() {
  local dir=$P/scenes/sc01/shots/$1 take=$2
  local want got approved
  approved=$(awk '/^ *approved_take:/{print $2; exit}' "$dir/shot.yaml")
  [ "$approved" = "$take" ] || { echo "sc01-$1: $take is not the approved take ($approved)" >&2; exit 1; }
  want=$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$dir/takes/$take/take.yaml")
  got=$(sha "$dir/takes/$take/output-1.mp4")
  [ "$want" = "$got" ] || { echo "sc01-$1/$take: output-1.mp4 differs from take.yaml" >&2; exit 1; }
  echo "$dir/takes/$take/output-1.mp4"
}

# seg <label> <a> <b> <M>: source frames [a,b) retimed to exactly M frames by repeat/drop
seg() {
  echo "[0:v]trim=start_frame=$2:end_frame=$3,setpts=(PTS-STARTPTS)*$4/($3-$2),fps=24,tpad=stop_mode=clone:stop=4,trim=end_frame=$4,setpts=PTS-STARTPTS[$1]"
}

build() { # build <name> <ffmpeg args...>
  local f=$OUT/$1.mp4; shift
  if [ -e "$f" ]; then echo "exists $f $(sha "$f")"; return; fi
  ffmpeg -nostdin -y -v error "$@" "${ENC[@]}" "$f"
  echo "built  $f $(sha "$f") frames=$(ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$f")"
}

# 1.5b sc01-sh055 t004: source [0,110) at 110/72 (~152.8%) -> 72 frames (review t004-r1).
SRC=$(approved_src sh055 t004)
build sh055-t004-retime -i "$SRC" -filter_complex "$(seg v 0 110 72)" -map '[v]'

# 1.6 sc01-sh060 t006: splice source 0-46 / 52-57 / 81-95 (inclusive) -> 60 / 6 / 30 frames
# (review t006-r1 finding 2: warm spans stretched by frame repeats, the dark held 6 frames).
SRC=$(approved_src sh060 t006)
build sh060-t006-splice -i "$SRC" -filter_complex "$(seg a 0 47 60);$(seg b 52 58 6);$(seg c 81 96 30);[a][b][c]concat=n=3:v=1:a=0[v]" -map '[v]'

# 1.15a sc01-sh150 t002: the whole take, 97 frames -> 72 (4.042 s to 3 s, ~1.35x; review t002-r1).
SRC=$(approved_src sh150 t002)
build sh150-t002-retime -i "$SRC" -filter_complex "$(seg v 0 97 72)" -map '[v]'

# Placeholders: <shot> <script row> <seconds> <still (production-relative)> <why>
placeholder() {
  local shot=$1 row=$2 secs=$3 still=$P/$4 why=$5
  local label=$OUT/labels/$shot.png
  [ -e "$label" ] || swift "$OUT/label.swift" "$label" \
    "PLACEHOLDER  $row  sc01-$shot  (${secs} s still)" "$why. Still: $4"
  build "$shot-placeholder" -loop 1 -framerate 24 -i "$still" -i "$label" \
    -filter_complex "[0:v]scale=1280:720,setsar=1[b];[b][1:v]overlay=0:0,format=yuv420p[v]" \
    -map '[v]' -frames:v $((secs * 24))
}
placeholder sh050 1.5a 3 scenes/sc01/shots/sh050/keyframes/first-frame-v3.png "No approved take (revision, spec v3)"
placeholder sh080 1.8  4 scenes/sc01/shots/sh080/keyframes/first-frame-v2.png "No approved take (generating)"
placeholder sh130 1.13 3 scenes/sc01/shots/sh130/keyframes/first-frame-v1.png "No approved take (revision)"
placeholder sh140 1.14 2 scenes/sc01/shots/sh140/keyframes/first-frame-v1.png "No approved take (in review)"
placeholder sh155 1.15b 3 scenes/sc01/shots/sh155/keyframes/first-frame-v1.png "No approved take (spec awaiting approval)"
placeholder sh160 1.16 4 scenes/sc01/shots/sh160/keyframes/first-frame-v1.png "No approved take (in review)"
placeholder sh175 1.17b 2 scenes/sc01/shots/sh175/keyframes/first-frame-v1.png "No approved take (revision, not generated)"
placeholder sh180 1.18 4 scenes/sc01/shots/sh180/keyframes/first-frame-v2.png "No approved take (revision, spec v2)"
