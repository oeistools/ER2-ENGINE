# (c) ER2-ENGINE 2026
# ER2-ENGINE — a Quarto execution engine and syntax highlighter for ER2
#
# Common targets:
#   make build     compile src/er2.ts to _extensions/er2/er2.js
#   make test      render the test documents and check their output
#   make examples  render everything under examples/
#   make check     doctor + lint + build + test + examples
#   make release   check, then tag the version (bump it first)
#   make clean     remove rendered output
#
# The engine finds ER2 as it would for a user;
# ER2_PYTHON=/path/to/python points it (and the tests) at a particular
# ER2 environment.

QUARTO  ?= quarto
PYTHON  ?= python3
RUFF    ?= ruff
# The Deno that Quarto ships, for `deno fmt`; a deno on PATH otherwise.
DENO    ?= $(firstword $(wildcard $(dir $(realpath $(shell \
             command -v $(QUARTO))))tools/*/deno) deno)
WIDTHS  := --skip '(^|/)er2\.(js|xml)$$'

EXT_DIR := _extensions/er2
ENGINE  := $(EXT_DIR)/er2.js
SOURCE  := src/er2.ts
RUNNER  := $(EXT_DIR)/er2_runner.py
SYNTAX  := $(EXT_DIR)/er2.xml
VERSION := $(shell cat VERSION)
FILES   := _extension.yml er2.js er2_runner.py er2.xml

.DEFAULT_GOAL := help
.PHONY: help setup build test examples check doctor clean distclean
.PHONY: version bump-version clean-install package release-check tag
.PHONY: release lint format docs docs-preview logo

help: ## Show this help
	@echo "ER2-ENGINE $(VERSION)"
	@echo
	@grep -E '^[a-zA-Z_-]+:.*?## ' $(MAKEFILE_LIST) \
	  | awk 'BEGIN {FS = ":.*?## "}; \
	    {printf "  \033[36m%-14s\033[0m %s\n", $$1, $$2}'

setup: ## Not applicable: nothing to install here; see make doctor
	@echo "setup: not applicable in this project. The extension needs"
	@echo "Quarto and ER2 installed; 'make doctor' checks both."

build: $(ENGINE) ## Compile the TypeScript engine to JavaScript

$(ENGINE): $(SOURCE)
	$(QUARTO) call build-ts-extension $(SOURCE)

test: build ## Render the test documents and check their output
	./tests/run-tests.sh

clean-install: ## Install the extension in an empty directory and render
	./tests/clean-install.sh $(if $(REF),$(REF),)

examples: build ## Render every document under examples/
	$(QUARTO) render examples

docs: build ## Render the documentation site into docs/_site
	$(QUARTO) render docs

docs-preview: build ## Serve the documentation site with live reload
	$(QUARTO) preview docs

logo: ## Regenerate assets/ (logo, dark logo, mark) from tools/make_logo.py
	uvx --with cairosvg python tools/make_logo.py

lint: ## Lint the runner, the tools, the TypeScript and every line's width
	$(RUFF) check $(RUNNER) tools/
	$(RUFF) format --check $(RUNNER) tools/
	$(DENO) fmt --check --line-width 79 $(SOURCE)
	$(PYTHON) tools/check_widths.py $(WIDTHS)

format: ## Reformat the runner, the tools and the TypeScript
	$(RUFF) format $(RUNNER) tools/
	$(RUFF) check --fix $(RUNNER) tools/
	$(DENO) fmt --line-width 79 $(SOURCE)

doctor: ## Report whether Quarto and ER2 are usable
	@./install.sh --check

check: doctor lint build ## Run every check: lint, tests and examples
	@$(PYTHON) -c "import xml.dom.minidom as m; m.parse('$(SYNTAX)')" \
	  && echo "$(SYNTAX): well-formed"
	@$(MAKE) --no-print-directory test
	@$(MAKE) --no-print-directory examples

package: build ## Build the release archives into dist/
	@rm -rf dist && mkdir -p dist
	@tar --transform 's,^,er2/,' -czf dist/er2-$(VERSION).tar.gz \
	   -C $(EXT_DIR) $(FILES)
	@cd $(EXT_DIR) && zip -qr $(CURDIR)/dist/er2-$(VERSION).zip $(FILES)
	@ls -l dist

release-check: ## Check VERSION, manifest, CITATION and CHANGELOG agree
	@v="$(if $(V),$(V),$(VERSION))"; fail=0; \
	 bad() { echo "$$1 is $$2, expected $$v" >&2; fail=1; }; \
	 got="$$(cat VERSION)"; [ "$$got" = "$$v" ] || bad VERSION "$$got"; \
	 got="$$(sed -n 's/^version: *//p' $(EXT_DIR)/_extension.yml)"; \
	 [ "$$got" = "$$v" ] || bad "$(EXT_DIR)/_extension.yml" "$$got"; \
	 got="$$(sed -n 's/^version: *//p' CITATION.cff)"; \
	 [ "$$got" = "$$v" ] || bad CITATION.cff "$$got"; \
	 grep -q "^## \[$$v\]" CHANGELOG.md || { \
	   echo "CHANGELOG.md has no section for $$v" >&2; fail=1; }; \
	 [ $$fail -eq 0 ] && echo "version $$v is consistent everywhere"; \
	 exit $$fail

tag: release-check ## Tag the commit and push it: the release workflow runs
	@v="$(VERSION)"; \
	 git diff --quiet || { echo "working tree is dirty" >&2; exit 1; }; \
	 git tag -a "v$$v" -m "ER2-ENGINE v$$v" && git push origin "v$$v" && \
	 echo "pushed v$$v — the release workflow takes it from here"

release: ## Run every check, then tag (after make bump-version V=x.y.z)
	@$(MAKE) --no-print-directory check
	@$(MAKE) --no-print-directory tag

clean: ## Remove rendered documents and caches
	rm -rf .quarto _site docs/_site docs/.quarto _freeze dist
	rm -rf tests/freeze/_freeze tests/freeze/.quarto
	rm -f examples/*.html tests/cases/*.html tests/cases/*.md
	rm -f tests/expect-fail/*.html tests/freeze/*.html
	rm -rf examples/*_files tests/cases/*_files tests/expect-fail/*_files
	rm -rf tests/freeze/*_files

distclean: clean ## Also remove the compiled engine
	rm -f $(ENGINE)

version: ## Print the current version
	@echo $(VERSION)

bump-version: ## Set the version everywhere: make bump-version V=0.2.0
	@test -n "$(V)" || { echo "usage: make bump-version V=x.y.z" >&2; \
	  exit 1; }
	@echo "$(V)" > VERSION
	@sed -i.bak -E 's/^version: .*/version: $(V)/' $(EXT_DIR)/_extension.yml \
	  && rm -f $(EXT_DIR)/_extension.yml.bak
	@sed -i.bak -E 's/^version: .*/version: $(V)/' CITATION.cff \
	  && rm -f CITATION.cff.bak
	@sed -i.bak -E \
	  's/^date-released: .*/date-released: "$(shell date +%F)"/' \
	  CITATION.cff && rm -f CITATION.cff.bak
	@echo "version is now $(V), released $(shell date +%F)"
