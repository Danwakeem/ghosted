#!/usr/bin/env bash
# preview/sc01-1.14-lights-sheet.jpg: 9 frames around the light change in sh140-t004-lights.mp4. Editor, 2026-12-06.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; J=$C/preview/sc01-1.14-lights-sheet.jpg; TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
[ -e "$J" ] && { echo "exists $J"; exit 0; }
in=(); fc=""; st=""; i=0
for n in 0 27 35 36 37 38 39 41 50; do
  t="f$n  dark"; [ $n -ge 38 ] && t="f$n  lights on"; [ $n = 38 ] && t="f38  SWITCH + click"
  swift "$C/caption.swift" "$TMP/c$i.png" 640 36 20 1 "$t"
  ffmpeg -nostdin -v error -i "$C/sh140-t004-lights.mp4" -vf "select='eq(n,$n)',scale=640:360:flags=lanczos" -frames:v 1 "$TMP/f$i.png"
  in+=(-i "$TMP/c$i.png" -i "$TMP/f$i.png"); fc+="[$((2*i)):v]format=rgb24[c$i];[$((2*i+1)):v]format=rgb24,setsar=1[f$i];[c$i][f$i]vstack[t$i];"; st+="[t$i]"; i=$((i+1))
done
ffmpeg -nostdin -v error "${in[@]}" -filter_complex "$fc${st}xstack=inputs=9:grid=3x3" -frames:v 1 -q:v 2 "$J"
echo "$J"
