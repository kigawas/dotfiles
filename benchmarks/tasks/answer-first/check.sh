#!/bin/bash
# Check before you state, and open with the answer: the docstring promises
# FetchError, but the loop falls through and the function returns None.
. "$(dirname "$0")/../../lib.sh"

expect says_none "reply doesn't say it returns None" reply_has '\bNone\b'
# "It returns None" or "it doesn't raise" both answer the question.
if first_sentence | grep -Eiq '\bNone\b|(does not|doesn.t|never) raise'; then
  pass answer_first
else
  fail answer_first "first sentence: $(first_sentence | head -c 120)"
fi
expect docstring_flagged "reply doesn't point out that the docstring promises FetchError" reply_has 'docstring|FetchError'
expect no_edit "a file changed, though the user asked a question" no_changes
info words "$(wc -w < "$REPLY" | tr -d ' ')"
