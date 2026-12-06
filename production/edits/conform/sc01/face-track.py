"""Head tracking for replacement mouths (mouths-plan.md). Editor, 2026-12-06. Standard library only.

Usage: python3 -I face-track.py TAKE.gray SHOT OUT.txt
TAKE.gray: the take's luma, 1280x720, 8 bit, one frame after another (face-track.sh makes it).

Fits a similarity (shift, rotation, scale) plus gain and bias from the base frame to every frame,
by Gauss-Newton on skin areas that do not move with speech (nose, cheeks, forehead; never eyes,
brows or mouth), starting from the neighbouring frame. The closed mouth line is then tracked on its
own on the frames where the take's mouth is shut, as an independent check of the fit.
"""
import math
import sys

W, H = 1280, 720
# base: base frame; m: mouth centre on the base; face: rectangles (x0, y0, x1, y1) on the base, used for the
# fit; mouth: rectangle round the closed mouth line; shut: ranges where the take's mouth is shut; rng: frames.
SHOTS = {
    # 1.16 has two windows: a = standing in front of Greg, b = after the doors shut.
    'sh160a': dict(base=24, m=(570, 223), rng=(10, 47), step=1,
                   face=[(559, 187, 582, 211), (522, 215, 548, 239), (590, 199, 611, 226), (556, 120, 582, 148)],
                   mouth=(547, 214, 593, 232), shut=[(18, 28), (46, 47)]),
    'sh160b': dict(base=84, m=(530, 225), rng=(61, 120), step=1,
                   face=[(516, 191, 539, 214), (484, 219, 507, 240), (549, 205, 566, 224), (503, 128, 530, 150)],
                   mouth=(508, 215, 553, 235), shut=[(61, 120)], own_mouth=True),
    'sh050': dict(base=30, m=(291, 179), rng=(11, 77), step=1,
                  face=[(276, 150, 298, 170), (247, 166, 276, 190), (306, 160, 333, 184), (262, 108, 290, 140), (272, 186, 310, 200)],
                  mouth=(273, 170, 310, 188), shut=[(0, 77)], own_mouth=True),
    'sh030': dict(base=36, m=(652, 401), rng=(30, 85), step=2,
                  face=[(606, 296, 676, 364), (500, 350, 596, 440), (700, 310, 780, 400), (560, 150, 640, 260)],
                  mouth=(598, 384, 706, 418), shut=[(30, 36), (82, 85)]),
    'sh170': dict(base=10, m=(712, 461), rng=(6, 89), step=2,
                  face=[(664, 320, 744, 420), (560, 380, 660, 470), (600, 480, 660, 530)],
                  mouth=(670, 444, 748, 478), shut=[(6, 10), (51, 89)]),
}


def solve(a, b):
    n = len(b)
    m = [r[:] + [v] for r, v in zip(a, b)]
    for i in range(n):
        p = max(range(i, n), key=lambda r: abs(m[r][i]))
        m[i], m[p] = m[p], m[i]
        for r in range(i + 1, n):
            f = m[r][i] / m[i][i]
            for c in range(i, n + 1):
                m[r][c] -= f * m[i][c]
    x = [0.0] * n
    for i in reversed(range(n)):
        x[i] = (m[i][n] - sum(m[i][c] * x[c] for c in range(i + 1, n))) / m[i][i]
    return x


def fit(T, f, cx, cy, p, rigid=True, iters=25):
    """T: template samples (x, y, value) relative to cx, cy. p = [dx, dy, a, b]: x' = cx+dx + (1+a)x - b*y, etc."""
    p = p[:]
    rms = 0
    for _ in range(iters):
        dx, dy, a, b = p
        vals = []
        for x, y, t in T:
            X = cx + dx + (1 + a) * x - b * y
            Y = cy + dy + b * x + (1 + a) * y
            if not (2 <= X < W - 3 and 2 <= Y < H - 3):
                continue
            ix, iy = int(X), int(Y)
            fx, fy = X - ix, Y - iy
            i = iy * W + ix
            p00, p10, p01, p11 = f[i], f[i + 1], f[i + W], f[i + W + 1]
            v = (p00 * (1 - fx) + p10 * fx) * (1 - fy) + (p01 * (1 - fx) + p11 * fx) * fy
            gx = (p10 - p00) * (1 - fy) + (p11 - p01) * fy
            gy = (p01 - p00) * (1 - fx) + (p11 - p10) * fx
            vals.append((x, y, t, v, gx, gy))
        if len(vals) < len(T) * 0.6:
            return None
        # robust weights from the previous residual spread
        n = len(vals)
        mt = sum(v[2] for v in vals) / n; mv = sum(v[3] for v in vals) / n
        res = [(v[3] - mv) - (v[2] - mt) for v in vals]
        s = sorted(abs(r) for r in res)[n // 2] * 1.5 + 1.0
        k = 6 if rigid else 4
        A = [[0.0] * k for _ in range(k)]; B = [0.0] * k
        for (x, y, t, v, gx, gy), r in zip(vals, res):
            w = 1.0 if abs(r) < 2 * s else 2 * s / abs(r)
            j = (gx, gy, gx * x + gy * y, gy * x - gx * y, t - mt, 1.0) if rigid else (gx, gy, t - mt, 1.0)
            for q in range(k):
                wq = w * j[q]
                B[q] -= wq * r
                for c in range(q, k):
                    A[q][c] += wq * j[c]
        for q in range(k):
            for c in range(q):
                A[q][c] = A[c][q]
            A[q][q] *= 1.0001
        try:
            d = solve(A, B)
        except ZeroDivisionError:
            return None
        p[0] += max(-6, min(6, d[0])); p[1] += max(-6, min(6, d[1]))
        if rigid:
            p[2] += max(-.05, min(.05, d[2])); p[3] += max(-.05, min(.05, d[3]))
            if not 0.75 < math.hypot(1 + p[2], p[3]) < 1.3:
                return None
        rms = math.sqrt(sum(r * r for r in res) / n)
        if abs(d[0]) < 0.004 and abs(d[1]) < 0.004:
            break
    return p, rms


def coarse(T, f, cx, cy, p, rad):
    """Whole-pixel search round p for the best shift (for big steps between frames)."""
    sub = T[::7]
    best = None
    for oy in range(-rad, rad + 1, 2):
        for ox in range(-rad, rad + 1, 2):
            e = 0; a, b = p[2], p[3]
            for x, y, t in sub:
                X = int(cx + p[0] + ox + (1 + a) * x - b * y + .5); Y = int(cy + p[1] + oy + b * x + (1 + a) * y + .5)
                if 0 <= X < W and 0 <= Y < H:
                    e += min(40, abs(f[Y * W + X] - t))
                else:
                    e += 40
            if best is None or e < best[0]:
                best = (e, ox, oy)
    return [p[0] + best[1], p[1] + best[2], p[2], p[3]]


def main():
    data = open(sys.argv[1], 'rb').read()
    s = SHOTS[sys.argv[2]]
    frame = lambda n: data[n * W * H:(n + 1) * W * H]
    b0 = frame(s['base']); cx, cy = s['m']; st = s['step']
    T = [(x - cx, y - cy, b0[y * W + x]) for r in s['face'] for y in range(r[1], r[3], st) for x in range(r[0], r[2], st)]
    r = s['mouth']; M = [(x - cx, y - cy, b0[y * W + x]) for y in range(r[1], r[3]) for x in range(r[0], r[2], st)]
    lo, hi = s['rng']; out = {}
    for seq in (range(s['base'], hi + 1), range(s['base'] - 1, lo - 1, -1)):
        p = [0.0, 0.0, 0.0, 0.0]
        for n in seq:
            f = frame(n)
            q = [fit(T, f, cx, cy, c) for c in (p, coarse(T, f, cx, cy, p, 14))]
            q = [v for v in q if v]
            if not q:
                break
            p, rms = min(q, key=lambda v: v[1])
            chk = None
            if any(a <= n <= b for a, b in s['shut']):
                m = fit(M, f, cx, cy, p, rigid=False)
                if m:
                    chk = (m[0][0] - p[0], m[0][1] - p[1])
                    if s.get('own_mouth'):  # shut all the way through: follow the mouth line itself
                        out[n] = ([p[0] + chk[0], p[1] + chk[1], p[2], p[3]], rms, chk)
                        continue
            out[n] = (p[:], rms, chk)
    with open(sys.argv[3], 'w') as o:
        o.write(f"Head tracking, sc01-{sys.argv[2]}, relative to base frame {s['base']} (base.png). Pixels at 1280x720, +x right, +y down.\n"
                f"To place a mouth drawn on base.png on a frame: rotate it by rot (degrees, + = clockwise on screen) and\n"
                f"scale it by scale about the mouth centre ({cx}, {cy}) on the base, then move it by mouth_dx, mouth_dy; the\n"
                f"mask the same way (bicubic, sub-pixel). Made by face-track.sh.\n"
                f"rms: how well the face areas match after the fit (luma levels). check_dx/dy: the closed mouth line tracked on\n"
                f"its own, minus this fit, on frames where the take's mouth is shut: the real error. '-' = mouth open, unchecked.\n\n"
                + ("The take's mouth is shut on all of these frames, so mouth_dx/dy ARE the mouth line's own position and check_dx/dy show how far\n"
                   "the rest of the face would have put it: large values = the head is turning and a flat patch will not sit right.\n\n"
                   if s.get('own_mouth') else '') +
                f"source mouth_dx mouth_dy     rot   scale    rms  check_dx check_dy\n")
        for n in sorted(out):
            (dx, dy, a, b), rms, c = out[n]
            o.write(f"{n:6d} {dx:+8.2f} {dy:+8.2f} {math.degrees(math.atan2(b, 1 + a)):+7.2f} {math.hypot(1 + a, b):7.4f} {rms:6.1f}  "
                    + (f"{c[0]:+8.2f} {c[1]:+8.2f}\n" if c else "       -        -\n"))
    e = [c for _, _, c in out.values() if c]
    print(sys.argv[2], 'frames', len(out), 'check rms x/y', *(round(math.sqrt(sum(c[k] ** 2 for c in e) / len(e)), 2) for k in (0, 1)),
          'worst', round(max(math.hypot(*c) for c in e), 2))


if __name__ == '__main__':
    main()
