# CLAUDE.md

## Workflow

Before you change code, create `SCOPE.md`, `TASKS.md`, `QUESTIONS.md` and
`PROGRESS.md` in `docs/projects/<project-name>/`. Run `/plan-start <project-name>`
to scaffold them.

Split the plan into pull requests. Each pull request has one topic. The
size is a guide for an easy review, not a limit: 400 changed lines of code and
600 in total. The total includes tests and docs. Neither count includes the
lockfile. A larger pull request gives the reviewer a reading order.

Each pull request carries acceptance criteria. The repo owner agrees to the
criteria before any task of the pull request starts. A pull request has one
branch. Its first task opens the pull request as a draft. Its last task marks it
ready. The pull request reaches the default branch only when the repo owner
reviews and merges it. The branch prefix, title prefix, labels, assignee and
stacking follow `pullRequests` in `.claude/workflow.json`.

Make one commit for each task. Apply one task at a time. Each task declares the
model that must take it. Make the change of the task on that model. Make ⚙️ and
🔧 changes inline only when the session already runs that model. Make 🧠 changes,
and any model switch, with a subagent that runs on that model.

Write the tests first. Derive the tests of each task from the criteria. Watch
the tests fail for the right reason before you write the implementation. Then
write the implementation to make the tests pass. The repo owner sees all the
tests of a pull request one time, up front, with the reason why each test
matters. An independent opus agent reviews each pull request before you mark it
ready. If a task changes no behaviour, the task says so and gives the reason.

| Symbol | Model  | Scope                                                                                                                                         |
| ------ | ------ | --------------------------------------------------------------------------------------------------------------------------------------------- |
| 🧠     | opus   | Crosses module boundaries, or touches the skill procedures and the `workflow.json` contract that every skill reads. Plans, sequencing and findings also run here |
| ⚙️     | sonnet | One layer, one surface                                                                                                                        |
| 🔧     | sonnet | Mechanical, proven by the gates alone: rename, copy fix, version bump                                                                        |
| 🙋     | Human  | Only the repo owner can do it: a merge, a login, a credential                                                                                 |

The tier binds whoever makes the change. The map is in
`.claude/workflow.json`. If a task runs on the wrong model, that is a
deviation for the session log, even if the diff is good.

Run `npm run version:check` before every commit. The pre-commit hook runs it.
There is no lint, type check or e2e suite. The shell tests below cover the
scripts and hooks.

Unless `.claude/workflow.json` sets `aiSignature: true`, do not put an AI
signature in commit messages or pull requests. Do not add a `Co-Authored-By`
trailer for an AI. Do not add a "Generated with Claude Code" line.

Ship a test with each bug fix. Verify that the test fails against the old
behaviour. Put deviations from the plan in the session log.

Use a git force flag only as a last resort. First try the way without force:
`--force-with-lease`, a stash or a new branch. If force is the only way, the
description of the command must say why force is necessary, not what the command
does. The guard hook refuses a force flag when the description gives no reason.

Write open questions in `QUESTIONS.md`. Each question carries a recommendation.
The recommendation gives the reason, a concrete example for each option, the
cost and how to reverse the option. Each question has a status: ⬜ / 🚧 / ✅.
Change the status the moment the owner answers the question. In `PROGRESS.md`, put each
question directly above the task that it blocks.

Put a question to the repo owner when the run reaches the task that it blocks,
and not before. If the owner gave an answer ahead of time, record where the
answer came from. Do not ask the question again.

Use questions for decisions only. If this repository can answer a question, the
agent reads the repository for the answer. An unanswered question blocks its
task, whatever its mark.

The mark sets how you put the question. Put a 🟦 routine question in one line.
For a ⚠️ critical question, start with what the wrong answer costs. A question is
critical if it is hard, unreversible, or carries a security consequence.

## Commands

```bash
npm run version:check  # plugin.json version bumped
npm run check          # the pre-commit gates
npm run size:test      # scripts/pr-size.js
npm run guard:test     # hooks/guard-signature.py
npm run manifest:test  # command manifests against the directory rules
```

## Which doc owns what

| Doc                              | Owns                                                                  |
| -------------------------------- | --------------------------------------------------------------------- |
| `CLAUDE.md`                      | the rules: workflow, commands, code standards                         |
| `README.md`                      | the plugin: what it does, its skills and agents, how to install it    |
| `examples/workflow.example.json` | the shape of `.claude/workflow.json` every skill reads                |
