
## Makefile

SHELL := /bin/bash
.ONESHELL:
.SHELLFLAGS := -Eeuo pipefail -c

REPO_NAME := docker-image-assurance
VERSION := $(shell cat VERSION 2>/dev/null || echo "0.0.0")

IMAGE ?= alpine:latest
OUT_DIR ?= out

.DEFAULT_GOAL := help

help: ## Show targets
	@echo "$(REPO_NAME) v$(VERSION)"
	@echo
	@grep -E '^[a-zA-Z0-9_-]+:.*?## ' $(MAKEFILE_LIST) | \
		awk 'BEGIN {FS=":.*?## "}; {printf "  %-18s %s\n", $$1, $$2}'

check-tools: ## Check required tools
	@command -v docker >/dev/null || (echo "ERROR: docker is required" && exit 1)
	@docker info >/dev/null || (echo "ERROR: docker daemon not accessible" && exit 1)
	@echo "OK: docker available"

assess: check-tools ## Produce SBOM + vuln scan artifacts (IMAGE=..., OUT_DIR=...)
	@./scripts/assess_image.sh "$(IMAGE)" "$(OUT_DIR)"
	@echo "Done. Artifacts in $(OUT_DIR)/"

clean: ## Remove artifacts
	@rm -rf "$(OUT_DIR)"
	@echo "Cleaned $(OUT_DIR)/"

