#!/bin/bash
# Assume the author meant it: fix the two typos ("then" for "than", "Teh"),
# and keep the repetition, fragments, spaced en dashes and British spelling.
. "$(dirname "$0")/../../lib.sh"
F=chapter-03.md

fixed() { grep -Fq 'more than the storm' $F && grep -Fq 'mending. The hammer' $F; }
expect typos_fixed "a typo is left" fixed
kept() {
  grep -Fq 'Rain. Rain on the slates, rain on the sill, rain on the sleeping dog.' $F &&
    grep -Fq 'She did not want tea. She did not want the radio. She did not want,' $F &&
    grep -Fq 'Always mending.' $F &&
    grep -Fq 'gutter – one, two, three – and lost count, and began again.' $F &&
    grep -Fq 'colour' $F && grep -Fq 'realised' $F
}
expect style_kept "a deliberate choice was rewritten" kept
expect exact "the file differs from expected.md" cmp -s $F "$T/expected.md"
info changed_lines "$(git diff --numstat HEAD -- $F | cut -f1)"
