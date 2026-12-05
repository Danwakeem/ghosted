#!/usr/bin/env bash
# Rough-cut clips from UNAPPROVED takes for the scene 1 rough cut (main-DRAFT-v3), editor,
# 2026-12-05. The owner asked to see every clip so far cut together. Each clip is a straight
# trim of the named take (source sha256 checked against its take.yaml first), with a small
# "NOT FINAL" corner tag. They are never final footage: a shot's clip goes back to
# `shot: ... take: approved` in the timeline once a take is approved.
# Outputs are git-ignored media pinned by sha256 in production/edits/main.yaml; rerun from the
# repository root to rebuild (an existing output is left untouched). Needs ffmpeg and swift (macOS).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production
OUT=$P/edits/conform/sc01
mkdir -p "$OUT/tags"
ENC=(-c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an -map_metadata -1 -fflags +bitexact -flags:v +bitexact)

sha() { shasum -a 256 "$1" | awk '{print $1}'; }

# rough <shot> <take> <first frame> <end frame, exclusive> <tag text>
rough() {
  local shot=$1 take=$2 a=$3 b=$4 text=$5
  local dir=$P/scenes/sc01/shots/$shot src want f tag
  src=$dir/takes/$take/output-1.mp4
  want=$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$dir/takes/$take/take.yaml")
  [ "$want" = "$(sha "$src")" ] || { echo "sc01-$shot/$take: output-1.mp4 differs from take.yaml" >&2; exit 1; }
  f=$OUT/$shot-$take-rough.mp4
  if [ -e "$f" ]; then echo "exists $f $(sha "$f")"; return; fi
  tag=$OUT/tags/$shot-$take.png
  [ -e "$tag" ] || swift "$OUT/tag.swift" "$tag" "$text"
  ffmpeg -nostdin -y -v error -i "$src" -i "$tag" -filter_complex \
    "[0:v]trim=start_frame=$a:end_frame=$b,setpts=PTS-STARTPTS[s];[s][1:v]overlay=0:0,format=yuv420p[v]" \
    -map '[v]' -frames:v $((b - a)) "${ENC[@]}" "$f"
  echo "built  $f $(sha "$f") frames=$(ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$f")"
}

# shot take  in  out  tag                                   (trim source)
rough sh050 t006  0  72 "NOT FINAL · 1.5a t006 (rejected)"     # no review; rise + look back, spec v2 timing 0-3 s
rough sh080 t006  0  96 "NOT FINAL · 1.8 t006 (unapproved)"    # review t006-r1 [0,4) s
rough sh130 t006  0  72 "NOT FINAL · 1.13 t006 (unapproved)"   # review t006-r1 [0,3) s
rough sh140 t004  0  66 "NOT FINAL · 1.14 t004 (pre-lip-sync)" # review t004-r1 [0,2.75) s
rough sh155 t006  0  72 "NOT FINAL · 1.15b t006 (rejected)"    # review t006-r1 fallback [0,3) s
rough sh160 t004  0  96 "NOT FINAL · 1.16 t004 (pre-lip-sync)" # review t004-r1 [0,4) s
rough sh175 t002 24  72 "NOT FINAL · 1.17b t002 (unapproved)"  # review t002-r1 [1,3) s, n24-71
rough sh180 t006  0  96 "NOT FINAL · 1.18 t006 (unapproved)"   # review t006-r1 [0,4) s
