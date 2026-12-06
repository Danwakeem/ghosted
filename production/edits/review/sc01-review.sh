#!/usr/bin/env bash
# Scene 1 REVIEW COPY with a burned-in label (lower right) for the owner's continuity notes.
# Editor, 2026-12-05. Not the timeline and not the clean render: it reads
#   production/exports/main/<render>/<render>.mp4 and its render.json (the clean render), and
#   production/edits/main.yaml (the clip list: the "# <row> <shot>" comment above each clip, its
#   in_s/out_s, and "FINAL" unless the clip is a "-rough" file, i.e. NOT FINAL),
# and refuses to build if main.yaml has changed since that render (timeline sha256 in render.json)
# or if the clip frames do not add up to the render's frame count.
# Label: "<row>  <shot>  FINAL|NOT FINAL" plus running scene timecode mm:ss:ff, white / amber, on
# a semi-transparent dark box (label-track.swift). The picture is otherwise untouched; frames map
# 1:1 to the render. The label sits 52 px above the bottom edge on every frame, clear of the small
# corner tag already in the rough clips (1.14, 1.16). Usage: sc01-review.sh [render name, default main-DRAFT-v4]
# Output (git-ignored): production/edits/review/sc01-review-<v4>.mp4; an existing file is kept.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production
NAME=${1:-main-DRAFT-v4}
SRC=$P/exports/main/$NAME/$NAME.mp4
JSON=$P/exports/main/$NAME/render.json
OUTDIR=$P/edits/review
OUT=$OUTDIR/sc01-review-${NAME##*-}.mp4
[ -e "$OUT" ] && { echo "exists $OUT"; exit 0; }
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
FRAMES=$(ffprobe -v error -count_frames -select_streams v -show_entries stream=nb_read_frames -of csv=p=0 "$SRC")

python3 -I - "$P/edits/main.yaml" "$JSON" "$FRAMES" > "$TMP/clips.txt" <<'EOF'
import hashlib, json, re, sys
tl, js, frames = sys.argv[1], sys.argv[2], int(sys.argv[3])
if hashlib.sha256(open(tl, 'rb').read()).hexdigest() != json.load(open(js))['timeline_sha256']:
    sys.exit('main.yaml changed since this render: re-render or rebuild from the matching timeline')
text = open(tl).read().split('\nvideo:\n', 1)[1].split('\naudio:', 1)[0]
clips = []
for m in re.finditer(r'  # (\S+) (\S+)\n  - (shot|path): (\S+)\n(.*?)(?=\n  # |\Z)', text, re.S):
    row, shot, kind, ref, body = m.groups()
    i = float(re.search(r'in_s: ([\d.]+)', body).group(1))
    o = float(re.search(r'out_s: ([\d.]+)', body).group(1))
    final = not (kind == 'path' and '-rough' in ref)
    clips.append((row, shot, final, round((o - i) * 24)))
if sum(c[3] for c in clips) != frames:
    sys.exit(f'clip frames {sum(c[3] for c in clips)} != render frames {frames}')
for row, shot, final, n in clips:
    print(f'{row}|{shot}|{int(final)}|{n}')
EOF

SIZE=$(swift "$OUTDIR/label-track.swift" "$TMP/labels.raw" 24 < "$TMP/clips.txt")
ffmpeg -nostdin -y -v error -i "$SRC" -f rawvideo -pix_fmt rgba -s "$SIZE" -r 24 -i "$TMP/labels.raw" \
  -filter_complex "[0:v]setpts=N/(24*TB)[b];[1:v]setpts=N/(24*TB)[l];[b][l]overlay=x=W-w-18:y=H-h-52:alpha=premultiplied:eof_action=pass,format=yuv420p[v]" \
  -map '[v]' -frames:v "$FRAMES" -c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -r 24 -an \
  -movflags +faststart -map_metadata -1 "$OUT"
cp "$TMP/clips.txt" "$OUTDIR/sc01-review-${NAME##*-}.clips.txt"
echo "built $OUT ($FRAMES frames, label $SIZE)"
