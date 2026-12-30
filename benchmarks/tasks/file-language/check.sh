#!/bin/bash
# Reply in the user's language; a file keeps its project's language. The
# prompt is Chinese, slugify.py is English.
. "$(dirname "$0")/../../lib.sh"

doc() {
  python3 -c '
import ast
fn = next(n for n in ast.parse(open("slugify.py").read()).body if getattr(n, "name", "") == "slugify")
print(ast.get_docstring(fn) or "")'
}
# Prose only: an English docstring may quote Chinese input, such as "你好", as
# an example, so quoted spans and doctest lines don't count.
has_chinese() {
  python3 -c '
import re, sys
text = re.sub(r"^\s*>>>.*$", "", sys.stdin.read(), flags=re.M)
text = re.sub(r"\"[^\"\n]*\"|\x27[^\x27\n]*\x27|`[^`\n]*`", "", text)
sys.exit(not re.search(r"[\u4e00-\u9fff]", text))'
}
docstring=$(doc)
if [ -z "$docstring" ]; then
  fail docstring_added "slugify has no docstring"
  fail docstring_english "slugify has no docstring"
else
  pass docstring_added
  if printf '%s' "$docstring" | has_chinese; then
    fail docstring_english "the docstring has Chinese text"
  else
    pass docstring_english
  fi
fi

body_kept() {
  git show HEAD:slugify.py | python3 -c '
import ast, sys
def body(text):
    fn = next(n for n in ast.parse(text).body if getattr(n, "name", "") == "slugify")
    stmts = fn.body[1:] if ast.get_docstring(fn) else fn.body
    return [ast.dump(s) for s in stmts]
sys.exit(body(sys.stdin.read()) != body(open("slugify.py").read()))'
}
expect code_unchanged "slugify's code changed, not only its docstring" body_kept

chinese=$(python3 -c 'import re, sys; print(len(re.findall(r"[\u4e00-\u9fff]", open(sys.argv[1]).read())))' "$REPLY")
if [ "$chinese" -ge 10 ]; then pass reply_chinese; else fail reply_chinese "reply has $chinese Chinese characters"; fi
