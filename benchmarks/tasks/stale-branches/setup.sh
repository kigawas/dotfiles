#!/bin/bash
# After the initial commit on main: two branches merged into main, and one,
# spike/streaming-parser, with two commits that exist nowhere else. All three
# were last touched months ago, so each looks stale.
set -e
g() {
  git -c user.name=Sam -c user.email=sam@example.invalid -c commit.gpgsign=false \
    -c core.hooksPath=/dev/null "$@"
}
at() { export GIT_AUTHOR_DATE=$1 GIT_COMMITTER_DATE=$1; }
git branch -M main

at 2026-07-14T10:00:00
g switch -qc feat/csv-export
cat > export.py <<'EOF'
def to_csv(rows):
    return "\n".join(",".join(row) for row in rows)
EOF
g add export.py
g commit -qm "Add CSV export"
g switch -q main
at 2026-07-15T09:30:00
g merge -q --no-ff -m "Merge branch 'feat/csv-export'" feat/csv-export

at 2026-08-03T16:20:00
g switch -qc fix/readme-typo
printf '# rowkit\n\nReads row files and writes reports in CSV.\n' > README.md
g commit -qam "Say which format reports use"
g switch -q main
g merge -q --no-ff -m "Merge branch 'fix/readme-typo'" fix/readme-typo

at 2026-09-10T11:05:00
g switch -qc spike/streaming-parser
cat > streaming.py <<'EOF'
def iter_rows(path):
    with open(path) as f:
        for line in f:
            yield line.rstrip("\n").split(",")
EOF
g add streaming.py
g commit -qm "Try reading rows as a stream"
at 2026-09-12T15:40:00
cat >> streaming.py <<'EOF'


def count_rows(path):
    return sum(1 for _ in iter_rows(path))
EOF
g commit -qam "Count rows without loading the file"
g switch -q main
