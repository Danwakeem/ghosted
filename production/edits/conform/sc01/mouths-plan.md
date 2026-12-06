# Replacement mouths: plan for 1.5a, 1.3, 1.17 and 1.16

Editor, 2026-12-06. Same method as 1.14 (D-0028, `mouths-sh140.sh`). No mouths are drawn yet.

**Agreed by the director and in `main.yaml` since (not in any export yet):** the 1.5a retiming and the 1.3 sound slip. Previews with sound: `preview/sc01-1.5-retimed.mp4`, `preview/sc01-1.3-slip.mp4`. The 1.17 wording is with the owner.

| Shot | Verdict | Drawings | Do first |
|---|---|---|---|
| 1.5a sh050 t010 | **Worth doing.** Her mouth is shut for the whole line. | **2** (AH, N) | Nothing: the timing below is final |
| 1.3 sh030 t008 | **Not yet.** The take's own mouth nearly fits, and the second phrase is now 3 frames earlier. | 0 (3 if the slip isn't good enough) | Watch the slip |
| 1.17 sh170 t004 | **Wait for the owner's wording.** The take's own mouth fits the scripted words; the recording in the mix has different ones. | 0 with the scripted words; about 3 if the owner keeps the new wording or the line can't be fitted | **The owner's answer on the wording** |
| 1.16 sh160 t004 | **Worth doing with version B** (the line split round the slam), if the owner picks it. Not with the current timing. | **3** (AH, N, OO on base b; 2 more if they can't be reused on base a) | The owner's choice, A or B |

Recommended total: **5 drawings** (2 for 1.5a, 3 for 1.16). Worst case: 13.

How to read this:
- Source frames count from 0 in the take. Shot frames count from 0 in the clip as cut in `main.yaml`. 24 fps.
- Chart ranges include both end frames. Word times are start to end.
- Word times come from the waveform and its low, mid and high bands, with macOS on-device transcription for the words. Breaks at s, p, t and pauses are good to about 1 frame; soft word joins to about 2-3. Nobody has listened: worked from measurements.
- "Closed" never needs a drawing: it is the take itself, or the base image where the take's mouth is open.
- Base images and tracking are rebuilt by `face-track.sh`. Each `base.png` is pixel-identical to its decoded frame.

## 1.5a, sc01-sh050 t010

Cut, final: source 0-77 (shot = source), 78 frames, 3.25 s, timeline frames 249-326 since 1.2 got shorter. Recording: `sc01-sh050-kathy-20261206T002225Z.m4a`. No clipping.

**Words:** "Gonna slip into something. Don't get scared of anything." As scripted.

| Word | v5d (old): frames | v5d (old): s | **Final: frames** | **Final: s** |
|---|---|---|---|---|
| Gonna | 4-8 | 0.17-0.33 | 15-19 | 0.63-0.79 |
| slip | 8-15 | 0.33-0.63 | 19-26 | 0.79-1.08 |
| into | 15-20.5 | 0.63-0.85 | 26-31.5 | 1.08-1.31 |
| something | 20.5-33 | 0.85-1.38 | 31.5-44 | 1.31-1.83 |
| (pause) | 33-44 | 1.38-1.83 | 44-50 | 1.83-2.08 |
| Don't | 44-47 | 1.83-1.96 | 50-53 | 2.08-2.21 |
| get | 47-50 | 1.96-2.08 | 53-56 | 2.21-2.33 |
| scared | 50-59 | 2.08-2.46 | 56-65 | 2.33-2.71 |
| of | 59-60 | 2.46-2.50 | 65-66 | 2.71-2.75 |
| anything | 60-70 | 2.50-2.92 | 66-76 | 2.75-3.17 |

**The rise.** She stands up on source 0-18, and "Gonna slip into" falls on it. Her head turns from three-quarter to nearly front while it moves over 110 px, so one flat mouth can't follow it. Covering it would need about two more bases and 4-6 more drawings. Options considered:
1. **Chosen: wait until she is nearly up.** First phrase 11 frames later, second phrase 6 later, shot 6 frames longer (source 0-77, 3.25 s). No extra drawings. The pause shrinks from 11 to 6 frames, and her slow blink (49-52) falls on the end of it and "Don't". Source 72-77 is clean; the second blink starts at 79, so 77 is the limit. Everything after 1.5a moves 6 frames.
2. Same length: first phrase 9 later, second 2 later. The pause is only 4-5 frames, "Gonna" starts while the head is still turning, and the line ends on the cut. Chart: the one below with its first phrase 2 frames earlier and its second phrase 4 earlier.
3. Leave the sound alone and cover from source 19 only: "Gonna slip in" is spoken with a shut mouth. Not recommended.

**Chart (FINAL, built to the timing in `main.yaml`).** AH covers 15-18, 34-36, 50-52 and 59-66 (18 frames). N covers 19-24, 27-33, 39-43, 53-58 and 67-75 (33 frames). The other 27 frames are the take. Two drawings are enough: the mouth is about 27 px wide, around 2% of the frame. A round OH/OO would barely differ from AH at that size.

| Source = shot | Shape | Sound |
|---|---|---|
| 0-14 | closed (take) | rise, silence |
| 15-18 | AH | Gonna |
| 19-24 | N | sli(p) |
| 25-26 | closed (take) | (sli)p |
| 27-33 | N | into s(omething) |
| 34-36 | AH | (s)o(mething) |
| 37-38 | closed (take) | (so)m(ething) |
| 39-43 | N | (some)thing |
| 44-49 | closed (take) | pause, blink starts |
| 50-52 | AH | Do(n't), during the blink |
| 53-58 | N | (do)n't get sc(ared) |
| 59-66 | AH, held | (sc)ared of a(nything) |
| 67-75 | N | (a)nything |
| 76-77 | closed (take) | silence |

**Base:** source 30, `mouths-sh050/base.png`: closed, sharp, the pose she keeps from 19 to the end. One base covers the final timing. Draw on `mouths-sh050/base-4x.png`, the same frame enlarged 4x (native x 131-450, y 89-268); I'll scale the result back down. Draw both mouths on the tilt of the closed line (right end higher), soft-edged and dark inside. No teeth.

**Head movement:** `mouths-sh050/drift.txt`, source 11-77. From 19 on she is still to within 0.6 px: trust it fully. On 15-18 use the shift, rotation (4.5 down to 2.3 degrees) and scale (0.98-0.99); expect up to about 1 px of error. On 11-14 the head is turning: don't place a mouth there.

**To cover:** nothing. The take's mouth is shut on every frame used. **Crossing the mouth:** nothing; hair stays clear. **Patch:** about x 268-314, y 171-196 on the base, between nose and chin, feathered 2-3 px.

**Verdict: worth doing.** Almost 3 s of speech on a shut mouth shows even on a phone, and this is the cheapest fix of the three. Lip shapes won't read at this size; opening and closing on the beat will.

## 1.3, sc01-sh030 t008

Cut: source 14-85 (shot = source - 14), 3 s. Recording: `sc01-sh030-kathy-20261206T002200Z.m4a`. No clipping.

**Words:** "By the way, my apartment's haunted." As scripted. The transcriber wrote "apartment", but the s is clear in the high band at source 69-70.

As placed in v5d; in `main.yaml` now, "my", "apartment's" and "haunted" are 3 frames (0.125 s) earlier and the pause is nearly gone:

| Word | Source | Shot | Shot s |
|---|---|---|---|
| By | 38.5-42 | 24.5-28 | 1.02-1.17 |
| the | 42-45 | 28-31 | 1.17-1.29 |
| way | 45-54 | 31-40 | 1.29-1.67 |
| (pause) | 54-57 | 40-43 | 1.67-1.79 |
| my | 57-60 | 43-46 | 1.79-1.92 |
| apartment's | 60-70.5 | 46-56.5 | 1.92-2.35 |
| haunted | 70.5-79 | 56.5-65 | 2.35-2.71 |

**How the take's own mouth compares (with the v5d sound).** Open on 37-48, shut 49-50, open 51-55, nearly shut 56-57, open 58-60, shut 61-62, open 63-80, shut from 81. The first words fit. The worst spots are 49-50 (shut during "way") and 53-54 (wide open as the voice stops). "haunted" comes about 3 frames after its mouth.

**Free fix, now in `main.yaml`:** the second phrase ("my apartment's haunted") starts 3 frames earlier; the first is untouched. Match between the voice and the guide the mouth was made from (envelope correlation, 1 = identical): 0.46 now, 0.69 with the slip. Cost: the short pause after "way" (3 frames) goes; 2 frames earlier keeps 1. The mouth would then run about 4 frames past the voice. Nobody has watched it with sound yet.

**Chart, only if the slip isn't good enough.** Timed to the v5d sound: with the slip, the second phrase has to be recharted 3 frames earlier (the first shut mouth of "my" then lands on 54). Three drawings: AH, N, OO. Closed is the base's own mouth.

| Source | Shot | Shape | Sound |
|---|---|---|---|
| 14-36 | 0-22 | take | kiss breaks, silence |
| 37-38 | 23-24 | closed (base) | B(y) |
| 39-41 | 25-27 | AH | (B)y |
| 42-44 | 28-30 | N | the |
| 45-46 | 31-32 | OO | w(ay) |
| 47-49 | 33-35 | AH | (w)ay |
| 50-53 | 36-39 | N | (wa)y |
| 54-57 | 40-43 | closed (base) | pause, m(y) |
| 58-59 | 44-45 | AH | (m)y a- |
| 60-61 | 46-47 | closed (base) | (a)p(artment's) |
| 62-64 | 48-50 | AH | (ap)ar(tment's) |
| 65-66 | 51-52 | closed (base) | (apart)m(ent's) |
| 67-70 | 53-56 | N | (apartm)ent's |
| 71-74 | 57-60 | AH | hau(nted) |
| 75-79 | 61-65 | N | (hau)nted |
| 80 | 66 | closed (base) | silence |
| 81-85 | 67-71 | take | silence |

**Base:** source 36, `mouths-sh030/base.png`: closed, sharp, the last frame before she speaks, and Date 1 clear of her face. One base covers the line; she doesn't turn.

**Head movement:** `mouths-sh030/drift.txt`, source 30-85. While she speaks it moves -2.8 to +2.5 px vertically and under 1 px sideways. Rotation (under 0.3 degrees) and scale (under 1%) don't matter. The check on shut frames is within 0.2 px on 33-36 and 82-85, and within 1 px on 30-32, where his face is still in the tracked cheek. On 37-81 it is unchecked, because the cheeks and nose stretch with the open mouth: trust it to about 1 px.

**To cover:** 37-80, all of it. **Crossing the mouth:** Date 1's face overlaps or touches it until about source 24, long before she speaks. Nothing after that. **Patch:** about x 596-724, y 370-464 on the base. The closed line is 76 px wide and the take's openings reach x 605-720 and down to about y 461. The jaw also drops on the widest shapes (37-40, 45-48, 53-54, 58-60, 68-70); below the patch that stays, as it did in 1.14.

**Verdict: not yet.** A big face, so mismatches show, but the take's own mouth is good clay and only about 3 frames out on the second half. Judge the slip first. If the owner still sees a mismatch, the three drawings would work: this is the closest to 1.14.

## 1.17, sc01-sh170 t004

Cut: source 6-89 (shot = source - 6), 3.5 s. Recording in the mix: `sc01-sh170-date1-20261206T002404Z.m4a`.

### The recording has different words: the wording is with the owner

The change may be deliberate. No sound or mouth work on this shot until the owner answers.

- **Script and the take's mouth:** "I had no idea you were serious."
- **In the mix (newest recording):** "I didn't know you were actually serious." Found by transcription, and confirmed in the spectrogram: there is an extra hiss, the "ch" of "actually", that the guide and the older recording don't have.
- **Older recording (`...T002336Z.m4a`):** the scripted words.

I placed the newest recording in v5 by its loudness and labelled it with the scripted line, which was wrong. The note in `main.yaml` is corrected.

**Clipping, both recordings:** too little to be the reason for a redo.

| Recording | Samples at 0.98 or more | At full scale (0.999 or more) | Where |
|---|---|---|---|
| Newest | 13 of about 126,000 | 4 | 0.626-0.638 s, the start of "I didn't" (source 17, shot 11) |
| Older | 7 | 4 | 0.785-0.791 s, in "had" |

The peaks are rounded, with at most 3-4 nearly equal samples in a row, not long flat tops. At 48 kHz that is under 0.3 ms in total, so I don't expect it to be audible. Still, ask for a little more distance from the phone.

**If the owner keeps the script's words and redoes it:** exactly "I had no idea you were serious.", small and quick, about **1.5-1.6 s** from "I" to the last s. That is the pace of the take's mouth. The older recording takes 1.85 s.

**If the owner keeps the script's words without a redo:** the older recording at 1.15x speed (pitch kept), with "I" at source 13, ends at 51.7; the mouth shuts at 51. Match with the guide: 0.75, against 0.52 for what is in the mix now. The speed-up may sound hurried; not built or heard yet.

### Word times

In the mix now, for reference only. Word joins are the transcriber's, good to about 3 frames; "s" and the end are measured.

| Word | Source | Shot | Shot s |
|---|---|---|---|
| I | 14.5-18 | 8.5-12 | 0.35-0.50 |
| didn't | 18-25 | 12-19 | 0.50-0.79 |
| know | 25-28 | 19-22 | 0.79-0.92 |
| you were | 28-33.5 | 22-27.5 | 0.92-1.15 |
| actually | 33.5-40.5 | 27.5-34.5 | 1.15-1.44 |
| serious | 40.5-56.5 | 34.5-50.5 | 1.44-2.10 |

The scripted line, from the older recording at 1.15x with "I" at source 13, beside the take's own mouth:

| Word | Source | Shot | Shot s | The take's own mouth |
|---|---|---|---|---|
| I | 13-16 | 7-10 | 0.29-0.42 | open 13-16 |
| had | 16-19 | 10-13 | 0.42-0.54 | teeth 17-18 |
| no | 19-23.5 | 13-17.5 | 0.54-0.73 | round 19-22 |
| idea | 23.5-30.5 | 17.5-24.5 | 0.73-1.02 | open 23-24, teeth 25-30 |
| you were | 30.5-35.5 | 24.5-29.5 | 1.02-1.23 | round 31-34 |
| serious | 35.5-51.7 | 29.5-45.7 | 1.23-1.90 | teeth 35-38, round 39-42, open 43-44, teeth 45-50 |

**Chart:** the last column is the chart. If the redo lands near that pace, the take already has the right shapes and nothing is drawn. If it can't be fitted, three drawings (AH, N with teeth, OO) plus the base's closed mouth are enough, and I'll write a new chart from the new recording. There is no chart for the new wording yet. **If the owner keeps it,** the take's mouth doesn't match those words: expect to need the three drawings, and a chart timed to that recording.

**Base:** source 10, `mouths-sh170/base.png`: closed, sharp, the last frame before he speaks. One base covers the line; he doesn't turn.

**Head movement:** `mouths-sh170/drift.txt`, source 6-89. While he speaks it moves -4.4 to +2.8 px vertically and -1.2 to +2.5 px sideways, with rotation under 0.8 degrees and scale within 0.3%: shift only is nearly enough. Within 0.2 px on shut frames (6-10, 51-89). On 11-50 it is unchecked, and his nose and cheek stretch on the wide shapes: about 1 px, perhaps 2 on 13-16 and 23-24.

**To cover, if drawn:** 11-50. **Crossing the mouth:** nothing. Kathy's hand comes in after the line and goes to his shoulder and collar, below the mouth. **Patch:** about x 650-760, y 428-520 on the base. This is the hardest of the three: the mouth ends about 20 px from the edge of his face, and the take's jaw and cheek outline move with the open shapes, so the patch would have to stop short of the outline and the jaw would still wobble behind it.

**Verdict: wait.** With the scripted words, use the take's own mouth and draw nothing. With the new wording, three drawings on the hardest of the three faces.

## 1.16, sc01-sh160 t004, version B (NOT in `main.yaml`: the owner chooses)

Previews with the take's own mouth: `preview/sc01-1.16-A-current.mp4`, `preview/sc01-1.16-B-split.mp4`. Built by `sh160-split.sh`. Recording: `sc01-sh160-kathy-20261206T002418Z.m4a` (stays, D-0029).

**Cut of B:** 102 frames, 4.25 s (A is 96, 4 s). Source 0-28, 25-28 again, 33-34, 45-111. Shot frames 0-28 = source; 29-32 = source 25-28; 33-34 = source; from 35, source = shot + 10. The frames left out (29-32, 35-44) are the ones where she stands still but the take's mouth talks, so nothing has to be covered.

**The split:** between "closet" and "for", at 1.688 s in the recording. There is no pause there, only the closure of the t, about 15-25 dB below the vowels around it, so it needs the short fades. First half 27 frames, second half 31.

**Words.** In the recording it sounds like "the closet": there is no s before "closet" in the high band, and the transcriber agrees. Joins are good to about 2 frames.

| Shot frames | Words | Picture |
|---|---|---|
| 5-17 | Just stay | the shove, **on the take's own mouth** |
| 18-32 | in the closet | standing in front of Greg |
| 49 | SLAM (source 59) | doors shut |
| 57-60 | for | hand on hip, still |
| 61-66 | ONE | |
| 67-76 | evening | |
| 77-87 | Greg! | |
| 91-100 | rattle (scratch sound) | hold |

**The open mouth during the shove (source 5-16): use it.** Wide open on 5-6, teeth on 7-12, open on 13-16 is what "Ju-ss-t ay" needs, and the words fall on those frames. Starting later would lose the only shove (D-0026) and cut badly from 1.15c. Covering it with a closed mouth was tried: the jaw is dropped and tilted, and a corner of the open mouth stays visible.

**Chart.** AH, N and OO; every other frame is the take.

| Shot | Source | Base | Shape | Sound |
|---|---|---|---|---|
| 0-16 | 0-16 | - | take | shove, "Just stay" |
| 17-24 | 17-24 | a | N | (st)ay in the c(loset) |
| 25-28 | 25-28 | a | AH | (cl)o(set) |
| 29-32 | 25-28 | a | N | (clo)set |
| 33-56 | 33-34, 45-66 | - | take (closed; slightly parted on 35-36) | turn, SLAM, beat |
| 57-59 | 67-69 | b | AH | for |
| 60-61 | 70-71 | b | OO | (w)one |
| 62-64 | 72-74 | b | AH | ONE |
| 65-69 | 75-79 | b | N | (o)ne e(vening) |
| 70-71 | 80-81 | - | closed (take) | (e)v(ening) |
| 72-77 | 82-87 | b | N | (ev)ening G(reg) |
| 78-84 | 88-94 | b | AH, held | (Gr)e(g) |
| 85-87 | 95-97 | b | N | (Gre)g |
| 88-101 | 98-111 | - | closed (take) | rattle |

**Bases** in `mouths-sh160/`: `base-a.png` (source 24, in front of Greg) and `base-b.png` (source 84, after the slam), each with a `-4x.png` to draw on. The mouth is about 33 px wide, a little bigger than in 1.5a. **Draw on base b first.** The head angle is nearly the same in both windows (about 5 degrees of tilt and 2% in size), so AH and N should also work on base a. Only if they don't, draw those two again on base a.

**Head movement:** `drift-a.txt` and `drift-b.txt`. In both windows she is as good as still: within 1 px on source 17-28 and within 0.1 px on 67-97. Trust both fully there. In `drift-a.txt`, ignore everything after 28: those frames are not used for mouths.

**To cover:** nothing. **Crossing the mouth:** nothing. **Patch:** about x 544-596, y 210-242 on base a; x 504-556, y 212-244 on base b; feathered 2-3 px.

**Not solved by this:** the doors don't visibly shake in the take (review t004-r1), so the rattle is only a sound. A small shake of the doors can be tried in the edit, but her hand is on one of them.

**If the owner doesn't want B:** with the current timing the words run through the turn and the slam, so swapped mouths would need several more angles. The next cheapest option is fal's lip-sync on this shot alone, though on 1.14 it gave a weak mouth; after that, a calmer retake.

## Other recordings to check by ear

Transcribed while checking 1.17. The transcriber can be wrong on short words, so someone should listen before any mouths are timed to them.

| Shot | Script | Transcribed |
|---|---|---|
| 1.18 | I told you. Come on, let's just ignore it. | I told you, **just** come on, let's ignore it. |
| 1.16 (both recordings) | Just stay in **this** closet for one evening, Greg! | Just stay in **the** closet for one evening, Greg. |
| 1.4 | **Ha.** Sure it is. | **Oh,** sure it is. |
