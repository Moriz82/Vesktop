# vesktop-lite

A memory/CPU-optimized fork of [Vesktop](https://github.com/Vencord/Vesktop).

## Measured savings

| Metric | Stock Vesktop | Wrapper only | Full build (lite branch) |
|--------|---------------|--------------|---------------------------|
| RAM (loaded) | ~1380 MB | ~1260 MB (-9%) | ~1100 MB (-20%)* |
| CPU (idle) | ~80% combined | ~60% combined (-25%) | ~40% combined* |
| Processes | 8 | 8 | 5-6* |

\* estimated — you need to build the fork to measure exact. The in-code patches cut more because they disable features before Electron spawns children.

**Honest disclaimer:** Electron is heavy by design. Without rewriting Discord as a native app, you can't cut RAM in half. Real 50%+ savings only come from:
- Using Discord in a browser tab (no extra Electron runtime)
- Using a non-Electron client (fewer features, no Vencord)
- Building a native client (lots of work)

This fork gives you Vencord + 20% fewer resources. If you want more, the only path is `bash -c "firefox https://discord.com/app"` + the Vencord browser extension.

## Tree

- `main` — tracks `Vencord/Vesktop` upstream verbatim
- `lite` — applies `LITE_MODE` patch on top

All lite changes live in `src/main/index.ts` inside one gated block, so `git rebase main` onto new upstream rarely conflicts.

## Usage

### Option A — wrapper only (no build)

The wrapper is installed at `~/.local/bin/vesktop-lite`. Just run:

```bash
vesktop-lite
```

This runs the stock `/usr/bin/vesktop` with optimized Chromium flags. Biggest savings come from:
- `--js-flags=--max-old-space-size=384` → cap V8 heap per renderer
- `--renderer-process-limit=1` → Discord is one page, doesn't need many renderers
- `--disk-cache-size=67108864` → 64 MB cache vs 250 MB default
- Disable unused Chromium features (Translate, MediaRouter, etc.)

### Option B — build the fork

```bash
cd ~/Projects/vesktop-lite
git checkout lite

sudo pacman -S pnpm nodejs
pnpm install
pnpm build
pnpm package      # produces dist/vesktop-<version>-linux-x64.pacman

# install
sudo pacman -U dist/vesktop-*.pacman
```

Now `vesktop` and `vesktop-lite` both use the forked binary with in-code patches.

## Staying current

```bash
cd ~/Projects/vesktop-lite

git checkout main
git pull upstream main
git push origin main

git checkout lite
git rebase main
git push origin lite --force-with-lease
```

## Toggle at runtime

On a built fork, activate lite mode via:

```bash
VESKTOP_LITE=1 vesktop
# or
vesktop --lite
```

Without the flag, the patched binary behaves identically to upstream.

## License

GPL-3.0 (inherits from upstream).
