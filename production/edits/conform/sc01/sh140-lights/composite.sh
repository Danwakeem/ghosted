#!/usr/bin/env bash
# 1.14 with the open bathroom door behind her and the lights coming on mid-line (D-0029). Editor, 2026-12-06.
# From the lossless swapped-mouth stage (mouth-stage.sh), not the encoded clip. Plates, masks, grade.md and
# apply_look.py are the cinematographer's, copied from production/inbox/sc01-1-14-lights/ (SHA256SUMS).
# The switch is on frame 38: the voice is silent from about 37.5 to 39.5, between "Oh my god." and "Not now.".
# Outputs in conform/sc01 (git-ignored media, left untouched if they exist), encoded like the other conform clips:
#   sh140-t004-lights.mp4       hard switch, frames 0-37 dark, 38-65 warm
#   sh140-t004-lights-half.mp4  frame 38 half lit, warm from 39 (the alternative)
# Needs ffmpeg and uv with numpy and opencv already in its cache (--offline: nothing is downloaded).
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; O=$C/sh140-lights
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
(cd "$O" && shasum -a 256 -c --quiet SHA256SUMS)
SWS=(-sws_flags accurate_rnd+full_chroma_int+bicubic)
RAW=(-f rawvideo -s 1280x720 -r 24)
for k in hard half; do
  F=$C/sh140-t004-lights.mp4; [ $k = half ] && F=$C/sh140-t004-lights-half.mp4
  if [ ! -e "$F" ]; then
    [ -e "$TMP/s.rgb" ] || { "$O/mouth-stage.sh" "$TMP/s.yuv"; ffmpeg -nostdin -v error "${RAW[@]}" -pix_fmt yuv420p -i "$TMP/s.yuv" "${SWS[@]}" -f rawvideo -pix_fmt rgb24 "$TMP/s.rgb"; }
    PYTHONDONTWRITEBYTECODE=1 uv run --offline --no-project --with numpy --with opencv-python-headless python "$O/composite.py" "$TMP/s.rgb" "$TMP/o.rgb" 38 $k
    ffmpeg -nostdin -v error "${RAW[@]}" -pix_fmt rgb24 -i "$TMP/o.rgb" "${SWS[@]}" -c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an \
      -map_metadata -1 -fflags +bitexact -flags:v +bitexact "$F"
  fi
  echo "$F $(shasum -a 256 "$F" | awk '{print $1}')"
done
