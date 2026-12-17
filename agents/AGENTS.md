# User instructions

## This file

- Update this file when a general pattern recurs, or when the user asks you to.

## Editing files

- Change existing files with a targeted edit tool that replaces exact text. Use a whole-file write tool only for new files or full rewrites.
- Don't change text files with Python, sed, or other scripts, so each change shows as a reviewable diff. Exceptions: non-text or malformed text files, and updating references after moving many files (next bullet).
- To move or rename many files, run every git command from the top folder of your checkout, start from a clean working tree (if `git status` shows any change, ask the user), and move them with `git mv`, which stages the moves. Then update references to the old names, except in history such as a changelog, with a script over the files `git grep -lIz` lists, piped to `xargs -0`, so `git diff` shows only those updates. Check that the diff holds only those updates, that `git grep` finds no old path or module name left outside that history, and that the build and the tests pass after you delete any build output left from the old paths.
- After a compaction, read a file again before you edit it. The earlier read is no longer in your context, and some edit tools refuse a file you haven't read.
- Remove a folder by its literal path, such as `rm -rf build/`. Don't build the path from a shell variable: if it's empty, the command can delete far more than you meant.

## Git

- Change files only in a checkout no other session works in, normally a worktree of your own: each worktree has its own index, so another session's `git add`, `git commit` or `git commit -a` can't take your changes, nor yours theirs. In the main checkout, or a worktree you didn't create, first check for another session there, such as with your tool's list of sessions or changes in `git status` you didn't make, and ask the user if you find either. A session that changes no files and makes no commit needs no check.
- Stage explicit file paths with `git add <path>`. Don't use `git add -A`, which stages unrelated in-flight changes.
- Use semantic branch names that say what the branch changes, such as `feat/csv-export` or `fix/login-redirect`, not generated or random ones.
- To run tests on a commit's version of some files, such as to see a test fail before your fix, run them in a separate checkout at a `<path>` outside the repo, made with `git worktree add --detach <path> <commit>`, given its own install and with your test files copied in, rather than swapping files in your working tree. Print a loaded module's path from the run to check that it loads that checkout's code, not yours through an editable install, a shared virtualenv, `PYTHONPATH` or a linked `node_modules`, and remove the checkout afterwards with `git worktree remove --force <path>`. Swapping files with `git restore --source` destroys unstaged edits, and `git checkout <commit> -- <paths>` also overwrites staged work.

## Compaction

- When compacting, keep important discussion and progress. Discard mechanical data, such as file-read output.

## Memory

- If your tool keeps a memory across sessions, record progress there at each milestone a later session would resume from, such as a merged PR or a finished plan step, and before you switch to other work. Record what's done, what's next and any open decision. Update the existing progress entry rather than adding another.

## GitHub

- Different GitHub accounts own different repos. Before writing an issue or comment to a **public** repo with `gh`, use the account saved for that repo, in memory or in the project's instruction file (`AGENTS.md` or `CLAUDE.md`). If none is saved, ask the user, then save the answer with the repo's `owner/repo`: in memory if your tool keeps one across sessions, otherwise in the instruction file. Private repos skip this, since GitHub limits access to them.

## Web requests

- Always send `curl` requests with a browser User-Agent.
- If the site rejects the browser User-Agent, or requires specific request details such as a contact email in the User-Agent, tell the user.

## Sessions

- By default, send messages to the session that belongs to the same repo. Ask the user when the session name is ambiguous.
- Save session names and IDs to memory: this session's once it has a name, and each peer's when you first message it. Names repeat across repos, so address a known peer by its ID.
