# Workflow section for CLAUDE.md

Paste this section into the `CLAUDE.md` of the target repo. Replace the
bracketed values.

---

## Workflow

Before you change code, create `SCOPE.md`, `TASKS.md`, `QUESTIONS.md` and
`PROGRESS.md` in `<project-name>/` under the plan directory. The plan directory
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
draft. The last task marks it ready. The pull request goes into the default
branch only when the repo owner reviews and merges it. The `pullRequests` key
in `.claude/workflow.json` sets the branch prefix, the title prefix, the labels,
the assignee and the stack settings of each pull request.

Each commit contains one task. Apply and review the tasks one at a time. Each
task gives the model that must do it. Make the change of the task on that
model. For ⚙️ and 🔧, make the change inline if the session already runs that
model. For 🧠, and for each change of model, start a subagent on that model to
make the change. Write the tests first. Make the tests of the task from the
acceptance criteria. Show the tests to the repo owner, with the reason that each
test is important. Make sure that each test fails for the correct reason. Then
write the implementation that makes the tests pass. A task that changes no
behaviour must say this and give the reason.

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

Write open questions in `QUESTIONS.md`. Each question has a recommendation. The
recommendation gives the reason, a real example for each option, the cost and
the method to reverse it. Each question has a ⬜ / 🚧 / ✅ status. Change the
status immediately when the question gets an answer. Put each question in
`PROGRESS.md` directly above the task that it blocks. Ask the repo owner a
question when the run gets to that task, not before. If an answer comes before
that time, record the answer and its source. Do not ask the question again. Use
questions only for decisions. If this repository can give the answer, the agent
reads the answer itself. A question without an answer blocks its task, whatever
its mark is. The recommendation makes the answer easy to give. It does not let
the work continue without the answer. The mark sets how you ask the question.
Ask a 🟦 routine question in one line. A ⚠️ critical question is hard, cannot be
reversed, or has a security consequence, for example an unchecked object
reference. Start a ⚠️ critical question with the cost of a wrong answer. If an
answer leaves the next step really unclear, that answer also blocks the task.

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
