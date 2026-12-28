# PR-1: feat: <title exactly as GitHub will show it>

**Branch:** `feat/<slug>` → `main` · **Depends on:** — · **Stack:** — · **Version:** — · **Ticket:** — · **Labels:** — · **Size:** ~310 / 400 code · ~450 / 600 total (a guide)

## Progress

Status: ⬜ pending · 🔄 in progress · ✅ done · ⚠️ partial · ❌ skipped · 🚧 blocked

| Status | ID | Model | Summary |
| ------ | -- | ----- | ------- |
| ✅ done `abc1234` | TASK-1 | 🧠 Opus | <what is true after the commit> |
| 🚧 blocked on Q2 | TASK-2 | ⚙️ Sonnet | <what is true after the commit> |
| ⬜ pending | TASK-3 | 🙋 Owner | <a merge, a login or a credential, and its "done" state> |

## Questions

Status: ⬜ unanswered · 🚧 partly answered · ✅ answered. The heading is the only place for the status.

### ✅ Q1 · 🟦 <the question, in one line>

**Decision:** **B**. <the reason> · **Source:** owner, kickoff YYYY-MM-DD

### ⬜ Q2 · ⚠️ <a new critical question, in one line>

**Blocks:** TASK-2
**Consequence of getting this wrong:** <the concrete failure, in the words of an incident report>
**The ask:** <what the ticket, the owner or an earlier answer asks for>
**What it needs:** <the decision that the code cannot make>

- **A:** <what it means>. Consequence: <who gets access, what becomes unreversible>
- **B:** <what it means>. Consequence: <the same, for B>

**Recommendation:** B.

- **Why:** <evidence that the owner can check, and why A loses>
- **What it looks like:** <the concrete result of each option>
- **What it costs:** <what B loses>
- **Reversible by:** <how to undo it, and the cost>

## Acceptance criteria and tests: 📋 in discussion

- **AC-1:** Given <a state>, when <an event>, then <one observable result>.
- **AC-2:** Given <a state>, when <an error>, then <one observable result>.

## Tasks

Category: 🔴 bug · 🟡 refactor · 🟢 chore · 🔍 investigation

### TASK-1: <title>

**Category:** 🔴 Bug · **Model:** 🧠 Opus · **Covers:** AC-1, AC-2

**Files:** `src/path/file.ts`, `src/path/file.test.ts`

**Approach:** <what is wrong now, and what to add, remove or change>

| Test | Covers | Why it is important |
| ---- | ------ | ------------------- |
| `it("<behaviour>")` | AC-1 | <the regression that it catches, and why it fails now> |

### TASK-2: <title>

**Category:** 🟡 Refactor · **Model:** ⚙️ Sonnet · **Covers:** —

**Files:** `src/path/other.ts`

**Approach:** <what to change>

**No new test:** <the reason, for example: the current suite proves the behaviour before and after>

## Log

One entry for each task, answer and deviation. Give the hash, the change, the tests from red to green and the suite counts.

- **YYYY-MM-DD:** AC-1 and AC-2 agreed. The owner approved the test table.
- **YYYY-MM-DD:** TASK-1 done (`abc1234`, draft #12, 140 / 400 code). <The change.> 2 tests went from red to green. 42 unit green.
- **YYYY-MM-DD:** Q1 decided by the agent: **B**. <The reason, and how to reverse it.>
- **YYYY-MM-DD:** TASK-2 done (`def5678`). **Deviation:** the plan said X. Y was true. The task did Z.
- **YYYY-MM-DD:** Review feedback: [comment](https://github.com/owner/repo/pull/12#discussion_r1) **valid**, cause test gap. Fix: TASK-4.
