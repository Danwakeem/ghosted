#!/usr/bin/env bash
# TEST: replacement mouths for 1.14 (sc01-sh140), a free alternative to the fal lip-sync take t008.
# Editor, 2026-12-06. Not used in the timeline. Inputs, all sha256-checked:
#   picture  sc01-sh140 t004, frames 0-65 (against take.yaml)
#   mouths   mouths-sh140/ (copied from production/inbox/kathy-mouths-cu/; SHA256SUMS)
#   voice    sc01-sh140/references/audio-v2.wav (the owner's recording, at its exact timing)
#   t008     the fal version, for the comparison only (against take.yaml)
# The exposure sheet and the compositing are in mouths-sh140.py. Raw planes are used as decoded and
# every output is left without color tags, like t004: t008's bt709 tag is ignored, because its raw
# values match t004's and converting between the tags is what shifts the color.
# Outputs (git-ignored media, left untouched if they exist; the sheet is a tracked jpg):
#   sh140-t004-mouths.mp4, preview/sc01-1.14-mouths.mp4, preview/sc01-1.14-compare.mp4,
#   preview/sc01-1.14-mouths-sheet.jpg. Needs ffmpeg, python3, and swift (macOS) for the labels.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production; OUT=$P/edits/conform/sc01; SH=$P/scenes/sc01/shots/sh140; PRE=$OUT/preview
VOICE=$SH/references/audio-v2.wav
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
mkdir -p "$PRE"
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
(cd "$OUT/mouths-sh140" && shasum -a 256 -c --quiet SHA256SUMS)
[ "$(sha "$VOICE")" = "6b9ebcce206f3b10f1ea8696a26565d6f628bba2fdcf49a0270d469d93e68135" ] || { echo "audio-v2.wav differs from its pinned sha256" >&2; exit 1; }
for t in t004 t008; do
  [ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$SH/takes/$t/take.yaml")" = "$(sha "$SH/takes/$t/output-1.mp4")" ] \
    || { echo "sc01-sh140/$t: output-1.mp4 differs from take.yaml" >&2; exit 1; }
done
raw() { ffmpeg -nostdin -v error -i "$SH/takes/$1/output-1.mp4" -an -frames:v 66 -f rawvideo -pix_fmt yuv420p "$2"; }
raw t004 "$TMP/take.yuv"; raw t008 "$TMP/t008.yuv"
for m in rest m oh ah n oo; do ffmpeg -nostdin -v error -i "$OUT/mouths-sh140/$m.png" -f rawvideo -pix_fmt yuv444p "$TMP/$m.444"; done
ffmpeg -nostdin -v error -i "$OUT/mouths-sh140/patch-mask.png" -f rawvideo -pix_fmt gray "$TMP/mask.gray"
cp "$OUT/mouths-sh140/drift.txt" "$TMP/"
python3 -I "$OUT/mouths-sh140.py" "$TMP"

RAW=(-f rawvideo -pix_fmt yuv420p -s 1280x720 -r 24)
VID=(-c:v libx264 -preset medium -pix_fmt yuv420p -r 24 -map_metadata -1)
F=$OUT/sh140-t004-mouths.mp4
[ -e "$F" ] || ffmpeg -nostdin -v error "${RAW[@]}" -i "$TMP/out.yuv" "${VID[@]}" -crf 10 -an -fflags +bitexact -flags:v +bitexact "$F"
echo "$F $(sha "$F")"
F=$PRE/sc01-1.14-mouths.mp4
[ -e "$F" ] || ffmpeg -nostdin -v error "${RAW[@]}" -i "$TMP/out.yuv" -i "$VOICE" -map 0:v -map 1:a "${VID[@]}" -crf 14 -c:a aac -b:a 160k -movflags +faststart "$F"
echo "$F"

F=$PRE/sc01-1.14-compare.mp4   # A, B, A, B
if [ ! -e "$F" ]; then
  swift "$OUT/caption.swift" "$TMP/A.png" 150 52 30 0.6 "A: fal"
  swift "$OUT/caption.swift" "$TMP/B.png" 350 52 30 0.6 "B: swapped mouths"
  cat "$TMP/t008.yuv" "$TMP/out.yuv" "$TMP/t008.yuv" "$TMP/out.yuv" > "$TMP/abab.yuv"
  ffmpeg -nostdin -v error "${RAW[@]}" -i "$TMP/abab.yuv" -i "$TMP/A.png" -i "$TMP/B.png" -i "$VOICE" -filter_complex \
    "[0:v][1:v]overlay=24:24:enable='lt(mod(n,132),66)'[x];[x][2:v]overlay=24:24:enable='gte(mod(n,132),66)',format=yuv420p[v];[3:a]asplit=4[a][b][c][d];[a][b][c][d]concat=n=4:v=0:a=1[s]" \
    -map '[v]' -map '[s]' "${VID[@]}" -crf 16 -c:a aac -b:a 160k -movflags +faststart "$F"
fi
echo "$F"

F=$PRE/sc01-1.14-mouths-sheet.jpg
if [ ! -e "$F" ]; then
  i=0; in=(); fc=""; st=""
  while IFS='|' read -r n text; do
    swift "$OUT/caption.swift" "$TMP/c$i.png" 480 40 21 1 "$text"
    ffmpeg -nostdin -v error "${RAW[@]}" -i "$TMP/out.yuv" -vf "select='eq(n,$n)',crop=420:350:450:150,scale=480:400:flags=lanczos" -frames:v 1 "$TMP/f$i.png"
    in+=(-i "$TMP/c$i.png" -i "$TMP/f$i.png")
    fc+="[$((2 * i)):v]format=rgb24[c$i];[$((2 * i + 1)):v]format=rgb24[f$i];[c$i][f$i]vstack[t$i];"
    st+="[t$i]"; i=$((i + 1))
  done <<'LIST'
19|f19  silence  (take, untouched)
21|f21  "Oh"  OH
24|f24  "m(y)"  M
27|f27  "(m)y"  AH
29|f29  "g(od)"  N
33|f33  "(g)o(d)"  AH
39|f39  "(go)d, N(ot)"  N
42|f42  "(N)o(t)"  AH
46|f46  "(No)t, n(ow)"  N
50|f50  "(n)ow"  AH, held
56|f56  "(no)w"  OO
59|f59  voice over  (take, untouched)
LIST
  ffmpeg -nostdin -v error "${in[@]}" -filter_complex "$fc${st}xstack=inputs=12:layout=0_0|w0_0|w0+w0_0|w0+w0+w0_0|0_h0|w0_h0|w0+w0_h0|w0+w0+w0_h0|0_h0+h0|w0_h0+h0|w0+w0_h0+h0|w0+w0+w0_h0+h0" -frames:v 1 -q:v 2 "$F"
fi
echo "$F"
