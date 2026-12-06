#!/usr/bin/env bash
# 1.13 (sc01-sh130 t010) door patch, review t010-r1 / D-0023. Editor, 2026-12-05.
# EXPERIMENTAL, NOT USED IN THE TIMELINE: the automatic matte leaves jagged blocks of door edge
# between Kathy's legs (f21-71). The gaps need real rotoscoping; main-DRAFT-v4 uses the unpatched
# trim. Kept for reference.
# Source frames 0-71 ([0,3) s). Frames 0-18 untouched. On 19-71 the frame-0 door plate replaces
# the picture inside native x856-1055, y0-651, masked to the door footprint (sh130-door-matte.py),
# with Kathy kept in front by the matte; the floor outside the door (her live cast shadow) is
# never touched. Matte: open + close 1 px, softened 0.7 px; door seam feathered ~2 px.
# Source sha256 is checked against take.yaml. Output: sh130-t010-doorfix.mp4 (git-ignored),
# left untouched if it exists. Run from anywhere inside the repository; needs ffmpeg, python3.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production
OUT=$P/edits/conform/sc01
DIR=$P/scenes/sc01/shots/sh130/takes/t010
SRC=$DIR/output-1.mp4
F=$OUT/sh130-t010-doorfix.mp4
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
want=$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$DIR/take.yaml")
[ "$want" = "$(sha "$SRC")" ] || { echo "sc01-sh130/t010: output-1.mp4 differs from take.yaml" >&2; exit 1; }
if [ -e "$F" ]; then echo "exists $F $(sha "$F")"; exit 0; fi
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT

ffmpeg -nostdin -v error -i "$SRC" -vf "crop=200:652:856:0" -frames:v 72 -f rawvideo -pix_fmt rgb24 "$TMP/region.raw"
python3 -I "$OUT/sh130-door-matte.py" "$TMP/region.raw" "$TMP"

ffmpeg -nostdin -y -v error \
  -i "$SRC" \
  -f rawvideo -pix_fmt gray -s 200x652 -r 24 -i "$TMP/mask.gray" \
  -f rawvideo -pix_fmt gray -s 200x652 -r 24 -stream_loop -1 -i "$TMP/door.gray" \
  -filter_complex "\
[0:v]trim=end_frame=72,setpts=N/(24*TB),format=gbrp,split=3[full][live0][plate0];\
[live0]crop=200:652:856:0[live];\
[plate0]crop=200:652:856:0,trim=end_frame=1,loop=loop=71:size=1,setpts=N/(24*TB)[plate];\
[1:v]dilation,dilation,erosion,erosion,erosion,erosion,dilation,dilation,gblur=sigma=0.7,format=gbrp[m];\
[2:v]trim=end_frame=72,setpts=N/(24*TB),erosion,gblur=sigma=1.2,format=gbrp[p];\
[m][p]blend=all_mode=darken[mm];\
[live][plate][mm]maskedmerge[patch];\
[full][patch]overlay=856:0,format=yuv420p[v]" \
  -map '[v]' -frames:v 72 -c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an \
  -map_metadata -1 -fflags +bitexact -flags:v +bitexact "$F"
echo "built  $F $(sha "$F") frames=$(ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$F")"
