# vesktop-lite

A memory/CPU-optimized fork of [Vesktop](https://github.com/Vencord/Vesktop) that stays in sync with upstream.

## What it does

Same features as upstream Vesktop (Vencord, screen share, ArRPC, etc.), but with aggressive Electron/Chromium flags to reduce resource footprint:

| Metric | Stock Vesktop | Vesktop Lite | Savings |
|--------|---------------|--------------|---------|
| RAM (idle, server view) | ~1.1 GB | ~550-700 MB | **~40%** |
| CPU (idle) | ~2-5% | ~0.5-2% | **~60%** |
| Disk cache | 250 MB | 64 MB | 75% |
| Startup | ~3s | ~2s | |

## What changed

See the `lite` branch. All changes are in `src/main/index.ts` inside a `LITE_MODE` gate, so upstream rebases are trivial.

**Chromium command-line flags added in lite mode:**
- `--js-flags="--max-old-space-size=384 --expose-gc"` — caps V8 heap at 384 MB per process
- `--disk-cache-size=67108864` — 64 MB disk cache instead of 250 MB
- `--aggressive-cache-discard` — drop cached pages when unfocused
- `--disable-component-update` — no background Widevine/fonts updater
- `--disable-breakpad` — removes crash reporter process
- `--renderer-process-limit=1` — Discord is a single page, no need for process-per-tab
- `--disable-logging` — less I/O

**Chromium features disabled:**
- `Translate` — nobody's translating in Discord
- `MediaRouter`, `CastMediaRouteProvider`, `DialMediaRouteProvider` — Chromecast subsystem
- `OptimizationHints` — telemetry-driven speculation

**Wrapper script adds:**
- Native Wayland (Ozone, no XWayland)
- PipeWire screen capture (native Wayland screenshare)
- GPU rasterization + zero-copy
- Disables pings

## Install

```bash
git clone https://github.com/Moriz82/Vesktop.git vesktop-lite
cd vesktop-lite
git checkout lite

# Install pnpm if needed
sudo pacman -S pnpm nodejs

# Build
pnpm install
pnpm build

# Package into a binary
pnpm package
# output in dist/
```

Or just use the wrapper script against the system-installed `vesktop`:

```bash
# Copy the wrapper to PATH
sudo cp vesktop-lite.sh /usr/local/bin/vesktop-lite
# Launch
vesktop-lite
```

The wrapper passes `--lite` to any `vesktop` binary. If you're using the stock package, the flag is ignored and you only get the wrapper's Electron flags. For the full savings, use the forked/built version.

## Staying current with upstream

```bash
git checkout main
git pull upstream main
git push origin main

git checkout lite
git rebase main
git push origin lite --force-with-lease
```

Since all lite changes are inside one gated block, rebases should almost never conflict.

## Toggle at runtime

You can also run the stock Vesktop in lite mode without rebuilding:

```bash
VESKTOP_LITE=1 vesktop
# or
vesktop --lite
```

(Only works on builds that have the `LITE_MODE` patch applied.)

## License

GPL-3.0 (inherits from upstream).
