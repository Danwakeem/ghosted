#!/usr/bin/env bash
# Faster 1.13, 1.15a and 1.15b for main-DRAFT-v7 (D-0031). Editor, 2026-12-06. From UNAPPROVED takes, under review.
# Whole source frames only, one each, in order: nothing is held, blended or interpolated. Every take's sha256 is checked first.
# 1.13 moves on ones until she lands: every second frame is exactly 2x. 1.15a and 1.15b move on twos (a new pose on every odd
# frame), so one frame of every pose is exactly 2x and keeps all the take's own steps.
# Outputs are git-ignored media pinned by sha256 in production/edits/main.yaml; an existing output is left untouched.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01
pick() { # pick <shot> <take> <name> <frames: tokens a, a-b, or a-b/step>
  local d=production/scenes/sc01/shots/$1/takes/$2 f=$C/$3.mp4 n expr
  [ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$d/take.yaml")" = "$(shasum -a 256 "$d/output-1.mp4" | awk '{print $1}')" ] \
    || { echo "sc01-$1/$2: output-1.mp4 differs from take.yaml" >&2; exit 1; }
  read -r n expr < <(python3 -I - "$4" <<'PY'
import re, sys
fr = []
for t in sys.argv[1].split():
    a, b, s = re.fullmatch(r'(\d+)(?:-(\d+))?(?:/(\d+))?', t).groups(); fr += range(int(a), int(b or a) + 1, int(s or 1))
assert all(x < y for x, y in zip(fr, fr[1:]))
print(len(fr), '+'.join(f'eq(n,{x})' for x in fr))
PY
)
  [ -e "$f" ] || ffmpeg -nostdin -v error -i "$d/output-1.mp4" -vf "select='$expr',setpts=N/(24*TB)" -frames:v "$n" -c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an \
    -map_metadata -1 -fflags +bitexact -flags:v +bitexact "$f"
  [ "$(ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$f")" = "$n" ] || { echo "$f: wrong frame count" >&2; exit 1; }
  echo "$f $(shasum -a 256 "$f" | awk '{print $1}') frames=$n"
}
pick sh130 t012 sh130-t012-v7 "0-2 4-28/2 30-49"       # door and run 2x; planted from 28, then the settle and stare at normal speed
pick sh150 t004 sh150-t004-v7 "2-62/2 70-76/2"         # march, reach, pinch (60); 64-69 left out: nothing moves; ends as Greg winces
pick sh155 t014 sh155-t014-v7 "10 14 18-84/2 85-88"    # no slow start: the first two steps are double, a yank, then the drag at 2x
