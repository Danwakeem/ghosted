#!/usr/bin/env bash
# Conform clips for the scene 1 rough cut main-DRAFT-v5, v5b and v5c (D-0025, D-0026). Editor, 2026-12-06.
# All from UNAPPROVED takes (under review), clean: no corner tags, no guide audio. Each clip is a
# list of source frames (24 fps, from 0) played in order: trims and frame drops only, no
# interpolation. Every take's sha256 is checked against its take.yaml first.
# They are never final footage: a shot goes back to `shot: ... take: approved` once approved.
# Also builds the 1.11 scare versions and their previews in context (preview/sc01-1.11-*.mp4:
# last second of 1.9, the pair, then 1.13). Outputs are git-ignored media pinned by sha256 in
# production/edits/main.yaml; an existing output is left untouched. Needs ffmpeg and python3.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production
OUT=$P/edits/conform/sc01
mkdir -p "$OUT/preview"
ENC=(-c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an -map_metadata -1 -fflags +bitexact -flags:v +bitexact)
PREV=(-c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -r 24 -an -movflags +faststart -map_metadata -1)
sha() { shasum -a 256 "$1" | awk '{print $1}'; }
count() { ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$1"; }

# pick <shot> <take> <name> <map>: map tokens are a frame, a range a-b (inclusive), a-b@S (the
# range at speed S: frames a+floor(i*S)), or a-b=N (the range in N frames, evenly spaced, keeping
# both end frames). Frames must ascend without repeats.
pick() {
  local shot=$1 take=$2 f=$OUT/$3.mp4 dir=$P/scenes/sc01/shots/$1/takes/$2 expr n
  [ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$dir/take.yaml")" = "$(sha "$dir/output-1.mp4")" ] \
    || { echo "sc01-$shot/$take: output-1.mp4 differs from take.yaml" >&2; exit 1; }
  read -r n expr < <(python3 -I - "$4" <<'EOF'
import re, sys
fr = []
for t in sys.argv[1].split():
    a, b, s, n = re.fullmatch(r'(\d+)(?:-(\d+))?(?:@([\d.]+)|=(\d+))?', t).groups()
    a = int(a); b = int(b or a); s = float(s or 1); i = 0
    if n:
        fr += [a + int(i * (b - a) / (int(n) - 1) + 0.5) for i in range(int(n))]
        continue
    while a + int(i * s) <= b:
        fr.append(a + int(i * s)); i += 1
assert all(x < y for x, y in zip(fr, fr[1:])), 'frames must ascend'
print(len(fr), '+'.join(f'eq(n,{x})' for x in fr))
EOF
)
  if [ -e "$f" ]; then echo "exists $f $(sha "$f")"; return; fi
  ffmpeg -nostdin -y -v error -i "$dir/output-1.mp4" -vf "select='$expr',setpts=N/(24*TB)" -frames:v "$n" "${ENC[@]}" "$f"
  [ "$(count "$f")" = "$n" ] || { echo "$f: $(count "$f") frames, expected $n" >&2; exit 1; }
  echo "built  $f $(sha "$f") frames=$n"
}

pick sh030 t008 sh030-t008-v5 "14-85"       # 1.3   kiss breaks, whole line, 3 s
pick sh040 t004 sh040-t004-v5 "0-47"        # 1.4   "Ha. Sure it is."; a guide chuckle starts at 47-50
pick sh055 t006 sh055-t006-v5 "10-105"      # 1.5b  walk, door shuts at 102, phone up and hand to hair
pick sh080 t008 sh080-t008-v5 "0-47"        # 1.8
pick sh130 t012 sh130-t012-v5 "2-49"        # 1.13
pick sh140 t004 sh140-t004-v5 "0-65"        # 1.14  lip-sync base, as in v4 without the tag
pick sh150 t004 sh150-t004-v5 "12-83"       # 1.15a
pick sh155 t014 sh155-t014-v5 "9-80"        # 1.15b
pick sh157 t002 sh157-t002-v5 "10-57@2"     # 1.15c 1 s
pick sh160 t004 sh160-t004-v5 "0-95"        # 1.16  lip-sync base, as in v4 without the tag
pick sh170 t004 sh170-t004-v5 "6-93"        # 1.17  a short silent beat, the line, the hand on his collar

# Second pass (main-DRAFT-v5c): trims from the independent reviews; they replace the clips of the
# same shots above, which only v5 and v5b use.
pick sh040 t004 sh040-t004-v5c "5-52"            # 1.4   shorter wait before "Ha", ends on the closed grin
pick sh055 t006 sh055-t006-v5c "0-82=70 83-108"  # 1.5b  walk 1.19x, then the door and the phone at speed
pick sh150 t004 sh150-t004-v5c "0-96=72"         # 1.15a 1.35x, whole action, ends on the frame 1.15b starts on
pick sh155 t014 sh155-t014-v5c "0-96=72"         # 1.15b 1.35x
pick sh157 t002 sh157-t002-v5c "6-30@2 33-63@3"  # 1.15c 1 s, the wisps get all the way in
pick sh170 t004 sh170-t004-v5c "6-89"            # 1.17  cuts as her hand reaches his collar

# 1.11, the scare. sh110 last frame (96) and sh115 frame 0 are the same moment: only one is used.
# creep: the rise at 1.5x, then the eyes and the reach at normal speed; ends 2-3 frames after the
# fingers land (84), so the next frame is the jolt. sh115 0-4 (still, then easing up) is dropped.
pick sh110 t004 sh110-t004-creep "0-47@1.5 48-86"
pick sh110 t004 sh110-t004-creepA "0-95@1.6"
pick sh115 t002 sh115-t002-leapA "1-30@2 31-63"      # A: the animator's timing
pick sh115 t002 sh115-t002-leapB "5 8 14 23 30-53"   # B: gone in 4 frames, then Greg alone, 1 s
pick sh115 t002 sh115-t002-leapC "5 8 14"            # C: 3 frames, hard cut to 1.13
pick sh115 t002 sh115-t002-leapD "5 8"               # D: 2 frames, 6 frames of black, then 1.13

SH090=$P/scenes/sc01/shots/sh090/takes/t004/output-1.mp4
preview() { # preview <name> <creep> <leap> <black frames>
  local f=$OUT/preview/$1.mp4
  [ -e "$f" ] && { echo "exists $f"; return; }
  local black="" mid="[a][b][c]" k=3
  if [ "$4" -gt 0 ]; then
    black=";color=black:s=1280x720:r=24,trim=end_frame=$4,setsar=1,format=yuv420p,setpts=N/(24*TB)[k]"; mid="[a][b][c][k]"; k=4
  fi
  ffmpeg -nostdin -y -v error -i "$SH090" -i "$OUT/$2.mp4" -i "$OUT/$3.mp4" -i "$OUT/sh130-t012-v5.mp4" -filter_complex \
    "[0:v]trim=start_frame=63:end_frame=87,setpts=PTS-STARTPTS,setsar=1[a];[1:v]setsar=1[b];[2:v]setsar=1[c];[3:v]setsar=1[d]$black;${mid}[d]concat=n=$((k + 1)):v=1:a=0,setpts=N/(24*TB)[v]" \
    -map '[v]' "${PREV[@]}" "$f"
  echo "preview $f frames=$(count "$f")"
}
# Silent bed for the scratch mix, so the render's sound stream covers the whole scene.
SIL=$P/audio/scratch/silence-62s.wav
mkdir -p "$(dirname "$SIL")"
[ -e "$SIL" ] || ffmpeg -nostdin -v error -f lavfi -i anullsrc=r=48000:cl=mono -t 62 -c:a pcm_s16le -map_metadata -1 -fflags +bitexact "$SIL"
echo "silence $SIL $(sha "$SIL")"

preview sc01-1.11-A-animator    sh110-t004-creepA sh115-t002-leapA 0
preview sc01-1.11-B-snap-hold   sh110-t004-creep  sh115-t002-leapB 0
preview sc01-1.11-C-smash-cut   sh110-t004-creep  sh115-t002-leapC 0
preview sc01-1.11-D-black       sh110-t004-creep  sh115-t002-leapD 6
