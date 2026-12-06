"""Replacement mouths for 1.14 (sc01-sh140 t004). Editor, 2026-12-06. Standard library only.

Usage: python3 -I mouths-sh140.py DIR   (called by mouths-sh140.sh)
DIR holds take.yuv (66 frames, 1280x720 yuv420p), <shape>.444 (yuv444p), mask.gray and drift.txt.
Writes DIR/out.yuv. Each shape and the mask are moved together by the head's drift on that frame
(bicubic, sub-pixel) and blended in the raw planes inside the mask only, so every sample where the
mask is 0 is the take's own byte. A tone correction fitted on the mask's feathered rim (a plane
in luma, a constant in chroma; a few levels at most) keeps the patch from pulsing as the light on
her face changes. Frames not in SHEET are the take, untouched.
"""
import sys

# The exposure sheet: first frame, last frame (inclusive), shape, sound.
SHEET = [
    (20, 23, 'oh', 'Oh'),
    (24, 25, 'm', 'm(y)'),
    (26, 28, 'ah', '(m)y'),
    (29, 30, 'n', 'g(od)'),
    (31, 36, 'ah', '(g)o(d)'),
    (37, 40, 'n', '(go)d, pause, N(ot)'),
    (41, 44, 'ah', '(N)o(t)'),
    (45, 47, 'n', '(No)t, n(ow)'),
    (48, 54, 'ah', '(n)ow'),
    (55, 58, 'oo', '(no)w'),
]

W, H, N = 1280, 720, 1280 * 720
FS = N * 3 // 2
# Working box (even, larger than the mask plus the largest drift).
X0, X1, Y0, Y1 = 572, 748, 348, 474


def cubic(t):  # Catmull-Rom weights for samples -1, 0, 1, 2 at fraction t
    return ((-t + 2 * t * t - t ** 3) / 2, (2 - 5 * t * t + 3 * t ** 3) / 2,
            (t + 4 * t * t - 3 * t ** 3) / 2, (-t * t + t ** 3) / 2)


def shifted(p, dx, dy):
    """The box of plane p (bytes, W x H) after moving the picture by dx, dy: rows of floats."""
    def split(v):
        i = int(v // 1)
        return i, cubic(v - i)
    ix, wx = split(-dx)
    iy, wy = split(-dy)
    rows = {}
    for y in range(Y0 + iy - 1, Y1 + iy + 2):
        r = p[y * W + X0 + ix - 1: y * W + X1 + ix + 2]
        rows[y] = [wx[0] * r[k] + wx[1] * r[k + 1] + wx[2] * r[k + 2] + wx[3] * r[k + 3] for k in range(X1 - X0)]
    out = []
    for y in range(Y0, Y1):
        a, b, c, d = (rows[y + iy + k] for k in (-1, 0, 1, 2))
        out.append([wy[0] * q + wy[1] * r + wy[2] * s + wy[3] * t for q, r, s, t in zip(a, b, c, d)])
    return out


def plane_fit(pts):
    """Least-squares z = a + b*x + c*y."""
    n = len(pts)
    mx, my, mz = (sum(p[k] for p in pts) / n for k in (0, 1, 2))
    sxx = sum((p[0] - mx) ** 2 for p in pts); syy = sum((p[1] - my) ** 2 for p in pts)
    sxy = sum((p[0] - mx) * (p[1] - my) for p in pts)
    sxz = sum((p[0] - mx) * (p[2] - mz) for p in pts); syz = sum((p[1] - my) * (p[2] - mz) for p in pts)
    det = sxx * syy - sxy * sxy
    b = (sxz * syy - syz * sxy) / det; c = (syz * sxx - sxz * sxy) / det
    return mz - b * mx - c * my, b, c


def down(box):
    """4:4:4 box to 4:2:0: co-sited [1 2 1] across, average of 2 down (MPEG-2 siting)."""
    out = []
    for y in range(0, len(box), 2):
        r = [(a + b) / 2 for a, b in zip(box[y], box[y + 1])]
        out.append([(r[max(x - 1, 0)] + 2 * r[x] + r[x + 1]) / 4 for x in range(0, len(r), 2)])
    return out


def main():
    d = sys.argv[1]
    rd = lambda n: open(f'{d}/{n}', 'rb').read()
    take = rd('take.yuv'); mask = rd('mask.gray')
    assert len(take) == 66 * FS
    drift = {}
    for line in open(f'{d}/drift.txt'):
        p = line.split()
        if len(p) == 12 and p[0].isdigit():
            drift[int(p[0])] = (float(p[1]), float(p[2]))
    plan = {f: s for a, b, s, _ in SHEET for f in range(a, b + 1)}
    shapes = {s: rd(s + '.444') for s in set(plan.values())}
    clamp = lambda v: 0 if v < 0 else 255 if v > 255 else int(v + 0.5)
    with open(f'{d}/out.yuv', 'wb') as o:
        for f in range(66):
            fr = bytearray(take[f * FS:(f + 1) * FS])
            if f in plan:
                dx, dy = drift[f]
                s = shapes[plan[f]]
                Y, U, V = (shifted(s[k * N:(k + 1) * N], dx, dy) for k in (0, 1, 2))
                M = [[min(max(v / 255, 0), 1) if v >= 0.5 else 0.0 for v in r] for r in shifted(mask, dx, dy)]
                rim = [(x, y) for y in range(Y1 - Y0) for x in range(X1 - X0) if 0.03 < M[y][x] < 0.7]
                a, b, c = plane_fit([(x, y, fr[(y + Y0) * W + x + X0] - Y[y][x]) for x, y in rim])
                for y in range(Y1 - Y0):
                    for x in range(X1 - X0):
                        m = M[y][x]
                        if m:
                            i = (y + Y0) * W + x + X0
                            fr[i] = clamp(fr[i] + m * (Y[y][x] + a + b * x + c * y - fr[i]))
                mc = down(M); cor = []
                for k, pl in ((0, down(U)), (1, down(V))):
                    base = N + k * N // 4
                    idx = lambda x, y: base + (y + Y0 // 2) * (W // 2) + x + X0 // 2
                    q = [(x, y) for y in range(len(mc)) for x in range(len(mc[0])) if 0.03 < mc[y][x] < 0.7]
                    e = sum(fr[idx(x, y)] - pl[y][x] for x, y in q) / len(q); cor.append(e)
                    for y in range(len(mc)):
                        for x in range(len(mc[0])):
                            if mc[y][x]:
                                i = idx(x, y)
                                fr[i] = clamp(fr[i] + mc[y][x] * (pl[y][x] + e - fr[i]))
                mid = a + b * (X1 - X0) / 2 + c * (Y1 - Y0) / 2
                print(f'frame {f} {plan[f]:4s} shift {dx:+.2f},{dy:+.2f} tone Y {mid:+.1f} U {cor[0]:+.1f} V {cor[1]:+.1f}')
            o.write(fr)
    # Proof: nothing outside the moved mask (grown to whole chroma samples) differs from the take.
    out = rd('out.yuv'); worst = 0; inside = 0
    for f in range(66):
        dx, dy = drift[f]
        x0, x1 = 585 + dx - 4, 733 + dx + 5; y0, y1 = 365 + dy - 4, 459 + dy + 5
        for pw, ph, off, sc in ((W, H, 0, 1), (W // 2, H // 2, N, 2), (W // 2, H // 2, N + N // 4, 2)):
            for y in range(ph):
                i = f * FS + off + y * pw
                if out[i:i + pw] != take[i:i + pw]:
                    for x in range(pw):
                        if out[i + x] != take[i + x]:
                            if f in plan and x0 <= x * sc <= x1 and y0 <= y * sc <= y1:
                                inside += 1
                            else:
                                worst = max(worst, abs(out[i + x] - take[i + x]))
    print(f'outside the patch, before encoding: max difference {worst} (samples changed inside: {inside})')
    if worst:
        sys.exit('the composite touched pixels outside the mask')


if __name__ == '__main__':
    main()
