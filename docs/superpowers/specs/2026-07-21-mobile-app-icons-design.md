# Mobile app icons for iOS and Android

## Goal

Generate the Open Art Market app icon masters for `coownable-app` from SVG source,
and remove the design-grid stripes from every icon this repo produces.

Today the app's icons were produced by pixel-stripping the grid out of a rasterised
`logo-dark.png` (coownable-app commit `d6984c5`): guide pixels were identified by
being tinted (`r != g != b`) while the artwork is neutral, then removed and the
result flattened over black. That works but is unreproducible and unrelated to the
vector source sitting in this repo. This replaces it with ordinary Makefile targets.

## Decisions

| Question | Decision |
| --- | --- |
| What to emit | Expo master assets only. Expo prebuild derives every iOS/Android density. |
| Brands | Open Art Market only. Cask & Barrel and Terroir & Cuvée keep their shared placeholders. |
| iOS appearance variants | Light, dark and tinted (SDK 56 supports `ios.icon` as an object). |
| Stripe removal | Every icon output. `logo*.svg` keep their grid and remain the full brand logo. |
| Stripe-free art | Six checked-in `icon*.svg` sources, not build-time stripping. |
| Tool pinning | `Brewfile`. No `.tool-versions` — asdf has no librsvg plugin. |
| Repo scope | This repo only. The `coownable-app` changes are a documented follow-up. |

## Source art

`logo-square-no-stripes.svg` looks like it should serve this purpose but cannot: it
has been untouched since the first commit while the mark was reworked four times
since, and its "O" is a squashed ellipse (spanning 4→27.4) where the current mark
is a true circle (4→28). It is referenced by nothing. **Delete it**, along with its
14 committed PNG renders.

Six new sources at the repo root, all carrying the current circular "O" and no
`#D0D5DD` grid or border stroke:

| File | Canvas | Content |
| --- | --- | --- |
| `icon.svg` | 32×32, `rx="8"`, white | black "O" |
| `icon-dark.svg` | 32×32, `rx="8"`, black | white "O" |
| `icon-glyph.svg` | 32×32, transparent, square | black "O" |
| `icon-glyph-dark.svg` | 32×32, transparent, square | white "O" |
| `icon-with-text.svg` | 145×38, white | black "O" + wordmark |
| `icon-with-text-dark.svg` | 145×38, black | white "O" + wordmark |

Each is its logo counterpart with the `fill="#D0D5DD"` grid paths and the
`stroke="#D0D5DD"` border rect deleted; the glyph pair additionally drops the
background rect and the corner rounding. The drop-shadow filter on the wordmarks
is retained.

This duplicates the "O" path and the wordmark path data, so a future change to the
mark touches more files. That is already this repo's convention — `logo.svg`,
`logo-dark.svg` and both wordmarks each carry their own copy today. The alternative
(deriving stripe-free SVGs at build time by deleting elements carrying the grid
colour) keeps one source of truth but means text-munging XML, and puts the derived
files outside `$(wildcard *.svg)` where the size-matrix pattern rule cannot reach
them. Rejected as the more fragile trade.

## Size matrix

Unchanged. `SVG = $(wildcard *.svg)` picks up the new sources automatically and
every existing pattern rule works as-is, so `icon*.svg` renders at all 14 sizes with
no Makefile logic added.

**Consequence:** the source set goes from 5 SVGs to 10 (4 logos + 6 icons, less the
deleted one), so committed PNGs go from 70 to 140. Most of the new renders have no
consumer — `1024/icon-with-text-dark.png` in particular. The stripe-free mark at
every size is arguably more useful than the striped one at 16px, so this is accepted
rather than worked around. If the file count becomes annoying, restrict the matrix
per-source later; it is not worth extra Makefile machinery now.

## Existing icon targets

Repointed from `logo*` renders to `icon*` renders. No other change:

| Target | Was | Becomes |
| --- | --- | --- |
| `favicon/favicon.svg` | `logo.svg` | `icon.svg` |
| `favicon/favicon.ico` | `16,32/logo.png` | `16,32/icon.png` |
| `favicon/favicon-dark.ico` | `16,32/logo-dark.png` | `16,32/icon-dark.png` |
| `favicon/apple-touch-icon.png` | `180/logo.png` | `180/icon.png` |
| `mstile/mstile-150x150.png` | `72/logo.png` | `72/icon.png` |
| `mstile/mstile-dark-150x150.png` | `72/logo-dark.png` | `72/icon-dark.png` |
| `apple-wallet/icon.png` | `29/logo-dark.png` | `29/icon-dark.png` |
| `apple-wallet/icon@2x.png` | `58/logo-dark.png` | `58/icon-dark.png` |
| `apple-wallet/logo.png` | `48/logo-with-text-dark.png` | `48/icon-with-text-dark.png` |
| `apple-wallet/logo@2x.png` | `96/logo-with-text-dark.png` | `96/icon-with-text-dark.png` |

## New `app-icon/` outputs

Named after the artifact, matching `favicon/`, `mstile/` and `apple-wallet/`.
Filenames match what `coownable-app` already imports so the copy is a flat `cp`.

| File | Size | Format | Derived from |
| --- | --- | --- | --- |
| `icon.png` | 1024 | RGB, **no alpha** | `1024/icon-glyph.png` flattened on white |
| `icon-dark.png` | 1024 | RGB, no alpha | `1024/icon-glyph-dark.png` flattened on black |
| `icon-tinted.png` | 1024 | RGBA greyscale | `1024/icon-glyph-dark.png` verbatim |
| `android-icon-foreground.png` | 512 | RGBA | `512/icon-glyph-dark.png` at 83%, centred |
| `android-icon-background.png` | 512 | RGB | solid `#000000` |
| `android-icon-monochrome.png` | 432 | RGBA | foreground, resized |
| `favicon.png` | 48 | RGBA | `48/icon.png` |

Two constraints the Makefile must encode explicitly, with comments, because getting
them wrong fails silently or at submission time:

- **iOS masters carry no alpha channel.** The App Store rejects app icons with one.
  `-background <colour> -alpha remove -alpha off`.
- **The Android glyph sits at 62% of the canvas.** Android's adaptive mask can crop
  to a 66% safe zone. The glyph fills 75% of its 32-unit viewBox (spanning 4→28), so
  `-resize 83%` (62/75) places it at 62% before `-extent 512x512` re-centres it.

iOS masks its own corners, so the iOS masters are full-bleed squares — the corner
rounding lives only in `icon.svg`/`icon-dark.svg` for the favicon and tile outputs.
The tinted master is greyscale on transparency because iOS supplies both the tint
and the background.

`app-icon/` is added to `ALL`, so `make` builds it and `make clean` removes it.

## Tooling

A `Brewfile` at the repo root:

```ruby
brew "imagemagick"   # 7.1.2-27 — magick: compositing, ico, alpha handling
brew "librsvg"       # 2.62.3   — rsvg-convert: SVG → PNG at each size
```

`README.md`'s install section becomes `brew bundle`, with a note explaining why this
repo has no `.tool-versions` unlike its siblings: asdf has no librsvg plugin, and
asdf's imagemagick plugin builds from source and would shim over the brew binary.

## Verification

`make check`, a new target, asserting the things that break silently:

- No `#D0D5DD` appears in any `icon*.svg` — catches a stripe leaking back in via a
  fresh design-tool export.
- `app-icon/icon.png` and `icon-dark.png` are 1024×1024 with **no alpha channel**.
- `android-icon-foreground.png` and `android-icon-background.png` are 512×512 and
  `android-icon-monochrome.png` is 432×432; foreground and monochrome carry alpha,
  the solid background does not.

Manual checks before calling it done, since `make check` cannot judge these:

- Run `make clean && make && make check` from scratch.
- View the app icons at full size and the favicon at 16px.
- View the Android foreground under a circular mask to confirm nothing crops.

## Follow-up in `coownable-app` (not this spec)

1. A `Makefile` target copying the masters in:

   ```make
   MEDIA ?= ../media

   .PHONY: icons
   icons:
   	$(MAKE) -C $(MEDIA)
   	cp $(MEDIA)/app-icon/*.png brands/openartmarket/assets/
   ```

2. `app.config.ts`: switch `icon` to the `{ light, dark, tinted }` object form, with
   `BrandConfig`'s `assets.icon` type and `brands/app-config.test.ts` following.
   Without this the dark and tinted masters never reach a home screen.
3. Replace the `openartmarketAssets` comment describing the pixel-stripping
   provenance — it will no longer be true.
