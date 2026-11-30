# SPDX-License-Identifier: BSD-2-Clause
# Copyright (c) 2026 Authors of shirudo

# A checkout of https://github.com/shirudo-dev/shirudo: the policy
# documents and logos of the site come from it.
SHIRUDO ?= ../shirudo
OUT ?= _site
PORT ?= 8000

.PHONY: build check serve clean

build: clean
	python3 build.py --shirudo $(SHIRUDO) --out $(OUT)

# Every file a page refers to is there and every link answers.
check: build
	.github/scripts/check-links.sh $(OUT)

serve: build
	python3 -m http.server --directory $(OUT) $(PORT)

clean:
	rm -rf $(OUT)
