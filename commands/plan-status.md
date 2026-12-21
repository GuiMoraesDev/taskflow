---
description: Show the current plan's task table, open questions and last session-log entries
argument-hint: "[project-name]"
allowed-tools: Read, Glob
---

Find the active plan under the plan dir. The `plan-start` skill's
**Where plans live** section gives the plan dir. With an argument, use
`<plan dir>/$1/`. Without an argument, use the folder whose `PROGRESS.md` has
the most recent change. If the change times of several folders are close, list
the folders and ask the owner.

Read `PROGRESS.md` for the state and `QUESTIONS.md` for the text of the
questions.

When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE:
follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style.
With any other value, keep the plain style and tell the owner one time that the value is not known.

Report only these items:

1. The ledger in its current state. Group it under its pull request rows, and
   keep the questions in their positions. Add a count line:
   `n done · n in progress · n pending · n blocked`. Add one count line for the
   pull requests: `n merged · n ready · n draft · n not opened · n in discussion`.
   Give each opened pull request its number and its size against the two
   budgets (`N / 400 code · M / 600 total`). Flag each pull request that is over
   a budget.
2. Each **unanswered** (⬜) or **partly answered** (🚧) question. Give its ID,
   its mark, the task that it blocks, and its recommendation. Give the reason
   that decides the recommendation in one line. Each of these questions stops
   its task. Thus, say which tasks you cannot reach until the owner answers
   the questions. Flag the ⚠️ questions separately. The owner must examine the
   consequences of these questions.
3. The last three session-log entries, one line for each entry.
4. The **frontier**: each ⬜ task whose blockers are settled and whose pull
   request has agreed criteria. Give the model that each task declares. If the
   criteria of a pull request are still 📋, list that pull request as owed by
   the owner. The order of the ledger shows which task to prefer, so list that
   task first. Do not start any of the tasks.

   When the frontier is empty and the plan is not complete, say this clearly:
   each remaining task waits for the owner. Then list what the owner owes.

This report is a status report. It is not the question gate. A question in this
list is not a question that you ask the owner. Do not push the owner for an
answer to a question whose task is not the next task. Do not apply a
recommendation. If the owner answers a question all the same, record the answer
in `QUESTIONS.md`. Then change the question to ✅ in its heading, in the status
table and in its `PROGRESS.md` row.

If a question's heading, its status-table row and its `PROGRESS.md` row do not
agree, flag the question.

If a row is 🔄, the tree is clean and there is a commit after the time of the
marker, flag the row. Probably, nobody changed the marker to ✅.
