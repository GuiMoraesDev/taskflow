---
description: Record a departure from the plan in the session log
argument-hint: "<what turned out differently>"
allowed-tools: Read, Glob
---

Append a session-log entry to the active `PROGRESS.md` - under the plan dir the
`plan-start` skill's **Where plans live** section locates - recording: `$1`

Shape it as: today's date, the task ID, the commit hash if one has landed, then
**Deviation:** what the plan called for, what turned out to be true, and what was
done instead.

Both directions count - a task that turned out unnecessary and a task that had to
do more than it said are equally worth writing down.

If the deviation changes the task's outcome, update its status marker too: ⚠️ for
partial (say what was left out), ❌ for skipped (say why).

When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE:
follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style.
With any other value, keep the plain style and tell the owner one time that the value is not known.

Write it in the register of a committed doc: state what is true, not the
conversation that produced it.
