---
name: standards-review
description: Audit a diff against the standards that the CLAUDE.md of the repo gives (abstraction, comments, register, boundaries, naming). Use this skill before a commit, when you review a branch or PR, or when the user asks if a change follows the standards.
---

# standards-review

`/code-review` finds correctness bugs. This skill examines a different
dimension: does the code read like the remainder of the repo?

**The `CLAUDE.md` of the repo owns the standards. This skill owns the
procedure.** Read the `CLAUDE.md` first. A rule that it does not give is not a
finding here. Do not add your own preferences. Do not use a rule from a
different repo.

When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE:
follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style.
With any other value, keep the plain style and tell the owner one time that the value is not known.

## Scope

The default scope is `git diff <base>...HEAD`. When there is no base, the scope
is the working tree. Examine only changed lines. A standard that an unchanged
line breaks is not a finding of this review. There is one exception: a stale
comment on a line that you changed is always in scope, and you can delete it.

## Checks worth running

Apply only the checks that the standards of the repo give. Apply each check in
the form that the standards give it.

| Check                                   | What fails it                                                                                                                                                                                                                                                                                                                                 |
| --------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **Escape hatches from the type system** | A cast or a suppression where an annotation, a guard or narrowing is sufficient. A third-party `unknown` with no practical guard gets a typed wrapper. Propose the wrapper. Do not add a cast.                                                                                                                                                |
| **Premature abstraction**               | A helper, component, constant or file with exactly one caller. Put it inline. A unit that you can test alone is not reuse because of that. Test its branches through the caller that owns them. A single caller can have one type of wrapper: a third-party primitive in the shape of the repo                                               |
| **Comment bar**                         | The default is no comment. A comment stays only if it records a decision that the code cannot show, and without it, a competent reader will misunderstand the code. Examples: an order that looks arbitrary, a guard against a race, an external constraint with no documentation. Never write one comment for each enum member, object key or function step. Always try a rename first |
| **Chat-narrative leak**                 | "as requested", "as we discussed", "let's", text copied from a prompt; "previously X now Y", "no longer used", "an earlier rule said". Also each reference to a doc in progress that git ignores, for example "see TASKS.md" or "TASK-3", in code, comments, commit messages or test names                                                   |
| **Dependency direction**                | An import that goes back up the layers, or a write to state that a different layer owns. If lint does not find it, the finding names the lint rule that can find it                                                                                                                                                                         |
| **Immutable by default**                | An accumulator that the code reassigns where a `map`/`filter`/`reduce` can do the same work. Sequential async code that must stop early uses recursion, not a mutable loop counter                                                                                                                                                           |
| **Derive once**                         | The code filters the same collection two times, or calculates a temporary count again from an array that it already has                                                                                                                                                                                                                      |
| **Boundary guards**                     | The code uses data that crosses a trust boundary without a runtime guard. Examples: persisted state, a cross-context message, an API envelope. Put the guard next to the type. The guard runs at the boundary that made the value wider, never on a literal that the compiler already knows                                                   |
| **User-facing copy**                    | Punctuation or words that break the stated convention of the repo for text that a user reads                                                                                                                                                                                                                                                  |
| **Test naming**                         | The suite names the unit. The case gives the behaviour in lowercase, with no "should" and no implementation detail                                                                                                                                                                                                                            |

## Test changes

Run this check whatever the `CLAUDE.md` of the repo says. A weaker test hides a
broken behaviour from each later reviewer and gate. The check applies to each
changed test:

- a changed or removed assertion
- a deleted or skipped case
- an edited fixture
- a mock
- a timeout
- a snapshot

For each changed test, decide which of these it is:

- **Follows a behaviour change.** The production part of the diff changes the
  behaviour that this test pins. The new expectation gives the new intended
  behaviour. You can trace it to the task or the requirement. It pins the
  behaviour at least as tightly as before.
- **Bent to pass.** The expectation changed to agree with the current output of
  the code, and no intended behaviour change caused it. Or, the test pins less
  than before.

Signs of a bent test:

- An assertion is looser: an exact match became partial, a value became
  `toBeDefined` or truthy, a count became "at least".
- The observed value replaced an expected value, and no production change
  explains the new value.
- The diff deletes or skips a case, gives it `.only` or marks it fixme. A
  table-driven case has fewer rows.
- A mock is wider and now accepts the call that failed. The diff removes an
  error-path assertion.
- A timeout is longer, or the diff adds retries, to stop a failure. The diff
  regenerates a snapshot completely.
- The diff changes a fixture, so that the input that failed does not occur.
- A title has a new name that does not give what the test checks.

For each bent change, give two items:

- **Coverage lost.** The behaviour, branch or input that the test no longer
  pins.
- **Behaviour risk.** Can the production change behind it break current
  behaviour for a caller or a user? Give a concrete scenario: "an upload with a
  refund now totals 4290 cents too high". If you cannot name a risk, say so.

These findings are ⚠️ and they come first in the report, before all standards
findings. They are an alert for the owner to decide on. Never fix them silently
with a new rewrite of the test. For a test change that follows a
behaviour change, write one line. The line gives the change that justifies it.

## Reporting

For each hunk, read the file around it. You cannot see a single-caller helper
from the hunk alone. Keep a finding only if it stays valid after the objection
of a competent reader.

A finding names the file, the line, the rule that it breaks and the concrete
result. It must be sufficiently specific that a person can fix it without a
conversation. Put the findings in order of severity, the most severe first. Put
all test-change alerts before the other findings.

These are not findings:

- a style that the repo already accepts
- a rule that an unchanged line breaks
- a preference that `CLAUDE.md` does not give
- a recommendation that has only symmetry as its reason

At the end, write one line that names what you checked and found clean. When
nothing failed, say so clearly. A clean diff is a result. Do not make up a
small finding because of it.
