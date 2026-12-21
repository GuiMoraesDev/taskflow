# Open questions — <Short Title>

This file holds the decisions that the plan cannot make itself. Each question
has a number and is in the order of the task that needs it. The repo owner owns
each question. The owner answers **here**, not in a chat message that goes out
of view.

**An unanswered question blocks its task.** The run stops at that task and waits
for the owner. A recommendation is advice that the owner can accept in one
word. Only the owner can accept it. The owner made each decision that this file
records.

Risk: 🟦 routine · ⚠️ critical

The mark tells how difficult the question is and how much the answer costs. It
does not tell if the question blocks. Both marks block.

| Mark | Means                                                                                                                    | How it is put to the owner                                                                        |
| ---- | ------------------------------------------------------------------------------------------------------------------------ | ----------------------------------------------------------------------------------------------------- |
| 🟦   | A preference, a name or a default. It costs little to reverse                                                            | Give the question and the recommendation. Usually the owner answers in one line                   |
| ⚠️   | Difficult, expensive to reverse, very specific to this business, high priority, **or with any security consequence** | Give the consequence first, then the options. The owner must see the cost of a wrong answer   |

⚠️ is not a feeling. Use it each time the answer changes who can read or write
data. Use it each time the answer crosses a trust boundary or touches
authorization. Examples: an object reference without an ownership check (IDOR),
a permission default and a token lifetime. Other examples: a field added to a
public response, a rate limit and any logged data. If a wrong answer makes a
vulnerability and not a preference, the mark is ⚠️.

**Each question has a recommendation, and the recommendation gives its
reasons.** A question without a recommendation is unfinished work that you give
to the owner. A bare "A, because it is simpler" is also unfinished work. The
owner did not read the code, so the recommendation must tell what you saw. It
gives:

- **Why** - the reason for the decision. Connect it to something the owner can
  examine: the code, the spec, the design or the existing behaviour. Also tell
  why the other options are worse, not only why this option is better.
- **What it looks like** - a concrete example: the copy that the user sees, the
  payload, or the row before and after. For a copy or UX choice, give **one
  example per option**. Then the owner compares results, not descriptions.
- **What it costs** - what this option loses, or what more work it needs.
- **Reversible by** - how to undo it, and how much that costs.

**This file holds only decisions.** If the repository has the answer, read it
there. Do not ask the owner. The answer can be in the code, the config, the git
history or the CI workflow. An unanswered question stops its task. Thus a
question that the repo can answer stops the work for no reason.

## Status

Each question has a status marker in its heading and in this table. The two
markers must always agree:

- ⬜ unanswered
- 🚧 partly answered - the answer is not clear or it opened a new question
- ✅ answered

When the owner answers, change the question to ✅ in the same turn. Change the
heading, this table and the `PROGRESS.md` row together. A reader sees a question
as open if the body records a decision and the heading still shows ⬜.

| ID | Mark | Question            | Blocks | Status                  |
| -- | ---- | ------------------- | ------ | ----------------------- |
| Q1 | 🟦   | <one-line question> | TASK-2 | ⬜ unanswered           |
| Q2 | ⚠️   | <one-line question> | TASK-5 | ⬜ unanswered           |
| Q3 | 🟦   | <one-line question> | TASK-7 | ✅ answered: **B**      |

## Provenance

Each decision records its source. A choice from a design conversation and a
choice at the gate are different types of evidence:

- **owner, at the gate** - the run asked it when the run got to its task, and
  the owner answered then.
- **owner, in the grilling** - the owner gave the answer in a grilling round at
  plan-start.
- **owner, ahead of time** - the owner gave the answer in conversation before
  the run got to the question. You copy the answer into this file.
- **prior decision** - an existing ADR or a previous plan gave the answer.
  Record the source of the answer. Do not discuss the decision again.

---

### ⬜ Q1 · 🟦 <the question, in one line>

**Blocks:** TASK-2 · **Asked when:** before TASK-2 starts

**The ask:** what the ticket, the owner or an earlier answer asks for.
**What it needs:** the decision that the plan examined and could not make from
the code.

**Options:**

- **A —** what it means, and what it costs.
- **B —** what it means, and what it costs.

**Recommendation:** A.

- **Why:** the reason for the decision. Connect it to what the code or the spec
  shows. Tell why B is worse.
- **What it looks like:** under A, the user sees "..."; under B, they see "...".
- **What it costs:** what A loses, or what more work it needs.
- **Reversible by:** how to undo it, and the cost.

**Decision:** _unanswered — TASK-2 is blocked_

---

### ⬜ Q2 · ⚠️ <the question, in one line>

**Blocks:** TASK-5 · **Asked when:** before TASK-5 starts

**The ask:** what the ticket, the owner or an earlier answer asks for.
**What it needs:** the decision that the plan examined and could not make from
the code.

**Options:**

- **A —** what it means.
  **Consequence:** tell it clearly. Who gets access to what? What becomes
  unreversible? What breaks for existing clients? What needs a migration?
- **B —** what it means.
  **Consequence:** the same, for B.

**Recommendation:** B.

- **Why:** the reason for the decision, and why A is worse.
- **What it looks like:** the concrete result of each option.
- **What it costs:** what B loses.
- **Reversible by:** how to undo it, and the cost.

**Consequence of getting this wrong:** the concrete failure. Write "any
authenticated user could read another user's invoices by guessing the ID", not
"a security concern". Use the words that an incident report uses.

**Decision:** _unanswered — TASK-5 is blocked_

---

### ✅ Q3 · 🟦 <answered example>

**Blocks:** TASK-7 · **Asked when:** before TASK-7 starts

**Recommendation:** A, because ... .

**Decision:** **B** — a short reason, in the words of the owner.
**Provenance:** owner, ahead of time — 2026-01-01, given in conversation before
the run got to TASK-7. TASK-7 is not blocked, and the run does not ask this
again.

---

## When a decision outgrows this file

This file is a working document in a gitignored folder. When the project folder
goes, this file and its reasons go too. Put a decision that a future reader
needs in the repository.

Move a decision to the decision record of the repo when all three conditions
are true. These are the conditions of the ⚠️ mark. Here you apply them after
the decision:

1. **Hard to reverse** - a later change of mind has a real cost.
2. **Surprising without context** - a future reader will ask why the work
   was done this way.
3. **A genuine trade-off** - there were real alternatives, and the decision
   chose one for given reasons.

`.claude/workflow.json` `decisions.adrDir` gives the location of the decision
record. If the repo has no such location, tell the owner one time when the
owner makes the decision. Do not let the reasons disappear without a word.
