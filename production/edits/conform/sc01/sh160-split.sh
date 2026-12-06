#!/usr/bin/env bash
# NOT CHOSEN: the owner picked timing A (D-0030; sh160-fix.sh). Kept for reference.
# TEST for 1.16 (sc01-sh160 t004, unapproved), D-0029: the line split round the slam. Editor, 2026-12-06.
# Not in main.yaml: the owner chooses. No new mouths yet (mouths-plan.md has the chart).
#   preview/sc01-1.16-A-current.mp4  1.15c, 1.16 as in main.yaml, start of 1.17
#   preview/sc01-1.16-B-split.mp4    the same with the split version
# Both get the same scratch slam and rattle (scratch-effects.sh), which main.yaml does not have.
# B, 102 frames (4.25 s): source 0-28, 25-28 again (a still hold), 33-34, 45-111. Left out: 29-32 and 35-44, where
# she stands still but the take's own mouth talks. The slam is source 59 = shot frame 49.
# Voice: "Just stay in the closet" on shot frames 5-32, "for one evening, Greg!" on 57-87; recording 002418Z,
# split at its frame 40.5 (1.688 s), in the closure between "closet" and "for".
# Outputs are git-ignored media, left untouched if they exist. Needs ffmpeg and python3.
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
C=production/edits/conform/sc01; T=production/scenes/sc01/shots/sh160/takes/t004; F=$C/sh160-t004-split.mp4
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
[ "$(awk '/^outputs:/{o=1} o&&/sha256:/{print $2; exit}' "$T/take.yaml")" = "$(shasum -a 256 "$T/output-1.mp4" | awk '{print $1}')" ] \
  || { echo "sc01-sh160/t004: output-1.mp4 differs from take.yaml" >&2; exit 1; }
if [ ! -e "$F" ]; then
  ffmpeg -nostdin -v error -i "$T/output-1.mp4" -an -f rawvideo -pix_fmt yuv420p "$TMP/t.yuv"
  python3 -I - "$TMP" <<'PY'
import sys
S = 1280 * 720 * 3 // 2
m = [*range(0, 29), *range(25, 29), 33, 34, *range(45, 112)]
assert len(m) == 102
with open(sys.argv[1] + '/t.yuv', 'rb') as i, open(sys.argv[1] + '/o.yuv', 'wb') as o:
    for n in m:
        i.seek(n * S); o.write(i.read(S))
PY
  ffmpeg -nostdin -v error -f rawvideo -pix_fmt yuv420p -s 1280x720 -r 24 -i "$TMP/o.yuv" -c:v libx264 -crf 10 -preset medium -pix_fmt yuv420p -r 24 -an \
    -map_metadata -1 -fflags +bitexact -flags:v +bitexact "$F"
fi
echo "$F $(shasum -a 256 "$F" | awk '{print $1}')"
"$C/scratch-effects.sh" >/dev/null
python3 -I - "$TMP" <<'PY'
import hashlib, re, sys
sha = lambda p: hashlib.sha256(open('production/' + p, 'rb').read()).hexdigest()
t = open('production/edits/main.yaml').read()
pos = 0
for e in re.split(r'\n(?=  # )', t.split('\nvideo:\n', 1)[1].split('\naudio:\n', 1)[0]):
    if '# 1.16 ' in e:
        S, clip = pos, e
    pos += round((float(re.search(r'out_s: (\S+)', e).group(1)) - float(re.search(r'in_s: (\S+)', e).group(1))) * 24)
def fx(name, frame, d, g):
    p = f'audio/effects/scratch-{name}.wav'
    return f'  # 1.16\n  - path: {p}\n    sha256: {sha(p)}\n    start_s: {(S + frame) / 24:.4f}\n    duration_s: {d}\n    gain_db: {g}\n'
head, rest = t.split('\naudio:\n', 1)
aud, tail = rest.split('\nsubtitles:', 1)
E = re.split(r'\n(?=  # )', aud)
k = next(i for i, e in enumerate(E) if e.startswith('  # 1.16'))
add = lambda slam, rattle: [fx('door-slam', slam, 0.5, -4).rstrip(), fx('door-rattle', rattle, 0.5, -3).rstrip()]
open(sys.argv[1] + '/A.yaml', 'w').write(head + '\naudio:\n' + '\n'.join(E + add(59, 70)) + '\nsubtitles:' + tail)
def voice(a, n, at):  # recording frame a, n frames, at shot frame
    e = re.sub(r'start_s: \S+', f'start_s: {(S + at) / 24:.4f}', E[k])
    e = re.sub(r'\n    in_s: \S+', f'\n    in_s: {a / 24:.4f}', e)
    return re.sub(r'duration_s: \S+', f'duration_s: {n / 24:.4f}', e)
B = E[:k] + [voice(11, 29.5, 3), voice(40.5, 34.5, 56.5)]
for e in E[k + 1:]:  # 1.17 onwards: 6 frames later
    B.append(re.sub(r'start_s: (\S+)', lambda m: f'start_s: {float(m.group(1)) + 0.25:.4f}', e))
c = 'edits/conform/sc01/sh160-t004-split.mp4'
new = re.sub(r'out_s: \S+', 'out_s: 4.25', re.sub(r'sha256: \S+', 'sha256: ' + sha(c), re.sub(r'path: \S+', 'path: ' + c, clip)))
assert head.count(clip) == 1
open(sys.argv[1] + '/B.yaml', 'w').write(head.replace(clip, new) + '\naudio:\n' + '\n'.join(B + add(49, 91)) + '\nsubtitles:' + tail)
PY
for v in A-current B-split; do
  o=$C/preview/sc01-1.16-$v.mp4
  [ -e "$o" ] && echo "exists $o" || python3 -I "$C/preview-range.py" 1.15c 1.17+60 "$o" "$TMP/${v%%-*}.yaml"
done
