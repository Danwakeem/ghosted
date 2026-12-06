# Brief: upload local inputs to fal storage instead of embedding them

For the session working in `~/projects/ai-marketplace` (plugin `plugins/animation-studio`). Small and
urgent: it blocks every lip-sync job in the Ghosted production. Deliver it as its own commit, so it can be
installed without waiting for the continuity work.

## Problem
The fal adapter sends every local input as a `data:` URI (`falInputs` and `dataUri` in
`skills/animation-studio-setup/templates/managed/scripts/studio-lib/providers.mjs`). Some fal models
refuse that. First live job, 2026-12-06, endpoint `fal-ai/sync-lipsync/v3`, HTTP 422 from the result URL:

> video_url must be a publicly accessible HTTP(S) URL. Inline data: URIs and other URL schemes are not supported.

The refused job used one of the owner's approved attempts and left a charge of unknown size in the ledger.

## What to build
1. **Upload inputs to fal storage and send the returned URLs.** fal documents a two-step upload:
   `POST https://rest.fal.ai/storage/upload/initiate?storage_type=fal-cdn-v3` with the file name and
   content type, then `PUT` the bytes to the returned upload URL and use the returned file URL. Verify
   hosts, fields and limits against fal's current docs and its JavaScript client (`libs/client/src/storage.ts`).
   Make it the default for fal, or a per-model or per-provider setting if small images are better embedded.
2. **Expiry.** Owner decision for this production: uploaded files delete themselves after **1 hour**. Make
   it a provider setting with a short default. The docs name the header
   `X-Fal-Object-Lifecycle-Preference`; the JavaScript client sends `X-Fal-Object-Lifecycle` on uploads.
   Find out which one the upload endpoint honors, and don't assume. If an expiry can't be set, refuse
   the upload rather than store a file forever. Check that a queued job can't outlive its inputs, or
   fail clearly when it does.
3. **Upload before the take is marked `submitting` and before an attempt or reservation is used.** A
   failed upload must leave no unknown outcome, no charge and no used attempt.
4. **Treat uploaded URLs as sensitive.** Anyone with the link can read the file, so keep the URLs out of
   committed records and logs. The record keeps the local path and sha256, as now.
5. **Don't send `prompt` to models that don't take one.** `mapParams` always maps it.
6. **Record provider validation errors in full**, with embedded data removed. The useful part was cut off.
   Consider whether a 422 on inputs should count as an attempt; the ledger must stay conservative.

## Constraints
- Node built-ins only, and the same redirect, size-limit and redaction care as the existing HTTP code.
- Send the fal key only to fal's own hosts, never to the upload URL if that is a signed third-party host.
- The repository's `AGENTS.md` applies: nothing project-specific ships, run `scripts/check`, add tests
  with a fake server in the style of `tests/adapters.test.ts`. No paid calls in tests.
- Don't change `~/projects/ghosted`. Its director updates the installed tooling afterwards with
  `studio-scaffold.mjs --status` and `--update`.

## Done when
Tests cover a successful upload and submit, a failed upload (no attempt, no charge), the expiry header, and
a model without a prompt field. Tell the owner how to install the update in an existing production.
