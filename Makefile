# app-*.svg are mobile sources, not brand logos: they are square, gridless and
# sized for launcher masks and the splash screen. They get their own targets
# (see MOBILE) rather than the 16..1024 matrix every logo is rendered into.
SVG = $(filter-out app-%.svg,$(wildcard *.svg))
ICO_16  = $(patsubst %.svg,16/%.ico,$(SVG))
ICO_32  = $(patsubst %.svg,32/%.ico,$(SVG))
PNG_16  = $(patsubst %.svg,16/%.png,$(SVG))
PNG_29  = $(patsubst %.svg,29/%.png,$(SVG))
PNG_32  = $(patsubst %.svg,32/%.png,$(SVG))
PNG_48  = $(patsubst %.svg,48/%.png,$(SVG))
PNG_58  = $(patsubst %.svg,58/%.png,$(SVG))
PNG_64  = $(patsubst %.svg,64/%.png,$(SVG))
PNG_72  = $(patsubst %.svg,72/%.png,$(SVG))
PNG_84  = $(patsubst %.svg,84/%.png,$(SVG))
PNG_96  = $(patsubst %.svg,96/%.png,$(SVG))
PNG_128 = $(patsubst %.svg,128/%.png,$(SVG))
PNG_180 = $(patsubst %.svg,180/%.png,$(SVG))
PNG_192 = $(patsubst %.svg,192/%.png,$(SVG))
PNG_512 = $(patsubst %.svg,512/%.png,$(SVG))
PNG_1024 = $(patsubst %.svg,1024/%.png,$(SVG))

WALLET_COLOUR = \#323743FF

# Icons for the Coownable React Native app (openartmarket/mobile-app). That
# repo copies these verbatim — it does no image processing of its own — so
# every constraint the stores impose has to be satisfied here.
MOBILE = mobile/icon.png \
			mobile/icon-dark.png \
			mobile/icon-tinted.png \
			mobile/android-icon-foreground.png \
			mobile/android-icon-background.png \
			mobile/android-icon-monochrome.png \
			mobile/favicon.png \
			mobile/splash-icon.png

ALL = favicon/favicon.ico \
      favicon/favicon-dark.ico \
			favicon/favicon.svg \
			favicon/apple-touch-icon.png \
			mstile/mstile-150x150.png \
			mstile/mstile-dark-150x150.png \
			apple-wallet/icon.png \
			apple-wallet/icon@2x.png \
			apple-wallet/logo.png \
			apple-wallet/logo@2x.png \
			$(PNG_16) \
			$(PNG_32) \
			$(PNG_29) \
			$(PNG_48) \
			$(PNG_58) \
			$(PNG_64) \
			$(PNG_72) \
			$(PNG_84) \
			$(PNG_96) \
			$(PNG_128) \
			$(PNG_180) \
			$(PNG_192) \
			$(PNG_512) \
			$(PNG_1024) \
			$(MOBILE)

default: $(ALL)

%.png: ../%.svg
	@mkdir -p $(@D)
	rsvg-convert --keep-aspect-ratio --height $(@D) --format png $< > $@

favicon/favicon.svg: logo.svg
	@mkdir -p $(@D)
	cp $< $@

favicon/favicon.ico: 16/logo.png 32/logo.png
	@mkdir -p $(@D)
	magick $^ $@

favicon/favicon-dark.ico: 16/logo-dark.png 32/logo-dark.png
	@mkdir -p $(@D)
	magick $^ $@

favicon/apple-touch-icon.png: 180/logo.png
	@mkdir -p $(@D)
	cp $^ $@

mstile/mstile-150x150.png: 72/logo.png
	@mkdir -p $(@D)
	magick -background transparent -gravity center $^ -extent 150x150 $@

mstile/mstile-dark-150x150.png: 72/logo-dark.png
	@mkdir -p $(@D)
	magick -background transparent -gravity center $^ -extent 150x150 $@

apple-wallet/icon.png: 29/logo-dark.png
	@mkdir -p $(@D)
	cp $< $@

apple-wallet/icon@2x.png: 58/logo-dark.png
	@mkdir -p $(@D)
	cp $< $@

apple-wallet/logo.png: 48/logo-with-text-dark.png
	@mkdir -p $(@D)
	magick -background transparent $^ -extent 160x50-1-1 $@

apple-wallet/logo@2x.png: 96/logo-with-text-dark.png
	@mkdir -p $(@D)
	magick -background transparent $^ -extent 320x100-2-2 $@

# --- Mobile app icons -------------------------------------------------------
#
# iOS derives every home screen / Settings / Spotlight size from one 1024x1024
# master, so there is exactly one file per appearance rather than a size matrix.
# The App Store rejects an icon that carries an alpha channel at all, even a
# fully opaque one, hence `-alpha remove -alpha off` on the light and tinted
# variants. The dark variant is the exception: iOS composites it over its own
# gradient, so its transparency is load-bearing and must survive.

mobile/icon.png: app-icon.svg
	@mkdir -p $(@D)
	rsvg-convert --keep-aspect-ratio --height 1024 --format png $< \
		| magick png:- -background black -alpha remove -alpha off -colorspace sRGB PNG24:$@

mobile/icon-dark.png: app-icon-dark.svg
	@mkdir -p $(@D)
	rsvg-convert --keep-aspect-ratio --height 1024 --format png $< > $@

# Grayscale already — the light icon is pure black and white — so iOS can map
# its luminance straight onto the user's chosen tint.
mobile/icon-tinted.png: mobile/icon.png
	@mkdir -p $(@D)
	cp $< $@

# Android adaptive layers must all share one canvas size; 512 is what the
# launcher tooling expects for a 108dp icon at xxxhdpi and above.
mobile/android-icon-foreground.png: app-icon-foreground.svg
	@mkdir -p $(@D)
	rsvg-convert --keep-aspect-ratio --height 512 --format png $< > $@

mobile/android-icon-background.png: app-icon-background.svg
	@mkdir -p $(@D)
	rsvg-convert --keep-aspect-ratio --height 512 --format png $< \
		| magick png:- -background black -alpha remove -alpha off -colorspace sRGB PNG24:$@

# Themed ("monochrome") icons are used as a mask: Android keeps the alpha and
# discards the colour, so the foreground layer doubles as the source.
mobile/android-icon-monochrome.png: mobile/android-icon-foreground.png
	@mkdir -p $(@D)
	cp $< $@

mobile/favicon.png: app-icon.svg
	@mkdir -p $(@D)
	rsvg-convert --keep-aspect-ratio --height 48 --format png $< \
		| magick png:- -background black -alpha remove -alpha off -colorspace sRGB PNG24:$@

# The splash mark is the one launch asset that must keep its alpha: Expo draws
# it over the brand's splashBackground colour rather than as a full-bleed tile,
# so `-alpha remove` would box it in on a black square.
mobile/splash-icon.png: app-splash.svg
	@mkdir -p $(@D)
	rsvg-convert --keep-aspect-ratio --height 960 --format png $< > $@

clean:
	rm -rf $(ALL)