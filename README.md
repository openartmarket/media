# Media

This directory contains brand images for Open Art Market.
All images are created using [ImageMagick](https://imagemagick.org/) and [librsvg](https://gitlab.gnome.org/GNOME/librsvg).

The images are created from `logo*.svg` files.

## Build

Insall image conversion tools:

    brew update
    brew install librsvg
    brew install imagemagick

Generate images:

    make