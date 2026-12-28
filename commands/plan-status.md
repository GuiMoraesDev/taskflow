---
description: Show the current plan's task table, open questions and last session-log entries
argument-hint: "[project-name]"
allowed-tools: Read, Glob
---

Find the active plan under the plan dir. The `plan-start` skill's
**Where plans live** section gives the plan dir. With an argument, use
`<plan dir>/$1/`. Without an argument, use the folder whose plan files have
the most recent change. If the change times of several folders are close, list
the folders and ask the owner.

Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.

Read `PLAN.md` for the pull requests and the decisions. Read each `PR-<n>.md`
for its progress, its questions and its log.

Report only these items:

1. The ledger in its current state. Group the tasks under their pull requests.
   Add a count line:
   `n done · n in progress · n pending · n blocked`. Add one count line for the
   pull requests: `n merged · n ready · n draft · n not opened · n in discussion`.
   Give each opened pull request its number and its size against the two
   guides (`N / 400 code · M / 600 total`). Flag each pull request that is over
   a guide.
2. Each **unanswered** (⬜) or **partly answered** (🚧) question. Give its ID,
   its mark, the task that it blocks, and its recommendation. Give the reason
   that decides the recommendation in one line. Each of these questions stops
   its task. Thus, say which tasks you cannot reach until the owner answers
   the questions. Flag the ⚠️ questions separately. The owner must examine the
   consequences of these questions.
3. The last three session-log entries, one line for each entry.
4. The **frontier**: each ⬜ task whose blockers are settled, in a pull request that
   is active or can start, with agreed criteria and tests. Give the model that each task declares. If the
   criteria of a pull request are still 📋, list that pull request as owed by
   the owner. The order of the ledger shows which task to prefer, so list that
   task first. Do not start any of the tasks.

   When the frontier is empty and the plan is not complete, say this clearly:
   no new task can start. List each 🔄 task, each task that
   waits for a different pull request, and what the owner owes. If each
   pull request is complete, say that only `finish.md` of `task-run` remains.

This report is a status report. Do not apply a recommendation. If the owner
answers a question, record the answer under the question in its `PR-<n>.md` and
change its heading to ✅.

Flag a 🔄 row if the tree is clean and a commit is more recent than the
marker. Probably, nobody changed the marker to ✅.
