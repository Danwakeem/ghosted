# 1.14 (sc01-sh140, D-0029): new background and the light change

`apply_look.py` holds these exact steps; this page explains them. One frame:

    apply_look.py FRAME.png MASK.png dark|warm OUT.png

Needs python with numpy and opencv; 1280x720 in and out; about 0.2 s a frame. `import apply_look`
and call `look(rgb, mask, mode, plate)` to run a whole clip. Use one plate file for all frames.
`masks/000.png` to `065.png` are Apple Vision person masks of t004 source frames 0-65 (made with `fgmask.swift`).
They only need her outline, so they also fit the version with the swapped mouths, **if** it is the same frames,
uncropped and not retimed.

All colour maths is in linear light: `lin = v^2.2`, then `v = lin^(1/2.2)`, with v from 0 to 1 and channels in
R, G, B order. x and y are pixels in the 1280x720 frame. `S(t)` is a smooth step: 0 below 0, 1 above 1.

## 1. Cut-out (both looks)
1. Threshold the mask at 50 %. Inside = eroded 6 px; outside = dilated 7 px; between them is the edge band.
2. In the band, estimate her hair colour F (blur 5 px from inside) and the wall colour B (blur 8 px from outside).
   Alpha = how far the pixel lies from B toward F, then `S((alpha - 0.12) / 0.76)`, which chokes the pale side.
3. Edge pixels may never be paler than `1.12 x F`. This takes t004's wall out of the hair edge.
4. The top row is keyed, not masked: t004 shows a sliver of wall above her hair.

## 2. Dark look
Let `x` be her linear colour, `Y` its luminance (0.2126, 0.7152, 0.0722).
1. Saturation 88 %: `x = Y + 0.88 (x - Y)`.
2. Exposure and cold balance: multiply R, G, B by (0.235, 0.40, 0.86) at screen left, going to (0.36, 0.455, 0.72)
   at screen right, mixed with `S((X - 380) / 420)`.
3. Key from screen left: multiply by `1.12 - 0.42 S((X - 560) / 340)`, then by `1 - 0.30 S((Y_px - 470) / 250)`.
4. Contrast around mid grey: `x = 0.17 (x / 0.17)^1.10`.
5. Warm rim, screen right. Mask: blur alpha 5 px, move it 8 px left and 3 px down, `(1 - that)^1.3`, times
   `S((X - 600) / 190)`. Add `(1.0, 0.40, 0.085) x 0.20 x mask x texture`. Texture is her own luminance divided by
   its 7 px blur (0.45 to 2.2), so the rim follows the grooves in the hair.
6. Cold edge, screen left: the same mask mirrored (6 px right, 2 px down, `S((620 - X) / 180)`);
   add `(0.05, 0.16, 0.34) x 0.12 x mask x texture`.
7. Warm edge on the shoulder, arm and outer ear at screen right, on skin only: fixed soft shapes, a 24 px wide band
   along X 862 below Y 530 (strength 0.34) and a 16 x 60 px spot at (872, 355) (strength 0.20); colour (1.0, 0.43, 0.12).

## 3. Warm look
Multiply R, G, B by (1.03, 0.965, 0.86), then a faint rim (6 px left, 2 px down, `S((X - 640) / 180)`),
`(1.0, 0.42, 0.13) x 0.05`.

## 4. Over the plate (both)
Light wrap: the plate blurred 14 px, inside her edge only, at 7 % (dark) or 5 % (warm). Then a normal over in linear light.

## The switch
Change the plate AND her grade on the same frame. It reads as a switch if it is a hard cut; at most one in-between
frame, mixed 50/50 in linear light. The bathroom glow stays on in both plates, so only the room changes.
`matte-test.mp4` switches at frame 33 only to test the cut-out. It uses t004's original mouths and is not a timing proposal.

## How the plates were made
No image tool. Both come from one picture: the sharp still behind 1.13's last keyframe (codex-still
sc01-b-sh130-last-b), window x 911-1562, y 104-470, enlarged 1.966 times. Kathy was removed by refilling the door
panel, jamb and tiles from their own clean pixels; the door's far-side knob was covered. `plate-dark` is matched to
sh130 t012 frame 49. `plate-warm` is the same pixels relit surface by surface toward sh150 t004. Both got the same
lens blur (about 13 px radius). The view is shifted about 95 px in that still (190 px on screen) from a true
close-up, so the door's knob and the doorway show on either side of her head.
