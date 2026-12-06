# 1.16 version A (sc01-sh160 t004): replacement mouths per head angle

Art director, 2026-12-06. Shapes are the 1.14 sculpts (`kathy-mouths-cu/`), resized, tilted and slightly foreshortened, coloured from this shot's skin. No codex-still runs.
Pixels at 1280x720, +x right, +y down. The take moves on twos: 0, then pairs 1-2, 3-4 ... 61-62. Source frame = shot frame.

## Angles

| Files | Base (source frame) | Serves | How |
|---|---|---|---|
| `shove1-*` | 2 (mouth shut) | 0-2 | transform below |
| `shove2-*` | 10 (take's mouth open, covered) | 9-10; for 3-16 use `open/` | in place |
| `stand-*` | 24 (= `base-a`, shut) | 17-28, 33-34 | transform below |
| `stand2-*` | 40 (take's mouth open, jaw dropped, covered) | 39-40; for 29-32 and 35-44 use `open/` | in place |
| `reach-*` | 54 (shut) | 45-58 | transform below |
| `slam-*` | 60 (shut) | 59-63 | transform below |

Each has `closed`, `ah`, `n`, `oo` and a `mask`.

**`open/fNN-*`: one fitted set for every pose where the take's own mouth is open** (NN = 04 06 08 10 12 14 16 30 32 36 38 40 42 44). One base can't serve these: the take's chin drops by up to 8.6 px, and a shared patch leaves the old chin line across the jaw. Here the skin is stretched to that pose's own chin and the patch is clipped inside her face. Paste `fNN-<shape>` through `fNN-mask` on frames NN-1 and NN, with no transform.

## Per pose

- Transform: dx, dy, rotation (degrees, + = clockwise on screen), scale. Rotate and scale about the BASE's mouth centre, then move; the mask the same way (bicubic, sub-pixel). Same convention as `drift-a.txt`.
- Colour: add this to the warped patch, R G B.
- Tilt: - = right end higher. Width: the closed line's length.
- Chin: how far the take's chin is below frame 24's, relative to the mouth (+ = lower).
- Position: measured = read off the closed line; tracked = from eyes, nose and cheeks; estimated = from nose and tilt, tied to the measured line on 34 and 48.
- Edge: visible change at the patch's outer edge with the closed shape, mean / worst, of 255.

| Frames | Files | Mouth centre | Tilt | Width | Transform | Colour | Chin | Position | Edge | In `test-chart.mp4` |
|---|---|---|---|---|---|---|---|---|---|---|
| 0 | `shove1` | 615.3, 281.5 | -7.7 | 39.9 | -3.78, -1.76, -0.25, 1.000 | -1.2 -0.5 -0.9 | - | tracked | 0.3 / 1.2 | take |
| 1-2 | `shove1` | 619.1, 283.3 | -7.5 | 39.9 | +0.00, +0.00, +0.00, 1.000 | +0.0 +0.0 +0.0 | - | measured | 0.0 / 0.0 | take |
| 3-4 | `open/f04` | 630.6, 289.5 | -6.1 | 39.7 | in place, no transform | - | -4.1 | tracked | 0.5 / 3.2 | take |
| 5-6 | `open/f06` | 631.1, 288.1 | -5.0 | 38.2 | in place, no transform | - | +6.7 | tracked | 0.7 / 4.9 | take |
| 7-8 | `open/f08` | 628.2, 281.5 | -5.0 | 38.2 | in place, no transform | - | +1.8 | tracked | 0.5 / 3.0 | take |
| 9-10 | `open/f10` | 620.3, 264.3 | -4.5 | 37.5 | in place, no transform | - | +2.1 | tracked | 0.6 / 3.1 | take |
| 11-12 | `open/f12` | 603.4, 241.8 | -5.0 | 36.9 | in place, no transform | - | +3.7 | tracked | 0.4 / 2.7 | take |
| 13-14 | `open/f14` | 586.0, 227.3 | -6.0 | 36.0 | in place, no transform | - | +8.3 | tracked | 0.4 / 2.7 | take |
| 15-16 | `open/f16` | 575.3, 223.5 | -5.5 | 35.8 | in place, no transform | - | +6.3 | tracked | 0.4 / 3.0 | take |
| 17-18 | `stand` | 570.6, 222.5 | -5.8 | 36.1 | +0.00, +0.00, +0.00, 1.001 | +0.3 -0.2 -0.9 | - | measured | 0.4 / 1.4 | n |
| 19-20 | `stand` | 570.6, 222.5 | -5.8 | 36.1 | +0.00, +0.00, +0.00, 1.000 | -0.3 -0.3 -0.2 | - | measured | 0.2 / 1.1 | n |
| 21-22 | `stand` | 570.6, 222.5 | -5.8 | 36.1 | +0.00, +0.00, +0.00, 1.000 | -0.3 -0.3 -0.3 | - | measured | 0.1 / 0.4 | n |
| 23-24 | `stand` | 570.6, 222.5 | -5.8 | 36.1 | +0.00, +0.00, +0.00, 1.000 | +0.0 +0.0 +0.0 | - | measured | 0.0 / 0.0 | ah |
| 25-26 | `stand` | 570.6, 222.5 | -5.8 | 36.1 | +0.00, +0.00, +0.00, 1.000 | +0.2 +0.3 -0.2 | - | measured | 0.2 / 0.8 | ah |
| 27-28 | `stand` | 570.6, 222.5 | -5.8 | 36.1 | +0.00, +0.00, +0.00, 1.000 | +0.2 +0.3 -0.3 | - | measured | 0.2 / 0.7 | n |
| 29-30 | `open/f30` | 571.0, 220.9 | -5.8 | 36.0 | in place, no transform | - | +3.2 | tracked | 0.4 / 2.9 | n |
| 31-32 | `open/f32` | 574.0, 219.6 | -5.8 | 36.0 | in place, no transform | - | +8.6 | tracked | 0.5 / 3.2 | ah |
| 33-34 | `stand` | 575.2, 223.0 | -1.4 | 36.2 | +4.58, +0.48, +4.38, 1.002 | +3.8 +3.0 +1.1 | - | measured | 1.0 / 3.2 | oo |
| 35-36 | `open/f36` | 576.9, 227.3 | -1.7 | 36.0 | in place, no transform | - | +0.1 | estimated | 0.7 / 3.6 | ah |
| 37-38 | `open/f38` | 578.5, 228.9 | -0.5 | 36.0 | in place, no transform | - | +3.0 | estimated | 0.5 / 2.5 | ah |
| 39-40 | `open/f40` | 578.6, 230.1 | -0.2 | 36.1 | in place, no transform | - | +7.4 | estimated | 0.4 / 3.0 | n |
| 41-42 | `open/f42` | 579.0, 228.8 | -0.4 | 35.9 | in place, no transform | - | +4.6 | estimated | 0.4 / 2.1 | n |
| 43-44 | `open/f44` | 583.0, 228.2 | -1.3 | 35.8 | in place, no transform | - | +1.3 | estimated | 0.4 / 1.9 | closed |
| 45-46 | `reach` | 598.5, 227.9 | -2.4 | 36.2 | -159.04, -33.12, -2.78, 0.989 | -6.0 -3.5 -1.2 | - | estimated | 1.5 / 5.4 | n |
| 47-48 | `reach` | 639.1, 229.3 | -3.9 | 34.4 | -118.35, -31.69, -4.21, 0.939 | -2.3 -0.0 +3.3 | - | measured | 1.2 / 3.5 | n |
| 49-50 | `reach` | 701.6, 239.5 | -3.6 | 36.8 | -55.87, -21.45, -3.94, 1.007 | -2.5 +0.4 +1.2 | - | measured | 1.2 / 4.6 | n |
| 51-52 | `reach` | 745.0, 253.9 | -1.3 | 37.1 | -12.45, -7.09, -1.63, 1.015 | +1.1 +0.7 +2.2 | - | measured | 0.6 / 1.9 | ah |
| 53-54 | `reach` | 757.5, 261.0 | +0.3 | 36.6 | +0.00, +0.00, +0.00, 1.000 | +0.0 +0.0 +0.0 | - | measured | 0.0 / 0.0 | ah |
| 55-56 | `reach` | 733.6, 264.7 | -0.9 | 35.5 | -23.91, +3.75, -1.24, 0.970 | +0.7 -0.1 +1.0 | - | measured | 0.7 / 2.2 | ah |
| 57-58 | `reach` | 633.0, 240.1 | -2.7 | 36.0 | -124.49, -20.88, -3.08, 0.984 | -5.4 -3.8 -1.6 | - | measured | 1.1 / 3.4 | ah |
| 59-60 | `slam` | 556.6, 225.0 | -8.9 | 35.2 | +0.00, +0.00, +0.00, 1.000 | +0.0 +0.0 +0.0 | - | measured | 0.0 / 0.0 | n |
| 61-62 | `slam` | 534.9, 223.6 | -10.6 | 34.5 | -21.63, -1.42, -1.64, 0.979 | -1.5 +0.0 -1.6 | - | measured | 0.5 / 2.3 | take |

Frame 63 belongs to the next pose; she is closed there and needs no mouth.

## Test chart

Words in A, moved from the editor's version B word times (good to 2-3 frames, not checked by ear): Just stay 3-15, in the closet 16-30, for 31-34, ONE 35-40, evening 41-50, Greg! 51-61.

| Frames | Shape | Sound |
|---|---|---|
| 0-2 | take (shut) | |
| 3-16 | **take's own mouth** | Just stay |
| 17-22 | N | in the c(loset) |
| 23-26 | AH | (cl)o(set) |
| 27-30 | N | (clo)set |
| 31-32 | AH | fo(r) |
| 33-34 | OO | (fo)r, (w)one |
| 35-38 | AH | ONE |
| 39-42 | N | (o)ne, e(vening) |
| 43-44 | closed | (e)v(ening) |
| 45-50 | N | (ev)ening, G(reg) |
| 51-58 | AH, held | (Gr)e(g) |
| 59-60 | N | (Gre)g |
| 61-95 | take (shut) | |

`test-chart.mp4`: these mouths on all 96 frames with the owner's recording (002418Z from 0.4583 s, -5 dB, starting on frame 1, as in `main.yaml`). No slam or rattle.

## The take's own mouth

- **Suits the sound, can stay:** 3-16 ("Just stay": parted, wide, teeth, open). It shows upper teeth and is bigger than the sculpts.
- **Suits it loosely:** 29-30 (teeth, "-set") and 31-32 (wide, "for"). Replaced in the test so the style doesn't flip for 4 frames. 37-38 (round, "ONE") is also usable.
- **Wrong:** 17-28 shut during "in the closet"; 33-34 shut; 35-36 clenched teeth on "ONE"; 39-44 a small round mouth on "-ne eve-"; 45-60 shut during "-ening, Greg!".

## Weak spots

- **39-42:** N sits on a jaw the take has dropped (7.4, then 4.6 px), so her face is a little long for a nearly shut mouth. AH fits that jaw better if the sound allows.
- **31-32:** same jaw drop (8.6 px), but AH suits it.
- **16 to 17:** the take's toothy mouth changes to the sculpted ones. The one style change in the shot.
- **5-6:** only if you replace the take's mouth: the chin is at its lowest and the cover comes within a few pixels of the chin edge; 25 dark pixels near it stay uncovered (chin shadow or lip, not resolved).
- **45-46:** the head moves and the take's line is short and low (24 px wide); position estimated, about 1-2 px uncertain.
- **55-60, the fastest frames:** her head jumps about 100 px between poses 55-56 and 57-58, and 78 px to 59-60. Her face is sharp on all of them, so no blur was added.
