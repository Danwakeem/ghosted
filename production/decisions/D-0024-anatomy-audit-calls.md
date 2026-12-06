---
id: D-0024
title: Anatomy audit of scene 1: hide 1.17b's doubled face in the edit; Date 1's three-finger hand and Greg's merged legs stay
date: 2026-12-05
decided_by: owner
status: decided
---

## Question
After the owner caught three arms in 1.15b's end frame, an anatomy audit covered all 39 keyframes
in use and all 16 approved takes in scene 1
(`production/scenes/sc01/shots/sh155/reviews/anatomy-audit.md`). It found:
1. 1.17b (sh175 t002, approved): Date 1's face doubles for 2 frames (37-38) during the leap.
2. Date 1's screen-right hand shows three digits in sh175's last frame and take, and in sh180's
   first frame.
3. 1.16 (sh160's first frame): Greg's sulk-form legs merge into one column.

## Decision
1. "Editor holds the clean frame."
2. "Let it ride."
3. "On character, keep."

## Consequences
- The editor covers sh175 t002 frames 37-38 with frame 36 when conforming 1.17b.
- No frame redraws or retakes for items 2 and 3.
- The anatomy check rule in AGENTS.md applies to all frames and reviews from now on.

## Addendum (same day)
The 1.13 door patch from D-0023 couldn't be made cleanly: an automatic patch left jagged blocks
between Kathy's moving legs. Asked again, the owner chose "Accept as is". sh130 t010 plays
unpatched; the experimental patch scripts stay on disk, unused.
