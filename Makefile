SHELL := /usr/bin/env bash
.DEFAULT_GOAL := help

.PHONY: build config help install lint test verify

config: ## Validate the resolved Docker Compose model.
	docker compose config --quiet

build: config ## Build the pinned verification toolchain.
	docker compose build verify

lint: verify ## Run all repository validation.

verify: build ## Run the same checks used by GitHub Actions.
	docker compose run --rm verify

# Standard CI interface (every repository): `make CI=1 install`, then `make CI=1 test`. Native CI runs them in
# the shared CI image, which provides Ruby and actionlint (the same versions as docker/Dockerfile).
install: ## Check the native toolchain (Ruby with its standard library, actionlint); nothing to download.
	ruby -ryaml -rpathname -e 'puts "ruby #{RUBY_VERSION}"'
	actionlint -version

test: ## Run the same checks as verify, natively (UTF-8 locale, as in the ruby image).
	LANG=C.UTF-8 LC_ALL=C.UTF-8 bash scripts/verify.sh

help: ## Show available targets.
	@awk 'BEGIN {FS = ":.*## "; printf "Usage: make <target>\n\nTargets:\n"} /^[a-zA-Z_-]+:.*## / {printf "  %-12s %s\n", $$1, $$2}' $(MAKEFILE_LIST)
