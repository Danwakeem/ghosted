"""1.9 (sc01-sh090 t004): the sweater in the drawer rides with the drawer (D-0031). Editor, 2026-12-06. Needs numpy and opencv.

Usage: sh090-drawer.py DIR ride|empty     (called by sh090-drawer.sh)
DIR holds take.yuv (97 frames, 1280x720 yuv420p); writes DIR/out.yuv, source frames 15-86. In the take the sweater is
painted still in the dark and the drawer front sinks away from it. Here:
1. The top edge of the drawer front is measured on every frame, per column, to a fraction of a pixel.
2. With the front's width when shut and open, its height says how far the drawer has come out. The sweater lies a little behind the
   front (DEPTH) and is moved and resized as an object at that depth would be, with the front's own steps.
3. The take's sweater is painted out with the dark inside as seen before it appears, and the sweater of frames 86-91
   is laid in at its new place: behind the front's edge, below the dresser top, dim in its shadow and lit as it comes out.
empty: step 3 without laying it in. Only samples inside the drawer opening change (checked).
"""
import sys
import cv2
import numpy as np

D, MODE = sys.argv[1:3]
W, H = 1280, 720
FIRST, LAST, REF = 15, 86, 86
DEPTH = 1.10            # the sweater's distance from the camera, the drawer front's at frame 86 being 1
TOP = 249.0             # underside of the dresser top
LIGHT = (251.0, 25.0)   # the shadow under it: nothing lit at the first height, fully lit this many px lower
OUT = np.float32([(528, 312), (533, 306), (541, 300), (552, 296), (561, 292.3), (570, 290.6), (585, 289.6), (589.5, 285.5), (595, 282), (601, 280.8), (606, 282.2), (612, 283.6),
                  (626, 285.6), (645, 286), (662, 285.2), (674, 283.2), (681, 281.2), (688, 280.8), (694, 283), (699, 287.5), (703, 291.4), (708, 292), (713, 290.6), (719, 292.5), (727, 295.6),
                  (736, 297.5), (743, 302), (749, 307), (752, 312)])
d = np.fromfile(D + '/take.yuv', np.uint8).reshape(-1, H * 3 // 2 * W)
up = lambda c: cv2.resize(c.reshape(H // 2, W // 2).astype(np.float32), (W, H), interpolation=cv2.INTER_LINEAR)
planes = lambda n: (d[n][:W * H].reshape(H, W), d[n][W * H:W * H * 5 // 4].reshape(H // 2, W // 2), d[n][W * H * 5 // 4:].reshape(H // 2, W // 2))
full = lambda n: np.dstack([planes(n)[0].astype(np.float32), up(planes(n)[1]), up(planes(n)[2])])

# 1. the drawer front's top edge: on every frame, per column, the sub-pixel height where the dark (or the sweater) turns into the lit rim
cols = np.arange(440, 850); EDGE = {}; guess = 309.0
for n in range(LAST, FIRST - 1, -1):
    a = int(round(guess)) - 7; g = np.diff(cv2.blur(planes(n)[0].astype(np.float32), (5, 1))[a:a + 15, cols], axis=0); k = np.clip(g.argmax(0), 1, 12); q = np.arange(len(cols))
    l, c, rr = g[k - 1, q], g[k, q], g[k + 1, q]; y = a + .5 + k + np.clip(.5 * (l - rr) / np.minimum(l - 2 * c + rr, -1e-3), -.5, .5)
    EDGE[n] = cv2.blur(cv2.medianBlur(y.astype(np.float32)[None], 5), (9, 1))[0]; guess = float(np.median(EDGE[n]))
rim = {n: float(np.median(EDGE[n])) for n in EDGE}
# 2. perspective, from the front's corners in frames 15 and 86 (about 553 px wide with its edge at 263, 621 px at 309), centred on x 642
cx, yh = 642.0, -109.0
print(f'edge {rim[FIRST]:.1f} at frame {FIRST}, {rim[REF]:.1f} at {REF}')

# 3. the pictures
C = np.mean([full(n) for n in range(86, 92)], 0)
P = np.median([full(n) for n in range(47, 55)], 0); t = np.linspace(0, 1, 270)[None, :, None]
row = C[:, 505:510].mean(1, keepdims=True) * (1 - t) + C[:, 766:771].mean(1, keepdims=True) * t      # the dark either side of it
b = np.clip((np.arange(H, dtype=np.float32) - 272) / 5, 0, 1)[:, None, None]
P[:, 503:773] = P[:, 503:773] * (1 - b) + cv2.blur(row.astype(np.float32), (1, 5))[:] * b
X, Y = np.meshgrid(np.arange(W, dtype=np.float32), np.arange(H, dtype=np.float32))
m = np.zeros((H, W), np.uint8); cv2.fillPoly(m, [np.round(OUT * 16).astype(np.int32)], 255, cv2.LINE_AA, 4)
obj = cv2.GaussianBlur(m.astype(np.float32) / 255, (0, 0), .6)
tmpl = C.copy(); tmpl[312:] = tmpl[306]          # below the edge nothing is ever shown; keep the rim out of the interpolation
tmpl[307:312] = C[306]
cover = np.clip(cv2.GaussianBlur(cv2.dilate(m, np.ones((15, 15))).astype(np.float32) / 255, (0, 0), 2) * 1.0, 0, 1); cover[:268] = 0
lit = lambda y: (lambda q: q * q * (3 - 2 * q))(np.clip((y - LIGHT[0]) / LIGHT[1], 0, 1))
out = open(D + '/out.yuv', 'wb'); worst = 0
for n in range(FIRST, LAST + 1):
    img = full(n); e = np.interp(np.arange(W), cols, EDGE[n]).astype(np.float32)[None]
    front = np.clip(e - .6 - Y, 0, 1) * np.clip(Y - TOP + 1, 0, 1); front[:, :470] = 0; front[:, 820:] = 0
    size = (rim[n] - yh) / (rim[REF] - yh); q = DEPTH / (DEPTH + 1 / size - 1)
    a = cover * front if n >= 53 else np.zeros_like(front)
    res = img * (1 - a[..., None]) + P * a[..., None]; M = a
    if MODE == 'ride':
        T = np.float32([[q, 0, cx * (1 - q)], [0, q, yh * (1 - q)]]); wr = lambda i: cv2.warpAffine(i, T, (W, H), flags=cv2.INTER_CUBIC, borderMode=cv2.BORDER_REPLICATE)
        o = np.clip(wr(obj), 0, 1) * front; o[o < .01] = 0; gain = (lit(Y) / np.maximum(lit((Y - yh * (1 - q)) / q), .05))[..., None]; gain = np.minimum(gain, 1)
        pic = np.float32([16, 128, 128]) + (wr(tmpl) - np.float32([16, 128, 128])) * gain
        res = res * (1 - o[..., None]) + np.maximum(pic, np.float32([15, 0, 0])) * o[..., None]; M = np.maximum(M, o)
    p = planes(n); y, u, v = (c.copy() for c in p); dl = res - img; k1 = M > 0; k2 = cv2.resize(k1.astype(np.float32), (W // 2, H // 2), interpolation=cv2.INTER_AREA) > 0
    y[k1] = np.clip(np.round(y[k1] + dl[..., 0][k1]), 0, 255)
    for c, pl in ((1, u), (2, v)):
        dd = cv2.resize(dl[..., c], (W // 2, H // 2), interpolation=cv2.INTER_AREA); pl[k2] = np.clip(np.round(pl[k2] + dd[k2]), 0, 255)
    for new, old, mk in zip((y, u, v), p, (k1, k2, k2)):
        worst = max(worst, int(np.abs(new.astype(int) - old)[~mk].max()))
    assert not k1[:int(TOP) - 1].any() and not k1[:, :470].any() and not k1[:, 820:].any()
    out.write(y.tobytes() + u.tobytes() + v.tobytes())
    if MODE == 'ride':
        print(f'frame {n}: edge {rim[n]:.1f}, sweater top at {yh + (281 - yh) * q:.1f}, size {q:.3f}')
print(f'outside the drawer opening, before encoding: max difference {worst}')
assert worst == 0
