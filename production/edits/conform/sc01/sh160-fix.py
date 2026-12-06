"""1.16 (sc01-sh160 t004, frames 0-95): replacement mouths and the door rattle. Editor, 2026-12-06. Needs numpy and opencv.

Usage: sh160-fix.py DIR MOUTHS_DIR     (called by sh160-fix.sh)
DIR holds take.yuv (96 frames, 1280x720 yuv420p); writes DIR/out.yuv. Positions, sizes and colours are the art director's
(angles.md). Work is on the raw planes, only inside soft masks; everything else is the take's own bytes (checked).
"""
import re
import sys
import cv2
import numpy as np

D, MD = sys.argv[1:3]
W, H, N = 1280, 720, 96
FS = W * H * 3 // 2
# The exposure sheet: first frame, last frame (inclusive), shape, sound. 'half' is the AH opening at 55 % of its height, made
# here, for the pose where the take's jaw is down but the vowel is small.
SHEET = [(3, 4, 'n', 'J(ust)'), (5, 6, 'ah', '(J)u(st)'), (7, 11, 'n', '(ju)st st(ay)'), (12, 16, 'ah', '(st)ay'), (17, 22, 'n', 'in the c(loset)'),
         (23, 26, 'ah', '(cl)o(set)'), (27, 30, 'n', '(clo)set'), (31, 33, 'ah', 'for'), (34, 35, 'oo', 'w(one)'), (36, 40, 'ah', 'ONE'),
         (41, 42, 'half', 'e(vening)'), (43, 44, 'n', 'e(vening)'), (45, 46, 'closed', '(e)v(ening)'), (47, 51, 'n', '(ev)ening G(reg)'),
         (52, 58, 'ah', '(Gr)E(g)'), (59, 61, 'n', '(Gre)g')]
# The rattle: how far the free edge of the screen-right door stands open (px), on twos. The knocks in the sound are 2 frames apart.
RATTLE = {74: 6, 75: 6, 78: 5, 79: 5, 82: 3, 83: 3}
DOOR = (773, 985, 27, 665)      # free edge, hinge edge, top, bottom of the screen-right door when shut

pose = {}
for l in open(MD + '/angles.md'):
    c = [x.strip() for x in l.split('|')]
    m = re.fullmatch(r'`(open/f\d+|shove1|stand|reach|slam)`', c[2]) if len(c) > 10 else None
    if m:
        a, _, b = c[1].partition('-'); ctr = tuple(float(v) for v in c[3].split(','))
        tr = None if 'in place' in c[6] else tuple(float(v) for v in c[6].split(','))
        col = np.float32([float(v) for v in c[7].split()]) if tr else np.zeros(3, np.float32)
        for f in range(int(a), int(b or a) + 1):
            pose[f] = (m.group(1), ctr, tr, col)
assert set(range(0, 63)) <= set(pose), sorted(set(range(63)) - set(pose))
read = lambda p: cv2.cvtColor(cv2.imread(p), cv2.COLOR_BGR2RGB).astype(np.float32)


def yuv(rgb):  # BT.601, limited range, as ffmpeg converts this untagged take
    k = np.float32([[65.481, 128.553, 24.966], [-37.797, -74.203, 112.0], [112.0, -93.786, -18.214]]) / 255
    return rgb @ k.T + np.float32([16, 128, 128])


def shape(files, s, ctr):
    if s != 'half':
        return read(f'{MD}/{files}-{s}.png')
    a, c = read(f'{MD}/{files}-ah.png'), read(f'{MD}/{files}-closed.png')
    m = cv2.GaussianBlur((np.abs(a - c).max(2) > 5).astype(np.float32), (0, 0), 1.0); x, y = ctr
    A = np.float32([[.94, 0, x * .06], [0, .55, y * .45]]); w = lambda i: cv2.warpAffine(i, A, (W, H), flags=cv2.INTER_AREA)
    m2 = np.clip(w(m), 0, 1)[..., None]; return c * (1 - m2) + w(a) * m2


take = np.fromfile(D + '/take.yuv', np.uint8); assert take.size == N * FS
plan = {f: s for a, b, s, _ in SHEET for f in range(a, b + 1)}


def planes(n):
    b = take[n * FS:(n + 1) * FS]
    return b[:W * H].reshape(H, W), b[W * H:W * H * 5 // 4].reshape(H // 2, W // 2), b[W * H * 5 // 4:].reshape(H // 2, W // 2)


def rattle(img, s):
    """The screen-right door standing open by s px at its free edge: the panel narrows towards its hinge, the gap shows blue light."""
    x0, x1, y0, y1 = DOOR; X, Y = np.meshgrid(np.arange(W, dtype=np.float32), np.arange(H, dtype=np.float32))
    t = np.clip((x1 - X) / (x1 - x0), 0, 1); cy = (y0 + y1) / 2
    sx = x1 - (x1 - X) * (x1 - x0) / (x1 - x0 - s); sy = cy + (Y - cy) / (1 + .0003 * s * t)
    door = cv2.remap(img, sx, sy, cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE); door[..., 0] = 16 + (door[..., 0] - 16) * (1 - .012 * s * t)
    g = np.clip((X - 769.5) / 1.2, 0, 1) * np.clip((x0 + s - .3 - X) / 1.2, 0, 1)
    v = np.clip(Y - y0 + 1, 0, 1) * np.clip(y1 + 1 - Y, 0, 1)
    glow = yuv(np.float32([[[34, 92, 104]]])); dark = yuv(np.float32([[[40, 24, 16]]])); k = (np.clip(1 - np.abs(X - 771 - s / 2) / (s / 2 + 1), 0, 1) * (.55 + .45 * np.clip((Y - y0) / 500, 0, 1)))[..., None]
    gap = dark * (1 - k) + glow * k
    inside = np.clip(X - (x0 + s) + 1, 0, 1) * np.clip((x1 - X) / 3, 0, 1) * v
    res = img * (1 - inside[..., None]) + door * inside[..., None]; g = (g * v)[..., None]
    res = res * (1 - g) + gap * g
    return res, np.maximum(inside, g[..., 0])


out = open(D + '/out.yuv', 'wb'); worst = 0
for n in range(N):
    p = planes(n); up = lambda c: cv2.resize(c.astype(np.float32), (W, H), interpolation=cv2.INTER_LINEAR)
    img = np.dstack([p[0].astype(np.float32), up(p[1]), up(p[2])]); res = img; M = np.zeros((H, W), np.float32)
    if n in plan:
        files, ctr, tr, col = pose[n]; s = shape(files, plan[n], ctr) + (col if tr else 0); m = cv2.imread(f'{MD}/{files}-mask.png', 0).astype(np.float32) / 255
        if tr:
            dx, dy, rot, sc = tr; cx, cy = ctr[0] - dx, ctr[1] - dy; r = np.deg2rad(rot); a, b = sc * np.cos(r), sc * np.sin(r)
            A = np.float32([[a, -b, cx + dx - a * cx + b * cy], [b, a, cy + dy - b * cx - a * cy]])
            s = cv2.warpAffine(s, A, (W, H), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE); m = np.clip(cv2.warpAffine(m, A, (W, H), flags=cv2.INTER_LINEAR), 0, 1)
        m[m < .004] = 0; res = img * (1 - m[..., None]) + yuv(s) * m[..., None]; M = m
    if n in RATTLE:
        res, M = rattle(img, RATTLE[n])
    y, u, v = (q.copy() for q in p); dl = res - img; q = M > 0; q2 = cv2.resize(q.astype(np.float32), (W // 2, H // 2), interpolation=cv2.INTER_AREA) > 0
    y[q] = np.clip(np.round(y[q] + dl[..., 0][q]), 0, 255)
    for c, pl in ((1, u), (2, v)):
        dd = cv2.resize(dl[..., c], (W // 2, H // 2), interpolation=cv2.INTER_AREA); pl[q2] = np.clip(np.round(pl[q2] + dd[q2]), 0, 255)
    for new, old, mk in zip((y, u, v), p, (q, q2, q2)):
        worst = max(worst, int(np.abs(new.astype(int) - old)[~mk].max()))
    out.write(y.tobytes() + u.tobytes() + v.tobytes())
print(f'outside the patches, before encoding: max difference {worst}')
assert worst == 0
