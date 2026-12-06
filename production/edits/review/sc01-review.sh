#!/usr/bin/env bash
# Scene 1 REVIEW COPY with a burned-in label (lower right) for the owner's continuity notes.
# Editor, 2026-12-05. Not the timeline and not the clean render: it reads
#   production/exports/main/<render>/<render>.mp4 and its render.json (the clean render), and
#   production/edits/main.yaml (the clip list: the "# <row> <shot>" comment above each clip, its
#   in_s/out_s; "FINAL" if the clip is the shot's approved take, as `shot:` or as a conform file
#   named shNNN-tNNN-... of the take in shot.yaml's approved_take, unless its note starts with NEW (new
#   edits over an approved take, not seen by the owner yet); otherwise "NEW (under review)"),
# and refuses to build if main.yaml has changed since that render (timeline sha256 in render.json)
# or if the clip frames do not add up to the render's frame count.
# Label: "<row>  <shot>  FINAL|NEW (under review)" plus running scene timecode mm:ss:ff, white / amber, on
# a semi-transparent dark box (label-track.swift). The picture is otherwise untouched; frames map
# 1:1 to the render. The render's sound, if any, is copied unchanged and the label says SCRATCH MIX.
# Usage: sc01-review.sh [render name, default main-DRAFT-v6b] [version in the output name, default v6]
# Output (git-ignored): production/edits/review/sc01-review-<version>.mp4; an existing file is kept.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
P=production
NAME=${1:-main-DRAFT-v6b}
VER=${2:-v6}
SRC=$P/exports/main/$NAME/$NAME.mp4
JSON=$P/exports/main/$NAME/render.json
OUTDIR=$P/edits/review
OUT=$OUTDIR/sc01-review-$VER.mp4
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
    if kind == 'shot':
        final = 'take: approved' in body
    else:
        m2 = re.search(r'/(sh\d+[a-z]?)-(t\d{3})-', ref)
        doc = open(f'production/scenes/{shot[:4]}/shots/{shot[5:]}/shot.yaml').read()
        final = bool(m2) and m2.group(1) == shot[5:] and \
            re.search(r'^  approved_take: (\S+)', doc, re.M).group(1) == m2.group(2) and 'note: "NEW' not in body
    clips.append((row, shot, final, round((o - i) * 24)))
if sum(c[3] for c in clips) != frames:
    sys.exit(f'clip frames {sum(c[3] for c in clips)} != render frames {frames}')
for row, shot, final, n in clips:
    print(f'{row}|{shot}|{int(final)}|{n}')
EOF

FOOTER=()
[ -n "$(ffprobe -v error -select_streams a -show_entries stream=codec_name -of csv=p=0 "$SRC")" ] && FOOTER=("$VER: SCRATCH MIX, 3 effects, no music")
SIZE=$(swift "$OUTDIR/label-track.swift" "$TMP/labels.raw" 24 ${FOOTER[@]+"${FOOTER[@]}"} < "$TMP/clips.txt")
ffmpeg -nostdin -y -v error -i "$SRC" -f rawvideo -pix_fmt rgba -s "$SIZE" -r 24 -i "$TMP/labels.raw" \
  -filter_complex "[0:v]setpts=N/(24*TB)[b];[1:v]setpts=N/(24*TB)[l];[b][l]overlay=x=W-w-18:y=H-h-18:alpha=premultiplied:eof_action=pass,format=yuv420p[v]" \
  -map '[v]' -map '0:a?' -c:a copy -frames:v "$FRAMES" -c:v libx264 -crf 18 -preset medium -pix_fmt yuv420p -r 24 \
  -movflags +faststart -map_metadata -1 "$OUT"
cp "$TMP/clips.txt" "$OUTDIR/sc01-review-$VER.clips.txt"
echo "built $OUT ($FRAMES frames, label $SIZE)"
