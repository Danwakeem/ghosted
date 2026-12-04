# Handoff

The director overwrites this file before every session ends. A fresh session in any harness
resumes from it with skill `animation-studio-resume`, after checking it against
`scripts/studio status` (the records win when they disagree).

## Current focus

Production set up on 2026-12-04 on branch `setup/animation-studio` (decisions D-0001 to D-0005).
The owner's story, shot list and art direction are in `production/script.md` and
`production/STYLE_GUIDE.md`; all 38 reference stills are candidate v1 versions of 20 catalog
assets. Waiting on the owner's approvals before any work that spends or changes the setup.

## In flight

- none (no jobs; generation mode is dry-run, only the mock provider is allowed)

## Pending owner decisions

Approvals (run in a terminal at the repo root; until R-0001 is approved, `--yes` does not work):

- **R-0001** production.yaml: logline, 1280x720, planned_usd 10, reviewer command, allow_flag true. `scripts/studio approve R-0001`
- **R-0002** providers.yaml: Seedance 2.5 and 2.5 Flash on OpenRouter. `scripts/studio approve R-0002`
- **R-0003** $10 development budget. `scripts/studio approve R-0003`

Open questions: production/decisions/OPEN.md (what "done" means, the (guess) details, the Seedance
tier, the audio approach, adapting the Grok prompt kit to Seedance).

## Next actions, in order

1. Owner approves R-0001 to R-0003 (or denies them with a note).
2. Owner reviews the 20 candidate assets; the director files `scripts/studio request asset <id> 1`
   for each one the owner wants canonical (Kathy everyday, Greg and the apartment first).
3. Smoke-test `scripts/codex-still` once (one cheap still, for example a Greg sulk variant) and
   import it; confirm the output path and the prompt record.
4. Storyboard artist: create scenes sc01 to sc06 and the shot contracts from script.md, then
   storyboard and the animatic for sc01 (`scripts/studio animatic sc01`). Owner reviews the animatic.
5. Mock rehearsal: one sc01 shot end to end (spec, request, approve, dry-run generate, review,
   timeline) on a throwaway branch.
6. Then the Seedance switch: owner sets `OPENROUTER_API_KEY` in `.env`; the director proposes
   `allowed_providers: [mock, openrouter]` and `generation.mode: live`; the first real spec is
   shot 1.11 (sc01-sh110), the owner's test shot.

## Running unattended

- none
