#!/usr/bin/env bash
# SCRATCH effects made with FFmpeg only (filtered noise and tones; no samples, no license needed). Editor, 2026-12-06.
# Placeholders to judge timing, to be replaced in the real mix. Outputs in production/audio/effects/ (git-ignored):
#   scratch-light-switch.wav  two short ticks, 45 ms apart (0.12 s)
#   scratch-door-slam.wav     low thump with a wooden slap (0.5 s)
#   scratch-door-rattle.wav   five small knocks (0.5 s)
set -euo pipefail
cd "$(git rev-parse --show-toplevel)"
O=production/audio/effects
mk() { # mk <name> <seconds> <mono filter graph ending in [o]>
  [ -e "$O/$1.wav" ] || ffmpeg -nostdin -v error -filter_complex "$3" -map '[o]' -t "$2" -ar 48000 -ac 1 -c:a pcm_s16le -map_metadata -1 -fflags +bitexact "$O/$1.wav"
  echo "$O/$1.wav $(shasum -a 256 "$O/$1.wav" | awk '{print $1}')"
}
NOISE="anoisesrc=r=48000:c=white:seed"
mk scratch-light-switch 0.12 "$NOISE=7:d=0.12,highpass=f=1500,lowpass=f=6500,asetnsamples=n=24,volume='exp(-t*520)+0.55*gte(t,0.045)*exp(-(t-0.045)*420)':eval=frame[a];sine=f=420:r=48000:d=0.12,asetnsamples=n=24,volume='0.5*exp(-t*260)':eval=frame[b];[a][b]amix=inputs=2:normalize=0,volume=1.6,alimiter=limit=0.7:level=0[o]"
mk scratch-door-slam 0.5 "$NOISE=11:d=0.5,lowpass=f=1400,asetnsamples=n=24,volume='1.6*exp(-t*38)':eval=frame[a];sine=f=78:r=48000:d=0.5,asetnsamples=n=24,volume='4.5*exp(-t*14)':eval=frame[b];[a][b]amix=inputs=2:normalize=0,volume=1.4,alimiter=limit=0.8:level=0[o]"
mk scratch-door-rattle 0.5 "$NOISE=23:d=0.5,bandpass=f=900:w=900,asetnsamples=n=24,volume='exp(-mod(t,0.085)*75)*lt(t,0.425)*(1-t)':eval=frame[a];sine=f=210:r=48000:d=0.5,asetnsamples=n=24,volume='1.8*exp(-mod(t,0.085)*60)*lt(t,0.425)*(1-t)':eval=frame[b];[a][b]amix=inputs=2:normalize=0,volume=1.8,alimiter=limit=0.6:level=0[o]"
