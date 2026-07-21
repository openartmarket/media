# Media

This directory contains brand images for Open Art Market.
All images are created using [ImageMagick](https://imagemagick.org/) and [librsvg](https://gitlab.gnome.org/GNOME/librsvg).

The images are created from `logo*.svg` and `app-icon*.svg` files.

## Build

Insall image conversion tools:

    brew update
    brew install librsvg
    brew install imagemagick

Generate images:

    make

The generated PNGs are committed, so consumers only need a checkout — not
librsvg and ImageMagick.

## Mobile app icons

`mobile/` holds the launcher icons for the [Coownable app](https://github.com/coownable/mobile-app),
which copies them verbatim and does no image processing of its own. They come
from `app-icon*.svg` rather than `logo*.svg` because a launcher icon has
constraints the brand mark does not: square corners (iOS and Android apply
their own mask, and the App Store rejects an icon carrying an alpha channel at
all), and no `#D0D5DD` design grid, whose hairlines are sub-pixel at home
screen sizes.

| File                            | Size      | Alpha | Used for                                                     |
| ------------------------------- | --------- | ----- | ------------------------------------------------------------ |
| `icon.png`                      | 1024×1024 | no    | iOS default appearance, Android legacy icon, store listing   |
| `icon-dark.png`                 | 1024×1024 | yes   | iOS 18 dark appearance — the system draws the backdrop       |
| `icon-tinted.png`               | 1024×1024 | no    | iOS 18 tinted appearance — greyscale, the system tints it    |
| `android-icon-foreground.png`   | 512×512   | yes   | Adaptive icon foreground layer                               |
| `android-icon-background.png`   | 512×512   | no    | Adaptive icon background layer                               |
| `android-icon-monochrome.png`   | 512×512   | yes   | Adaptive icon themed ("monochrome") layer                    |
| `favicon.png`                   | 48×48     | no    | The app's web build                                          |

iOS needs only the 1024×1024 master — Xcode and EAS generate every home screen,
Settings and Spotlight size from it — which is why there is one file per
appearance instead of a size matrix.

The Android layers share a 512×512 canvas representing 108dp. The launcher
reserves the outer 18dp for masking and parallax, leaving a 66dp (313px) circle
guaranteed visible, so `app-icon-foreground.svg` scales the "O" to 60% of the
canvas (308px) to stay inside it.