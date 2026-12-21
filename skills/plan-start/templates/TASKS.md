# Task details — <Short Title>

`SCOPE.md` contains the scope. `QUESTIONS.md` contains the open questions.
`PROGRESS.md` contains the status. This file contains only the details of the
work.

The plan divides the work into **pull requests**, and divides each pull request
into **tasks**.

- A **pull request** is the unit that the owner reviews on GitHub. It has one
  topic and one branch. It has a maximum of `pullRequests.maxLines` changed lines
  of code (400 if `workflow.json` does not set a different value). It has a
  maximum of `maxTotalLines` changed lines in total (600). Tests and docs in
  `codeExcludes` count only in the total. Generated files count in neither
  limit. The section of the pull request tells what the owner will see on
  GitHub. This is the title, the branch, the commits in order, the files and
  the acceptance criteria that it proves.
- A **task** is one commit on that branch. Apply each task alone, and get a
  review of it before the next task. Each task declares a category and the model
  that must do it. Make the change on that model. If the session already runs
  the model, apply ⚙️ and 🔧 tasks inline. For 🧠 tasks, and for each model
  change, start a subagent on that model. A task that you apply on the wrong
  model is a deviation.

Category: 🔴 bug · 🟡 refactor · 🟢 chore · 🔍 investigation
Model: 🧠 deep · ⚙️ single-surface · 🔧 mechanical · 🙋 human

If a task names an open question in **Blocked by**, do not start the task until
`QUESTIONS.md` has the answer. Do not start a task while the acceptance criteria
of its pull request are still 📋 in discussion.

**Cut vertically.** A task moves one behaviour through all the layers that it
touches: schema, service, view and test. When the task is complete, something is
true that a person can observe. "Add the column" is a layer, not a task. It
passes the gates, but it gives a reviewer nothing to examine. To check a task,
say what is true after the commit that was not true before it.

**Tests come first.** Each task that changes behaviour names the tests that it
adds or changes. Each test connects to an acceptance criterion. Watch these
tests fail before you write the implementation. A task that changes no
behaviour says **No new test** and gives the reason.

---

## PR-1 · feat: <title exactly as it will appear on GitHub>

**Branch:** `feat/<slug>` → `main` · **Size:** ~310 / 400 code · ~450 / 600 total
· **Tasks:** TASK-1, TASK-2 · **Depends on:** — · **Stack:** — · **Labels:** —

**What you will see on GitHub:** a draft that TASK-1 opens, and one commit for
each task below. The workflow marks the draft ready for review after the TASK-2
commit. The diff changes `src/auth/login.ts`, `src/auth/limiter.ts` and their
tests. To review it, compare each acceptance criterion with the test that
proves it.

**Acceptance criteria:** ✅ agreed YYYY-MM-DD

- **AC-1** — Given an account with five failed logins in the last minute, when a
  sixth attempt arrives, then the service refuses it with 429 and does not check
  the password.
- **AC-2** — Given an account with failed attempts, when a login succeeds, then
  the counter resets to zero.

### TASK-1 · <Task title>

**Category:** 🔴 Bug · **Model:** 🧠 Opus · **Blocked by:** — · **Covers:** AC-1

**Files:** `src/auth/limiter.ts`, `src/auth/limiter.test.ts`

Tell what is wrong now and what the behaviour must be.

**Tests (red first):**

| Test | Covers | Why it matters |
| ---- | ------ | -------------- |
| `it("refuses the sixth failed login within a minute with 429")` | AC-1 | Locks the threshold. It fails now because no code counts the attempts |
| `it("does not check the password once the limit is hit")` | AC-1 | Without it, a limited account still leaks timing data through the password check |

**Implementation:** the approach: what to add, remove or change. Add a snippet
only where the change is not obvious.

**Verification:** the tests above. They are red before the implementation and
green after it. The rest of the suite stays green.

---

### TASK-2 · <Task title>

**Category:** 🟡 Refactor · **Model:** ⚙️ Sonnet · **Blocked by:** Q1 · **Covers:** —

**Files:** `src/path/to/another.ts`

...

**Tests:** No new test. The change moves code, but it does not change what the
code does. The existing suite stays green before and after the change. Name each
test that you must move or point to the new code.

---

## PR-2 · chore: <title>

**Branch:** `chore/<slug>` → `main` · **Size:** ~20 / 400 code · ~20 / 600 total · **Tasks:**
TASK-3 · **Depends on:** — · **Stack:** — · **Labels:** —

**What you will see on GitHub:** ...

**Acceptance criteria:** none. This pull request changes no behaviour, and it
says so here.

### TASK-3 · <Task title>

**Category:** 🟢 Chore · **Model:** 🙋 Human · **Blocked by:** — · **Covers:** —

**Files:** `<what the owner has to touch>`

A step that no model can complete. For example: a credential, a merge, a
dashboard, or a diagram that the repo keeps in a canvas format. The step has a
row so that the plan tracks it and does not assume it. It stays ⬜ until the
repo owner does it. Describe the "done" state of the step.

**Tests:** No new test. Nothing in the repo changes behaviour.

---

## Wide mechanical changes

Use this structure when one change breaks call sites across all the codebase at
the same time. For example: a rename, a shared symbol with a new type, or a
module that moves. No vertical slice stays green here. Thus the plan says so and
puts the work in a sequence. The plan does not pretend that a slice can stay
green.

There are three phases. Each phase is a separate task:

| Phase        | Task                                                              | Blocked by         |
| ------------ | ----------------------------------------------------------------- | ------------------ |
| **Expand**   | Add the new form next to the old form. Nothing breaks and nothing migrates | —                  |
| **Migrate**  | Move the call sites to the new form in batches. Make each batch small enough to stay green alone: one package, one directory, or the size that the blast radius permits. One batch is one task | the expand task    |
| **Contract** | Delete the old form when no caller remains                        | every migrate task |

Make the size of the batches agree with what stays green, not with what is tidy.
If one batch alone cannot go green, write this in the plan. Do not ship a red
commit. This is a scope question for the owner. Do not solve it with a bigger
batch.

The line budget applies here too. Put the phases into pull requests, and keep
each pull request below the budget. Usually: the expand phase in one pull
request, the migrate batches in as many as the budget needs, and the contract
phase in the last.

### TASK-4 · Expand: add `<new form>` alongside `<old form>`

**Category:** 🟡 Refactor · **Model:** ⚙️ Sonnet · **Blocked by:** — · **Covers:** —

**Files:** `src/path/to/definition.ts`

**Tests:** No new test. The suite stays green, and no call site is on the new
form yet.

---

### TASK-5 · Migrate `<area>` to `<new form>`

**Category:** 🟡 Refactor · **Model:** 🔧 Haiku · **Blocked by:** TASK-4 · **Covers:** —

**Files:** `src/<area>/**`

One batch. Put the boundary in the title, so that the batches read as a set.
Give each batch its own row.

**Tests:** No new test. The suite stays green with this batch on the new form
and the other batches still on the old form.

---

### TASK-6 · Contract: remove `<old form>`

**Category:** 🟡 Refactor · **Model:** ⚙️ Sonnet · **Blocked by:** TASK-5, and
every other migrate task · **Covers:** —

**Files:** `src/path/to/definition.ts`

**Tests:** No new test. The old form has no callers (tell how you checked this),
and the suite stays green.
