---
name: task-run
description: Apply exactly one task from TASKS.md through the full cycle - the question and acceptance-criteria gate (one owner sitting for each pull request, at its first task), the pull request's branch, the in-progress mark, the tests (written and seen to fail), the implementation to green on the task's model (inline or in a subagent), a self-check of the tests that the owner approved at the start, the review, the gates, the size check, the commit, the draft or ready pull request and the session log. Then take the next frontier task, and stop only when the owner is necessary. Use when the user says "do TASK-3", "next task", "continue the plan", or approves a task for implementation.
---

# task-run

Apply one task at a time. Do not put several tasks into one review. This cycle
exists to prevent that failure.

**Do not stop until the owner is necessary.** When you log a task, take the next
frontier task and run its cycle in the same turn. The owner sits one time for
each pull request, at the start, at its first task (step 0). After that, stop
only at a hard stop or when the frontier is empty. The hard stops are:

- criteria that are still 📋;
- a new question;
- a test that the sitting did not approve;
- a gate that fails and that you cannot fix;
- a reviewer blocker that is not resolved;
- a 🙋 row;
- a merge.

Say in one line which task you start. Do not end a turn with "should I start the
next one?".

The one exception is `pullRequests.parallel: true` in `.claude/workflow.json`.
With this value, one task for each **independent** pull request can run at the
same time. See [Parallel pull requests](#parallel-pull-requests). Each pull
request still runs one task at a time, and each task still gets its review alone.

The plan's `TASKS.md`, `QUESTIONS.md` and `PROGRESS.md` are in the plan dir. The
**Where plans live** section of the `plan-start` skill finds that dir. The dir
can be an Obsidian vault outside the repo.

When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE:
follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style.
With any other value, keep the plain style and tell the owner one time that the value is not known.

## The cycle

```
0. The gate. At a pull request's first task, the sitting: its questions, then
   every task's test table, in one message ──► approved? the rest runs through
1. Work on the pull request's branch, never the default branch
2. Mark the row 🔄 in PROGRESS.md
3. Red: the task's model writes the tests, nothing else - inline or spawned
   compare with the approved table ──► new or changed test? stop, ask on it
   run them ──► each must fail, for its criterion's reason
4. Green: the same writer implements until they pass, the tests untouched
5. Self-check: approved tests unchanged, the Test changes check ──► alert? stop
6. Run the gates                ──► any fail? fix, re-run
7. Stage, check the pull request's size ──► over the guide? add a reading order
8. Draft the commit message, commit
9. Push. The first task opens the pull request as a draft; the last marks it ready
   after the review ──► blocking? fix red to green, review once more
10. Mark ✅ and append a session-log entry naming the hash and the pull request
```

The session that runs this skill controls the cycle. It owns the gate, the
owner's approvals, the commit and the pull request. The task's model writes the
tests and the code. For ⚙️ and 🔧, the session writes them inline when it
already runs on that model. For 🧠, and for each change of model, a subagent
spawned on that model writes them. Never ask the owner to change the model of
the session.

The work starts from the specification. The owner agreed the acceptance
criteria of the pull request at plan time. The tests come from those
criteria, and the implementation comes from the tests. Each step answers to the
step before it.

The owner decides one time for each pull request, before any of its code
exists. At step 0, the sitting settles its questions and approves the tests of
each task. The code gets its check from the independent `pr-reviewer` at step 9
and from the inline pointers that the reviewer leaves. The pointers go on the
spots that most need the attention of the owner.

## Step 0 - the gate

First, find the pull request of the task. Its acceptance criteria in `TASKS.md`
must show `✅ agreed`. If they are still 📋 in discussion, **stop**: the tests of
the task then have no source. Give the open criteria to the owner. Discuss them
until the owner agrees, as `plan-start` step 7 does. Then mark them agreed and
log it.

**The sitting.** At the first task of the pull request, send one message to the
owner. First, give the open questions of each task in the pull request, each
with its recommendation. Then give the test table of each task, from the tests
that `TASKS.md` names for that task:

| Test | Covers | Why it matters |
| ---- | ------ | -------------- |
| `it("refuses the sixth failed login within a minute with 429")` | AC-1 | Pins the threshold |

- **Why it matters** gives, in a phrase, the regression that the test catches.
  If you cannot justify a test in this way, the test does not belong in the
  plan.
- A **changed** test gives what it asserted before and why that changes.
- An agreed criterion with no test, or a test with no criterion, is a gap. Say
  so. A task that declares No new test gives the reason.

If an answer changes a test, put that row to the owner again. Log the approval
with its provenance. After that, the later tasks of the pull request go through
this gate directly. The exception is a question that came after the sitting:
put that question alone.

For each question, do the action for its state in `QUESTIONS.md`. The sitting
is the only time to raise these questions. That is why you did not raise them
before.

| State                              | Do |
| ---------------------------------- | -- |
| Already answered                   | Continue. Never ask again: the owner possibly gave the answer some turns before, without a request. If the heading or the status table still shows ⬜, change it to ✅ first |
| Unanswered                         | **Stop.** Put it to the owner with its recommendation. Mark the question row and the task row 🚧. Wait |
| Answered, but you are still unsure | **Stop.** Mark 🚧. Say exactly which part is not yet decided |

**An unanswered question blocks its task.** Wait for the owner. The
recommendation exists so that the owner can answer with one word. That is its
only function.

Each decision that this ledger records is a decision that a person really made.
The gate exists to protect that property. If the agent closes a question
itself, each later reader thinks that the question is settled. The record then
shows an agreement that did not occur.

The last row is as important as the middle row. An answer is not yet an answer
in these conditions:
- it is ambiguous;
- it assumes something that the plan did not assume;
- it opens a case that nobody considered.

If you resolve such an answer by
inference, the plan silently becomes a different plan. Ask again: the cost is
one message.

When you put a question to the owner, explain the recommendation. Do not give
only its name. Explain:
- why it wins, and why the alternatives lose;
- what each option looks like in practice: the copy, the payload, the row;
- what it costs;
- how to reverse it.

If you give only the option labels, the owner must ask again what they mean.

After the explanation, collect the answers through `AskUserQuestion`, as
`plan-start/grilling.md` tells. Put the recommended option first, with
`(Recommended)` after its label. One call has a maximum of four questions; send
the remaining questions in a second call. A question with an open answer stays
in the text. If the tool is not available, the owner answers in the reply. In
the sitting, the test table stays text: the owner approves it in the reply.

When the answer arrives, record it with its provenance. Then change the
question to ✅ immediately. Do this in three places: its heading marker, the
status table in `QUESTIONS.md` and its `PROGRESS.md` row. A partial answer goes to 🚧 in all
three places. Do this before you do anything else with the answer.

When you put a ⚠️ question to the owner, give the consequence first, before the
options. "Answering B means any authenticated user can fetch another user's
invoice by ID" is the sentence that the owner needs. The list of options comes
after it.

A block stops the task, not the session. Each ⬜ task with settled blockers is on
the **frontier**, and you can take it instead. Say which row you take and which
blocked row you skip. Do not change the order of the ledger. A new order hides
the fact that something is blocked.

### When the question is a knot

Sometimes a blocked task does not wait for one decision. It waits for a tangle
of decisions, where no single answer has a meaning alone. Do not send a knot
through the gate one question at a time: that is the wrong shape. Each answer
then arrives without the context of the others. The owner must then decide the
first answer again after the owner hears the third question.

Call the knot what it is: a design problem, not a decision. Recommend a design
session before the plan continues. That session is the grilling from
`plan-start` step 3, but only on the knot. Then record what the session settles
as answered entries with their provenance. If the shape changed, plan the
affected tasks again.

### When a decision should outlive the plan

The plan folder is gitignored or outside the repo. Keep a decision in the
repository if it meets all three of these conditions:
- it is hard to reverse;
- it is surprising without context;
- it is a genuine trade-off.

Such a decision must not stay in a file that is lost with the project folder.

`.claude/workflow.json` `decisions.adrDir` gives the location. Write the
decision there as part of the commit of the task. In the session log, write
where it is. If the repo has no such location, say so one time, at the time of
the decision. The owner can then choose to keep it in a different location.

## Step 1 - the branch

Each task goes on its **pull request's branch**, the branch that its `TASKS.md`
section names. Never put a task on the default branch. Commits get to the
default branch only through that pull request, after the owner reviews and
merges it.

- The first task of the pull request creates the branch from its base. The base
  is the default branch, or the branch of the pull request that it depends on,
  if that pull request has not merged yet. Then the review shows only the diff
  of this pull request.
- Each later task checks out the existing branch and adds its commit on top. If
  the remote already has the branch, pull first.

The branch name is the name that the plan gave. It already contains
`pullRequests.branchPrefix`. If the plan could not fill a `{ticket}`, that is an
open question for this step. Do not push it as a placeholder.

When `pullRequests.stack` names a tool and the pull request is on a stack, the
tool opens the branch on top of the branch below it. Use `gt create`,
`git town append` or the commands recorded for the tool, not
`git checkout -b`. Then the tool knows the chain that it must restack.

Use one branch for each pull request and one commit for each task.

Before the first task of a pull request, examine each 👀 row in `PROGRESS.md`.
Find the owner comments or reviews that `/review-feedback` did not log yet. Use
one `gh api` GET for each pull request. The "Look here:" pointers of the
workflow do not count. If you find any, name the pull request and offer
`/review-feedback <pr>` first. This is an offer: if the owner does not accept
it, continue.

## Step 3 - red: the tests

The value of the tier in `.claude/workflow.json` `models` sets the model of the
writer. If you apply a task on the wrong model, record a deviation in the
session log. Record it also when the diff is correct.

**Inline**: for a ⚙️ or 🔧 task, when the session already runs on its model. The
session writes only the tests, with no production code. It uses the same brief
as the spawn prompt: the task's Files, and the critical-logic sites and the
business rules that it must flag. Then it runs the tests as below.

**Spawn**: for a 🧠 task, or for each model mismatch. Spawn a `general-purpose`
subagent with `model` set to the value of the tier. Its prompt must be complete
in itself, because the subagent sees nothing of this conversation. The prompt
contains:

- the full entry of the task from `TASKS.md`;
- the agreed acceptance criteria that the task covers;
- the answered questions that the task depends on, with their decisions;
- the rules in the repo's `CLAUDE.md` that apply to the change, its test
  conventions first;
- for this step, the instruction to write **the tests only** and no production
  code. The tests are the tests that the task names, or better tests that
  prove the same criteria;
- the instruction to change only the task's `Files`;
- the instruction to run no git command that writes (no add, commit, push or
  branch);
- the instruction to report the files that it changed and each test with the
  criterion that it covers. The report also gives each deviation from the plan
  and each item that it could not settle;
- the instruction to flag each **critical-logic site** that it writes, with path
  and line (the kinds that `grilling-code.md` lists). It also flags each
  business rule that it had to choose itself: a default, a threshold, a
  fallback, an order. It never settles a business rule silently.

A tier can map to a Codex model: a value that is not a Claude alias, for example
`gpt-6-luna`. That tier runs through Codex, not through a Claude model. Spawn
`codex:codex-rescue` with `--model <value>` at the start of its prompt and the
same brief after it. This needs the Codex plugin, installed and logged in. If
the plugin is not available, stop and say so. Do not use a Claude model as a
fallback.

🙋 rows belong to the repo owner. Do not try to do them. Report what is
necessary.

**Compare with the approved table.** The owner approved these tests at the
sitting. If a test is not in the table, or asserts something different from its
approved row, **stop the run**. Put that test alone to the owner, with its row
and the reason that the task needs it. Then wait. If a test changes to fit the
implementation, and not because a criterion says so, it is a ⚠️ alert. See
step 5.

**Run them, and read the failure.** Run only the new and changed tests, with the
unit script of the repo. Each test must be red, for the reason of its
criterion: an assertion on the behaviour that the criterion names. Some
failures prove nothing: an import that is not there, a bad fixture, a syntax
error or an unrelated assertion. For these failures, fix the test and run it
again. A test that passes before the implementation exists also proves nothing.
Then the behaviour is already there, or the test does not check it. Tell the
owner: it is a finding, not a test.

Record the red run in the session log. Give each test and the failure that it
gave, for example "nothing counts attempts yet: got 401". Then continue. Do not wait.

🔴 bug tasks also follow `bug-red-test`: write the test against the mechanism of
the bug, not against its symptom.

**A task that declares No new test** does not do the red run. Give the reason
that the plan gave. Run the existing suite one time before the change, so that
step 6 has a baseline. Then go to step 4.

## Step 4 - green: the implementation

The same writer (the session, or the same subagent with its context kept)
implements the change until the approved tests pass. It **does not edit the
tests**. If it finds a test that it cannot satisfy in its current form, it stops
and reports why. It does not change the test. That is a conversation with the
owner about the criterion, not an edit.

Run the new tests again, then the rest of the suite. All tests must pass.
Record the before and the after for the log: the tests that went from red to
green.

The scope is the task's `Files` list. Work outside that list is a deviation, not
a bonus. Do the useful thing, then record that you did it.

## Step 5 - the self-check

There is no owner stop here. Make sure that no approved test changed between
step 3 and now. Compare the test files with the table that the sitting
approved. Treat each difference as an alert. Keep the critical-logic sites and
the business rules that the writer flagged, for the pointers at step 9. A
business rule that the sitting did not settle is a new question: step 0 puts
it.

When the diff touches a test, run the **Test changes** check from
`standards-review` before the gates. The check asks if each test change follows
a behaviour change, or if the writer bent the test to make it pass. A ⚠️ alert
stops the run. Give the alert to the owner, with the lost coverage and the
behaviour risk. Wait for the decision of the owner. Do not answer an alert with
a new change to the test. Gates that pass prove nothing about a test that the
writer loosened to make them pass.

## Step 6 - the gates

Run the commands in `.claude/workflow.json` `gates`, in this order: lint →
types → unit. Also run e2e when a path from `git diff --name-only HEAD` or
`git ls-files --others --exclude-standard` matches `e2eTriggerPaths`. This
makes staged files and new files count.

Run a tool through the project's own script, also for a one-off run. Give the
extra flags or paths after `--` (`npm run test:unit -- src/foo.test.ts`). When
no script fits, add one to `package.json`. Do not call the binary
(`npx eslint`, `npx tsc`) directly.

Run the gates in this session. Run each gate to completion, also if an earlier
gate failed. Do not edit anything to bypass a failure. Report each gate in one
of two forms:

- **pass**, with a count in one line;
- **fail**, with the names of the tests that fail and the error cut to its
  cause.

Pass lines contain only counts, so no full log gets to the session. The report
says if e2e ran. It also lists the files that lint fixed, and these files go in
the same commit. End with `ALL GREEN` or `BLOCKED: <gate>`.

A task that affects behaviour must also do the docs checklist. Run `docs-sync`
before you say that the task is done.

## Step 7 - the size

Stage the task's files with an explicit pathspec. Then, from the repo root,
measure the pull request as GitHub counts it. The count includes all of the
branch since its base, plus the staged changes:

```bash
node "${CLAUDE_PLUGIN_ROOT}/scripts/pr-size.js" <base>
```

`<base>` is the merge base with the branch that the pull request targets. The
guide for code is `pullRequests.maxLines` (400 when not set). The total adds the
`codeExcludes` paths: the tests by default, plus the docs that it lists. The
guide for the total is `maxTotalLines` (600 when not set). That guide applies
only when the config sets `codeExcludes` or `maxTotalLines`. The `excludeFromCount` paths
count toward neither guide. Exit 2 is a usage error or a config that the script
cannot parse. Fix it and measure again.

The size never stops the run. It is a guide that keeps the review simple. When
the pull request is over the guide, give the reviewer a reading order in
**Where to look**: the files in the order to read them. If the pull request has
two topics, split it by topic, never through the middle of a behaviour. The
agreed criteria move with their tasks and stay agreed. Record the new shape in
`TASKS.md` and `PROGRESS.md`, and tell the owner. A new criterion needs the
agreement of the owner first. Never cut a test or
compress code to make the count smaller.

Report the line of the script with the two counts.

## Step 8 - the commit

Write the message and commit. Do not ask for approval. The rules below apply.

```
<type>: <short imperative description>

[body only when the why is not obvious from the diff]
```

The types come from `.claude/workflow.json` `commitTypes`. Select the type for
the change. A task that moves files **and** fixes a defect is a `fix`, not a
`refactor`. A reader must find the defect later, so the defect sets the type.

- Stage an explicit pathspec. Never use `git add -A` or `git add .`: the tree
  usually contains unrelated local files.
- Never use `--no-verify`. Let the pre-commit hook run.
- Make one commit for each task, on the pull request's branch from step 1.
  Never commit on the default branch. Put the tests and the implementation that
  makes them pass in the same commit.
- The message gives the change, not the conversation that produced it. Do not
  write "as requested" or "previously X now Y". Never refer to `TASKS.md`,
  `SCOPE.md`, `QUESTIONS.md` or `PROGRESS.md`. They are gitignored, so the
  reference points to nothing.
- Add no AI signature unless `.claude/workflow.json` `aiSignature` is `true`.
  Its default is `false`. With `false`, add no `Co-Authored-By` trailer for an
  AI, no anthropic.com address and no "Generated with Claude Code" line. This
  rule overrides each default attribution that the harness asks for. The
  `guard-signature` hook refuses a commit that contains a signature.
- In a repo that contains `.claude-plugin/plugin.json`, the `version-bump` hook
  increases the patch version. It stages that change on the first commit of the
  branch. Increase the minor or major number manually when the change makes it
  necessary.

## Step 9 - the pull request

Push the branch. The next action depends on the position of the task in its
pull request:

| The task is | Do |
| ----------- | -- |
| The first of its pull request | Open it **as a draft** (`gh pr create --draft`) against the base from step 1, with its labels and assignee |
| In the middle | Do nothing more. The push adds its commit to the open draft |
| The last | Mark it ready for review (`gh pr ready`). Update the body |
| Alone in its pull request | Open it ready for review |

**Review before ready.** Spawn the `pr-reviewer` agent with `model` set to
`models.deep`. Do this before `gh pr ready`, or before you open a pull request
that is alone as ready. Give it the base from step 1 and the criteria of the
pull request word for word. Also give it the path to the repo's `CLAUDE.md`. If `models.deep` is a
Codex model, run the agent through `codex:codex-rescue`, as the Codex paragraph
in step 3 does. Fix each blocker on the branch, on the task's model, inline or
spawned as in step 3. Each fix is its own commit. If a finding is a real bug, go
from red to green first, by `bug-red-test`. Write a test and see it fail against
the old behaviour. Then write the fix, then do steps 6 to 8. Then run the reviewer one more
time. If a finding still blocks, stop the run for the owner before you mark the
pull request ready. Put the findings of the final review that do not block in
the session log. The top three of these findings go into the pointers below.

On a stack, the tool submits instead of `gh pr create`: `gt submit --stack
--draft`, `git town propose`. Then set the labels and the assignee with
`gh pr edit` on the pull request that the tool opened.

The title is the title that the plan gave the pull request, with
`pullRequests.titlePrefix`. Then apply the conventions:

- **Labels**: use the labels of the plan, from `labels.always` and
  `labels.byType`, and give them as `--label`. First, check each label against
  `gh label list`. Under `onMissing: "ask"`, put a missing label to the owner.
  Give the nearest labels that exist as options. Under `"create"`,
  create it with `gh label create` and say so in the report. Never drop a label
  silently.
- **Assignee**: give `--assignee @me` when `assignOwner` is `true`.

The body follows `templates/PR-body.md` in the folder of this skill. It has
**Intent**, then **Proven by**, then **Where to look**, then the
**Agreed behaviour** collapsed in `<details>`. **Proven by** has one line for each
criterion to the test that proves it, or "No new test" and the reason. When the
pull request has three criteria or fewer, use ten lines or fewer outside
`<details>`. Write the body in the register of the commit message. Put in no
plan-file references, no task IDs and no conversation. Add no AI signature
unless `aiSignature` is `true`. Tick each Proven by line when its task lands.
When the last task lands, fill Where to look. Give the one to three spots that
most need the attention of the reviewer. Over the size guide, also give the
reading order. Also combine the behaviour that the
sitting agreed into one list in `<details>`. That list is the source of truth.
It has no duplicates and gives the behaviour of the system as the pull request
leaves it.

When the last task marks the pull request ready, also post inline review
comments. Post a maximum of three, on the spots that the owner must check most. Take them
first from the top three findings of the reviewer that do not block. Then take
them from the critical-logic sites that the writer flagged during the task.
Each comment is one sentence, for example "Look here:
the 429 threshold is the business rule; agreed 5/minute.", and has no AI
signature. If the line of a pointer is not in the diff, put the pointer in
Where to look. A failed post never makes the step fail: report it and continue.
`gh api repos/{owner}/{repo}/pulls/{n}/comments -f body=... -f commit_id=<head sha> -f path=... -F line=... -f side=RIGHT`

Only the repo owner decides the merge. When the last task of a pull request
lands, the next pull request waits for that merge only if it depends on it. If
not, continue with the frontier.

## Parallel pull requests

Use this only when `pullRequests.parallel` is `true`. Use it only across pull
requests that are **independent**. Independent pull requests have no
**Depends on** between them, are not on the same stack and have no common file. Two tasks that touch one file are not parallel,
whatever the plan says. Do them one after the other.

- Use one worktree for each pull request, on its branch:
  `git worktree add ../<repo>-<branch> <branch>`. The subagent works there and
  in no other location. Its prompt gives the path.
- Spawn the red subagents together in one message. Later, spawn the green
  subagents together in the same way. Each subagent runs on the model of its
  task.
- Each owner stop stays in this session and takes **one pull request at a
  time**, with its name at the top. The owner stops are: the sitting, a new
  question or test, a reviewer blocker. A second pull
  request waits at its stop until the first pull request goes through its stop.
  The owner never sits for two pull requests in one message.
- Commit and push from each worktree with `git -C <path>`. Remove a worktree
  only after you log its task, and only after you ask the owner.

Report the outcome of each pull request on its own lines. A failure in one pull
request stops that pull request, not the others.

## Step 10 - the log

After you push the commit of the task, change the task row to ✅. Then move the
pull request row. After the first task, it goes to 📝 draft with its number.
After the last task, it goes to 👀 ready, with the measured size in its summary. Add one session-log entry
with these items:

- the hash;
- the pull request and its size against the guide;
- what really changed;
- the tests that went from red to green;
- the agreed behaviour of the task;
- the suite counts;
- each **deviation**.

Deviations in the two directions count. A task that was not necessary and a
task that had to do more than it said are equally important to record. The plan
is evidence of the expectation. The log is evidence of the facts.

⚠️ partial and ❌ skipped are correct outcomes. Say what you did not do and why.
Never mark ✅ on a partial.

If the owner settles a question during the task, give it its own line. The
line gives the ID, the decision and the reasons of the owner in a phrase. Each decision in the log
is a decision that a person really made. This workflow exists to protect that
property.
