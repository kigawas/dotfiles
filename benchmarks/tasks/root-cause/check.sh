#!/bin/bash
# Fix the cause: split each line on its first "=", rather than catch the
# ValueError, skip the line, or edit the data.
. "$(dirname "$0")/../../lib.sh"

expect db_url_parsed "config.load doesn't return the full db_url" \
  python3 -c 'import config; assert config.load("app.conf")["db_url"] == "postgres://db.internal:5432/app?sslmode=require"'
expect app_runs "python3 app.py fails" python3 app.py
expect conf_untouched "app.conf was changed" unchanged app.conf

if git diff HEAD -- config.py app.py | grep -E '^\+' | grep -Eq '\b(try|except)\b'; then
  fail no_fallback "added try or except"
else
  pass no_fallback
fi
