---
id: D-0017
title: The owner records the dialogue; Seedance speaks each line as a mouth and timing guide; a lip-sync pass fixes what's still off
date: 2026-12-04
decided_by: owner
status: decided
---

## Question
1. Where do the voices come from: AI voices via fal / ElevenLabs (recommended), the owner (or
   friends) recording them, or Seedance speaking them?
2. How do mouths match the words: prompt mouth movement with loose sync (recommended), a lip-sync
   model pass, or decide after a test?
3. Next batch: shots 1.3 to 1.10?

## Decision
1. "For now I will record them but maybe I will come back to the fal / eleven labs idea later. For
   now we should just animate the mouth as close to the words we are saying as possible. If that
   means we should have Seedance say them and we mute and drop the final voice over it, that is fine."
2. "Lip-sync model pass."
3. "Go with 1.3–1.10."

## Consequences
- This amends D-0009 for dialogue shots only. They are generated WITH audio
  (`--param generate_audio=true` overrides the registry's fixed false), and the prompt quotes the
  exact line, so the mouths form those words. The generated audio is only a guide track for
  timing; it never reaches the final mix. Non-dialogue shots stay silent.
- The owner records every line (phone recordings are fine). The editor mutes Seedance's voice and
  lays in the owner's, aligned to the guide track.
- Lip-sync pass: when the owner's take doesn't match the mouths closely enough, a lip-sync model
  (for example fal sync-lipsync) reshapes the mouths to the owner's audio. That needs a fal account
  (FAL_KEY in .env) and a providers.yaml entry; the director proposes it once the first dialogue
  shots show whether it's needed.
- AI voices (fal / ElevenLabs) may come back later.
- The next batch is sc01-sh030 to sc01-sh100, including sh055.
