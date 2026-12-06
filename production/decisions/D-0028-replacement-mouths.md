---
id: D-0028
title: 1.14 uses swapped clay mouths timed to the owner's voice, not the fal lip-sync
date: 2026-12-06
decided_by: owner
status: decided
---

## Question
Which version of 1.14 ("Oh my god. Not now."): A, fal's lip-sync (sh140 t008), or B, six drawn mouth shapes
swapped onto the silent take t004 and timed to the owner's recording (recommended)?

## Decision
"1.14 I would also pick B"

## Consequences
- This amends D-0020 for 1.14: the base is sh140 t004, with the mouths composited in the edit
  (`production/edits/conform/sc01/mouths-sh140.sh`). t008 is not used.
- The final mix uses `sh140/references/audio-v2.wav` at the timing the mouths were built to.
- t004 still needs a review of the finished result and the owner's take approval.
- Director's plan for the other lines, shown to the owner with the question (their answer covered 1.14 only):
  the same method for 1.5a, then 1.3 and 1.17, each with its own mouths, each shown to the owner; 1.4 probably
  left as it is; options for 1.16 and 1.18 come to the owner first. The mouths cost no budget, but they count
  toward the owner's ChatGPT usage limit.
