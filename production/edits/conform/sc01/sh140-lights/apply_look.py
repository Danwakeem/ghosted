#!/usr/bin/env python3
"""1.14 (sc01-sh140, D-0029): put Kathy from t004 over the new plates, in the dark or the warm light.

  apply_look.py FRAME.png MASK.png dark|warm OUT.png      (1280x720; needs numpy and opencv)

MASK is a person mask of the same frame (Apple Vision foreground mask, or any roto): white = Kathy.
It only says roughly where she is; the soft edge is worked out here from the picture. Nothing in her
face is redrawn: every step is a per-pixel colour change through smooth, fixed masks. See grade.md."""
import sys, os
import cv2, numpy as np
HERE = os.path.dirname(os.path.abspath(__file__)); W, H = 1280, 720
lin = lambda x: np.clip(x, 0, 1) ** 2.2
enc = lambda x: np.clip(x, 0, 1) ** (1 / 2.2)
blur = lambda a, s: cv2.GaussianBlur(a, (0, 0), s)
smooth = lambda t: np.clip(t, 0, 1) ** 2 * (3 - 2 * np.clip(t, 0, 1))
def read(p): return cv2.cvtColor(cv2.imread(p), cv2.COLOR_BGR2RGB).astype(np.float32) / 255
def spread(img, w, s):  # average of the pixels where w=1, carried outward
    return blur(img * w[..., None], s) / np.maximum(blur(w, s), 1e-5)[..., None]

def cutout(rgb, mask):
    """alpha and her own edge colour (the pale wall of t004 taken out)"""
    m = (mask > .5).astype(np.uint8); pad = 24   # the top and bottom of the frame are not edges of her
    m = cv2.copyMakeBorder(m, pad, pad, pad, pad, cv2.BORDER_REPLICATE); I = cv2.copyMakeBorder(rgb, pad, pad, pad, pad, cv2.BORDER_REPLICATE)
    m[:pad] = 0                                  # row 0 of t004 still shows a sliver of wall above her hair: let the key decide
    el = lambda r: cv2.getStructuringElement(cv2.MORPH_ELLIPSE, (2 * r + 1,) * 2)
    inner = cv2.erode(m, el(6)).astype(np.float32); outer = 1 - cv2.dilate(m, el(7)).astype(np.float32)
    F = spread(I, inner, 5); B = spread(I, outer, 8)
    d = F - B; a = ((I - B) * d).sum(2) / np.maximum((d * d).sum(2), 1e-4)
    a = smooth((a - .12) / .76)                  # choke: the palest 12% of the blend is wall
    a = np.where(inner > 0, 1, np.where(outer > 0, 0, a)).astype(np.float32)
    band = blur(1 - cv2.erode(m, el(4)).astype(np.float32), 1.0)[..., None]   # 0 inside, 1 on the edge
    C = I * (1 - band) + np.minimum(I, F * 1.12) * band                       # edge pixels never paler than her own hair
    c = lambda x: x[pad:pad + H, pad:pad + W]
    return c(a), c(C)

def shift(a, dx, dy): return cv2.warpAffine(a, np.float32([[1, 0, dx], [0, 1, dy]]), (W, H), borderMode=cv2.BORDER_REPLICATE)

def grade_dark(C, a):
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    x = lin(C); Y = (x @ np.float32([.2126, .7152, .0722]))[..., None]
    x = Y + (x - Y) * .88                                   # 1 saturation 88 %
    t = smooth((xx - 380) / 420)[..., None]                 # 0 at screen left, 1 at screen right
    x = x * (np.float32([.235, .40, .86]) * (1 - t) + np.float32([.36, .455, .72]) * t)   # 2 exposure and cold balance, per channel
    key = 1.12 - .42 * smooth((xx - 560) / 340)             # 3 cold key from screen left, falling off to the right
    key = key * (1 - .30 * smooth((yy - 470) / 250))        #   and toward the bottom
    x = x * key[..., None]
    x = .17 * np.power(np.maximum(x, 0) / .17, 1.10)        # 4 contrast around mid grey
    # 5 warm rim from the doorway, screen right
    e = blur(a, 5); rim = np.clip(1 - shift(e, -8, 3), 0, 1) ** 1.3 * smooth((xx - 600) / 190)   # 1 on her right edge, gone about 18 px in
    tex = np.clip(Y / np.maximum(blur(Y[..., 0], 7)[..., None], .004), .45, 2.2)
    x = x + np.float32([1.0, .40, .085]) * rim[..., None] * .20 * tex
    cold = np.clip(1 - shift(e, 6, 2), 0, 1) ** 1.3 * smooth((620 - xx) / 180)
    x = x + np.float32([.05, .16, .34]) * cold[..., None] * .12 * tex       #   thin cold edge on the other side, as in 1.13
    skin = smooth((lin(C)[..., 0] - .25) / .2) * smooth((C[..., 1] - C[..., 2] - .02) / .05) * smooth((C[..., 1] - .28) / .1)
    sh = np.exp(-((xx - (862 - 60 * smooth((610 - yy) / 70))) / 24) ** 2) * smooth((yy - 530) / 40)     # shoulder and arm
    ck = np.exp(-((xx - 872) / 16) ** 2 - ((yy - 355) / 60) ** 2)                                       # outer ear
    x = x + np.float32([1.0, .43, .12]) * ((sh * .34 + ck * .20) * skin)[..., None]
    return x

def grade_warm(C, a):
    x = lin(C); xx = np.mgrid[0:H, 0:W][1].astype(np.float32)
    x = x * np.float32([1.03, .965, .86])                   # a little more amber, toward 1.15a
    e = blur(a, 5); rim = np.clip(1 - shift(e, -6, 2), 0, 1) ** 1.3 * smooth((xx - 640) / 180)
    return x + np.float32([1.0, .42, .13]) * rim[..., None] * .05

def look(rgb, mask, mode, plate):
    a, C = cutout(rgb, mask); x = (grade_dark if mode == 'dark' else grade_warm)(C, a)
    p = lin(plate); wrap = blur(p, 14) * (blur(1 - a, 7) * a)[..., None] * (.07 if mode == 'dark' else .05)   # light wrap
    return enc((x + wrap) * a[..., None] + p * (1 - a[..., None])), a

if __name__ == '__main__':
    f, m, mode, o = sys.argv[1:5]
    msk = cv2.resize(cv2.imread(m, 0), (W, H)).astype(np.float32) / 255
    r, a = look(read(f), msk, mode, read(os.path.join(HERE, f'plate-{mode}.png')))
    cv2.imwrite(o, cv2.cvtColor((r * 255 + .5).astype(np.uint8), cv2.COLOR_RGB2BGR))
