#!/bin/bash
# SPDX-License-Identifier: BSD-2-Clause
# Copyright (c) 2026 Authors of shirudo
#
# Check that every file the pages of the built site refer to is in the
# site and that every link they make answers, so that a page renamed in
# the documentation does not leave a dead link here.

set -u

site=${1:-_site}
fail=0

if [ ! -e "$site/index.html" ]; then
	printf 'no site in %s: build it first\n' "$site"
	exit 1
fi

pages=$(find "$site" -name '*.html' | sort)

# Files of the site, which a page names relative to itself.
for page in $pages; do
	dir=$(dirname "$page")
	for ref in $(grep -oE '(src|srcset|href)="[^"]+"' "$page" |
		sed -E 's/^[a-z]+="//; s/"$//; s/#.*//' | sort -u); do
		case $ref in
		[a-z]*:*) continue ;;
		esac
		[ -d "$dir/$ref" ] && ref=$ref/index.html
		if [ ! -e "$dir/$ref" ]; then
			printf 'missing file: %s in %s\n' "$ref" "${page#"$site"/}"
			fail=1
		fi
	done
done

# Links a reader follows. The canonical addresses are the pages
# themselves, which the first deployment brings up only after this
# check passes.
# shellcheck disable=SC2086
for url in $(grep -ohE '<a [^>]*href="https?://[^"]+"' $pages |
	sed -E 's/.*href="//; s/"$//; s/#.*//' | sort -u); do
	code=$(curl -s -L -o /dev/null -m 30 --retry 3 --retry-delay 5 \
		-w '%{http_code}' "$url") || code=000
	# Some sites throttle or refuse scripted requests, with a 429, a
	# 401 or 403, or a 5xx; only an answer that the page is gone fails
	# the check.
	case $code in
	2??) ;;
	401 | 403 | 429 | 5?? | 000)
		printf 'not checked: %s %s\n' "$code" "$url"
		;;
	*)
		printf 'dead link: %s %s\n' "$code" "$url"
		fail=1
		;;
	esac
done

exit $fail
