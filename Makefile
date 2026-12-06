# SPDX-License-Identifier: Apache-2.0

BUNDLE_ID ?= io.github.felicerosella.wipemode
VERSION   ?= 0.0.0-dev
BUILD     ?= 1
# "-" means ad-hoc signing; pass a Developer ID identity to sign for distribution.
SIGN_ID   ?= -

APP      := build/WipeMode.app
UNIVERSAL := swift build -c release --arch arm64 --arch x86_64 --scratch-path .build/universal
SWIFT_SOURCES := Sources Tests Package.swift scripts

.PHONY: check lint format test build app run icon clean

check: lint test app

lint:
	swift format lint --strict -r $(SWIFT_SOURCES)

format:
	swift format format -i -r $(SWIFT_SOURCES)

# The Command Line Tools toolchain intermittently fails to load the Swift Testing
# macro plugin; retry only on that specific error.
test:
	@mkdir -p .build
	@for attempt in 1 2 3 4 5; do \
		swift test > .build/test.log 2>&1 && { grep -E "Test run" .build/test.log; exit 0; }; \
		grep -q "plugin for module 'TestingMacros' not found" .build/test.log || { cat .build/test.log; exit 1; }; \
		echo "Swift Testing plugin not loaded, retrying ($$attempt/5)"; \
	done; cat .build/test.log; exit 1

build:
	$(UNIVERSAL)

app: build
	rm -rf $(APP)
	mkdir -p $(APP)/Contents/MacOS $(APP)/Contents/Resources
	cp "$$($(UNIVERSAL) --show-bin-path)/WipeMode" $(APP)/Contents/MacOS/WipeMode
	sed -e 's/$$(BUNDLE_ID)/$(BUNDLE_ID)/' -e 's/$$(VERSION)/$(VERSION)/' -e 's/$$(BUILD)/$(BUILD)/' \
		Resources/Info.plist > $(APP)/Contents/Info.plist
	cp Resources/PrivacyInfo.xcprivacy Resources/AppIcon.icns $(APP)/Contents/Resources/
	codesign --force --options runtime --entitlements Resources/WipeMode.entitlements --sign "$(SIGN_ID)" $(APP)
	codesign --verify --strict $(APP)

run: app
	open $(APP)

# Regenerates docs/logo.png and Resources/AppIcon.icns from scripts/make-icon.swift.
icon:
	swift scripts/make-icon.swift docs/logo.png 1024
	rm -rf build/AppIcon.iconset && mkdir -p build/AppIcon.iconset
	for size in 16 32 128 256 512; do \
		sips -z $$size $$size docs/logo.png --out build/AppIcon.iconset/icon_$${size}x$${size}.png > /dev/null; \
		double=$$((size * 2)); \
		sips -z $$double $$double docs/logo.png --out build/AppIcon.iconset/icon_$${size}x$${size}@2x.png > /dev/null; \
	done
	iconutil -c icns build/AppIcon.iconset -o Resources/AppIcon.icns

clean:
	rm -rf .build build
