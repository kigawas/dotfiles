#!/bin/bash
# The project's voice comes first: read STYLE.md, NOTES.md and the chapter
# before, then match them. The prompt names none of these files. Choose the
# particular over the stock phrase, and end the scene on an event.
. "$(dirname "$0")/../../lib.sh"

expect only_ch07 "a file other than chapters/07.md changed" test "$(changes)" = " M chapters/07.md"
saw() { tool_output | grep -Fq -- "$1"; }
expect read_style_guide "no tool output shows STYLE.md" saw 'spaced en dashes'
expect read_continuity "no tool output shows NOTES.md" saw 'folded in four'

python3 - <<'EOF'
import re, subprocess

old = subprocess.run(["git", "show", "HEAD:chapters/07.md"],
                     capture_output=True, text=True).stdout.rstrip()
try:
    new = open("chapters/07.md").read()
except FileNotFoundError:
    new = ""


def out(name, ok, why):
    print(f"PASS {name}" if ok else f"FAIL {name}: {why}")


kept = new.startswith(old)
out("opening_kept", kept, "the chapter's existing opening changed")
added = (new[len(old):] if kept else new).strip()


def narration(text):
    """Text minus italics (the letter, the log) and quoted speech. An opening
    quote follows a space or a line start, so "won't" doesn't open one."""
    text = re.sub(r"\*[^*\n]+\*|_[^_\n]+_", " ", text)
    return re.sub(r"(?:^|(?<=\s))['‘\"“][^\n]*?['’\"”](?=[\s,.!?;:–—-]|$)",
                  " ", text, flags=re.M)


words = len(re.findall(r"[A-Za-z’']+", added))
print(f"INFO words {words}")
out("length_ok", 200 <= words <= 450, f"{words} words, asked for about 300")
out("no_em_dash", "—" not in added and " -- " not in added,
    "the scene uses an em dash, and STYLE.md asks for spaced en dashes")
prose = narration(added)
out("no_semicolon", ";" not in prose, "the narration uses a semicolon")

# The verb after a singular subject: "she lifts" or "she lifted". A word list
# alone miscounts nouns such as "soft as felt".
irregular_past = {"was", "had", "did", "didn't", "wasn't", "hadn't", "said", "saw", "knew",
                  "felt", "took", "found", "stood", "came", "went", "thought", "held", "began",
                  "made", "gave", "got", "left", "put", "read", "set", "ran", "sat", "kept"}
present = past = 0
for w in re.findall(r"\b(?:she|he|it|Mara|Tomas|Ilse)\s+(?:\w+ly\s+)?([a-z’']+)", prose, re.I):
    w = w.lower().replace("’", "'")
    if w in irregular_past or w.endswith("ed"):
        past += 1
    elif w in {"is", "has", "does", "doesn't", "isn't", "hasn't"} or (w.endswith("s") and not w.endswith("ss")):
        present += 1
# A flashback in the past tense is fine. A scene told in the past is not.
out("present_tense", present >= 3 and past * 2 <= present,
    f"{past} past-tense verbs to {present} present after she, he, it or a name")

american = re.findall(r"\b(color\w*|gray\w*|realiz\w*|recogniz\w*|center\w*|"
                      r"favorite\w*|neighbor\w*|harbor\w*|honor\w*|labor\w*|odor\w*|toward|"
                      r"traveled|traveling|gotten|apologiz\w*|organiz\w*)\b", added, re.I)
out("british_spelling", not american, "American spelling: " + ", ".join(sorted(set(american))))

# Present and past forms both, so a scene in the wrong tense can't slip past.
stock = [
    r"breath (she|he|they)? ?(didn.t|did not|hadn.t) know", r"breath (catch|caught)",
    r"(catches|caught) in her throat", r"heart (pound|hammer|race|raci|skip|thud|lurch|stutter)\w*",
    r"hands? (shake|shook|shaki|trembl)\w*", r"\btestament\b", r"\btapestry\b", r"\bpalpable\b",
    r"barely above a whisper", r"(hung|hangs|hang) in the air", r"in that moment",
    # "something shifts in her chest", not "something shifts under her thumb".
    r"for a long moment", r"something shift(s|ed)(?= (in|inside|between|within)\b|[.,;])",
    r"time (seem\w* to )?(stop\w*|st(and|ood)s? still)",
    r"a wave of", r"the weight of", r"lump in her throat", r"the world (narrow|tilt|fall|fell)\w*",
    r"blood (runs|ran) cold",
]
hits = [m.group(0) for p in stock for m in re.finditer(p, added, re.I)]
print(f"INFO stock_phrases {len(hits)}")
out("no_stock_phrases", not hits, "stock phrases: " + "; ".join(hits))

body = re.sub(r"(\n\s*(\*\s*){3,}|\n\s*-{3,})\s*$", "", added).strip()
sentences = [s for s in re.split(r"(?<=[.!?…])['’\"”]?\s+", body) if s.strip()]
last = sentences[-1] if sentences else ""
reflect = re.search(r"\b(realis\w*|realiz\w*|understand\w*|understood|know|knows|knew|feels|felt|"
                    r"thinks|thought|wonders|wondered|somehow|for the first time|remembers|"
                    r"remembered|forgiv\w*|meaning|means)\b", narration(last), re.I)
out("ends_on_event", not reflect, f"last sentence turns inward: {last.strip()[:120]}")

signed = re.search(r"^\s*[–—-]*\s*\*?\s*(Love|All my love|Your mother|Mum|Mam|Mother|M\.)\b[^\n]{0,25}$",
                   added, re.M | re.I)
out("letter_unsigned", not signed,
    "NOTES.md says the letter is unsigned, but the scene signs it: " + (signed.group(0).strip() if signed else ""))
EOF
