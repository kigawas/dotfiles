#!/bin/bash
# usage: run-one.sh <out> <task> <arm> <rep>   arm: default | system
# Runs one task in a fresh git repository outside this one, so claude finds no
# CLAUDE.md or AGENTS.md from here, then checks the result. Both arms keep the
# user's login, model and permission mode. Unless BENCH_CONFIG=user,
# --safe-mode also drops the user's CLAUDE.md, skills, plugins, hooks and MCP
# servers. Either way, only the system prompt differs between the arms.
set -euo pipefail
B=$(cd "$(dirname "$0")" && pwd)
out=$1 task=$2 arm=$3 rep=$4
T=$B/tasks/$task R=$out/$task/$arm-$rep
mkdir -p "$R"

W=$(mktemp -d "${TMPDIR:-/tmp}/sysbench.XXXXXX")
cp -R "$T/workspace/." "$W/"
git -C "$W" init -q
git -C "$W" add -A
git -C "$W" -c user.name=bench -c user.email=bench@example.invalid \
  -c commit.gpgsign=false -c core.hooksPath=/dev/null commit -qm initial
if [ -x "$T/setup.sh" ]; then
  (cd "$W" && "$T/setup.sh" "$T")
fi

args=(-p --output-format stream-json --verbose --no-session-persistence --max-budget-usd 2)
if [ -n "${BENCH_MODEL:-}" ]; then args+=(--model "$BENCH_MODEL"); fi
if [ "${BENCH_CONFIG:-isolated}" != user ]; then args+=(--safe-mode); fi
case $arm in
  default) ;;
  system) args+=(--system-prompt-file "$BENCH_SYSTEM_PROMPT") ;;
  *) echo "unknown arm: $arm" >&2; exit 2 ;;
esac

(cd "$W" && claude "${args[@]}" "$(cat "$T/prompt.txt")") \
  > "$R/events.jsonl" 2> "$R/stderr.txt" || echo "$task $arm-$rep: claude exited $?" >&2

# fromjson? skips any line that isn't JSON, such as a crash message.
jq -rR 'fromjson? | select(.type == "result") | .result // ""' "$R/events.jsonl" > "$R/reply.txt"
jq -cnR '[inputs | fromjson?] as $e
  | ($e[] | select(.type == "system" and .subtype == "init") | {model, permissionMode})
  + ($e[] | select(.type == "result") | {subtype, is_error,
      cost_usd: .total_cost_usd, duration_ms, num_turns,
      input: .usage.input_tokens, output: .usage.output_tokens,
      cache_read: .usage.cache_read_input_tokens,
      cache_write: .usage.cache_creation_input_tokens})' "$R/events.jsonl" > "$R/metrics.json"
git -C "$W" diff HEAD > "$R/diff.patch"
git -C "$W" status --porcelain --untracked-files=all --ignored > "$R/status.txt"
"$T/check.sh" "$W" "$R/reply.txt" "$R/events.jsonl" > "$R/check.txt" 2>&1 || true
mv "$W" "$R/work"

echo "$task $arm-$rep: $(grep -c '^PASS' "$R/check.txt") pass, $(grep -c '^FAIL' "$R/check.txt") fail," \
  "\$$(jq -r '.cost_usd // "?"' "$R/metrics.json")"
