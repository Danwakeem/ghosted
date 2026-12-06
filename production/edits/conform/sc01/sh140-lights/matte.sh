#!/usr/bin/env bash
# Matte of Kathy for the 1.14 lights-on composite (D-0029). Editor, 2026-12-06. Tools on this Mac only.
# Source: ../sh140-t004-mouths.mp4 (approved idea D-0028; sha256 pinned, the clip used in main.yaml), 66 frames.
# Outputs here, lossless (FFV1 in mkv; git-ignored media, left untouched if they exist):
#   kathy-matte.mkv  gray, 0 = wall, 255 = Kathy
#   kathy-fg.mkv     rgb, her picture with the warm wall taken out of the edge pixels (straight alpha)
# and ../preview/sc01-1.14-matte-test.jpg: 8 frames over flat dark blue. See matte.swift for the method.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; O=$C/sh140-lights; SRC=$C/sh140-t004-mouths.mp4
[ "$(shasum -a 256 "$SRC" | awk '{print $1}')" = d01489fec47b6d9d612e6e7b750ea77cbbb1a5bdf37be186fb0a12d326ec5198 ] \
  || { echo "$SRC differs from its pinned sha256" >&2; exit 1; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
if [ ! -e "$O/kathy-matte.mkv" ] || [ ! -e "$O/kathy-fg.mkv" ]; then
  mkdir "$TMP/f"
  ffmpeg -nostdin -v error -i "$SRC" -start_number 0 -pix_fmt rgb24 "$TMP/f/%03d.png"
  swiftc -O -o "$TMP/matte" "$O/matte.swift" 2>/dev/null
  "$TMP/matte" "$TMP/f" 66 "$TMP/m.gray" "$TMP/fg.rgb"
  ffmpeg -nostdin -y -v error -f rawvideo -pix_fmt gray -s 1280x720 -r 24 -i "$TMP/m.gray" -c:v ffv1 -level 3 -map_metadata -1 -fflags +bitexact "$O/kathy-matte.mkv"
  ffmpeg -nostdin -y -v error -f rawvideo -pix_fmt rgb24 -s 1280x720 -r 24 -i "$TMP/fg.rgb" -c:v ffv1 -level 3 -pix_fmt bgr0 -map_metadata -1 -fflags +bitexact "$O/kathy-fg.mkv"
fi
for f in matte fg; do echo "$O/kathy-$f.mkv $(shasum -a 256 "$O/kathy-$f.mkv" | awk '{print $1}')"; done
J=$C/preview/sc01-1.14-matte-test.jpg
[ -e "$J" ] || ffmpeg -nostdin -v error -i "$O/kathy-fg.mkv" -i "$O/kathy-matte.mkv" -f lavfi -i "color=0x0B1A2E:s=1280x720:r=24:d=4" -filter_complex \
  "[0:v]format=gbrp[f];[1:v]format=gray[m];[f][m]alphamerge[k];[2:v]format=gbrp[b];[b][k]overlay=format=gbrp,select='eq(n,0)+eq(n,10)+eq(n,20)+eq(n,27)+eq(n,36)+eq(n,40)+eq(n,50)+eq(n,65)',scale=960:-2:flags=lanczos,tile=4x2:padding=4:color=white" \
  -frames:v 1 -q:v 2 "$J"
echo "$J"
