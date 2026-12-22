<!--
Adapted from the "grilling" skill in https://github.com/mattpocock/skills.

MIT License

Copyright (c) 2026 Matt Pocock

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
-->

# Grilling

Do not stop the interview until you and the user have the same understanding.
Show the work as a **design tree**. In the tree, each decision divides into the
decisions that depend on it.

Go through the tree in **rounds**. The **frontier** is all the decisions whose
prerequisites are already settled. These are the questions that you can ask
_now_, with no guess about answers that you did not get yet. Ask all the
frontier in one round. Number each question. Give your recommended answer for
each question. Then wait for the user's answers before the next round.

Use this format for a round. Each question tells what is asked, the decision
that it needs, the options and a recommendation with its reasons. The owner can
then answer in one word.

```
### ❓ **Q1** · 🟦 **<question title>**

**The ask:** <what the ticket, the owner or an earlier answer asks for>.
**What it needs:** For this, we need <the decision that the code cannot make>.

**Options:**
- **A.** <what it means, and what the user sees or what the payload is>.
- **B.** <...>.
- **C.** <...>.

➡️ **I recommend A.**
- **Why:** <evidence that the owner can check>. <why B and C lose>.
- **What it looks like:** <the result of A, and the result of B>.
- **What it costs:** <what A loses, or what more work it needs>.
- **Reversible by:** <how to undo it, and the cost>.

---

### ❓ **Q2** · ⚠️ **<question title>**

**Consequence of getting this wrong:** <the concrete failure, in the words of an incident report>.
**The ask:** <...>.
**What it needs:** For this, we need <...>.

**Options:**
- **A.** <what it means>. Consequence: <who gets access to what, what becomes unreversible>.
- **B.** <what it means>. Consequence: <the same, for B>.

➡️ **I recommend B.**
- **Why:** <...>.
- **What it looks like:** <...>.
- **What it costs:** <...>.
- **Reversible by:** <...>.
```

Give an option that the code shows to be wrong too, if the owner can think of
it. Tell why it is wrong. Mark a question ⚠️ with the rule of `SKILL.md`,
**The mark of a question**.

### Collect the answers in the question dialog

Write the full format of the round as text first. Then, in the same turn, call
`AskUserQuestion` to collect the answers. The dialog does not replace the text:
the text gives the reasons, the dialog gives the choice.

- Make one dialog question for each question of the round. Its `header` is the
  number, for example `Q1`, or `⚠️ Q2` for a critical question. Its `question`
  is the title of the question, ended with a question mark.
- Make one option for each option of the text. The `label` is the letter and
  a name of one to five words, for example `A. Inline toast`. The
  `description` tells what the user sees or what the payload is, in one line.
- Put the recommended option first, with `(Recommended)` after its label.
- Do not add an "Other" option. The dialog always adds it, and the owner uses
  it for an answer that the options do not cover, or for a question back.
- One call has a maximum of four questions. If the round has more, send a
  second call after the owner answers the first. Keep the numbers of the text.
- A question with only one option, or with an open answer, stays out of the
  dialog. Tell the owner to answer it in the reply.
- If the `AskUserQuestion` tool is not available, the owner answers in the
  reply. The text format alone is then the round.

An answer through Other is not a choice of an option. Read it with the rules
below: it can be a question from the owner, a partial answer or a conflict.

Apply these rules in each round:

- **Never ask a shorter question.** Each time that you ask a question again (a
  rerun, a resumed session, a reminder), use the full format. A one-line list
  can follow the full questions. It must never replace them. An owner who sees
  only a label must ask you what the label means.
- **Answer a question from the owner first.** If the owner asks a question
  instead of an answer, start that question with the answer. Then give the full
  format again. The question stays 🚧 until the owner decides.
- **Tell why a recommendation changed.** If a recommendation is different from
  an earlier round, give the old option and the new option. Tell why the old
  option now loses. A preference of the owner is not evidence: tie the change
  to something that the owner can check.
- **Ask a conflict as a new question.** If an answer changes an earlier answer,
  ask the conflict as its own question. Do not put it in the recommendation of
  a different question.

Each round that the user answers changes the shape of the tree. Settled
decisions move the frontier outward. They also unblock the questions that
depended on them. Calculate the frontier again. Then ask the next round. A
question can depend on the answer to another question that is still open in this
round. Put that question in a _later_ round, not in this round.

You find the _facts_. The user never finds them. A frontier question can need a
fact from the environment (filesystem, tools, etc.). Then send a sub-agent to
find the fact. Do not ask the user for information that you can find yourself.
Do not stop the round for the sub-agent. A sub-agent that still runs is a
prerequisite that is not settled. Thus, only the questions that depend on it wait
for the sub-agent's report. Ask the other frontier questions now. The user
makes the _decisions_. Ask the user each decision and wait for the answer.

The rounds are complete when the frontier is empty. Then you visited each branch
of the design tree, and you made no silent assumption. Ask no separate question to
confirm this. The agreement of `SKILL.md` step 6 confirms it, with the full plan.
