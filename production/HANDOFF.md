# Handoff

The director overwrites this file before every session ends. A fresh session in any harness
resumes from it with skill `animation-studio-resume`, after checking it against
`scripts/studio status` (the records win when they disagree).

## Current focus

**Scene 1 sound.** The owner is happy with the picture in cut v7 (D-0032): `production/exports/main/main-DRAFT-v7/`
(58.46 s, 1,403 frames), labeled copy `production/edits/review/sc01-review-v7.mp4`, timeline `production/edits/main.yaml`.
The mix so far is a scratch: the owner's lines plus three placeholder effects (switch, slam, rattle).

## In flight

- No generation jobs and no agents running.
- The owner's other session is building the continuity upgrade (ai-marketplace branch
  `animation-studio-continuity`). Install it only after it is merged and the owner agrees.

## Pending owner actions

- Answer the three sound questions in `production/decisions/OPEN.md` (not asked yet).
- The owner checked: fal did not charge for the refused job sc01-sh140 t006. The books still hold it at $0.385 until
  the owner corrects the charge to $0 in a terminal (an owner-only command).
- Unanswered offer: start the review desk at login.
- Pushed to GitHub on 2026-12-06 at the owner's request. The repository is PUBLIC: no recordings, review site link
  or credentials in commits. Ask before pushing again. Videos and recordings exist only on this Mac.

## Next actions, in order

1. Ask the owner the sound questions in one batch, recommendation first.
2. Have the editor write a cue sheet for v7: every effect with its exact frame, from the script's sound column and the
   notes in `main.yaml` (they include a couch squeak under 1.4, covering Kathy sitting up off screen). Also room
   tone, level matching of the lines, and the cold hum that means Greg is near. Then a first mix for the owner.
3. Alongside it, finish the picture paperwork. Review the edited shots (1.5a, 1.9, 1.13, 1.14, 1.15a, 1.15b, 1.16),
   continuity-supervisor on the D-0005 model. Then file take requests in plain words: sh030 t008, sh040 t004, sh055
   t006, sh080 t008, sh110 t004, sh115 t002, sh130 t012, sh140 t004, sh150 t004, sh155 t014, sh157 t002, sh160 t004
   and sh170 t004.
   - sh115's review says revise for the raw take, because the stills replace its leap.
   - sh155's says escalate over Greg's far arm. The director looked: it only passes behind his head.
   - sh140's current spec is the fal lip-sync pass, which isn't used (D-0028). Check that t004 can be approved under
     it, or bump the spec.
   - sh050 t010 and sh090 t004 are already approved and now have edits on top.
4. The blind review of v6 is `sc01/shots/sh010/reviews/sequence-review-v6.md`. Its blocking findings are the owner's
   choices (D-0029). v7 changed only 1.9, 1.13, 1.15a and 1.15b after it.
5. Plan scene 2 with cut reviews at the board, keyframe and draft-cut stages.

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

- The owner's Claude and ChatGPT plans both hit usage limits on 2026-12-06. The reviewer and codex-still use ChatGPT,
  the other agents use Claude. Ask agents to save work as they go, and resume the same session after a reset.
- To continue a specialist with its context: editor `ses_dbc190bd6ffeinvWDuflH8Kuy7`, art director
  `ses_dbcd7565cffeHSsXMOllXBEN4Q`. If a session can't be resumed, the records are enough for a fresh one.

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
