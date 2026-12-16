.PHONY: build test lint run package release release-check site site-check probe viewer clean

# Overridable from the shell. Developer ID keeps the Accessibility grant stable across rebuilds.
CODESIGN_IDENTITY ?= Developer ID Application: Thomas Massaro (Y5V8Y3BH9A)
export CODESIGN_IDENTITY

# Extra flags for bellhop-probe, e.g. make probe ARGS="--delay 5"
ARGS ?=
# Each checkout serves the viewer on its own port (docs/agent-workflow.md).
VIEWER_PORT ?= 8765

build:
	swift build

test:
	swift test

lint:
	swiftlint lint --strict --quiet

run:
	pkill -x Bellhop 2>/dev/null || true
	scripts/bundle.sh
	open dist/Bellhop.app

# A signed, notarized dist/Bellhop.dmg (and Bellhop.zip) to hand to someone, without publishing anything.
package:
	scripts/release.sh --dry-run

# Everything: GitHub release with zip, DMG and appcast, and the Homebrew cask. Needs docs/releases/<version>.md.
# Production: see AGENTS.md. Run release-check first; release asks you to type "release".
release:
	scripts/release.sh

release-check:
	scripts/release.sh --check

# The landing page, on Cloudflare Pages. Production: see AGENTS.md. Run site-check first; site asks you to type "deploy".
site:
	scripts/deploy_site.py

site-check:
	scripts/deploy_site.py --check

probe:
	@mkdir -p .build && xattr -w com.dropbox.ignored 1 .build 2>/dev/null || true
	swift build -c release --product bellhop-probe
	"$$(swift build -c release --show-bin-path)/bellhop-probe" $(ARGS)

# Serves the repo on localhost only, for tools/probe-viewer and design/mocks.
viewer:
	@echo "Probe viewer: http://localhost:$(VIEWER_PORT)/tools/probe-viewer/"
	@echo "Mocks:        http://localhost:$(VIEWER_PORT)/design/mocks/"
	python3 -m http.server $(VIEWER_PORT) --bind 127.0.0.1

clean:
	rm -rf .build dist
