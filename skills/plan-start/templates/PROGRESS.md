# Progress — <Short Title>

Status: ⬜ pending · 🔄 in progress · ✅ done · ⚠️ partial · ❌ skipped · 🚧 blocked
Pull request: 📋 criteria in discussion · ⬜ not opened · 📝 draft · 👀 ready for review · ✅ merged
Category: 🔴 bug · 🟡 refactor · 🟢 chore · 🔍 investigation · ❓ question · 🔀 pull request
Model: 🧠 deep · ⚙️ single-surface · 🔧 mechanical · 🙋 human

This file has one ledger, in the order of execution. Each **pull request row**
is above the tasks that go on its branch. Thus the table shows the same order as
GitHub. **A question is in the row immediately above the task that it blocks.**
🙋 The repo owner owns each question. Thus the order of the table is the order
in which the run needs each item.

| Status                     | ID     | Category    | Owner     | Summary                                                     |
| -------------------------- | ------ | ----------- | --------- | ----------------------------------------------------------- |
| 📝 draft #12                | PR-1   | 🔀 PR        | —         | feat: rate-limit login · `feat/login-rate-limit` · ~310 / 400 code · ~450 / 600 total |
| ✅ done                     | TASK-1 | 🔴 Bug       | 🧠 Opus    | Short description                                           |
| ⬜ unanswered               | Q1     | ❓ 🟦         | 🙋 Owner   | Short question — blocks TASK-2                              |
| 🚧 blocked on Q1            | TASK-2 | 🟡 Refactor  | ⚙️ Sonnet | Short description                                           |
| 📋 criteria in discussion   | PR-2   | 🔀 PR        | —         | fix: <title> · `fix/<slug>` · ~120 / 400 code · ~180 / 600 total |
| 🚧 blocking TASK-5          | Q2     | ❓ ⚠️        | 🙋 Owner   | Short question — blocks TASK-5                              |
| 🚧 blocked on Q2            | TASK-5 | 🟡 Refactor  | ⚙️ Sonnet | Short description                                           |
| ⬜ not opened               | PR-3   | 🔀 PR        | —         | chore: <title> · `chore/<slug>` · ~20 / 400 code · ~20 / 600 total |
| ✅ answered: **B**          | Q3     | ❓ 🟦         | 🙋 Owner   | Short question — blocks TASK-7                              |
| ⬜ pending                  | TASK-7 | 🟢 Chore     | 🙋 Owner   | A step only the owner can do                                |

A pull request row changes 📋 → ⬜ when the owner agrees its acceptance
criteria. It changes → 📝 when its first task opens the draft. It changes → 👀
when you commit its last task. It changes → ✅ when the owner merges it. When
the draft is open, its summary shows the measured size. Its tasks cannot start
while the row is 📋.

`QUESTIONS.md` holds the full text of each question: the options, the
consequences and the recommendation. This table holds the position and the
state, not the argument.

## How question rows move

- **Ask late.** Put a ❓ row to the owner when the run gets to the task below
  it. Never put it at the start of the session. Do not start a plan with a
  series of questions.
- **Accept early.** If the owner answers before the run asks, record the
  decision in `QUESTIONS.md`. Change the row to ✅ immediately. Never ask a
  question again if it has an answer.
- **Unanswered when its task comes up:** change the row to 🚧, and the task
  too. Do not start the task. Put the question to the owner. If the question is
  ⚠️, give its consequences. Wait for a real answer.
- **An answer that does not settle it** - the answer is not clear, or it opens a
  topic that the plan did not examine. Keep the row 🚧. Do not guess the meaning
  of a half-answer from the owner. Ask again. A guess is worse than a second
  question.

No question gets a default answer. A recommendation lets the owner answer in
one word. It does not let the run continue without the owner. If a plan decides
its own open questions, those questions did not block it.

## The frontier

The **frontier** is each ⬜ task that has all its blockers settled and its pull
request criteria agreed. This is the work that the run can start now. A blocked
task stops only itself, not the run. If a different task does not depend on the
open question, that task is on the frontier. The run can start it.

The order of the ledger is the intended order. Thus the default choice is the
top of the frontier. You can take a different task, but tell the owner. Name the
row that you take and the blocked row that you go past. Do not change the order
of the ledger. A changed order hides a task that cannot continue.

If the frontier is empty and the plan is not complete, each remaining task
waits for the owner. Tell the owner exactly that, and list what the owner must
do.

Record the model that the task actually used. If the plan gave a task 🔧 and
the run applied it on ⚙️, record a deviation in the session log.

---

## Session Log

Write one entry for each applied task, when you commit the work. Give the
commit hash and what actually changed. Record each difference from the plan.
Write an entry for each answered question too. The decision is part of the
history of the work.

**YYYY-MM-DD** — PR-1 acceptance criteria agreed: AC-1, AC-2. One line about
what the discussion changed: a criterion that it removed, divided or added.

**YYYY-MM-DD** — Q1 answered: **A**, by the owner at the gate. One line about
the reasons of the owner. If you moved a decision to the decision record of the
repo, write it here, with its location.

**YYYY-MM-DD** — TASK-1 applied (`abc1234`, PR-1 draft #12, 140 / 400 code · 210 / 600 total). What
changed, in one or two sentences. Tests: 2 added. They failed before the
implementation for the given reason, and passed after it. For a bug: what the
defect actually was. 42 unit / 7 e2e green.

**YYYY-MM-DD** — TASK-2 applied (`def5678`). **Deviation:** the plan gave X, but
Y was true. Thus this task does Z. Record each deviation here. Do this when the
deviation made the task larger and when it made the task smaller.

**YYYY-MM-DD** — Review feedback on PR-1 (#12):
[comment](https://github.com/owner/repo/pull/12#discussion_r1) **valid**, cause
test gap. The criteria included the empty-input case, but no test examined it.
Fix: TASK-9.
