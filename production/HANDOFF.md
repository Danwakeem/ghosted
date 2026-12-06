# Handoff

The director overwrites this file before every session ends. A fresh session in any harness
resumes from it with skill `animation-studio-resume`, after checking it against
`scripts/studio status` (the records win when they disagree).

## Current focus

Scene 1 continuity pass (D-0025, D-0026) after the owner's notes on the v4 cut. 1.10, 1.12 and 1.17b are
cut; 1.11 is split into sh110 and sh115 (joined on one touch frame); 1.15c (sh157) is new. Scene 1 is 21
shots, about 64 s. All new keyframes are final and passed a cut-by-cut review
(`sc01/shots/sh010/reviews/keyframe-cut-review-v1.md`; how each finding was settled is in D-0026).

## In flight

- No generation jobs. The review desk runs supervised on this Mac (`scripts/review-desk`; URL in
  `.studio-cache/review-desk/url`). It doesn't survive a reboot; the owner hasn't answered the offer to
  start it at login.
- The owner may have a separate session in `~/projects/ai-marketplace` (branch
  `animation-studio-continuity`) working from `production/proposals/continuity-upgrade-brief.md` and
  `production/proposals/fal-upload-brief.md`.

## Pending owner actions

- R-0105 to R-0115: 11 retake specs (about $8 for one take of each, $16 for both attempts).
- Have the fal upload fix built and merged, then install it here (studio-scaffold `--status`, `--update`).
- Check fal's billing page for sc01-sh140 t006 (refused job, held as $0.385, unknown).

## Next actions, in order

1. After approval, generate ONE take of each with one animator submitting jobs one at a time; commands
   are in the strategy notes. Run sh110 before sh115 and check how it lands on the touch frame.
2. Take reviews (with anatomy counts), then take requests. Then a new cut, and a blind cut-by-cut review
   of it BEFORE the owner sees it. Then the labeled review copy for the owner.
3. The edit: drop sh100, sh120 and sh175 from `production/edits/main.yaml`; 1.17 needs about 3.5 s; look at
   trimming the repeated flicker in 1.6 and 1.7; a couch squeak under 1.4.
4. Lip-sync (D-0017, D-0020, D-0027): sh140 has one attempt left on R-0104 and its inputs are ready
   (recording `T002253Z`, because the newest take has a tone under it). If it works: sh050, sh160 and
   sh180, then sh030, sh040 and sh170 on their new takes. Check each recording for noise and clipping
   first; the newest 1.16 and 1.17 takes peak at 0 dB.
5. The sound pass, then plan scene 2 with cut reviews at the board, keyframe and draft-cut stages.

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

## Known tooling gaps

- `take.yaml` doesn't record `--param` values (for example generate_audio).
- File clips in timelines (conformed retimes, splices, holds) bypass the render's approval check,
  and `render.json` marks them `approved: true` anyway. Review the timeline by hand before locking.
- The timeline schema has no speed change or frame-hold, so those are conformed with scripts in
  `production/edits/conform/sc01/`.
- The cinematographer can't write `shots/*/prompts/`; the director moves prompts there.

## Budget

Approved $110; see `scripts/studio cost` (about $74.66 remaining before the D-0025 retakes).

## Running unattended

- The review desk server and the opentunnel route (`scripts/review-desk stop` to stop).
