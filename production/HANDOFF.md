# Handoff

The director overwrites this file before every session ends. A fresh session in any harness
resumes from it with skill `animation-studio-resume`, after checking it against
`scripts/studio status` (the records win when they disagree).

## Current focus

Setup is done (D-0001 to D-0011). The owner reviews and approves on the review desk from a phone
(D-0011). Next creative work: the first real test, shots 1.1 into 1.2 with a mid-fall cut (D-0010).

## In flight

- The review desk server runs on this Mac (127.0.0.1:4790, pid in
  `.studio-cache/review-desk/pid`), published through opentunnel. The URL is in
  `.studio-cache/review-desk/url` (git-ignored). Restart with `scripts/review-desk`; it does not
  survive a reboot yet.
- No generation jobs. Mode dry-run; only `mock` is allowed.

## Pending owner decisions

On the review desk:
- R-0002 providers.yaml: Seedance 2.5 and 2.5 Flash on OpenRouter (owner said approve in chat).
- R-0003 $10 development budget (owner said approve in chat).
- 20 candidate designs (v1 of every catalog asset): "Make canonical" or feedback.

Always check `production/feedback/` for open owner feedback first.

## Next actions, in order

1. Owner approves R-0002 and R-0003 on the desk, and reviews the candidate designs.
2. Smoke-test `scripts/codex-still` with one still and import it.
3. Storyboard artist: scenes sc01 to sc06 and the shot contracts from script.md (1.1 is
   sc01-sh010, 1.2 is sc01-sh020, ...), then the sc01 storyboard and animatic for the desk.
4. Cinematographer: the 1.1/1.2 matched mid-fall cut (1.1's last frame and 1.2's first frame),
   made with `scripts/codex-still` from the canonical apartment, Kathy (Date 1 look) and Date 1.
5. Animator: adapt the Grok prompt kit to Seedance (silent video, D-0009), then a mock rehearsal
   of sc01-sh010 end to end.
6. Seedance switch: owner sets `OPENROUTER_API_KEY` in `.env`; the director proposes
   `allowed_providers: [mock, openrouter]` and `generation.mode: live`; then spec requests for
   sc01-sh010 and sc01-sh020 (Flash by default, D-0008).

## Running unattended

- The review desk server and the opentunnel route (see In flight). Stop with
  `scripts/review-desk stop`.
