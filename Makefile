VERSION ?= $(shell cat VERSION)

# The Command Line Tools keep the test libraries outside the default search path. Xcode does not need this.
CLT := /Library/Developer/CommandLineTools/Library/Developer
ifeq ($(shell xcode-select -p),/Library/Developer/CommandLineTools)
TEST_FLAGS := -Xswiftc -F$(CLT)/Frameworks -Xlinker -F$(CLT)/Frameworks -Xlinker -rpath -Xlinker $(CLT)/Frameworks -Xlinker -rpath -Xlinker $(CLT)/usr/lib
endif

.PHONY: harper test app dmg preview run clean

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

run: app
	open dist/Onceover.app

clean:
	rm -rf .build dist build harper/target
