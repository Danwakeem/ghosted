"""1.14 lights-on composite (D-0029). Editor, 2026-12-06. Called by composite.sh; needs numpy and opencv.

Usage: composite.py STAGE.rgb OUT.rgb SWITCH hard|half
STAGE.rgb: the swapped-mouth picture (66 frames, 1280x720 rgb24, never encoded). SWITCH: first lit frame.
Uses the cinematographer's apply_look.py, masks and plates unchanged, plus one thing: her edge (alpha) is the median of
three frames, so a few hair pixels that jumped for one frame at 43 no longer do. hard: dark before SWITCH, warm from
it. half: frame SWITCH is dark and warm mixed 50/50 in linear light, warm from SWITCH + 1.
"""
import os
import sys
import cv2
import numpy as np
import apply_look as L

HERE = os.path.dirname(os.path.abspath(__file__))
src, dst, sw, kind = sys.argv[1], sys.argv[2], int(sys.argv[3]), sys.argv[4]
N, W, H = 66, L.W, L.H
rgb = np.fromfile(src, np.uint8).reshape(N, H, W, 3)
plate = {m: L.read(f'{HERE}/plate-{m}.png') for m in ('dark', 'warm')}
cut = [L.cutout(rgb[n].astype(np.float32) / 255, cv2.imread(f'{HERE}/masks/{n:03d}.png', 0).astype(np.float32) / 255) for n in range(N)]
alpha = [np.median(np.stack([cut[max(0, n - 1)][0], cut[n][0], cut[min(N - 1, n + 1)][0]]), 0).astype(np.float32) for n in range(N)]


def frame(n, mode):  # apply_look.look() with the steadied alpha; linear light
    a, c, p = alpha[n], cut[n][1], L.lin(plate[mode])
    x = (L.grade_dark if mode == 'dark' else L.grade_warm)(c, a)
    wrap = L.blur(p, 14) * (L.blur(1 - a, 7) * a)[..., None] * (.07 if mode == 'dark' else .05)
    return np.clip((x + wrap) * a[..., None] + p * (1 - a[..., None]), 0, 1)


with open(dst, 'wb') as o:
    for n in range(N):
        x = (frame(n, 'dark') + frame(n, 'warm')) / 2 if kind == 'half' and n == sw else frame(n, 'dark' if n < sw else 'warm')
        o.write((L.enc(x) * 255 + .5).astype(np.uint8).tobytes())
