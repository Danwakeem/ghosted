---
id: D-0016
title: The first test is approved with the tightest cut; scene 1 animatic next; $100 film budget requested
date: 2026-12-04
decided_by: owner
status: decided
---

## Question
After the first test (sc01-sh010 t004 and sc01-sh020 t002, both approved by the owner):
1. Which of three cut versions between 1.1 and 1.2: the reviewer's trims, tighter, or tightest?
2. What next: a scene 1 animatic and then scene 1 shots (recommended), an animatic for the whole film, or straight to scene 1 shots?
3. When to file a budget request for the remaining video: $100 now (recommended), scene by scene, or after the scene 1 animatic?

## Decision
1. "Tightest": "this one is perfect".
2. "Scene 1 animatic, then scene 1 shots."
3. "File $100 now."

## Consequences
- Edit points, at 24 fps with frame numbers from 0 and the out point exclusive:
  - sc01-sh010 t004 runs from frame 70 to 140 (2.917 s to 5.833 s, 70 frames).
  - sc01-sh020 t002 runs from frame 14 to 97 (0.583 s to 4.042 s, 83 frames).
  - The landing comes about 0.125 s after the cut. The editor builds this into the draft timeline.
- Filed R-0036 (a $100 film budget) and a matching config request to raise `planned_usd` to 110.
- The storyboard artist boards the other 19 shots of scene 1 with `scripts/codex-still`, and makes the scene 1 animatic for the owner. Shots then go to Seedance in small batches.
- Lessons from the test, for every later shot:
  - **Cost:** real Seedance cost ran 3-5% under our estimates ($1.40 against $1.44 on 2.5; $0.61 against $0.64 on Flash).
  - **End frame:** Seedance lands very close to the last frame, so it must show exactly the instant we want. A "nearly landed" frame produced a landing.
  - **Timing:** Seedance compresses it. A "hold still for 1.5 s" instruction became a 4.4 s freeze with the action rushed at the end. Avoid hold instructions: generate the action and make holds in the edit.
  - **Color and stillness:** warm-light and furniture-stays-still instructions worked once stated explicitly.
  - **Motion:** it eases into the end pose, so expect to trim a few frames at matched cuts.
  - **Image tools:** codex-still keyframes composited onto the canonical anchor prevent set drift.
