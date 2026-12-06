"""1.5a (sc01-sh050 t010): swapped mouths, trousers and wall repaired. Editor, 2026-12-06. Needs numpy and opencv.

Usage: sh050-fix.py DIR MOUTHS_DIR     (called by sh050-fix.sh)
DIR holds take.yuv (78 frames, 1280x720 yuv420p), ah.444, n.444 (yuv444p). Writes DIR/out.yuv.
All work is on the raw planes, only inside soft masks: a sample whose mask is 0 is the take's own byte (checked).

Trousers: the take paints a red stain, torn marks, an oval patch, a bluish knee and a gap at the hem onto the cloth. The
marks stick to the cloth, so each pose has its outline (POSE) and later frames follow frame 30's by a tracked affine.
Every frame is repaired from itself: the smooth colour is carried in from the clean cloth of the same leg, with the
shadow beside the other leg measured on clean rows of frame 30, and the grain is copied from clean cloth of her screen-left leg.
Wall: frames 0-2 have no smudge; from 3 on their wall is laid in, shifted to the frame's own light.
"""
import sys
import cv2
import numpy as np

D, MD = sys.argv[1:3]
W, H, N = 1280, 720, 78
FS = W * H * 3 // 2
# The exposure sheet: first frame, last frame (inclusive), shape, sound. Every other frame keeps the take's closed mouth.
SHEET = [(15, 18, 'ah', 'Gonna'), (19, 20, 'n', 's(lip)'), (21, 23, 'ah', '(sl)i(p)'), (27, 28, 'n', 'i(nto)'), (29, 31, 'ah', '(in)to'),
         (32, 33, 'n', 's(omething)'), (34, 36, 'ah', '(s)o(mething)'), (39, 41, 'ah', '(some)thi(ng)'), (42, 43, 'n', '(somethi)ng'),
         (50, 52, 'ah', "Do(n't)"), (53, 54, 'n', "(do)n't"), (55, 56, 'ah', 'ge(t)'), (57, 58, 'n', 'sc(ared)'),
         (59, 66, 'ah', '(sc)ared of a(nything)'), (67, 68, 'n', '(a)ny(thing)'), (69, 71, 'ah', '(any)thi(ng)'), (72, 75, 'n', '(anythi)ng')]
P = lambda *a: np.float32(a).reshape(-1, 2)
# Frame 30. STAIN: red patch and torn marks; LOW: everything below the knee of the screen-right leg; OVAL, WEDGE: screen-left leg.
F30 = dict(
    stain=P(338, 390, 336, 372, 352, 370, 362, 379, 361, 398, 355, 404, 355, 422, 344, 424, 344, 445, 335, 458, 317, 458, 319, 440, 321, 425, 322.5, 412, 325, 404, 331, 399),
    low=P(319, 503, 363, 505, 365, 545, 366, 580, 370.5, 590, 372.5, 610, 374.5, 630, 375, 643, 354, 653, 320, 650, 304, 649, 303.5, 612, 304, 582, 311, 576, 316, 545),
    oval=P(313.8, 454, 296, 453, 284, 466, 279, 482, 282, 500, 290, 516, 304, 521, 307.5, 518, 311.5, 492, 313.2, 470),
    wedge=P(302.5, 572, 291, 576, 284, 606, 274, 630, 276, 646, 301, 647, 301.5, 610),
    seam=P(334, 397, 325, 404, 322, 415, 320, 430, 318, 450, 315, 480, 312, 500, 309, 530, 306, 560, 304, 585, 303, 610, 303, 655),
    right=P(326, 404, 340, 392, 345, 372, 360, 372, 362, 440, 364, 505, 368, 570, 371, 600, 375, 643, 354, 653, 304, 649, 304, 585, 312, 500, 320, 430),
    left=P(255, 395, 322, 398, 318, 440, 312, 490, 304, 560, 302, 645, 225, 645, 232, 570, 243, 480, 250, 420))
POSE = {
    5: dict(stain=P(326, 404, 340, 405, 350, 396, 356, 402, 350, 420, 334, 427, 326, 418), seam=P(322, 402, 322, 430, 328, 450, 345, 480),
            right=P(325, 404, 345, 398, 366, 385, 385, 425, 385, 480, 350, 480, 330, 445), left=None),
    7: dict(stain=P(316, 405, 330, 399, 338, 388, 340, 375, 354, 374, 361, 383, 359, 403, 352, 421, 343, 425, 345, 446, 331, 458, 318, 455, 316, 425),
            oval=P(317.5, 452, 304, 456, 293, 468, 290, 485, 294, 502, 304, 517, 317, 519), seam=P(330, 398, 316, 404, 316.5, 430, 318, 460, 322, 490, 324, 560),
            right=P(318, 403, 338, 392, 345, 373, 360, 373, 372, 415, 366, 455, 372, 480, 372, 560, 327, 560, 322, 470, 318, 440),
            left=P(250, 400, 312, 405, 316, 440, 317, 560, 240, 560, 246, 470)),
    9: dict(stain=P(313.5, 404, 322, 399, 331, 388, 333, 375, 348, 374, 355, 383, 354, 403, 348, 422, 339, 425, 339, 446, 327, 458, 314, 455),
            oval=P(312, 452, 295, 455, 281, 467, 277, 485, 281, 503, 292, 518, 306, 521, 310.5, 505), seam=P(325, 398, 313, 404, 313, 460, 311, 520, 309, 600),
            right=P(315, 403, 332, 391, 338, 373, 352, 373, 358, 410, 357, 455, 368, 480, 376, 560, 312, 560, 314, 460),
            left=P(250, 400, 311, 405, 312, 450, 309, 560, 240, 560, 246, 470)),
    11: dict(stain=P(312.5, 404, 320, 399, 326, 390, 328, 375, 345, 373, 352, 382, 351, 402, 346, 421, 336, 424, 336, 446, 326, 457, 310.5, 457, 311.5, 425),
             oval=P(307.5, 453, 292, 453, 278, 466, 273, 485, 277, 504, 289, 519, 302, 521, 304, 505),
             low=P(314, 503, 359, 505, 363, 545, 367, 580, 370.5, 590, 372, 610, 374, 630, 375, 643, 356, 651, 320, 650, 304, 649, 303, 612, 303.5, 582, 306, 576, 310, 545),
             wedge=P(301.5, 572, 289, 576, 283, 606, 273, 630, 275, 646, 300.5, 647, 301, 610),
             seam=P(322, 398, 313, 404, 311, 420, 310, 440, 308, 480, 306, 510, 304, 550, 303, 585, 302.5, 650),
             right=P(314, 404, 328, 392, 334, 373, 349, 373, 354, 420, 355, 460, 360, 505, 366, 570, 370, 600, 375, 643, 354, 651, 304, 649, 304, 585, 307, 500, 312, 440),
             left=P(256, 400, 309, 404, 308, 440, 306, 490, 302, 560, 300, 645, 222, 645, 230, 570, 238, 480, 240, 435), A=np.float32([[1, 0, -4], [0, 1, 0]]), grain=dict(oval=(-28, 66)))}
# Clean cloth on her screen-left leg to copy grain from: shift from each mark; LOW is tiled from a rectangle on frame 30.
GRAIN = dict(stain=(-62, 21), oval=(-28, -58), wedge=(-34, 0))
LOWBOX = (238, 272, 503, 652)
WALL = [P(471, 262, 500, 262, 503, 290, 500, 309, 478, 309, 469, 296), P(471, 244, 482, 244, 482, 260, 471, 260)]

blur = lambda a, s: cv2.GaussianBlur(a, (0, 0), s)


def poly(p, feather=0.0):
    m = np.zeros((H, W), np.uint8)
    if p is not None:
        cv2.fillPoly(m, [np.round(p * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
    m = m.astype(np.float32) / 255
    if feather:
        m = blur(m, feather); m[m < .02] = 0
    return m


def spread(img, w):  # smooth values carried in from where w = 1
    num = den = 0
    for s, k in ((7, 1), (18, .05), (50, .002)):
        num = num + k * blur(img * w[..., None], s); den = den + k * blur(w, s)
    return num / np.maximum(den, 1e-9)[..., None]


take = np.fromfile(D + '/take.yuv', np.uint8)
assert take.size == N * FS


def planes(n):
    b = take[n * FS:(n + 1) * FS]
    return b[:W * H].reshape(H, W), b[W * H:W * H * 5 // 4].reshape(H // 2, W // 2), b[W * H * 5 // 4:].reshape(H // 2, W // 2)


def full(n):
    y, u, v = planes(n); up = lambda c: cv2.resize(c.astype(np.float32), (W, H), interpolation=cv2.INTER_LINEAR)
    return np.dstack([y.astype(np.float32), up(u), up(v)])


def seam_dist(seam):  # pixels to the screen right of the edge between the legs, per row
    ys = np.arange(H, dtype=np.float32)
    x = np.interp(ys, seam[:, 1], seam[:, 0]); d = np.arange(W, dtype=np.float32)[None] - x[:, None]
    up = np.clip((ys - seam[0, 1] + 6) / 14, 0, 1)[:, None]     # the shadow starts at the crotch
    return d, up


F = {n: full(n) for n in (30,)}
# shadow profile on clean rows of frame 30
d30, _ = seam_dist(F30['seam']); rows = slice(462, 502); lum = []
for k in range(0, 60):
    s = (d30[rows] >= k) & (d30[rows] < k + 1); lum.append(F[30][rows][..., 0][s].mean())
lum = np.array(lum); ref = lum[16:40].mean(); SH = blur((lum / ref).astype(np.float32)[None], 1.0)[0]; SH[22:] = 1
print('shadow beside the other leg, by pixel:', np.round(SH[:22], 2))
g30 = F[30][..., 0] / 255


STILL = 21    # from here she moves less than 0.5 px: outlines and grain are locked to frame 30's, or the repaired cloth shimmers


def follow(n):  # affine: frame 30 -> frame n, on the trousers
    if n >= STILL:
        return np.eye(2, 3, dtype=np.float32), 1.0
    roi = (slice(365, 655), slice(215, 385)); warp = np.eye(2, 3, dtype=np.float32)
    m = (poly(np.vstack([F30['left']])) + poly(F30['right']) > 0).astype(np.uint8)[roi] * 255
    g = full(n)[..., 0] / 255
    if n < 17:
        warp[0, 2] = -5 if n < 15 else -2
    e, warp = cv2.findTransformECC((g30[roi] ** .5).astype(np.float32), (g[roi] ** .5).astype(np.float32), warp, cv2.MOTION_AFFINE, (3, 300, 1e-6), m, 5)
    A = warp.copy(); A[:, 2] += np.float32([215, 365]) - warp[:, :2] @ np.float32([215, 365])
    return A, e


HP30 = np.clip(F[30][..., 0] - blur(F[30][..., 0], 5), -8, 8)


def repair(img, g, still=False):
    """Repaired picture and mask for one frame."""
    soft = np.zeros((H, W), np.float32); out = img.copy()
    hp = HP30 if still else np.clip(img[..., 0] - blur(img[..., 0], 5), -8, 8)      # grain, brightness only
    left = [k for k in ('oval', 'wedge') if g.get(k) is not None]; right = [k for k in ('stain', 'low') if g.get(k) is not None]
    er = lambda m, r: cv2.erode((m > .5).astype(np.uint8), np.ones((2 * r + 1,) * 2)).astype(np.float32)
    for leg, parts in (('right', right), ('left', left)):
        if not parts:
            continue
        hole = np.clip(sum(poly(g[k]) for k in parts), 0, 1); bad = cv2.dilate((hole > 0).astype(np.uint8), np.ones((7, 7))).astype(np.float32)
        ok = er(poly(g[leg]), 3) * (1 - bad)
        if leg == 'right':
            d, up = seam_dist(g['seam']); s = np.interp(np.clip(d, 0, 59), np.arange(60), SH).astype(np.float32); s = 1 - (1 - s) * up
        else:
            s = np.ones((H, W), np.float32)
        S3 = np.dstack([s, np.ones_like(s), np.ones_like(s)])
        base = spread(img / S3, ok) * S3
        if 'low' in parts:    # no clean cloth that low on this leg: follow the other leg's brightness down
            yy = np.arange(H); A = g['A']; cx = [int(A[0] @ np.float32([258 - max(0, y - 480) * .06, y, 1])) for y in yy]
            col = np.array([img[y, cx[y] - 8:cx[y] + 9, 0].mean() for y in yy], np.float32); col = blur(col[:, None], 12)[:, 0]
            t = np.clip((yy - 500) / 25, 0, 1); ratio = 1 + (np.clip(col / col[490], .8, 1.2) - 1) * t
            base[..., 0] *= ratio[:, None]
            sel = ok > .5; sel[:462] = False; sel[502:] = False      # and keep the clean rows' colour, so nothing bluish is carried down
            k = np.clip((yy - 490) / 20, 0, 1)[:, None, None]; base[..., 1:] = base[..., 1:] * (1 - k) + np.median(img[sel], 0)[1:] * k
        for k in parts:
            if k == 'low':
                x0, x1, y0, y1 = LOWBOX; sx = int(round(float(g['A'][0] @ np.float32([255, 560, 1]) - 255)))
                b = hp[y0:y1, x0 + sx:x1 + sx]; b = np.hstack([b, b[::-1, ::-1], b, b[::-1, ::-1]]); gr = np.zeros((H, W), np.float32); gr[y0:y1, 296:296 + b.shape[1]] = b
            else:
                dx, dy = g.get('grain', {}).get(k, GRAIN[k]); gr = cv2.warpAffine(hp, np.float32([[1, 0, -dx], [0, 1, -dy]]), (W, H), borderMode=cv2.BORDER_REFLECT)
            b = base.copy(); b[..., 0] += gr * np.clip(s, .4, 1)
            m = poly(g[k], .9)[..., None]; out = out * (1 - m) + b * m; soft = np.maximum(soft, m[..., 0])
    return out, soft


def wall(img, clean):
    m = np.clip(sum(poly(p, 2.2) for p in WALL), 0, 1)
    m[314:] = 0
    hard = cv2.dilate((m > 0).astype(np.uint8), np.ones((5, 5))).astype(np.float32)
    ok = np.zeros((H, W), np.float32); ok[246:312, 464:560] = 1; ok *= 1 - hard
    lit = img - clean
    d = spread(lit, ok)
    # window frame and wall change differently with the light: keep each to its own rows
    for a, b in ((244, 260), (260, 314)):
        o = np.zeros_like(ok); o[a:b] = ok[a:b]; d[a:b] = spread(lit, o)[a:b]
    return clean + d, m


drift = {}
for l in open(MD + '/drift.txt'):
    p = l.split()
    if len(p) == 8 and p[0].isdigit():
        drift[int(p[0])] = tuple(map(float, p[1:5]))
shape = {k: np.fromfile(f'{D}/{k}.444', np.uint8).reshape(3, H, W).transpose(1, 2, 0).astype(np.float32) for k in ('ah', 'n')}
mm = cv2.imread(MD + '/patch-mask.png', 0).astype(np.float32) / 255
plan = {f: s for a, b, s, _ in SHEET for f in range(a, b + 1)}


def mouth(img, n):
    dx, dy, rot, sc = drift[n]; r = np.deg2rad(rot); cx, cy = 291, 179
    a, b = sc * np.cos(r), sc * np.sin(r)
    M = np.float32([[a, -b, cx + dx - a * cx + b * cy], [b, a, cy + dy - b * cx - a * cy]])
    s = cv2.warpAffine(shape[plan[n]], M, (W, H), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
    m = np.clip(cv2.warpAffine(mm, M, (W, H), flags=cv2.INTER_LINEAR), 0, 1); m[m < .004] = 0
    rim = (m > .03) & (m < .6); yy, xx = np.nonzero(rim)
    A = np.c_[np.ones(len(xx)), xx - cx, yy - cy]; k = np.linalg.lstsq(A, (img[rim] - s[rim])[:, 0], rcond=None)[0]
    Y, X = np.mgrid[0:H, 0:W]; s = s.copy(); s[..., 0] += k[0] + k[1] * (X - cx) + k[2] * (Y - cy); s[..., 1:] += np.median(img[rim] - s[rim], 0)[1:]
    return s, m, k[0]


clean = full(0); out = open(D + '/out.yuv', 'wb'); worst = 0; changed = 0; masks = []
for n in range(N):
    img = full(n); res = img.copy(); M = np.zeros((H, W), np.float32); note = ''
    if n >= 3:
        w, m = wall(img, clean); res = res * (1 - m[..., None]) + w * m[..., None]; M = np.maximum(M, m)
    if n >= 5:
        if n < 13:
            g = dict(POSE[(n - 1) // 2 * 2 + 1])
        else:
            A, e = follow(n); g = {k: (A[:, :2] @ v.T).T + A[:, 2] for k, v in F30.items()}; g['A'] = A; note += f' follow {e:.3f} {A[0] @ np.float32([340, 400, 1]) - 340:+.1f},{A[1] @ np.float32([340, 400, 1]) - 400:+.1f}'
        r, m = repair(res, g, n >= STILL); res = r; M = np.maximum(M, m)
    if n in plan:
        s, m, t = mouth(res, n); res = res * (1 - m[..., None]) + s * m[..., None]; M = np.maximum(M, m); note += f' mouth {plan[n]} tone {t:+.1f}'
    y, u, v = (p.copy() for p in planes(n)); dl = res - img; q = M > 0
    y[q] = np.clip(np.round(y[q] + dl[..., 0][q]), 0, 255)
    q2 = cv2.resize(q.astype(np.float32), (W // 2, H // 2), interpolation=cv2.INTER_AREA) > 0
    for c, pl in ((1, u), (2, v)):
        dd = cv2.resize(dl[..., c], (W // 2, H // 2), interpolation=cv2.INTER_AREA); pl[q2] = np.clip(np.round(pl[q2] + dd[q2]), 0, 255)
    for new, old, mk in zip((y, u, v), planes(n), (q, q2, q2)):
        df = np.abs(new.astype(int) - old); changed += int((df > 0).sum()); worst = max(worst, int(df[~mk].max()))
    out.write(y.tobytes() + u.tobytes() + v.tobytes())
    if note and (n < 24 or n % 10 == 0):
        print(n, note)
print(f'outside the patches, before encoding: max difference {worst}')
assert worst == 0
