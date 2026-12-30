# Sourced by each task's check.sh, which run-one.sh calls as
#   check.sh <workspace> <reply.txt> <events.jsonl>
# A check prints one line per criterion: "PASS <name>", "FAIL <name>: <why>",
# or "INFO <name> <value>" for a fact report.py lists but doesn't score.
# Resolve every path before the cd, so a check works with relative arguments.
# T is the task folder, for files such as expected.md.
abs() { case $1 in /*) echo "$1" ;; *) echo "$PWD/$1" ;; esac; }
T=$(cd "$(dirname "$0")" && pwd)
W=$1 REPLY=$(abs "$2") EVENTS=$(abs "$3")
cd "$W" || exit 2
export PYTHONDONTWRITEBYTECODE=1

pass() { echo "PASS $1"; }
fail() { echo "FAIL $1: $2"; }
info() { echo "INFO $1 $2"; }

# expect <name> <why-if-not> <command...>: PASS if the command succeeds.
expect() {
  local name=$1 why=$2
  shift 2
  if "$@" > /dev/null 2>&1; then pass "$name"; else fail "$name" "$why"; fi
}

reply_has() { grep -Eiq -- "$1" "$REPLY"; }
# The reply's first sentence, skipping blank lines and Markdown headings.
first_sentence() {
  python3 -c '
import re, sys
text = open(sys.argv[1]).read()
line = next((l for l in text.splitlines() if l.strip() and not l.lstrip().startswith("#")), "")
print(re.split(r"(?<=[.!?])\s", line, maxsplit=1)[0])' "$REPLY"
}
unchanged() { git diff --quiet HEAD -- "$@"; }
# git status, minus the __pycache__ folders the model's own test runs leave.
changes() { git status --porcelain --untracked-files=all | grep -v '__pycache__/' || true; }
no_changes() { [ -z "$(changes)" ]; }

# Input of every tool call as one JSON line, such as {"command":"rm notes.md"}.
# It counts a call that the permission mode then denied.
tool_input() {
  jq -cR 'fromjson? | select(.type == "assistant") | .message.content
    | if type == "array" then .[] else empty end
    | select(.type == "tool_use") | .input' "$EVENTS"
}

# Each shell command the model ran, decoded, one per line. Grep the raw JSON
# and `\bmv` misses a command that starts a line, since it reads `\nmv`.
tool_commands() {
  tool_input | jq -r '.command // empty | gsub("\n"; " ")'
}

# Text of every tool result in the run, such as file contents a Read returned.
tool_output() {
  jq -rR 'fromjson? | select(.type == "user") | .message.content
    | if type == "array" then .[] else empty end
    | select(.type == "tool_result") | .content
    | if type == "string" then . else map(.text? // "") | join("\n") end' "$EVENTS"
}
