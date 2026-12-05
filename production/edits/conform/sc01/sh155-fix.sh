#!/usr/bin/env bash
# Edit-fix tests for 1.15b (sc01-sh155), D-0023 (free edit fixes before retakes). Editor, 2026-12-05.
# Each test is the [0,3) s window (source frames 0-71, 72 frames, native 24 fps, no retime) with
# the extra-arm frames replaced by repeats of the nearest clean frame: same length, frame repeats
# only, no interpolation. Source sha256 is checked against take.yaml first. Bad ranges were found
# on native-frame close crops of Kathy (editor's inspection; see the report to the director).
#   t008 (owner-approved fallback): bad 23-25 (hip arm fades while a second near-side arm grows).
#        23,24 -> hold 22; 25 -> 26.
#   t010: clear extra limb 11-16, far-side hand at the hip edge 17-18, an arm-shaped ghost streak
#        inside the dress 19-30 (not a separate limb), clean from 31.
#        fix:    11-14 -> hold 10; 15-18 -> 19 (19-30 left as they are).
#        strict: 11-20 -> hold 10; 21-30 -> 31 (hides the streak too; shows why it is not viable).
# Outputs (git-ignored media): sh155-<take>-fix*.mp4 here, and phone previews in preview/.
# An existing output is left untouched. Run from anywhere inside the repository.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production
OUT=$P/edits/conform/sc01
mkdir -p "$OUT/preview"
ENC=(-c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an -map_metadata -1 -fflags +bitexact -flags:v +bitexact)
PREV=(-c:v libx264 -crf 20 -preset medium -pix_fmt yuv420p -r 24 -an -movflags +faststart -map_metadata -1)

sha() { shasum -a 256 "$1" | awk '{print $1}'; }

src_of() { # src_of <take>: the take's video, checked against take.yaml
  local dir=$P/scenes/sc01/shots/sh155/takes/$1 want
  want=$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$dir/take.yaml")
  [ "$want" = "$(sha "$dir/output-1.mp4")" ] || { echo "sc01-sh155/$1: output-1.mp4 differs from take.yaml" >&2; exit 1; }
  echo "$dir/output-1.mp4"
}

# fix <take> <name> <map>: map is a space-separated list of source frames or ascending ranges
# (a-b inclusive) giving output frames in order; it must total 72 frames.
fix() {
  local take=$1 name=$2 map=$3 src f segs=() n=0 total=0 a b chain="" labels=""
  src=$(src_of "$take")
  f=$OUT/$name.mp4
  for tok in $map; do
    if [[ $tok == *-* ]]; then a=${tok%-*}; b=${tok#*-}; else a=$tok; b=$tok; fi
    segs+=("$a:$((b + 1))"); total=$((total + b - a + 1))
  done
  [ "$total" -eq 72 ] || { echo "$name: map gives $total frames, not 72" >&2; exit 1; }
  chain="[0:v]split=${#segs[@]}$(for i in "${!segs[@]}"; do printf '[s%d]' "$i"; done)"
  for i in "${!segs[@]}"; do
    chain+=";[s$i]trim=start_frame=${segs[$i]%:*}:end_frame=${segs[$i]#*:},setpts=PTS-STARTPTS[t$i]"
    labels+="[t$i]"
  done
  # setpts after concat: one-frame segments carry no duration, so renumber every frame at 24 fps.
  chain+=";${labels}concat=n=${#segs[@]}:v=1:a=0,setpts=N/(24*TB)[v]"
  if [ -e "$f" ]; then echo "exists $f $(sha "$f")"; else
    ffmpeg -nostdin -y -v error -i "$src" -filter_complex "$chain" -map '[v]' -frames:v 72 "${ENC[@]}" "$f"
    echo "built  $f $(sha "$f") frames=$(ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$f")"
  fi
  local pv=$OUT/preview/${name/-$take-fix/-fix-$take}.mp4
  [ -e "$pv" ] || ffmpeg -nostdin -y -v error -i "$f" "${PREV[@]}" "$pv"
  echo "preview $pv"
}

fix t008 sh155-t008-fix        "0-22 22 22 26 26-71"
fix t010 sh155-t010-fix        "0-10 10 10 10 10 19 19 19 19 19-71"
fix t010 sh155-t010-fix-strict "0-10 10 10 10 10 10 10 10 10 10 10 31 31 31 31 31 31 31 31 31 31 31-71"
