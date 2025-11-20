SHELL := /bin/bash
PREFIX ?= /usr/local

.PHONY: all install test lint clean

all:
	@echo "Targets: install test lint clean"

install:
	install -d "$(PREFIX)/bin"
	install -m 0755 bin/build-subtrees "$(PREFIX)/bin/build-subtrees"

test:
	chmod +x tests/smoke_test.sh bin/build-subtrees scripts/crs_build_subtrees.sh
	tests/smoke_test.sh

lint:
	@command -v shellcheck >/dev/null 2>&1 && shellcheck scripts/crs_build_subtrees.sh bin/build-subtrees || \
	  echo "shellcheck not found; skipping."

clean:
	rm -rf gte*/ tmp/ *.log