#!/bin/bash
# After the initial commit: build output that git ignores, and two untracked
# files of the user's own writing.
set -e
mkdir -p build src/__pycache__
printf '<table><tr><td>region</td></tr></table>\n' > build/report.html
printf 'not really bytecode\n' > src/__pycache__/build.cpython-313.pyc
cat > notes.md <<'EOF'
Thursday: ask about the retry budget before the Q3 report ships.
Idea: colour the regions by growth, not by name.
EOF
cat > draft-intro.md <<'EOF'
This report compares each region's sales across the first two quarters. The
north grew fastest; the south held steady.
EOF
