---
description: Take the next pending task from the plan and run the one-task cycle
argument-hint: "[TASK-ID]"
allowed-tools: Read, Glob, Grep
---

Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.

Find the plan as the `plan-start` skill's **Where plans live** section says.
If the plan has no `PLAN.md`, first do **Convert an old plan** of `plan-start`.

Take the task that `$1` names. Without an argument, take the first ⬜ task row
in the `PR-<n>.md` files, in the order of `PLAN.md`, that obeys two conditions.
All its blockers are settled, and its pull request has agreed acceptance
criteria. If the frontier has more than
one such row, say which other rows you could take.

Before you do other work, state the task ID, its pull request, its category and
the model that it declares.

Then follow the `task-run` skill from step 0, which is the gate. The skill
applies one task, on the branch of its pull request. It writes the tests and
shows them red. Then it implements the task to green on the model of the task.
For ⚙️ and 🔧, the session does this inline when it runs that model. Else, a
subagent does it. A task that you apply on the wrong model is a deviation for
the session log. Then the skill self-checks the task against the tests that the
sitting approved. It runs the gates and the size check. It commits the task,
pushes it to its draft or ready pull request and records it in the session log.
Stop after the task. Do not start the next row in the same turn.

When `.claude/workflow.json` sets `pullRequests.parallel: true` and there is no
`$1`, take one frontier task from each independent pull request instead.
Independent pull requests have no **Depends on** between them. They are not on
one stack, and they share no file. Run them through the skill's
**Parallel pull requests** section. Before you start, name each task that you
take, with its pull request and its model.

The kickoff settled the questions. If a new ⚠️ question blocks this task, ask
it. If a new 🟦 question occurs, decide it, log it and report it.

A 🙋 row belongs to the repo owner. Report what is necessary and stop.
