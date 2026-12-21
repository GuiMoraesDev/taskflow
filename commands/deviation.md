---
description: Record a departure from the plan in the session log
argument-hint: "<what turned out differently>"
allowed-tools: Read, Glob
---

Add a session-log entry at the end of the active `PROGRESS.md`. The plan dir is
the one that the `plan-start` skill's **Where plans live** section gives. The
entry records: `$1`

Give the entry this shape:

1. today's date
2. the task ID
3. the commit hash, if a commit exists
4. **Deviation:** what the plan said to do, what was true, and what you did
   instead

Record deviations in the two directions. A task that was not necessary is a
deviation. A task that had to do more than it said is also a deviation. The two
types are equally important to record.

If the deviation changes the result of the task, also change its status
marker:

- ⚠️ for partial. Write what you did not do.
- ❌ for skipped. Write why.

When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE:
follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style.
With any other value, keep the plain style and tell the owner one time that the value is not known.

Write the entry in the register of a committed doc. State what is true. Do not
state the conversation that caused it.
