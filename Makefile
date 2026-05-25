SVG = $(wildcard *.svg)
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
			$(PNG_1024)

default: $(ALL)

%.png: ../%.svg
	@mkdir -p $(@D)
	rsvg-convert --keep-aspect-ratio --height $(@D) --format png $< > $@

favicon/favicon.svg: logo.svg
	@mkdir -p $(@D)
	cp $< $@

favicon/favicon.ico: 16/logo.png 32/logo.png
	@mkdir -p $(@D)
	convert $^ $@

favicon/favicon-dark.ico: 16/logo-dark.png 32/logo-dark.png
	@mkdir -p $(@D)
	convert $^ $@

favicon/apple-touch-icon.png: 180/logo.png
	@mkdir -p $(@D)
	cp $^ $@

mstile/mstile-150x150.png: 72/logo.png
	@mkdir -p $(@D)
	convert -background transparent -gravity center -extent 150x150 $^ $@

mstile/mstile-dark-150x150.png: 72/logo-dark.png
	@mkdir -p $(@D)
	convert -background transparent -gravity center -extent 150x150 $^ $@

apple-wallet/icon.png: 29/logo-dark.png
	@mkdir -p $(@D)
	cp $< $@

apple-wallet/icon@2x.png: 58/logo-dark.png
	@mkdir -p $(@D)
	cp $< $@

apple-wallet/logo.png: 48/logo-with-text-dark.png
	@mkdir -p $(@D)
	convert -background transparent -extent 160x50-1-1 $^ $@

apple-wallet/logo@2x.png: 96/logo-with-text-dark.png
	@mkdir -p $(@D)
	convert -background transparent -extent 320x100-2-2 $^ $@

clean:
	rm -rf $(ALL)