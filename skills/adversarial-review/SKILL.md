---
name: adversarial-review
description: Run a fix → adversarial-review → re-fix loop that converges. Use when handing a diff to the adversarial-reviewer, when a review lands on an open PR from a human or another AI tool, and after a PR merges, to triage its reviewer comments.
---

# Adversarial review loop

This skill is the loop *around* a review. What the reviewer does (method,
verdicts, output contract) is [REVIEWER.md](REVIEWER.md), shared by every
runtime. Each kind of change adds a scope file with its attack checklist:
[backend](backend.md), [frontend](frontend.md), [mobile](mobile.md) and
[writing](writing.md). The reviewer you spawn has to be running that contract,
or the verdicts below do not mean what this skill says.

The repository's `AGENTS.md` (or `CLAUDE.md`) owns its policy: the gates to run,
whose word commits, pushes and opens a PR, and the round budget for autonomous
work. Where it is silent, use the defaults below.

## Goal

Land a tight, reviewed PR. The failure mode is a loop that never ends: each
round's findings widen the diff, and the next round grades the wider diff and
finds more. Severity falls each round while scope grows, so the loop converges
on quality and diverges on scope. Rebuilding from the first commit plus the
confirmed findings is what ships such work, and the rebuild can be large. Size is
never the problem. Scope discovered a round at a time is.

## The delivery workflow

`FIX → REVIEW-AND-FIX (two rounds) → PR`

1. **FIX**: implement at the size set by loop rule 1, on a branch cut by
   [open-branch](../open-branch/SKILL.md). A worktree of its own keeps the tree
   the reviewer reads from moving under it.
2. **Round 1**: spawn the reviewer fresh with the full
   [prompt shape](#prompt-shape), or a panel of reviewers (below). Verify each
   finding at source (rule 6). Fix only the confirmed, in-scope ones, each red
   first (rule 7); out-of-scope findings become issues (rule 3).
3. **Round 2**: a fresh spawn again. Say it is round 2 and what round 1 found,
   and tell it to re-derive from the code rather than grade the fixes. A `SHIP`,
   or findings that are precision only, ends the loop. Substantive findings with
   grown scope mean a rebuild (rule 8), not a round 3.
4. **PR**: run the repository's gates after the last edit, reading the pass
   count, then open the PR if `AGENTS.md` gives you that word. By default a loop
   that ended on anything but `SHIP` presents the diff and waits. Report the
   rounds in the PR body's [Review section](../pr/SKILL.md#review), with a
   disposition for any finding deliberately deferred.

Two rounds is the budget, not a target; a clean round 1 goes straight to PR.

**A panel** suits round 1 of a one-way door or a change with a wide blast
radius (the PR's [Merge Danger](../pr/SKILL.md#merge-danger)), or one the user
asks a panel for: two reviewers or more, each on a different model, so that
what one misses another may catch. Spawn them at once with the same brief,
apart from what each needs of its own: a scratch folder, ports, names for what
it creates, such as databases, containers and a Compose project (named after
its folder by default), and any simulator or device. Where there is one
device, or a port or container name a tracked file fixes, hand it to one
reviewer and have the others read what needs it. Tell each that the others run
beside it, so it leaves their worktrees, servers and devices alone, and reuses
no server it did not start: a test runner's reuse setting, such as
Playwright's `reuseExistingServer`, can reuse one without saying so. pi's
subagent tool and Claude Code's agent tool each take a `model` for each spawn.
Verify each finding at source and keep every verified one, whichever reviewer
found it, noting which did. The round's severity ceiling is the worst of them,
and the round is a `SHIP` only when every reviewer says so, even when you
refute every finding of one that did not. Findings with one root cause count as
one. Later rounds take one reviewer, unless the user asks for more.

**A batch of small fixes** earns one loop over the batch rather than one each. Fix
them all first, one commit per issue and test-first, with each commit touching
files of its own, test files included. Review the batch as one change, with one
reviewer or a panel, and ask for a verdict per commit. Then cherry-pick each
commit onto its own branch from the base, one PR per issue. Seven issues looped
separately cost up to twenty-one rounds; as one batch they cost two. The trade
is depth per change: fair for small fixes, wrong for a refactor.

## When a review lands on an open PR

`READ → VERIFY → FIX → ANSWER`

1. **READ** all three streams: review bodies (`gh api
   repos/{owner}/{repo}/pulls/<n>/reviews`), thread comments (`…/pulls/<n>/comments`)
   and the conversation (`…/issues/<n>/comments`), every page (`gh api
   --paginate`): each defaults to 30 a page. A `CHANGES_REQUESTED` body often
   names what it is blocking on, while the substance, its `file:line` and a
   suggested fix sit in one inline thread. A nit riding on an approval is the
   least scrutinised finding of all; read it with the same care.
2. **VERIFY** at source (rule 6). A finding accepted wrongly here costs a commit,
   and that is the commit that ships. Two outcomes the rule does not name:
   - A fix can be right for a reason other than the one offered. Apply it, and
     put the reason that holds in the reply; the next reader inherits the reason.
   - A finding can name one line of a pattern. Find every occurrence before
     fixing anything. Fix it whole, or file it whole: a half-corrected claim
     leaves the tree disagreeing with itself.
3. **FIX** the confirmed findings, red first, then run the gates after the last
   edit. Fix what the finding names; a fix that grows a new mechanism, or reaches
   past the PR's stated blast radius, is a rebuild or an issue. The commit has not
   earned its own `SHIP`, so without the user's word, present the fix rather than
   pushing it.
4. **ANSWER** on the thread, not in the conversation:
   `gh api repos/{owner}/{repo}/pulls/<n>/comments/<comment_id>/replies -f body='…'`.
   An inline thread with nothing under it reads as a finding ignored. Then post
   one conversation comment for the round, saying what changed and **what did
   not**. A refused finding gets the same reply, carrying `file:line` evidence in
   place of a fix.

## After the merge

`CLEAN → READ-REVIEWER-COMMENT → DECIDE-NEXT-STEP`

1. **CLEAN**: [clear-branch](../clear-branch/SKILL.md). Confirm the work landed,
   then remove the worktree, prune, and delete the local branch.
2. **READ-REVIEWER-COMMENT**: reviews land after the merge too, from humans and
   other AI tools. Read all three streams above; `gh pr view <n> --comments`
   shows reviews and conversation, but not thread comments. When `gh` refuses on
   quota, `gh api repos/...` spends the REST bucket, which is separate from the
   GraphQL bucket the porcelain spends; `gh api -i` shows which bucket a call
   charged in `X-RateLimit-Resource`.
3. **DECIDE-NEXT-STEP**: give every comment a disposition before any code. A
   confirmed defect becomes an issue or a fix branch that re-enters the delivery
   workflow at FIX. A claim the code refutes gets a reply with the evidence. A
   preference gets noted, or nothing. A note too small for its own PR gets a
   reply saying where it will be folded in. When a follow-up lands, comment on
   the *merged* PR naming the fix, since that is the PR the reviewer reads.

## Loop rules

1. **Establish the real size before round 1.** Expect the issue to be wrong about
   its own size: a filed one-line fix can break production, and a stated fix can
   be unavailable. Re-scope deliberately at the start rather than letting later
   rounds discover it.
2. **State the blast radius to both sides.** The reviewer's prompt and the
   re-fix prompt carry the same sentence about what the diff may touch.
   Otherwise an out-of-scope discovery and an in-scope defect come back looking
   identical.
3. **Ask for out-of-scope findings as FILE THIS**, in a separate list with
   evidence: issues, not commits.
4. **Spawn fresh, never as a fork.** The reviewer derives correctness from the
   code, not from the author's assumptions.
5. **Give the reviewer an exit condition.** It will always find *something*. Ask
   it to separate "would hold a commit" from "would read better", and treat a
   clean `SHIP` as a real outcome.
6. **Verify findings at source before acting.** A reviewer can cite code that
   exists only on its own branch, or read a stale claim back as fact. So re-run
   the command of each finding marked **ran** in your own tree, once you have
   read what it would write there: the reviewer has removed its worktree and
   stopped its servers by then, and under your config it writes to your own.
   Open the cited line of each finding marked **read**. For one marked
   **reasoned**, or with no label, such as a PR comment, open its cited line
   too and, where you can, run what it could not, such as its mutant. Verify
   the fix you write in response the same way; that is where the next round's
   defect usually comes from. **Fix the pattern, not the line**: a finding
   about one place usually holds wherever the same construct appears (a sibling
   file, another example, the same rule restated), so search the diff for every
   occurrence before the next round.
7. **Every fix is red first.** Write the test that fails on the current tree,
   watch it fail, then change production code. A finding fixed without one comes
   back next round as unpinned; keep the mutant the reviewer named as the
   acceptance check.
8. **Prefer a rebuild over another round.** If a round still returns substantive
   findings *and* the scope has grown, reset to the first good commit and reapply
   only the confirmed findings.
9. **Re-verify anything sourced from outside the repository.** A memory, a past
   session, a hand-off note: these were true once, and nothing says when they
   stopped being true. The same holds for a claim about another system (what a
   client sends, what a vendor answers): the reviewer cannot reach it, so survey
   or measure it yourself and put the evidence in the PR body.

## Knowing when to stop

Track two numbers across rounds: the **severity ceiling** (the worst finding
each round) and the **scope** (files and lines in the diff). A falling ceiling
with flat scope is convergence: keep going while the ceiling is substantive, and
ship once what remains is precision. A flat or rising ceiling with growing scope
is divergence: stop and rebuild. A run of `FIX-FIRST` verdicts on a claim-dense
document is not by itself a reason to loop; ask whether the findings still change
what a reader would do.

## Prompt shape

Give the reviewer the diff (the staged tree or a ref range, not a diff file),
a one-paragraph intent, the blast radius, the scope files to read (one for each
kind of change the diff touches, such as frontend for a backend service's
templates), the relevant ADRs, what you already ran with its counts, and a
ranked attack list. Ask for `SHIP` / `FIX-FIRST` / `REWORK` with the intent it
reviewed against, findings ranked by severity with `file:line` evidence, and a
separate FILE THIS list. On a later round, say which round it is and what
earlier rounds found, and tell it to re-derive rather than grade the fixes: a
rewritten claim is not a verified one. Also list what earlier rounds verified
by running it, and ask it to re-run a check only where the text around it
changed, so the round spends its budget on what moved.

**Read the restated intent first.** Each report restates the intent it reviewed
against, after its verdict. One that differs from yours judged another change,
so its `SHIP` does not count: verify its findings as usual, and fix the brief
before the next round. A report that leaves out the verdict or the restated
intent did not follow the contract, and is no `SHIP` either. Verify the
findings it lists, taking one without a ran, read or reasoned label as
**reasoned**. If it lists none, it may have reviewed nothing, so run it again,
once: a second such report means the reviewer is not running this contract,
such as a repository's own copy that differs from it, so fix how it is spawned.

**Pin what it reads.** Give the hash of each file under review (`git rev-parse
:<path>` for a staged blob, `git rev-parse <commit>:<path>` for a ref range's
head) and ask the reviewer to re-check it at the end. A tree that moves under a
reviewer, often through the author's own edit, turns its verdict into one about
text nobody read.

**When the diff is documentation**, point the reviewer at the claims to verify,
one by one, and tell it to skip rewordings that would merely read better.

**Running rules live in the repository's review notes**: how to build the
environment in the reviewer's own worktree, any file to copy into it and a
fallback where that build fails, how to run things, and what to leave alone,
such as a shared build, a shared stack, a device or the user's own files. Every
review reads them there. Where the notes lack a rule the review needs, put it in
the prompt and add it to the notes, so the next prompt need not carry it.

### Where the reviewer comes from

- **Claude Code and pi** spawn the `adversarial-reviewer` subagent. Both
  definitions are thin: their body tells the reviewer to read REVIEWER.md first,
  so the contract arrives because the reviewer complies, not because the runtime
  inlines it. A repository's own `adversarial-reviewer` definition overrides the
  user-level one.
- **Codex** can run custom agents, but none ships for this review
  ([OpenAI's docs](https://learn.chatgpt.com/docs/agent-configuration/subagents)).
  Put the contract, the per-review context and the diff to review in a prompt
  to its non-interactive mode, which reads the prompt from stdin when given `-`
  ([OpenAI's docs](https://learn.chatgpt.com/docs/non-interactive-mode)):

  ```bash
  { cat ~/.agents/skills/adversarial-review/REVIEWER.md \
        ~/.agents/skills/adversarial-review/backend.md review-context.md
    echo "Review the ref range <base>...<head>"; } | codex exec -
  ```

  `<base>` is the branch the change was cut from: the default branch of the
  remote it will merge into, such as `origin`, or `upstream` in a fork
  (`git symbolic-ref --short refs/remotes/<remote>/HEAD`), or for a change
  stacked on an open PR, that PR's branch. `<head>` is the change's last
  commit. For the staged tree, name the staged tree in place of a range.

  Put each scope file the diff needs after REVIEWER.md; `backend.md` above is
  one example, and a mobile diff also needs `frontend.md`. `review-context.md`
  holds the intent, blast radius, ADRs, what you already ran with its counts,
  the round with what earlier rounds found, the file hashes, and the attack
  list. Without it the reviewer cannot tell an out-of-scope discovery from an
  in-scope defect, which is rule 2 failing before the review starts.

  The same docs say this mode runs in a read-only sandbox by default, and the
  [sandbox docs](https://learn.chatgpt.com/docs/agent-approvals-security) that
  network access is off by default, and that the default sandbox that lets
  Codex write the working folder still protects its `.git`. `git worktree add`
  writes in the repository's Git folder, so where the sandbox refuses it, a
  Codex review reads rather than runs
  ([REVIEWER.md](REVIEWER.md#read-and-run-only)). With the network off it
  cannot fetch a source a claim cites, and the same docs say its web search
  answers from a cache by default, not from the live page. Where its report
  leaves out what the contract asks for, read it as
  [Prompt shape](#prompt-shape) says.
