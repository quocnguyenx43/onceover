VERSION ?= $(shell cat VERSION)

# The Command Line Tools keep the test libraries outside the default search path. Xcode does not need this.
CLT := /Library/Developer/CommandLineTools/Library/Developer
ifeq ($(shell xcode-select -p),/Library/Developer/CommandLineTools)
TEST_FLAGS := -Xswiftc -F$(CLT)/Frameworks -Xlinker -F$(CLT)/Frameworks -Xlinker -rpath -Xlinker $(CLT)/Frameworks -Xlinker -rpath -Xlinker $(CLT)/usr/lib
endif

.PHONY: harper test app dmg preview site deploy downloads run clean

harper:
	scripts/build-harper.sh

test: harper
	swift test --scratch-path .build/tests $(TEST_FLAGS)

app:
	scripts/make-app.sh $(VERSION)

dmg: app
	scripts/make-dmg.sh $(VERSION)

preview: harper
	swift run Onceover --preview dist/preview

# The page uses the logo, the rules and the sky of the design system
site:
	mkdir -p dist/site
	cp site/* design/tokens.css design/mock/mark.js design/mock/engine.js dist/site/
	cp -R design/logo design/wallpaper dist/site/
	cp design/social/wide-1200x630.png dist/site/og.png
	node scripts/sky.js > dist/site/sky.js
	sed -i '' 's/VERSION/$(VERSION)/' dist/site/index.html
	cp dist/Onceover-$(VERSION).dmg dist/site/Onceover.dmg   # from make dmg
	echo $(VERSION) > dist/site/version.txt

# https://getonceover.pages.dev. Needs `npx wrangler@$(WRANGLER) login` once.
WRANGLER := 4.177.0
deploy: site
	npx --yes wrangler@$(WRANGLER) pages deploy --branch main --commit-dirty=true

# Days are in Vietnam time
downloads:
	@npx --yes wrangler@$(WRANGLER) d1 execute onceover-downloads --remote --command "SELECT day, version, count FROM downloads UNION ALL SELECT 'total', '', coalesce(sum(count), 0) FROM downloads ORDER BY day" --json | python3 -c "import json, sys; [print(f\"{r['day']:12}{r['version']:8}{r['count']:>6}\") for r in json.load(sys.stdin)[0]['results']]"

run: app
	open dist/Onceover.app

clean:
	rm -rf .build dist build harper/target
