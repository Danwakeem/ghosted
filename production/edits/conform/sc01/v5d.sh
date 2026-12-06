#!/usr/bin/env bash
# 1.11 for the scene 1 rough cut main-DRAFT-v5d: the creep with an empty start, and the leap as
# stop-motion poses. Editor, 2026-12-06. Sources, all sha256-checked before use:
#   sc01-sh110 t004 and sc01-sh115 t002 (UNAPPROVED, under review; against take.yaml)
#   leap/pose-1..4.png (the cinematographer's drawn poses, copied from
#   production/inbox/sc01-1-11b-leap/; prompts in sc01-sh115/prompts/prompt-leap-pose-*.md)
# Whole frames are copied in order: holds, drops and (shake test only) a position shift; nothing is
# interpolated or blended. Also builds the variants of pose 1's hold as previews in context
# (preview/sc01-1.11-leap-*.mp4: last second of 1.9, 1.11a, 1.11b, 1.13; silent).
# Outputs are git-ignored media pinned by sha256 in production/edits/main.yaml; an existing output
# is left untouched. Run v5.sh first (it builds 1.13). Needs ffmpeg and python3.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production
OUT=$P/edits/conform/sc01
SH=$P/scenes/sc01/shots
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
mkdir -p "$OUT/preview"
ENC=(-c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an -map_metadata -1 -fflags +bitexact -flags:v +bitexact)
PREV=(-c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -r 24 -an -movflags +faststart -map_metadata -1)
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
count() { ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$1"; }

take() { # take <shot> <take> <letter>: decode a take to raw frames after checking it
  local d=$SH/$1/takes/$2
  [ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$d/take.yaml")" = "$(sha "$d/output-1.mp4")" ] \
    || { echo "sc01-$1/$2: output-1.mp4 differs from take.yaml" >&2; exit 1; }
  ffmpeg -nostdin -v error -i "$d/output-1.mp4" -an -f rawvideo -pix_fmt yuv420p "$TMP/$3.yuv"
}
take sh110 t004 a
take sh115 t002 b
shasum -a 256 -c - >/dev/null <<EOF || { echo "a leap pose differs from its pinned sha256" >&2; exit 1; }
dfa756f40bd59c17c07dbb6a9ec28669154fdd92a6c51e72c343cf18adbe6848  $OUT/leap/pose-1.png
c7e1b79678aad2aeeaae6e39951d9613729ed53bc017ccfa6460cf2bb4277056  $OUT/leap/pose-2.png
7c9f2cd7aa5e6c8d279070e377c0ee6d3e4283330f1cbbfa19e5e866cdb344c9  $OUT/leap/pose-3.png
8444629017519424f189a415bad6743ae7b167f57c88a9c787ca3daa9480906a  $OUT/leap/pose-4.png
EOF
ffmpeg -nostdin -v error -start_number 1 -i "$OUT/leap/pose-%d.png" -f rawvideo -pix_fmt yuv420p "$TMP/p.yuv"

# assemble <name> <tokens>: a token is SRC:A[-B][@SPEED][xHOLD][+DX,DY]. SRC a = sh110 t004, b = sh115
# t002 (frames from 0), p = poses (1-4). HOLD repeats each frame; DX,DY (even) shifts the whole
# frame, repeating the edge pixels.
assemble() {
  local f=$OUT/$1.mp4 n
  if [ -e "$f" ]; then echo "exists $f $(sha "$f")"; return; fi
  n=$(python3 -I - "$TMP" "$2" <<'PY'
import re, sys
tmp, toks = sys.argv[1], sys.argv[2].split()
W, H = 1280, 720
S = W * H * 3 // 2
src = {k: open(f'{tmp}/{k}.yuv', 'rb') for k in 'abp'}
def plane(b, w, h, dx, dy):
    rows = [b[y * w:(y + 1) * w] for y in range(h)]
    out = []
    for y in range(h):
        r = rows[min(max(y - dy, 0), h - 1)]
        out.append(r[:1] * dx + r[:w - dx] if dx >= 0 else r[-dx:] + r[-1:] * -dx)
    return b''.join(out)
n = 0
with open(f'{tmp}/out.yuv', 'wb') as o:
    for t in toks:
        k, a, b, s, x, dx, dy = re.fullmatch(r'([abp]):(\d+)(?:-(\d+))?(?:@([\d.]+))?(?:x(\d+))?(?:\+(-?\d+),(-?\d+))?', t).groups()
        a = int(a); b = int(b or a); s = float(s or 1); i = 0
        while a + int(i * s) <= b:
            src[k].seek((a + int(i * s) - (k == 'p')) * S)
            d = src[k].read(S)
            assert len(d) == S, t
            if dx:
                dx, dy = int(dx), int(dy); c = W * H
                d = plane(d[:c], W, H, dx, dy) + plane(d[c:c + c // 4], W // 2, H // 2, dx // 2, dy // 2) \
                    + plane(d[c + c // 4:], W // 2, H // 2, dx // 2, dy // 2)
            for _ in range(int(x or 1)):
                o.write(d); n += 1
            i += 1
print(n)
PY
)
  ffmpeg -nostdin -y -v error -f rawvideo -pix_fmt yuv420p -s 1280x720 -r 24 -i "$TMP/out.yuv" "${ENC[@]}" "$f"
  [ "$(count "$f")" = "$n" ] || { echo "$f: $(count "$f") frames, expected $n" >&2; exit 1; }
  echo "built  $f $(sha "$f") frames=$n"
}

# 1.11a: the couch is empty behind him for 16 frames (source 1 and 2, four frames each, twice; Greg's
# bun shows from 3), the rise at 1.5x, the eyes and the reach at normal speed, then the hand on his
# shoulder for exactly 2 frames (86, 87; the soft landing, 84-85, is skipped so it arrives).
assemble sh110-t004-creepE "a:1x4 a:2x4 a:1x4 a:2x4 a:3-47@1.5 a:48-83 a:86-87"

# 1.11b: pose 1 (recoil, the yell) held 3, 5 or 7 frames; poses 2, 3, 4 on twos; Greg alone, 24 frames.
TAIL="p:2x2 p:3x2 p:4x2 b:34-57"
assemble sh115-t002-leapE3 "p:1x3 $TAIL"
assemble sh115-t002-leapE5 "p:1x5 $TAIL"
assemble sh115-t002-leapE7 "p:1x7 $TAIL"
assemble sh115-t002-leapE5shake "p:1+-6,4 p:1+4,-2 p:1x3 $TAIL"

preview() { # preview <name> <leap>
  local f=$OUT/preview/$1.mp4
  [ -e "$f" ] && { echo "exists $f"; return; }
  ffmpeg -nostdin -y -v error -i "$SH/sh090/takes/t004/output-1.mp4" -i "$OUT/sh110-t004-creepE.mp4" -i "$OUT/$2.mp4" -i "$OUT/sh130-t012-v5.mp4" -filter_complex \
    "[0:v]trim=start_frame=63:end_frame=87,setpts=PTS-STARTPTS,setsar=1[a];[1:v]setsar=1[b];[2:v]setsar=1[c];[3:v]setsar=1[d];[a][b][c][d]concat=n=4:v=1:a=0,setpts=N/(24*TB)[v]" \
    -map '[v]' "${PREV[@]}" "$f"
  echo "preview $f frames=$(count "$f")"
}
preview sc01-1.11-leap-hold3 sh115-t002-leapE3
preview sc01-1.11-leap-hold5 sh115-t002-leapE5
preview sc01-1.11-leap-hold7 sh115-t002-leapE7
preview sc01-1.11-leap-hold5-shake sh115-t002-leapE5shake

# Silent bed for the scratch mix (v5d is longer than the 62 s one v5.sh made).
SIL=$P/audio/scratch/silence-90s.wav
mkdir -p "$(dirname "$SIL")"
[ -e "$SIL" ] || ffmpeg -nostdin -v error -f lavfi -i anullsrc=r=48000:cl=mono -t 90 -c:a pcm_s16le -map_metadata -1 -fflags +bitexact "$SIL"
echo "silence $SIL $(sha "$SIL")"
