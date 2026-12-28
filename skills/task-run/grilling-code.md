# Critical logic

A suite that passes proves that the code does what the tests say. Only the
owner can say if that is what the domain needs. Thus the run names the code
that most probably diverges from the domain need, so that the owner does not
have to find it.

## What counts

A test or code counts if it contains:

- domain business logic, branch conditions (`if` / `switch`), or state
  transitions;
- domain validation rules, error boundaries, or edge cases;
- data mappings, external service contracts, or persistence mutations.

All other tests and code go through the usual review: glue code, renames,
format changes and syntax.

## Where it is used

| Where | What |
| ----- | ---- |
| `plan-start` step 6 and the hard stop of `task-run`, the test tables | The test rows that pin these kinds get the questions below |
| `task-run` step 2 | The writer reports each site of these kinds that it writes, with the path and the line |
| `task-run` step 4 | The inline comments show the flagged sites, after the findings of the reviewer |

## Questioning the tests

With the test tables, ask **concise, high-impact questions** about intent, edge cases
and domain invariants. Do not ask about trivial syntax. Connect each question
to a test row:

> This test pins a fallback status when the payment fails. Is that the failure
> state your domain expects, or should it abort immediately?

Number the questions. Give your recommended answer with each question. If an
answer does not handle an edge case, challenge the answer on that edge case.
Name the edge case. Ask the owner what occurs in a case. Do not tell the owner
what occurs. If the answer does not agree with the test, that difference is the
finding. The owner decides which side is wrong.

If the writer selected a business rule (a default, a threshold, a fallback or an
order), that rule is a decision, not a fact. Use the decision rule of `SKILL.md`.
