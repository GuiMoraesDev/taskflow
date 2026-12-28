---
description: Continue the plan from the next pending task, or run the one task that you name
argument-hint: "[TASK-ID]"
allowed-tools: Read, Glob, Grep
---

Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.

Find the plan as the `plan-start` skill's **Where plans live** section says. If
the plan has no `PLAN.md`, first do **Convert an old plan** of `plan-start`. Then
follow the `task-run` skill from step 1.

- **Without an argument:** start each pull request that can start. Continue through the
  frontier, as `task-run` says.
- **With `$1`:** run only the task that `$1` names. Then give the final report. If a
  blocker of the task is open, name the blocker.

Before you start each task, give its ID, its pull request and its model in one line.
