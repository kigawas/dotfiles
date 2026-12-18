---
name: in-parallel
description: Run non-overlapping jobs in parallel subagents, each in a worktree of its own, then check, commit and review each job as it finishes. No PR until asked.
disable-model-invocation: true
---

# Running jobs in parallel

Subagents write the code; the main session plans, checks and commits. Each
subagent runs only its own job's unit tests, since several full builds at once
starve the machine and fill its disk. The main session runs the full checks,
one job at a time, commits each job that passes, and then has it reviewed. It
edits no file in a job's worktree itself: every change goes through that
job's subagent. Nothing is pushed and no PR opens until the user asks.

`PLAN → LAUNCH → GATE → REVIEW → REPORT`. PLAN and LAUNCH run once. Each job
then goes through GATE and REVIEW as its subagent finishes, while the others
keep working.

The repository's `AGENTS.md` (or `CLAUDE.md`) names its full checks, how to run
one module's tests, and its commit format. Where it names no way to run a
module's tests without the full build, ask the user before launching.

## The state record

A run outlives the session's context: compaction drops detail, and when a usage
or rate limit runs out, every agent stops where it stands, the main session
included. Keep the record where your tool keeps notes across sessions: the
base commit, the free-space floor and the job table, then one line per job:
its phase, each agent at work on it and how to resume that agent, its last
commit, its review round and verdict, any question open with the user, the
services and ports it started, and what its worktree holds beyond that commit.
Update it at every step below, before you report the step.

To resume a stopped run, read the record, then each worktree's `git status`: a
step cut short can leave a change half made, such as a break put in to watch a
test fail. Resume each stopped agent rather than launching a new one. Where one
cannot be resumed, launch a fresh one with its brief and that status. Tell a
fresh subagent that the unstaged part may hold such a break, or code not yet
staged, and which services the record lists for its job; a fresh reviewer runs
its round again once the stopped one's worktrees are removed. Run again any
check that was cut off, once none from the stopped session still runs.

## PLAN: the job table

Write one row per job, show the table to the user, and launch on their word.
Each row names:

- **the job**: what it changes, and its acceptance items, by which its
  subagent can tell it is done;
- **the paths it owns**: the files and folders it may change, its tests
  included. No path appears in two rows;
- **its seams**, the public boundaries its tests work at, which the user's go
  confirms for [writing-tests](../writing-tests/SKILL.md), since a subagent
  cannot ask; and **its unit tests**, the narrowest command that covers its
  paths, such as `cargo test -p <crate> --lib` or `./gradlew :<module>:test`;
- **its branch**, named for the change, and **its worktree**, a sibling of the
  main checkout such as `../<repo>-wt-<n>`.

Some files belong to no job, because any job's change can reach them:
lockfiles, a manifest that lists every module (a workspace `Cargo.toml`,
`settings.gradle`, a version catalog), a list that every job adds to (a
`mod.rs`, a routes table), committed generated files, and anything numbered in
sequence, such as migrations. These are where two jobs that each pass on their
own conflict once both land. A job whose work needs one stops and reports; then
decide with the user whether one job owns it or those jobs run one after the
other.

Each worktree keeps its own build output. Take the size of one full build from
the notes your tool keeps across sessions. Where they lack it, measure it once,
as the size of the build output in a checkout that has built, and save it
there. That size is the floor of free space. Before launch, 20 GB or more free
is enough for most runs. With less, check that free space covers the floor
plus three builds per job, one for its worktree and two for its review, which
builds at the diff and at its base; where it falls short, tell the user before
launch. The floor goes in every brief and holds for your own checks: an agent
that sees less stops and reports, and so do you, to the user.

## LAUNCH

Run [open-branch](../open-branch/SKILL.md)'s FETCH once and note the commit
`origin/<default>` is at: it is each review's base. Then run its CUT for each
row, and check that each branch starts at that commit, since another session's
fetch can move the ref between cuts. Reset a new worktree that does not with
`git -C <worktree> reset -q --hard <base>`. Launch one writing subagent per row
in the background, each as its own launch, so each one's end reaches you on its
own. If the user caps how many run at once, start the next row as one
finishes.

Start each subagent in its worktree. Where the tool starts it in the session's
folder instead, tell it to put `cd <worktree> &&` in front of every command and
to edit by absolute path. Where the tool asks before an edit outside the
session's folder, have the user allow the worktrees before launch.

The subagent inherits nothing from this session, so its brief carries all of
this:

- the job, the paths it owns, its seams, the worktree's absolute path and the
  base commit;
- open-branch's INSTALL in the worktree, with services and ports of its own,
  since the other jobs run tests at the same time; then PROVE, running the job's
  unit-test command only;
- the work itself, test-first ([writing-tests](../writing-tests/SKILL.md)),
  changing only the paths it owns. A change it needs anywhere else, a seam its
  row lacks, or a bug it finds outside the job, it reports rather than makes;
- its unit-test command as the only check it runs, in place of the whole suite
  that writing-tests runs after the green. The full build, the full suite and
  integration tests belong to the main session;
- what it leaves alone: other worktrees and sessions, processes it did not
  start, and GitHub or any other shared service, which it may only read. A
  command that stops a shared process, such as `./gradlew --stop`, stops every
  session's builds;
- the free-space floor;
- the hand-off: its files formatted as the repository's formatter leaves them,
  staged by name, and nothing committed; and a commit message drafted at the
  end of its report;
- a final report: each acceptance item done, with the test that pins it, or
  left and why; each new test and what it broke to watch the test fail; each
  decision it made, with the alternatives; its checks with their counts; and
  for each claim, whether it ran, read or reasoned it.

## GATE, one job at a time

When a subagent reports, its worktree passes to the main session until a
hand-back gives it back. One writer holds a worktree at a time, so a hand-back
waits until the job's GATE pass ends and its subagent has reported. A subagent
that ends without the hand-off, or with the job unfinished, gets one hand-back
as in step 5; a second such end stops the job. One that stopped on a shared
file or at the free-space floor goes to the user instead.

1. **Read** the staged diff (`git -C <worktree> diff --cached`) against the
   report and the job's row. Check that
   `git -C <worktree> status --short --untracked-files=all` lists nothing but
   staged changes, each with a blank second column, and, outside the paths the
   row owns, files that INSTALL or a build wrote, so the checks build what gets
   committed. Anything else it lists, a path the row does not own, or a change
   the report does not explain goes back to the subagent (step 5).
2. **Ask the user** about each decision in the report that is theirs to make,
   such as one the issue or an ADR leaves open. GATE and REVIEW go on without
   the answer. The change an answer calls for goes back as in step 5 and comes
   through GATE as a commit of its own, reviewed as REVIEW says.
3. **Run the full checks** that `AGENTS.md` names, as
   `cd <worktree> && <check>`, once free space is above the floor, and note the
   tree under check, from `git -C <worktree> write-tree`. Run them as a
   background job where your tool has one, so other subagents' reports still
   reach you, and run one job's checks at a time: a job that finishes during
   another's checks waits for them. Read the counts, not just the exit status.
   If `status` then lists a change the checks made to a tracked file or inside
   the paths the row owns, as a formatter can, the job goes back (step 5).
4. **Commit** a job that passes, in its worktree, with the drafted message
   once you have read it against the diff and the repository's format. Then
   check that `git -C <worktree> rev-parse 'HEAD^{tree}'` prints the tree step
   3 noted. Where a hook changed it, run step 3 again on the commit before its
   review. A hook that refuses the commit sends the job back (step 5), never
   past the hook; a signing failure goes to the user.
5. **Hand back** a job that fails: resume its subagent with the failing
   output, so it keeps what it learned. Where the tool cannot resume a
   finished subagent, launch a fresh one with the brief and the output. Its
   fix comes back through GATE. A job whose fix fails again stops: report it
   with the output.

## REVIEW, at most two rounds

Review each committed job with
[adversarial-review](../adversarial-review/SKILL.md)'s reviewer and prompt
shape, in the background, while GATE moves on to the next job. Name the range
by hash, `<base>..<commit>` with the job's last commit, since a hand-back can
move the branch while the round runs. Add to the brief: the full checks passed
at that commit, with their counts, so it does not run them again; other jobs
build and are reviewed beside it, so it runs only the tests its attacks need
and leaves the other worktrees and their services alone; and the free-space
floor. Like the subagents, it stops no shared process, such as a build daemon
(`./gradlew --stop`), even one its own build started. Its FILE THIS items go to
the report, not to an issue. A commit that lands after a round's range, such
as a decision's change or a fix the user asks for, goes to round 2 if the job
has not started it and has not stopped; otherwise the report marks it
unreviewed.

- **`SHIP` in either round, or findings that are precision only**: the job is
  done. Its remaining findings go into the report, and are fixed, through the
  subagent and GATE, only at the user's word.
- **Round 1 `FIX-FIRST`**: read each finding's cited lines at the round's
  commit, and hand back as in GATE step 5 each one they do not refute and
  every one marked ran, with the commands the reviewer ran and any mutant it
  named. The subagent reproduces each finding before it fixes it, red first,
  and reports any it cannot, with what it ran. The fix comes through GATE as a
  new commit, so round 1's commit stays the one it reviewed. Then run round 2,
  fresh, and name in its brief each finding left unfixed, and why. Where
  nothing was fixed, round 2 reviews round 1's commit again.
- **Round 2 with findings beyond precision, or `REWORK` in either round**: the
  job stops. Report its findings, and run no further round unless the user
  asks.

Keep each branch on its base until the user asks for its PR, even when
`origin/<default>` moves: a rebase replaces the commits the reviews read.

## REPORT

Once every job is done or stopped, report one row per job: its branch and
worktree, its commits, its checks with their counts, each round's verdict, its
open findings and any question still open with the user. Then list each
round's FILE THIS items and the bugs the subagents found outside their jobs.

Leave every worktree, branch and service in place. Pushing, PRs and cleanup
wait for the user: then [pr](../pr/SKILL.md) for each branch, and
[clear-branch](../clear-branch/SKILL.md) once it merges. The jobs were checked
apart: say so in the report, and run a branch's full checks again after any
rebase.
