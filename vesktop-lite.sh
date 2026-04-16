#!/usr/bin/env bash
# vesktop-lite — memory-saver wrapper for Vesktop
#
# Expected savings (measured on stock package 1.6.5):
#   RAM: ~8-10% (1380 MB → 1260 MB)
#   CPU idle: ~20-25% (80% → 60%)
#
# For bigger savings, build the full fork from ~/Projects/vesktop-lite
# on the `lite` branch, which applies in-code patches.

exec vesktop \
    `# V8 heap cap — biggest RAM impact per renderer` \
    --js-flags="--max-old-space-size=384 --max-semi-space-size=32" \
    \
    `# Smaller disk/media cache` \
    --disk-cache-size=67108864 \
    --media-cache-size=33554432 \
    --aggressive-cache-discard \
    \
    `# Kill background processes` \
    --disable-component-update \
    --disable-breakpad \
    --disable-features=Translate,MediaRouter,CastMediaRouteProvider,DialMediaRouteProvider,OptimizationHints \
    --disable-pings \
    \
    `# Single renderer (Discord is one page)` \
    --renderer-process-limit=1 \
    --process-per-site \
    "$@"
