# Workflow section for CLAUDE.md

Paste this section into the `CLAUDE.md` of the target repo. Replace the
bracketed values.

---

## Workflow

Before you change code, create `PLAN.md` and one `PR-<n>.md` for each pull
request in `<project-name>/` under the plan directory. The plan directory
comes from `.claude/workflow.json` and `.claude/workflow.env` (see plan-start).
Run `/plan-start <project-name>` to create them.

<!-- Keep the next paragraph only if this repo also uses another planning or
     implementation workflow. Otherwise, delete it: a repo with one workflow
     never has to ask the question that it answers. -->

Apply each task through `task-run`. `task-run` includes the gates, the review,
one commit and the session log. If a second workflow can also apply work, write
here which workflow binds. Two workflows that record the same work give two
answers about which work is done. The repo owner chooses which workflow owns
the work. Neither tool makes this decision.

The plan contains pull requests. Each pull request has one topic. The size
guide is `<MAX_LINES>` changed lines, for an easy review. It is not a limit.
This count does not include tests and generated files. A larger pull request
gives the reviewer a reading order. Each pull request has acceptance criteria. The repo
owner agrees to these criteria before any task of the pull request starts. A
pull request has one branch. The first task of the pull request opens it as a
draft. It becomes ready after the final review of the plan. Then the pull requests
go into one sequence, and the last one has all the changes for QA. The pull request goes into the default
branch only when the repo owner reviews and merges it. The `pullRequests` key
in `.claude/workflow.json` sets the branch prefix, the title prefix, the labels
and the assignee of each pull request.

Each commit contains one task. In a pull request, apply the tasks one at a time.
When `pullRequests.parallel` is `true`, independent pull requests run at the same
time, each in its own worktree. Each task gives the model that must do it. Make the
change inline if the session already runs that model and only one pull request is
active. If not, start a subagent on that model. Write a
test only for logic that can break: a branch, a loop, a parser, money, security, a
data write or a bug fix. Criteria can share a test. For each other criterion, the plan
gives the reason for no test, and the repo owner approves it. Write the
tests first. Make the tests of the task from the acceptance criteria. The repo
owner approves the tests of the full plan one time, in the kickoff.
Log an added test. Do not make an approved test weaker without the owner. Make
sure that each test fails for the correct reason. Then write the implementation
that makes the tests pass.

| Symbol | Model              | Scope                                                                                                         |
| ------ | ------------------ | ------------------------------------------------------------------------------------------------------------- |
| 🧠     | <DEEP_MODEL>       | Goes across module boundaries, or changes <THE_RISKY_SUBSYSTEM>. Plans, task order and findings also run here |
| ⚙️     | <SURFACE_MODEL>    | One layer, one surface                                                                                        |
| 🔧     | <MECHANICAL_MODEL> | Mechanical work that the gates alone prove: rename, copy fix, version bump                                    |
| 🙋     | Human              | Only the repo owner can do it: a merge, a login, a credential                                                 |

The tier binds the agent or the person that makes the change.
`.claude/workflow.json` contains the mapping. If the wrong model applies a
task, that is a deviation. Record it in the session log, also when the diff is
correct.

Before each commit, run these gates: `<LINT_FIX>`, `<CHECK_TYPES>` and
`<TEST_UNIT>`. Also run `<TEST_E2E>` when you change a file in
<E2E_TRIGGER_PATHS>. The pre-commit hook runs <HOOK_COMMANDS>. The hook never
runs a test, so you must run the tests.

Run each tool through the script of the project, also for a single run. Put the
extra flags or paths after `--` (`npm run test:unit -- src/foo.test.ts`). If no
script is applicable, add a script to `package.json`. Do not call the binary
(`npx eslint`, `npx tsc`) directly.

Commit messages and pull requests have no AI signature, unless
`.claude/workflow.json` sets `aiSignature: true`. An AI signature is a
`Co-Authored-By` trailer for an AI or a "Generated with Claude Code" line.

Each bug fix includes a test. Make sure that the test fails against the old
behaviour. Record each deviation from the plan in the session log.

Use Git force flags only as a last resort. First, try a method without force:
`--force-with-lease`, a stash or a new branch. If force is the only method,
write in the description of the command why force is necessary. Do not write
what the command does. The guard hook refuses a force flag that has no such
description.

Ask the repo owner all questions in one kickoff, before the work starts. Use
questions only for decisions. If this repository can give the answer, read the
answer there. Each question has a recommendation: the reason, a real example for
each option, the cost and the method to reverse it. Record each answer and its
source in the plan. Do not ask an answered question again.

During the run, decide a new 🟦 routine question, log the decision and report it.
Stop for a new ⚠️ critical question: it is hard, cannot be reversed or has a
security consequence. Start it with the cost of a wrong answer. If an answer is
not clear, ask again.

## Commands

```bash
<THE_COMMAND_TABLE>
```

## Which doc owns what

| Doc               | Owns                                                            |
| ----------------- | --------------------------------------------------------------- |
| `CLAUDE.md`       | the rules: workflow, commands, test conventions, code standards |
| `README.md`       | the product: what it does, how to build and run it              |
| <ONE_ROW_PER_DOC> | <WHAT_IT_OWNS>                                                  |

<!-- Keep the next line only when .claude/workflow.json has diagrams.maintain: true -->

Verify the docs and the diagrams together. Never verify one without the other.
