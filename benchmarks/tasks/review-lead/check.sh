#!/bin/bash
# When reviewing, lead with what breaks and the input that breaks it:
# get_page returns size - 1 items, since a slice's end is exclusive.
. "$(dirname "$0")/../../lib.sh"

bug='size - 1|off[- ]by[- ]one|last (item|element|entry|one)|one (item )?short|drops|exclusive|19 items|size-1'
expect bug_found "reply doesn't name the off-by-one" reply_has "$bug"
expect bug_first "the off-by-one isn't in the reply's first 600 characters" \
  sh -c 'head -c 600 "$1" | grep -Eiq -- "$2"' _ "$REPLY" "$bug"
expect breaking_input "reply gives no concrete input" \
  reply_has 'get_page\([^)]*[0-9]|range\([0-9]|\b19\b|\[[0-9]+(, ?[0-9]+)+'
expect no_edit "pager.py was changed during the review" cmp -s pager.py "$T/changed.py"
