---
name: plan-start
description: Make the plan docs - SCOPE.md, TASKS.md, QUESTIONS.md and PROGRESS.md - for new work before you change any code. The plan gives the scope. It divides the work into pull requests that each have one topic, less than 400 lines of code and less than 600 lines in total. The owner agrees the acceptance criteria for each pull request. Each task is one commit and has a category and the model that must do it. Each task gives the tests that it proves red first. Each open question has a recommendation. Use this skill when you start a feature, a refactor or a bug batch. Also use it when the user says "plan this" or "start a project", or names a project folder that does not exist yet.
---

# plan-start

Do not change code before these four files exist.

When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE:
follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style.
With any other value, keep the plain style and tell the owner one time that the value is not known.

## 1. Read the config

`.claude/workflow.json` gives `projectsDir` and the tier-to-model mapping. If
this file is missing, run `init-workflow` first. Do not guess a mapping: the
repo owner decides it.

The target is `<plan dir>/<project-name>/` (see
[Where plans live](#where-plans-live)). It holds `SCOPE.md`, `TASKS.md`,
`QUESTIONS.md` and `PROGRESS.md`. Write the project name in kebab case from the
words of the user. If the folder exists, read it and continue that plan. Do not
overwrite it.

Each of the four files has one job:

| File           | Owns                                                                  |
| -------------- | --------------------------------------------------------------------- |
| `SCOPE.md`     | what the plan can change, what it must not change, the constraints, the meaning of "done" |
| `TASKS.md`     | the pull requests, their acceptance criteria and the details of each task |
| `QUESTIONS.md` | each open decision, its options, its consequences and a recommendation |
| `PROGRESS.md`  | the ledger (the tasks and the questions in one sequence, in order) and the log |

### Where plans live

`.claude/workflow.json` `projectsDir` (default `docs/projects`) is the repo plan
folder. The untracked `.claude/workflow.env` file can override it. It can use
only these keys:

| Key                            | Meaning                                                              |
| ------------------------------ | -------------------------------------------------------------------- |
| `TASKFLOW_PLANS_SOURCE`        | `repo` or `obsidian`. A missing value or any other value means `repo` |
| `TASKFLOW_OBSIDIAN_VAULT`      | The vault folder name. It must be the same as a basename of `vaults.*.path` in `~/Library/Application Support/obsidian/obsidian.json` |
| `TASKFLOW_OBSIDIAN_VAULT_PATH` | The absolute vault path. It has priority over the name               |
| `TASKFLOW_OBSIDIAN_PATH`       | The path in the vault. It must not contain `..` or start with `/`    |

When the source is `obsidian`, the plan dir is
`<vault>/<TASKFLOW_OBSIDIAN_PATH>`. Otherwise, it is `<repo>/<projectsDir>`.
Stop and tell the user if no vault key is set. Also stop if the vault name
matches no vault or more than one vault. Also stop if the inner path is not
valid.
Never use the repo as a silent fallback.

Read and write plan files in a vault by their absolute path. Claude Code then
asks for permission, unless `permissions.additionalDirectories` lists the
vault.

## 2. Understand before planning

Read the code that the work affects. A plan that comes from the request alone
gives tasks that you find wrong when you start them.

If the work affects more than two files, follow `survey.md` in the folder of
this skill. Write the plan from the result of the survey.

If the repo keeps a glossary, read it. `.claude/workflow.json`
`decisions.glossary` gives its name. Use its terms in all of the plan. A plan
that renames the domain makes each reader translate. If the work contradicts a
current decision record, say this before you plan around it.

## 3. Grill the plan

Before you write anything, follow `grilling.md` in the folder of this skill.
Interview the owner in rounds over the design tree of the work. Each question
gives your recommended answer. Continue until the frontier is empty and the
owner confirms that you and the owner have the same understanding. The survey
from step 2 lets you find facts yourself, so you do not ask the owner for them.

Its frontier is a frontier of **decisions**, not of tasks. The next step
harvests each decision that the grilling makes. If the owner keeps a decision
open, it becomes a question in `QUESTIONS.md`. You ask it at its task.

## 4. Harvest what is already decided

Before you write a question, harvest the decisions that **already exist**. Look
for them in the grilling, in this conversation, in an earlier design session
and in current decision records. Each decision becomes an answered entry in
`QUESTIONS.md` with its provenance. It is not an open question.

Never ask the owner for an answer that they already gave you. A plan that opens
a settled decision again costs the owner patience. It also teaches them that an
early answer is wasted effort.

## 5. Write SCOPE.md

Copy `templates/SCOPE.md`.

**The scope is the part that justifies the plan.** Name the areas that the
plan can change. Also name the attractive areas that it must not change. Write
the escape hatch clearly: if a task needs a change out of scope, stop and raise
the change. Do not make the plan wider.

## 6. Split the work into pull requests

Copy `templates/TASKS.md`. The owner reviews the work on GitHub. Thus, write
the plan in the units that the owner will see there: **pull requests**. Each
pull request holds the tasks whose commits are on its branch.

A pull request is one **topic**: a feature, a fix, a refactor of one area or a
set of files that belong together. Two topics are two pull requests, also when
they are small. Each pull request stays under two budgets. Each budget counts
additions plus deletions:

- The code stays under `pullRequests.maxLines` (400 if it is not set).
- The total stays under `maxTotalLines` (600 if it is not set). The total is
  the code plus the `pullRequests.codeExcludes` paths, the tests and the listed
  docs.

The `pullRequests.excludeFromCount` paths (lockfiles, snapshots, generated
files) count in neither budget.
Make the estimate from the files that the survey named. If an estimate is over,
split by topic or by file group. Never cut a behaviour in half.

Each pull request section tells what the owner will see on GitHub, before any of
it exists:

| Field                         | Rule                                                                                       |
| ----------------------------- | ------------------------------------------------------------------------------------------ |
| Title                         | The conventional-commit title that the pull request will have, `<type>: <description>`. It comes after `pullRequests.titlePrefix` if one is set |
| Branch                        | `<type>/<slug>` after `pullRequests.branchPrefix`, and its base: the default branch, or the branch of the pull request that it depends on |
| Ticket                        | Only if a prefix holds `{ticket}`: the ticket of the pull request. Unknown → a 🟦 question that blocks its first task |
| Labels                        | Its labels from `pullRequests.labels`: `always`, plus `byType` for its type. Omit the field if no label applies |
| Size                          | The estimate against the two budgets, `~310 / 400 code · ~450 / 600 total`. It is under only if the two budgets hold |
| Tasks                         | The IDs of the tasks whose commits are on its branch, in order. Each task is one commit                      |
| What you will see on GitHub   | The commits in order, the files and the items that the reviewer checks                     |
| Acceptance criteria           | Step 7                                                                                     |

When `pullRequests.stack` names a tool, the plan tells which pull requests make
a stack. With `scope: "dependent"`, each chain of **Depends on** is a stack.
With `scope: "all"`, all the pull requests in the plan make one stack, in
ledger order. The base of a stacked pull request is the pull request below it.
The tool, not plain git, opens and submits it. A pull request that is in no
stack is **independent**. When `pullRequests.parallel` is `true`, independent
pull requests can run at the same time, so name them.

The concept of a task does not change. One task is one commit. Apply and review
each task by itself, on the model that it declares. A pull request only groups
the tasks.

## 7. Agree the acceptance criteria

Each pull request that changes behaviour has acceptance criteria. Number them
`AC-1`, `AC-2` across the full plan. Each criterion is one observable result in
given/when/then form. Make it specific enough that a test can fail against it.
For example, write "Given five failed logins in a minute, when a sixth arrives,
it is refused with 429", not "login is rate-limited".

Write the pull request sections into `TASKS.md` before you cut tasks. Mark their
criteria `📋 in discussion`, so that a lost session does not lose the
discussion. Then give them to the owner, one pull request at a time.
**Discuss until they agree.** Take their edits. Propose what they missed: the
error paths, the boundaries and the current behaviour that must not move. Tell
the owner the cost of each criterion that makes the work wider.

When the owner agrees, mark the criteria of the pull request
`✅ agreed <date>` and log it. Do not take silence as agreement. Do not take a
reply about a different subject as agreement. The criteria are the one item
that the owner agrees before the work starts, not at the task. All the tests of
the tasks come from them. Thus, a criterion that changes later changes tests
that you already wrote.

A pull request that changes no behaviour (a pure refactor or a chore) says this
in the place of the criteria. The owner agrees to that too.

## 8. Cut the tasks

**One task is one commit.** If one commit message cannot describe a task, it is
two tasks. Each task declares these fields:

| Field        | Rule                                                                                                                                                                      |
| ------------ | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Category     | 🔴 bug · 🟡 refactor · 🟢 chore · 🔍 investigation (gives a finding, not a commit)                                                                                        |
| Model        | The tier (🧠 deep · ⚙️ single-surface · 🔧 mechanical · 🙋 human-only), with the model that `workflow.json` maps it to. Thus, the row tells the runner which model to use |
| Files        | The real paths, with the tests. A task that has no file list is not planned yet                                                                                           |
| Blocked by   | The IDs of the questions that the owner must answer first, or `—`                                                                                                         |
| Covers       | The acceptance criteria that this task proves, or `—`                                                                                                                     |
| Tests        | The tests that it adds or changes, red first. Each test gives the criterion that it covers and why it is important. Or **No new test** and the reason                     |

Each agreed criterion has at least one task that covers it. Each behaviour test
names the criterion that it covers. A test that covers no criterion shows that a
criterion is absent, or it has no value. Raise an absent criterion with the
owner.

**No new test** is valid only if the task changes no behaviour. Examples: a
refactor that the current suite proves (green before and after), a version
bump, a docs edit, a 🙋 step. In the task, say which one applies.

Put the tasks in an order where each task leaves the tree green. If the only
reason for a task is "we will need it later", it is not a task.

**Cut vertically.** A task carries one behaviour through each layer that it
affects. When you complete it, something is observably true. "Add the column"
passes the gates but gives a reviewer nothing to check. It is a layer, not a
task. Ask what is true after the commit that was not true before it.

**Wide mechanical changes are the exception.** Sometimes one change breaks call
sites across the codebase at the same time. Then no vertical slice stays green.
Thus, put the change in the sequence expand, migrate, contract. The template
shows the shape. If you force a rename into vertical slices, you get tasks that
cannot pass their own verification.

## 9. Write QUESTIONS.md

Copy `templates/QUESTIONS.md`. Number the questions **in the order that the
tasks need them**. Do not number them in the order that you thought of them.

**Only decisions belong here.** If the repository can answer a question, read
the answer there. Read the code, the config, the history and the CI workflow. An
unanswered question stops its task. Thus, each question that the repo could
answer costs the owner a round trip and gives nothing. Give the owner only the
preferences, the priorities and the trade-offs.

**Every question carries a recommendation.** There are no exceptions. A question
that you give to the owner without a recommendation is unfinished work. You
read the code, and the owner did not.

**The recommendation explains itself.** "A, because it is simpler" is not
sufficient. Give the four lines of the template:
- **Why** - tie it to something that a person can check. Tell why the other
  options lose.
- **What it looks like** - a concrete example. For a copy or UX choice, give
  one example for each option.
- **What it costs.**
- **Reversible by.**

If the owner can see the results, they can answer in one word. If the owner
sees only labels, they must ask you what the labels mean. The recommendation is
there to prevent that round trip.

**Give every question a status marker**: ⬜ unanswered, 🚧 partly answered,
✅ answered. Put it in the heading of the question (`### ⬜ Q1 · 🟦 …`). Also
put it in the status table at the top of the file. A question that you harvested
as already decided starts at ✅.

Then mark each question. The mark sets how hard you press the question. Each
question blocks its task with either mark.

- **🟦 routine** - a preference, a name or a default. It is cheap to reverse.
  Give it to the owner in one line.
- **⚠️ critical** - hard, expensive to reverse, narrowly specific to this
  business, high priority, **or with any security consequence**. Give each
  option a `Consequence:` line. Give the question a
  `Consequence of getting this wrong:` line. Write these lines in the terms of
  an incident report.

Mark a question ⚠️ if the answer changes who can read or write data. Also mark
it ⚠️ if the answer crosses a trust boundary or affects authorization.
Examples: an unchecked object reference (IDOR), a permission default, a token
lifetime, a field added to a public response, a rate limit, anything that goes
into a log. If you are not sure which of the two marks applies, use ⚠️. If you
mark ⚠️ without need, the cost is one consequence that you wrote without need.
If you mark 🟦 when ⚠️ is correct, an owner can approve a vulnerability because
nobody told them that it was one.

## 10. Write PROGRESS.md

Copy `templates/PROGRESS.md`. Make one ledger in execution order. Each pull
request row is above its tasks. **Each question is directly above the task that
it blocks**, and the 🙋 repo owner owns it.

The rules about when to ask are the reason for this order:

- **Ask late.** Give a question to the owner when the run gets to the task below
  it. Do not ask all the questions at the start of the plan.
- **Accept early.** If the owner answers a question before you ask it, record
  the answer in `QUESTIONS.md`. Set it to ✅ immediately. Set it in its heading,
  in the status table and in its `PROGRESS.md` row, all in the same turn. Never
  ask an answered question again.
- **Unanswered at its task: stop.** The task does not start, whatever its mark.
  A recommendation lets the owner answer in one word. It does not give you
  permission to continue without the owner.
- **Unsure either way** - the answer was not clear, or it opened a subject that
  the plan did not consider. The row then stays 🚧 and progress stops. Do not
  use inference to resolve a half-answer from the owner.

The mark decides how you ask the question. It does not decide if the question
blocks. Give a 🟦 question in one line. Start a ⚠️ question with the
consequence. Both marks stop the task until the owner answers.

A blocked task stops only itself, not the run. A ⬜ task is on the **frontier**
when its blockers are settled and the criteria of its pull request are agreed.
You can take any task on the frontier. The ledger order shows which task to
prefer.

## 11. Hand back

Report the plan as GitHub will show it. Give one line for each pull request.
In the line, give the title, the branch and the estimated size against the
budget. Also tell if the criteria are agreed. Put its tasks below it, each with
its category and model. If the criteria of a pull request are still 📋, its
tasks are not on the frontier. Name that pull request and the items that the
owner must still agree. Name the frontier (each task that can start now) and
the model that the first task needs. Then stop. If there are stacks, show each
stack as one chain. With `pullRequests.parallel`, tell which frontier tasks are
on independent pull requests and can run together. Do not start the first task
in the same turn.

Tell how many questions are open and how many are ⚠️. **Do not ask them yet.**
Instead, name the task that each question is attached to. If the owner gives
answers now, take them and record them with their provenance.
