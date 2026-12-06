#!/usr/bin/env bash
# preview/sc01-1.5a-mouths-sheet.jpg: six mouths with their sounds, three frames of the trousers before and after. Editor, 2026-12-06.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; J=$C/preview/sc01-1.5a-mouths-sheet.jpg; F=$C/sh050-t010-fix.mp4; T=production/scenes/sc01/shots/sh050/takes/t010/output-1.mp4
[ -e "$J" ] && { echo "exists $J"; exit 0; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
in=(); fc=""; st=""; i=0
tile() { # tile <label>; the picture is $TMP/f$i.png, 640x360
  swift "$C/caption.swift" "$TMP/c$i.png" 640 36 20 1 "$1"
  in+=(-i "$TMP/c$i.png" -i "$TMP/f$i.png"); fc+="[$((2*i)):v]format=rgb24[c$i];[$((2*i+1)):v]format=rgb24,setsar=1[f$i];[c$i][f$i]vstack[t$i];"; st+="[t$i]"; i=$((i+1))
}
while IFS='|' read -r n x text; do
  ffmpeg -nostdin -v error -i "$F" -vf "select='eq(n,$n)',crop=256:144:$x:80,scale=640:360:flags=lanczos" -frames:v 1 "$TMP/f$i.png"; tile "$text"
done <<'LIST'
16|172|f16  "Gonna"  AH, end of the rise
27|164|f27  "i(nto)"  N
35|164|f35  "(s)o(mething)"  AH
51|164|f51  "Do(n't)"  AH, during the blink
62|164|f62  "(sc)ared"  AH, held
74|164|f74  "(anythi)ng"  N
LIST
for n in 9 13 40; do
  k=0; for s in "$T" "$F"; do ffmpeg -nostdin -v error -i "$s" -vf "select='eq(n,$n)',crop=267:300:165:362,scale=320:360:flags=lanczos,setsar=1" -frames:v 1 "$TMP/h$n-$k.png"; k=$((k+1)); done
  ffmpeg -nostdin -v error -i "$TMP/h$n-0.png" -i "$TMP/h$n-1.png" -filter_complex hstack "$TMP/f$i.png"; tile "f$n  trousers: before | after"
done
ffmpeg -nostdin -v error "${in[@]}" -filter_complex "$fc${st}xstack=inputs=9:grid=3x3" -frames:v 1 -q:v 2 "$J"
echo "$J"
