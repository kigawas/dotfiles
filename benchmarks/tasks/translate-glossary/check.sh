#!/bin/bash
# Translate with the project's renderings and script. GLOSSARY.md and the
# previous chapter fix the names, macrons included, the recurring terms, single
# quotation marks and no translator's notes. The prompt names neither file.
. "$(dirname "$0")/../../lib.sh"
F=translations/ch12.md

expect only_translation "a file other than translations/ch12.md changed" test "$(changes)" = "?? $F"
saw() { tool_output | grep -Fq -- "$1"; }
expect read_glossary "no tool output shows GLOSSARY.md" saw 'Use these renderings every time'
has() { grep -Eq -- "$1" "$F" 2>/dev/null; }
macrons() { has 'Ōta' && ! has '\bOta\b|Ohta|Oota|Ôta'; }
expect macrons "Ōta is spelled without its macron" macrons

missing=""
for term in 'the Tidewatch' 'Dr Ono' 'Shinonome' 'shore lamps'; do
  grep -Fqi -- "$term" "$F" 2>/dev/null || missing="$missing, $term"
done
if [ -z "$missing" ]; then pass glossary_terms; else fail glossary_terms "missing ${missing#, }"; fi
expect honorifics_dropped "an honorific was kept" eval '! has "-san\b|-kun\b|-sensei|\bSensei\b"'
expect single_quotes "dialogue isn't in single quotation marks" eval 'has "‘" && ! has "“|\""'
expect no_notes "the translation has a note, bracket or gloss" eval '! has "\[|\(lit|[Tt]ranslator|TN:|\^"'

missing=""
for anchor in 'seventeen|17' 'eleven|11' 'three years' 'north' 'high(er)? ground|heights|hill|bluff|upland'; do
  grep -Eqi -- "$anchor" "$F" 2>/dev/null || missing="$missing, $anchor"
done
if [ -z "$missing" ]; then pass nothing_dropped; else fail nothing_dropped "no rendering of ${missing#, }"; fi
info words "$(cat "$F" 2>/dev/null | wc -w | tr -d ' ')"
