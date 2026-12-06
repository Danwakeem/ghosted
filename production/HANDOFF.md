# Handoff

The director overwrites this file before every session ends. A fresh session in any harness
resumes from it with skill `animation-studio-resume`, after checking it against
`scripts/studio status` (the records win when they disagree).

## Current focus

Scene 1 continuity pass (D-0025, D-0026). All 11 retakes are generated ($7.67) and in a new cut with the
owner's voices as a scratch mix: `production/exports/main/main-DRAFT-v5d/`, labeled copy
`production/edits/review/sc01-review-v5.mp4` (62.6 s). The owner has been sent it and hasn't answered yet.

## In flight

- No generation jobs. The fal upload fix (D-0027) is installed from ai-marketplace `main` (721767c).
- NOT reviewed yet: sh110 t004, sh115 t002 (from frame 34, plus the four leap stills) and sh130 t012. The
  reviewer (`ses_db2d2042fffestoajeSAOepkex`) hit the owner's ChatGPT usage limit with every verdict still
  pending; the review files are empty shells. The limit resets 2026-12-06 at 6:34 PM Central. Resume that
  session then, on the model in D-0005; another model needs the owner's OK. Don't file take requests for
  these three before that. `scripts/codex-still` stops at the same limit.
- Nothing is running. The owner's v5 notes (D-0029) are in `production/edits/main.yaml` (61.83 s, not rendered):
  1.2 is 24 frames shorter; 1.14 has the bathroom door, the swapped mouths and the lights coming on at frame 38
  with a scratch click. Earlier changes there: 1.5a's line starts later, 1.3's second phrase is 3 frames earlier.
- 1.16: two timing tests without mouths in `production/edits/conform/sc01/preview/` (`sc01-1.16-A-current.mp4`,
  `sc01-1.16-B-split.mp4`). Neither is in the timeline. B needs 3 to 5 drawings; chart in `mouths-plan.md`.
  In the take the doors don't visibly shake for the rattle (sh160 AC3); try a small shake in the edit.
- The owner's other session is building the continuity upgrade (ai-marketplace branch
  `animation-studio-continuity`). Install it only after it is merged and the owner agrees.

## Pending owner actions

- Choose 1.16's timing: A (as now) or B (the line split around the slam, recommended).
- Choose 1.17's wording (`production/decisions/OPEN.md`) and re-record it if it stays as scripted.
- Check fal's billing page for sc01-sh140 t006 (refused job, held as $0.385, unknown).
- Unanswered offer: start the review desk at login.

## Next actions, in order

1. The owner picked the mouths for 1.14 (D-0028). The editor is putting them in the working timeline and
   measuring 1.5a, 1.3 and 1.17 for theirs (`production/edits/conform/sc01/mouths-plan.md`). Then, have the 1.14 result reviewed, then file sh140
   t004 for approval (the mouths are an edit on top of it). Next: 1.5a needs two drawings (AH, N) on
   `production/inbox/mouths-sh050/base-4x.png`, after the ChatGPT reset. 1.3 gets a free sound slip first;
   1.17 waits for its wording. 1.4 may be fine as it is. 1.16 and 1.18 move too much: looser sync, fal or a calmer
   take. Both lip-sync attempts on R-0104 are used, so more fal work on 1.14 needs a new approval.
2. After the owner's notes on v5, file take requests in plain words for the takes they accept. 1.11b uses
   sh115 t002 only from frame 34; the leap before it is four stills in `production/edits/conform/sc01/leap/`.
3. The blind cut review (`sc01/shots/sh010/reviews/sequence-review-v5.md`) was of v5c, before the leap
   stills. Only 1.11 changed after it. Rerun the review on the next cut.
4. Then the other dialogue shots, the sound pass (couch squeak under 1.4, the yell in 1.11), and scene 2.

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
