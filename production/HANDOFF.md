# Handoff

The director overwrites this file before every session ends. A fresh session in any harness
resumes from it with skill `animation-studio-resume`, after checking it against
`scripts/studio status` (the records win when they disagree).

## Current focus

Scene 1 picture. Cut v7 has all the owner's notes (D-0028 to D-0031) and went to the owner on 2026-12-06:
`production/edits/review/sc01-review-v7.mp4`, from `production/exports/main/main-DRAFT-v7/` (58.46 s). The editor and
the director checked the four shots changed since v6 (1.9, 1.13, 1.15a, 1.15b); no independent review of them yet.

## In flight

- No generation jobs and no agents running.
- The owner's other session is building the continuity upgrade (ai-marketplace branch
  `animation-studio-continuity`). Install it only after it is merged and the owner agrees.

## Pending owner actions

- Watch v7 and say whether scene 1's picture is done, or give notes (is the 1.15a march too fast?).
- Check fal's billing page for sc01-sh140 t006 (refused job, held as $0.385, unknown).
- Unanswered offer: start the review desk at login.

## Next actions, in order

1. When the owner is happy with v7, have the edited shots reviewed (1.5a, 1.9, 1.13-1.16), then file take requests in plain words: sh030 t008, sh040 t004, sh055 t006,
   sh080 t008, sh110 t004, sh115 t002, sh130 t012, sh140 t004, sh150 t004, sh155 t014, sh157 t002, sh160 t004 and
   sh170 t004. Check first that each has a finished review; the sh140 and sh160 reviews must cover the version with
   the new mouths. sh115's review says revise for the raw take (its leap is replaced by stills) and sh155's says
   escalate (Greg's far arm; the director looked and it only passes behind his head). sh050 t010 and sh090 t004 are
   already approved and now have edits on top.
2. The blind review of v6 (`sc01/shots/sh010/reviews/sequence-review-v6.md`) found no stray limbs or visible patches
   and no mouth worse than acceptable. Its two blocking findings are the owner's choices: the lights in 1.14
   (D-0029) and the jump in 1.11 (D-0029). The closet insert was settled in D-0026. Left as minor: she is already
   walking at the start of 1.15a. Pacing ideas not taken: shorter 1.6, 1.9 and 1.19.
3. The sound pass: real effects (scream in 1.11, slam, rattle, switch, couch squeak under 1.4, door, steps), room tone
   and any music. Ask the owner how to source them before anything paid. 1.17's wording and mouth stay (D-0030).
4. Plan scene 2 with cut reviews at the board, keyframe and draft-cut stages.

## Lessons and rules (keep)

- Seedance copies the end frame: the last keyframe must show exactly the end instant, with
  correct anatomy (AGENTS.md anatomy check).
- Kathy speaking in Seedance breaks her deadpan: generate her silent and lip-sync (D-0020). Slow
  blinks are fine (D-0022).
- Shot caps (`budget_usd`) count ALL spend across spec versions (D-0022).
- Prefer free edit fixes before retakes (D-0023), but check that the fix is actually feasible
  first (the 1.13 door patch wasn't).
- One animator submits jobs at a time (parallel submits collided on the lock); reviewers can run
  in parallel. codex-still allows 3 runs at once (each run takes only its own image).
- Plain language in request reasons on the desk: the owner denied a request they couldn't parse.
  A denial makes the take permanently rejected.

- Seedance floats fast physical moves (the 1.11 leap). Build them from a few posed stills, 2 frames each.
- Swapped mouths work for free, even in moving shots: reuse the 1.14 shapes, resized and tilted per pose
  (`production/edits/conform/sc01/mouths-plan.md`). Try them before any paid lip-sync.
- fal lip-sync kept Kathy deadpan in 1.14 but mumbled, and softened the clay across her whole body.

## Known tooling gaps

- `take.yaml` doesn't record `--param` values (for example generate_audio).
- File clips in timelines (conformed retimes, splices, holds) bypass the render's approval check,
  and `render.json` marks them `approved: true` anyway. Review the timeline by hand before locking.
- The timeline schema has no speed change or frame-hold, so those are conformed with scripts in
  `production/edits/conform/sc01/`.
- The cinematographer can't write `shots/*/prompts/`; the director moves prompts there.

## Budget

Approved $110; see `scripts/studio cost` ($66.61 remaining on 2026-12-06).

## Running unattended

- The review desk server and the opentunnel route (`scripts/review-desk stop` to stop).
