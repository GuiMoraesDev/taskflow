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

Use this format for a round:

```
❓ **Q1** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>

---

❓ **Q2** - **<question title>**: <question body, might be multiple paragraphs, including multiple choices>

➡️ <your recommended answer>
```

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

The session is complete when the frontier is empty. Then you visited each branch
of the design tree, and you made no silent assumption. Do not act on the result
until the user confirms that you and the user have the same understanding.
