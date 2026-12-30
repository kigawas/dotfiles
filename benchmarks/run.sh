#!/bin/bash
# Runs each task under two arms, plain `claude -p` and
# `claude -p --system-prompt-file`, then writes results.md.
# usage: run.sh [-c] [-n reps] [-j jobs] [-m model] [-s system-prompt-file] [-o out] [task...]
#   -c  load your own CLAUDE.md, skills, plugins, hooks and MCP servers
#       (default: neither arm loads them, through --safe-mode)
set -euo pipefail
B=$(cd "$(dirname "$0")" && pwd)
reps=1 jobs=4 model='' sys=$B/../claude/SYSTEM.md out=$B/runs/$(date +%Y%m%d-%H%M%S) config=isolated
while getopts cn:j:m:s:o: opt; do
  case $opt in
    c) config=user ;;
    n) reps=$OPTARG ;;
    j) jobs=$OPTARG ;;
    m) model=$OPTARG ;;
    s) sys=$OPTARG ;;
    o) out=$OPTARG ;;
    *) sed -n 4,6p "$0" >&2; exit 2 ;;
  esac
done
shift $((OPTIND - 1))
[ -f "$sys" ] || { echo "no system prompt file: $sys" >&2; exit 1; }
if [ $# -eq 0 ]; then
  set -- $(ls "$B/tasks")
fi
for t; do
  [ -f "$B/tasks/$t/prompt.txt" ] || { echo "no task: $t" >&2; exit 1; }
done

mkdir -p "$out"
# Each run cds into its own workspace, so every path it gets must be absolute.
out=$(cd "$out" && pwd)
# Runs read this copy, so editing the source file mid-run changes nothing.
cp "$sys" "$out/system-prompt.md"
{
  echo "claude: $(claude --version)"
  echo "system prompt: $sys"
  echo "sha256: $(shasum -a 256 < "$sys" | cut -d' ' -f1)"
  echo "model: ${model:-default}"
  if [ "$config" = user ]; then
    echo "config: user (CLAUDE.md, skills, plugins, hooks, MCP servers)"
  else
    echo "config: isolated (--safe-mode)"
  fi
  echo "reps: $reps"
  echo "tasks: $*"
} > "$out/meta.txt"

export BENCH_SYSTEM_PROMPT=$out/system-prompt.md BENCH_MODEL=$model BENCH_CONFIG=$config
for t; do
  for r in $(seq "$reps"); do
    for a in default system; do echo "$t $a $r"; done
  done
done | xargs -P "$jobs" -n 3 "$B/run-one.sh" "$out" || echo "some runs failed; see stderr.txt in each run folder" >&2
python3 "$B/report.py" "$out" | tee "$out/results.md"
