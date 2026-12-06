"""Render part of production/edits/main.yaml with its sound, for previews. Editor, 2026-12-06. Standard library only.

Usage (from the repository root): python3 -I preview-range.py FIRST_ROW LAST_ROW OUT.mp4 [TIMELINE.yaml]
Rows are the script numbers in the "# <row> <shot>" comments (1.4, 1.5a ...). LAST_ROW can be 1.15a+24: only
its first 24 frames. TIMELINE defaults to main.yaml. Uses the same trims, sound
placement, gain and fades as `scripts/studio render`, and checks every file clip and recording against its
pinned sha256 and every take against take.yaml. Never overwrites.
"""
import hashlib
import os
import re
import subprocess
import sys

P = 'production/'
first, last, dst = sys.argv[1:4]
last, _, part = last.partition('+')
if os.path.exists(dst):
    sys.exit(f'exists {dst}')
text = open(sys.argv[4] if len(sys.argv) > 4 else P + 'edits/main.yaml').read()
vid, aud = text.split('\nvideo:\n', 1)[1].split('\naudio:\n', 1)
aud = aud.split('\nsubtitles:', 1)[0]
sha = lambda f: hashlib.sha256(open(f, 'rb').read()).hexdigest()


def entries(s):
    for e in re.split(r'\n(?=  # )', s):
        yield e.lstrip().split('\n')[0].strip('# ').split()[0], \
            dict((k, v.strip('"')) for k, v in re.findall(r'^(?:  - |    )(\w+): (.*?)(?:\s+#.*)?$', e, re.M))


def pinned(path, want):
    if sha(path) != want:
        sys.exit(f'{path} does not match its sha256')
    return path


pos = 0; clips = []; a = b = None
for row, e in entries(vid):
    n = round((float(e['out_s']) - float(e['in_s'])) * 24)
    if row == last and part:
        n = int(part)
    if row == first and a is None:
        a = pos
    if a is not None and (b is None or row == last):
        if 'path' in e:
            f = pinned(P + e['path'], e['sha256'])
        else:
            d = f"{P}scenes/{e['shot'][:4]}/shots/{e['shot'][5:]}"
            take = re.search(r'^  approved_take: (\S+)', open(d + '/shot.yaml').read(), re.M).group(1)
            y = open(f'{d}/takes/{take}/take.yaml').read().split('\noutputs:', 1)[1]
            f = pinned(f'{d}/takes/{take}/output-1.mp4', re.search(r'sha256: (\w+)', y).group(1))
        clips.append((f, e['in_s'], n))
    pos += n
    if row == last:
        b = pos
if a is None or b is None:
    sys.exit('rows not found')
args = []; fc = []
for i, (f, s, n) in enumerate(clips):
    args += ['-ss', s, '-i', f]
    fc.append(f'[{i}:v]fps=24,trim=end_frame={n},setpts=PTS-STARTPTS,setsar=1,format=yuv420p[v{i}]')
fc.append(''.join(f'[v{i}]' for i in range(len(clips))) + f'concat=n={len(clips)}:v=1:a=0,setpts=N/(24*TB)[v]')
k = len(clips); labs = []
for row, e in entries(aud):
    s, d = float(e['start_s']), float(e['duration_s'])
    if s >= b / 24 or s + d <= a / 24:
        continue
    args += ['-i', pinned(P + e['path'], e['sha256'])]
    fo = float(e.get('fade_out_s', 0))
    fc.append(f"[{k}:a]atrim=start={e.get('in_s', 0)}:duration={d},asetpts=PTS-STARTPTS,aresample=48000,volume={e.get('gain_db', 0)}dB"
              + (f",afade=t=in:st=0:d={e['fade_in_s']}" if 'fade_in_s' in e else '') + (f',afade=t=out:st={d - fo}:d={fo}' if fo else '')
              + f',adelay={round(s * 1000)}:all=1[a{k}]')
    labs.append(f'[a{k}]'); k += 1
fc.append(''.join(labs) + f'amix=inputs={len(labs)}:normalize=0:duration=longest,atrim=start={a / 24}:end={b / 24},asetpts=PTS-STARTPTS[a]')
subprocess.run(['ffmpeg', '-nostdin', '-v', 'error', *args, '-filter_complex', ';'.join(fc), '-map', '[v]', '-map', '[a]',
                '-frames:v', str(b - a), '-c:v', 'libx264', '-crf', '16', '-preset', 'medium', '-pix_fmt', 'yuv420p', '-r', '24',
                '-c:a', 'aac', '-b:a', '160k', '-movflags', '+faststart', '-map_metadata', '-1', dst], check=True)
print(f'built {dst}: timeline frames {a}-{b - 1}, {b - a} frames')
