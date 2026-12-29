# CLAUDE.md

## Workflow

Before you change code, create `PLAN.md` and one `PR-<n>.md` for each pull
request in `docs/projects/<project-name>/`. Run `/plan-start <project-name>` to
scaffold them. Only `task-run` does the work of a plan. No other pull request
workflow replaces it.

Split the plan into pull requests. Each pull request has one topic. The
size is a guide for an easy review, not a limit: 400 changed lines of code and
600 in total. The total includes tests and docs. Neither count includes the
lockfile. A larger pull request gives the reviewer a reading order.

Each pull request carries acceptance criteria. The repo owner agrees to the
criteria before any task of the pull request starts. A pull request has one
branch. Its first task opens the pull request as a draft. It becomes
ready after the final review of the plan. The pull request reaches the default branch only when the repo owner
reviews and merges it. The branch prefix, title prefix, labels and assignee
follow `pullRequests` in `.claude/workflow.json`.

Make one commit for each task. In a pull request, apply one task at a time.
When `pullRequests.parallel` is `true`, independent pull requests run at the same time, each in
its own worktree. Each task declares the model that must take it. Make the change inline when the
session already runs that model and only one pull request is active. If not, use a subagent that
runs on that model.

Write a test only for logic that can break: a branch, a loop, a parser, money,
security, a data write or a bug fix. Criteria can share a test. For each other
criterion, and each task with no criterion, the plan gives the reason for no test, and
the owner approves it.

Write the tests first. Derive the tests of each task from the criteria. Watch
the tests fail for the right reason before you write the implementation. Then
write the implementation to make the tests pass. The repo owner approves the
tests of the full plan one time, in the kickoff, with the reason why each test
matters. Log an added test. Do not make an approved test weaker without the
owner. An independent opus agent reviews each pull request. After the last one, it
reviews the full plan. Then the pull requests become one stack with `gh stack`, and the
last one has all the changes for QA.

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
