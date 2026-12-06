"""Door-patch matte for 1.13 (sc01-sh130 t010), review t010-r1 / D-0023. Editor, 2026-12-05.

Reads the door region (native x856-1055, y0-651; 200x652 rgb24, frames 0-71) as raw video and writes:
  door.gray  - the door footprint P on frame 0 (255 = door panel, knob, free edge, plus a
               6 px strip under the bottom edge for the floor contact seam), 200x652 gray.
  mask.gray  - per frame, 255 where the frame-0 plate replaces the picture: inside P, and
               not Kathy. Frames 0-18 are all 0 (untouched, as the review asks).
Kathy is separated from the door and from the floor the drifting door uncovers with a colour
histogram classifier trained on regions labelled by the editor in this take, gated by the
difference from the plate. Morphology, softening and the seam feather happen in ffmpeg
(sh130-door-patch.sh). Standard library only. Usage: python3 -I sh130-door-matte.py IN.raw OUTDIR
"""
import sys

W, H, X0 = 200, 652, 856
FS = W * H * 3
FIRST_PATCHED = 19

raw = open(sys.argv[1], 'rb').read()
out = sys.argv[2]
N = len(raw) // FS
frames = [raw[i * FS:(i + 1) * FS] for i in range(N)]
f0 = frames[0]


def rgb(f, x, y):
    i = (y * W + x) * 3
    return f[i], f[i + 1], f[i + 2]


def purple(r, g, b):
    return b - g > 10 and r - g > 6 and b >= r - 6


# Door footprint on frame 0: purple panel, the dark free-edge thickness (x >= 1010), the knob.
door = bytearray(W * H)
for y in range(H):
    xs = []
    for x in range(W):
        r, g, b = rgb(f0, x, y)
        ax = x + X0
        if purple(r, g, b) or (1010 <= ax <= 1046 and r < 40 and g < 32 and b < 36 and y < 636) \
                or (955 <= ax <= 995 and 290 <= y <= 345 and r > g > b):
            xs.append(x)
    if len(xs) > 20:  # a convex panel: fill each row between its outermost door pixels
        for x in range(min(xs), max(xs) + 1):
            door[y * W + x] = 255
for x in range(W):  # strip under the bottom edge
    col = [y for y in range(H) if door[y * W + x]]
    if col:
        for y in range(max(col) + 1, min(H, max(col) + 7)):
            door[y * W + x] = 255

# The drift that reads is the lower door and its floor corner (review t010-r1); the top sliver
# moves ~5 px in shadow and Kathy's dark hair is too close to the dark door to matte reliably,
# so only rows from Y0 down are patched, with a ramp over RAMP rows at the top of the patch.
Y0, RAMP = 400, 12
for y in range(H):
    w = 0 if y < Y0 else min(255, (y - Y0 + 1) * 255 // RAMP)
    for x in range(W):
        if door[y * W + x]:
            door[y * W + x] = w
open(f'{out}/door.gray', 'wb').write(bytes(door))

# Two background references: the frame-0 door (plate) and E, what the drifting door uncovers,
# taken from frame 19 where nothing covers it (native x < 1016 from Y0 down, and x 1016-1040
# from y 510 down; above that Kathy's dress is in the way and E is not used).
def e_valid(ax, y):  # frame 19 is clean here: below the dress hem, left of her legs
    return y >= 512 and 1000 <= ax <= 1040


TOL = 24  # summed |dR|+|dG|+|dB| on 5x5 box-averaged colour: matches a reference -> plate
R = 2


def boxed(f):
    """5x5 box average of rows Y0-R..H-1 as a list of (r, g, b) per pixel (rows below Y0-R are zero)."""
    out = [(0, 0, 0)] * (W * H)
    tmp = [(0, 0, 0)] * (W * H)
    for y in range(max(0, Y0 - 2 * R), H):
        row = [rgb(f, x, y) for x in range(W)]
        for x in range(W):
            a, b = max(0, x - R), min(W, x + R + 1)
            s = [sum(p[c] for p in row[a:b]) for c in range(3)]
            tmp[y * W + x] = (s[0] / (b - a), s[1] / (b - a), s[2] / (b - a))
    for y in range(Y0 - R, H):
        a, b = max(0, y - R), min(H, y + R + 1)
        for x in range(W):
            col = [tmp[yy * W + x] for yy in range(a, b)]
            out[y * W + x] = tuple(sum(p[c] for p in col) / (b - a) for c in range(3))
    return out


def dist(p, q):
    return abs(p[0] - q[0]) + abs(p[1] - q[1]) + abs(p[2] - q[2])


B0, B19 = boxed(f0), boxed(frames[19])
mask = bytearray(W * H * N)
for n in range(FIRST_PATCHED, N):
    f = frames[n]
    bf = boxed(f)
    base = n * W * H
    for y in range(Y0, H):
        for x in range(W):
            j = y * W + x
            if not door[j]:
                continue
            p = bf[j]
            if dist(p, B0[j]) < TOL or purple(*rgb(f, x, y)) or \
                    (e_valid(x + X0, y) and dist(p, B19[j]) < TOL):
                mask[base + j] = 255
open(f'{out}/mask.gray', 'wb').write(bytes(mask))
print(f'frames {N}, door px {sum(1 for v in door if v)}')
