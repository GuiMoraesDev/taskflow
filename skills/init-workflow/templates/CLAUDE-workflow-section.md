# Workflow section for CLAUDE.md

Paste into the target repo's `CLAUDE.md`, replacing the bracketed values.

---

## Workflow

Before touching code, create `SCOPE.md`, `TASKS.md`, `QUESTIONS.md` and
`PROGRESS.md` in `<project-name>/` under the plan directory
`.claude/workflow.json` / `.claude/workflow.env` resolve (see plan-start). Run
`/plan-start <project-name>` to scaffold them.

<!-- Keep the next paragraph only if this repo also uses another planning or
     implementation workflow. Delete it otherwise: it answers a question a
     single-workflow repo never has to ask. -->

Applying a task goes through `task-run` - gates, review, one commit, session log.
Where a second workflow could also apply work, say here which one binds: two
pipelines tracking the same work give two answers about what is done, and the
choice of which owns it is the repo owner's, not something either tool settles.

The plan is split into pull requests - one topic each, under
`<MAX_LINES>` changed lines not counting tests and generated files - and each
pull request carries acceptance criteria agreed with the repo owner before any
of its tasks start. A pull request has one branch; its first task opens it as a
draft, its last marks it ready, and it reaches the default branch only when the
repo owner reviews and merges it. Its branch prefix, title prefix, labels,
assignee and stacking follow `pullRequests` in `.claude/workflow.json`.

One task per commit, applied and reviewed one at a time. Every task declares the
model that must take it, and its change is made on that model: ⚙️ and 🔧
inline when the session already runs it; 🧠, and any model switch, by a
subagent spawned on it. Tests come first: the task's tests are derived from the criteria, shown
to the repo owner with why each matters, and watched failing for the right
reason before the implementation is written to make them pass. A task that
changes no behaviour says so and why.

| Symbol | Model              | Scope                                                                                                     |
| ------ | ------------------ | --------------------------------------------------------------------------------------------------------- |
| 🧠     | <DEEP_MODEL>       | Crosses module boundaries, or touches <THE_RISKY_SUBSYSTEM>. Plans, sequencing and findings also run here |
| ⚙️     | <SURFACE_MODEL>    | One layer, one surface                                                                                    |
| 🔧     | <MECHANICAL_MODEL> | Mechanical, proven by the gates alone: rename, copy fix, version bump                                     |
| 🙋     | Human              | Only the repo owner can do it: a merge, a login, a credential                                             |

The tier binds whoever makes the change, and the mapping lives in
`.claude/workflow.json`. A task applied on the wrong model is a deviation for the
session log even when the diff is fine.

Gates before every commit: `<LINT_FIX>`, `<CHECK_TYPES>`, `<TEST_UNIT>`, plus
`<TEST_E2E>` when the change touches <E2E_TRIGGER_PATHS>. The pre-commit hook
runs <HOOK_COMMANDS> and never a test, so running them is on you.

Run a tool through the project's own script, even for a one-off: pass the
extra flags or paths after `--` (`npm run test:unit -- src/foo.test.ts`). When
no script fits, add one to `package.json` rather than calling the binary
(`npx eslint`, `npx tsc`) directly.

Commit messages and pull requests carry no AI signature - no `Co-Authored-By`
trailer for an AI, no "Generated with Claude Code" line - unless
`.claude/workflow.json` sets `aiSignature: true`.

A bug fix ships a test verified failing against the old behaviour. Deviations
from the plan go in the session log.

Git force flags are a last resort. Try the way without force first -
`--force-with-lease`, a stash, a new branch. When force is the only way, the
command's description says why it is necessary, not what it does; the guard
hook refuses a force flag without one.

Open questions live in `QUESTIONS.md`, each carrying a recommendation - why, a concrete example per option, the cost, how to reverse it - and a ⬜ / 🚧 / ✅ status that flips the moment it is answered, and sitting
in `PROGRESS.md` directly above the task it blocks. They are put to the repo
owner when the run reaches that task and not before, and an answer given ahead of
time is recorded with where it came from, rather than re-asked. Questions are for
decisions only: anything this repository can answer, the agent reads for itself.
An unanswered question blocks its task,
whatever its mark - the recommendation exists so the answer is cheap to give, not
so the work can proceed without it. The mark sets how the question is put: 🟦
routine goes over in a line, while ⚠️ critical - hard, unreversible, or carrying
a security consequence such as an unchecked object reference - leads with what
the wrong answer costs. An answer that leaves the next step genuinely unclear
blocks too.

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

Docs and diagrams are verified together, never one without the other.
