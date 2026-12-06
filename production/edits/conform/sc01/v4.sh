#!/usr/bin/env bash
# Conform clips added for the scene 1 cut main-DRAFT-v4. Editor, 2026-12-05.
#   1.17b sc01-sh175 t002 (approved): source frames 24-71 ([1,3) s, review t002-r1), with frames
#         37-38 (Date 1's face doubles, anatomy audit) covered by frame 36 (D-0024). 48 frames.
# Frame repeats only, no interpolation; the take's sha256 is checked against take.yaml first.
# Output is git-ignored media pinned by sha256 in production/edits/main.yaml; an existing output
# is left untouched. Run from anywhere inside the repository; needs ffmpeg.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production
OUT=$P/edits/conform/sc01
ENC=(-c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an -map_metadata -1 -fflags +bitexact -flags:v +bitexact)
sha() { shasum -a 256 "$1" | awk '{print $1}'; }

# remap <shot> <take> <name> <map>: map lists source frames or ascending ranges a-b (inclusive)
# in output order; the take must be the shot's approved take.
remap() {
  local shot=$1 take=$2 name=$3 map=$4 dir src f segs=() total=0 a b chain labels=""
  dir=$P/scenes/sc01/shots/$shot
  [ "$(awk '/^ *approved_take:/{print $2; exit}' "$dir/shot.yaml")" = "$take" ] || { echo "sc01-$shot: $take is not the approved take" >&2; exit 1; }
  src=$dir/takes/$take/output-1.mp4
  [ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$dir/takes/$take/take.yaml")" = "$(sha "$src")" ] || { echo "sc01-$shot/$take: output-1.mp4 differs from take.yaml" >&2; exit 1; }
  f=$OUT/$name.mp4
  if [ -e "$f" ]; then echo "exists $f $(sha "$f")"; return; fi
  for tok in $map; do
    if [[ $tok == *-* ]]; then a=${tok%-*}; b=${tok#*-}; else a=$tok; b=$tok; fi
    segs+=("$a:$((b + 1))"); total=$((total + b - a + 1))
  done
  chain="[0:v]split=${#segs[@]}$(for i in "${!segs[@]}"; do printf '[s%d]' "$i"; done)"
  for i in "${!segs[@]}"; do
    chain+=";[s$i]trim=start_frame=${segs[$i]%:*}:end_frame=${segs[$i]#*:},setpts=PTS-STARTPTS[t$i]"
    labels+="[t$i]"
  done
  chain+=";${labels}concat=n=${#segs[@]}:v=1:a=0,setpts=N/(24*TB)[v]"
  ffmpeg -nostdin -y -v error -i "$src" -filter_complex "$chain" -map '[v]' -frames:v "$total" "${ENC[@]}" "$f"
  echo "built  $f $(sha "$f") frames=$(ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$f")"
}

remap sh175 t002 sh175-t002-hold36 "24-36 36 36 39-71"
