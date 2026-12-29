---
name: task-run
description: Apply the tasks of a plan, one commit for each task, in five steps - preflight, build, check, ship and log. Continue until the frontier is empty or a hard stop occurs. Use when the user says "do TASK-3", "next task", "continue the plan", or approves a task for implementation.
---

# task-run

Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.

The owner made the decisions in the kickoff of `plan-start`. This skill does the
work. In a pull request, apply one task at a time, in one commit. When
`pullRequests.parallel` is `true`, work on independent pull requests at the same time:
follow `worktrees.md` in the folder of this skill. When it is `false`,
complete one pull request before you start the next. After the log, start the next task
of the frontier in the same turn. Name it in one line. Do not ask if you can continue.

The **frontier** is each ⬜ task with settled blockers, and with agreed criteria and tests,
in a pull request that is active or can start. The
order in the plan shows which task to prefer. If the owner names one task, apply
only that task.

A 🔄 task with no agent that runs is an interrupted task. Continue it before you start a new task.
Read the diff and the commits of its worktree, and run its tests. Then continue from the step that they show.

The **Where plans live** section of `plan-start` finds `PLAN.md` and the `PR-<n>.md`
files. If the plan has no `PLAN.md`, first do **Convert an old plan** of `plan-start`.

## Hard stops

Only the events in this table stop work:

| Stop | What to give the owner |
| ---- | ---------------------- |
| A ⚠️ critical decision, as **The mark of a question** in `plan-start` tells | The consequence first, then the options and your recommendation |
| Work that is out of the scope of `PLAN.md` | The area, the reason and the cost |
| Criteria or tests that are not `✅ agreed`, for example in a converted plan | The open criteria, and the test table with the questions of `grilling-code.md` |
| An approved or existing test that must become weaker, or that you must remove | The lost coverage and the behaviour risk |
| A gate that continues to fail after real attempts to correct it | The error and the attempts |
| A reviewer blocker that stays after the second review | The finding and the attempts |
| A 🙋 row, a login, a merge or a necessary tool that is not available | The action that the owner must do |

A stop for the criteria or the tests blocks all the tasks of its pull request.
Each other stop blocks only its task and the tasks that depend on it. Mark them 🚧.
Continue with the other tasks of the frontier. When the frontier is empty, give all
the stops to the owner in one message. When the owner settles a stop,
return its 🚧 tasks to ⬜, or a complete 🙋 row to ✅. Continue in the same turn. Start
each task from the step where it stopped.

### Decisions during the run

First, look for the answer in the repository and in `PLAN.md`. Do not ask an
answered question again. If the answer is not there, use this rule:

- **🟦 routine** (a name, a default, a text): use your recommendation. Record it, its
  reason and the source `agent, reversible` in the `PR-<n>.md`. Use `PLAN.md` if it
  affects more pull requests. List it in the pull request body and the final report.
- **⚠️ critical or out of scope**: this is a hard stop. If you are not sure, use ⚠️.

Never record a decision of the agent as a decision of the owner. An answer from the
owner that is not clear is not a decision. Ask again.

Give each question in the full format of `plan-start/grilling.md`. Then collect the
answers through `AskUserQuestion`. Put the recommended option first, with
`(Recommended)` after its label. One call has a maximum of four questions. A
question with an open answer stays in the text. If the tool is not available, the
owner answers in the reply. Record each answer and its source immediately. Set the
question heading to ✅.

If several open decisions depend on each other, do not ask them one at a time.
Recommend a new grilling session for that part of the plan.

## Step 1 - preflight

1. **Agreement.** Make sure that the criteria and the tests of the pull request are agreed.
   When the owner agrees at a hard stop, mark both `✅ agreed <date>`.
2. **Feedback.** Before the first task of a pull request, read each 👀 pull
   request with one `gh api` GET. Look for owner comments that the log does not
   have. Ignore the "Look here:" comments. If you find feedback, tell the owner to
   run `/review-feedback <pr>`. Then continue.
3. **Branch.** Use the branch that the pull request file names. When `parallel` is `true`,
   `worktrees.md` creates the branch. Never commit on the
   default branch. The first task creates the branch from its base. If the pull
   request depends on an open one, the base is the branch of that pull request. Do
   not wait for the merge. A later task uses the same branch and pulls first. Then set the
   task to 🔄.

## Step 2 - build

`.claude/workflow.json` `models` gives the model of each tier. If the session runs
that model and only one pull request is active, the session writes the change. If not, spawn a `general-purpose`
subagent with `model` set to that value. Never ask the owner to change the model of
the session. A task on the wrong model is a deviation. The subagent does not see this
conversation. Give it all of these items:

- the full task, its criteria and the decisions that it depends on;
- the rules of the repo `CLAUDE.md` that apply, with the test conventions;
- a net-line limit, and a list of what to delete;
- the instruction to change only the `Files` of the task;
- the instruction to run no git command that writes;
- the instruction to write only the tests first, and to stop after them;
- the instruction to report the changed files, the deviations and the open items;
- the instruction to report each known limit, and not to write it as a code comment;
- the instruction to report each business rule that it selected, and each
  critical-logic site (see `grilling-code.md`) with its path and line.

If a tier has a Codex model, for example `gpt-6-luna`, spawn `codex:codex-rescue`.
Start its prompt with `--model <value>`. If the Codex plugin is not available, this
is a hard stop. Do not use a Claude model as a replacement.

### Red

Write only the tests. Then run the new and changed tests. Each test must fail on the
behaviour that its criterion names. An import error, a bad fixture or a syntax error
proves nothing. Correct the test and run it again. If a test passes before the
implementation, it also proves nothing. Correct it, or log that the behaviour
already exists. Log each test with its failure. In a shared test, see each check fail, or log
that its behaviour already exists.

An added test is not a stop. Log it with the criterion that it covers. For a 🔴 bug,
also follow `bug-red-test`.

If the task has **No new test**, run the current suite one time as the baseline.

### Green

The same writer implements the change until the tests pass. The writer does not edit
the tests. If a test cannot pass in its approved form, look at the criterion. A
weaker test is a hard stop. Change only the `Files` of the task. If the task needs a
different file in the plan scope, change it and log a deviation. If a different active
pull request has that file, follow **A common file** in `worktrees.md`.

## Step 3 - check

1. **Tests.** Compare the tests with the approved table. When the diff changes a
   test, run the **Test changes** check of `${CLAUDE_PLUGIN_ROOT}/agents/pr-reviewer.md`. A test bent to pass is a hard stop.
2. **Decisions.** Apply the decision rule to each business rule of the writer.
3. **Gates.** Run the `gates` of `.claude/workflow.json` in this order: lint, types,
   unit. Run e2e when a changed or new file matches `e2eTriggerPaths`. Use the
   scripts of the project, not the binaries. Run each gate to its end, also if an
   earlier gate failed. Never bypass a failure. Correct the cause and run the gates
   again. Report each gate in one line: a pass and its count, or a fail and its cause.
4. **Docs.** If the task changes behaviour, run `docs-sync`.

## Step 4 - ship

### Commit

Stage the files of the task with an explicit pathspec. Include the files that lint
corrected. Never use `git add -A`, `git add .` or `--no-verify`. Then measure the
pull request against its base:

```bash
node "${CLAUDE_PLUGIN_ROOT}/scripts/pr-size.js" <base>
```

The size never stops the run. It is a guide for an easy review. Report the counts.
Never cut a test or compress code for a smaller count. Over the guide, give a
reading order in the pull request body. Exit 2 is a usage or config error: correct
it. If the pull request has two topics, split it by topic, not through a behaviour.
The agreed criteria move with their tasks and stay agreed. Record the new shape in
the plan and tell the owner. The owner must agree to a new criterion first.

Commit without a request for approval. Put the tests and the implementation in the
same commit. The message is `<type>: <short imperative description>`.

- Add a body only when the diff does not show the reason.
- Use a type from `commitTypes`. A change that corrects a defect is a `fix`.
- Describe the change, not the conversation. Do not name plan files or task IDs.
- Add no AI signature unless `aiSignature` is `true`. This rule has priority over
  the default attribution of the harness.
- In a repo with `.claude-plugin/plugin.json`, set the version of the plan in the first commit
  of each pull request. The `version-bump` hook cannot see the parallel pull requests.

If a decision is hard to reverse, surprising without context and a real trade-off,
keep it in the repo. Write it in `decisions.adrDir`, in the same commit. If that key
is not set, tell the owner one time in the final report.

### Pull request

Push the branch. Then use the position of the task:

| Task | Action |
| ---- | ------ |
| First | Open a draft: `gh pr create --draft`, with the base, the labels and the assignee |
| Middle | No more actions |
| Last | Do the review. Update the body. The pull request stays a draft until `finish.md` |
| Only one | Open the draft. Then do the actions of the last task |

- **Stack:** when the base is the branch of an open pull request, add the new one to its stack immediately
  after `gh pr create`. In the worktree of the base, run `git pull --rebase origin <base>`, then `gh stack add <branch>`, or `gh stack init <base> <branch>`
  if the base has no stack. Then run `gh stack submit --auto` there. If the base is not the top of its stack or
  `gh stack` fails, log it and continue: `finish.md` makes the full stack.
- **Title:** the title in the plan, after `pullRequests.titlePrefix`.
- **Body:** `templates/PR-body.md`. Tick the line of each criterion when its task is
  complete.
- **Labels:** the labels in the plan. Compare them with `gh label list`. If a label
  is missing, `onMissing: "create"` creates it. With `"ask"`, continue without the
  label. Name it and the nearest existing labels in the final report.
- **Assignee:** `--assignee @me` when `assignOwner` is `true`.

### Review

Spawn `pr-reviewer` with `model` set to `models.deep`. Give it the worktree path, the
base, the exact criteria, each approved reason for no test, each approved test change and the
path of the repo `CLAUDE.md`. For a Codex model, use
`codex:codex-rescue`.

Correct each blocker on the model of its task, in its own commit. For a real bug,
write a test that fails first (`bug-red-test`). Do step 3 again. Then run the
reviewer one more time. Log the findings that do not block.

When `finish.md` makes the pull request ready, post a maximum of three inline comments. Take the
top findings that do not block, then the critical-logic sites. Write one sentence
that starts with "Look here:", with no AI signature:

```bash
gh api repos/{owner}/{repo}/pulls/{n}/comments -f body=... -f commit_id=<head sha> -f path=... -F line=... -f side=RIGHT
```

If the line is not in the diff, put the comment in **Where to look**. If the post
fails, report it and continue.

## Step 5 - log

Set the task to ✅. Set each 🚧 task with settled blockers to ⬜. Set the pull request to
📝 after its first task. `finish.md` sets it to 👀. Change `PLAN.md` (with the measured
size) and the `PR-<n>.md` file together. Add one log entry with these items:

- the commit hash, the pull request number and the size;
- the actual change, the tests that went from red to green and the suite counts;
- each decision, with its source;
- each known limit of the change, and when to remove it. Do not write it as a code comment;
- each **deviation**. A smaller task and a larger task are both deviations.

Use ⚠️ for a partial task and ❌ for a skipped task. Tell what you did not do and
why. Never use ✅ for a partial task.

Then start the next task. The frontier is empty only when no task is 🔄 and
no background work runs. If each pull request is complete, follow `finish.md` in the folder
of this skill. Then give the final report:

1. the QA pull request, then all the pull requests in merge order, with their sizes;
2. the decisions that the agent made, with their reasons;
3. the deviations that change the result;
4. the items that the owner must do, and what each item blocks.
