---
id: D-0020
title: Kathy's talking shots are generated silent with a still deadpan face and lip-synced to the owner's voice; 1.11 and 1.19 accepted as they are
date: 2026-12-05
decided_by: owner
status: decided
---

## Question
1. Whenever Seedance made Kathy speak (1.5a, 1.14, 1.16, 1.18), her deadpan broke into grimaces,
   bared teeth or closed eyes; silent, she stays on model. Options: silent takes plus a lip-sync
   pass to the owner's voice (recommended), retry with speech on Seedance 2.5, or lip-sync the
   existing takes first.
2. 1.11: Greg's outline appears about 0.3 s before his eyes. Approve as is (recommended) or retake.
3. 1.19: the dawn brightens in place rather than sweeping. Approve as is (recommended) or retake.

## Decision
1. "Silent takes + lip-sync to your voice."
2. "Approve as is."
3. "Approve as is."

## Consequences
- This amends D-0017 for Kathy. Her talking shots are generated WITHOUT audio. The prompt keeps her
  face still and deadpan (eyes open under heavy lids, relaxed mouth corners) with only small, closed
  mouth movement. The fal sync-3 lip-sync pass then shapes her mouth to the owner's recording.
- Other characters may keep the guide-track approach while it works (Date 1's lines did).
- The retakes use the attempts left on the existing approvals: sh050, sh140, sh160 and sh180.
- Lip-sync needs FAL_KEY in `.env`, R-0038 and R-0039 approved, and the owner's recordings on the
  review desk's "Record dialogue lines" page. Each lip-sync pass is a spec change on its shot
  (inputs `source_video` and `audio`) with its own approval.
- 1.11 (sh110 t002) and 1.19 (sh190 t002) go to the owner as take requests as they are.
