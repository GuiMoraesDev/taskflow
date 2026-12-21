# Survey

Survey the code that the work touches before you write the plan. Do not change
code during the survey.

## Facts are yours, decisions are the owner's

Answer each question that you can answer from the repository. Read the code, the
config, the git history, the lockfile and the CI workflow. An unanswered
question stops its task. If the answer to an open question is in the repository,
you caused the stop. A question that you could close yourself costs the owner a
round trip with no value.

Ask the owner only what the repository cannot tell you: a preference, a
priority, a trade-off or an intent. Find all other information yourself.

## Method

1. **Map the ground.** Find each file that the work probably touches, and the
   tests that cover these files. Report paths, not impressions.
2. **Find what the request did not know.** Find the parts of the request that
   are already done or impossible as the request states them. Also find the
   parts that depend on something that the request does not mention. This is
   the most valuable half of your output.
3. **Cut into commits.** Each task is one commit: a single coherent change that
   keeps the tree green. If one commit message cannot describe it, it is two
   tasks. Put the tasks in an order where no task depends on a later task.

   Cut **vertically**. A task should carry one behaviour through each layer that
   it touches (schema, service, view, test). Then the complete task makes
   something observably true. A task can deliver one horizontal layer ("add the
   column"). That task obeys the letter of the one-commit-green rule, but it
   delivers nothing that a reviewer can check.

   **Wide mechanical changes are the exception.** Say that they are the
   exception. Do not force them into vertical slices. Some changes break call
   sites across the full codebase at one time, for example a rename or a shared
   symbol with a new type. For these changes, no vertical slice stays green.
   Do such a change in the sequence expand, migrate, contract. First, add the
   new form next to the old form. Then migrate the call sites in batches. Make
   each batch small enough to stay green alone. Each batch is a separate task.
   Last, delete the old form in a task that each batch blocks.
4. **Group the tasks into pull requests.** Give each pull request one topic: a
   feature, a fix or the refactor of one area. Each pull request stays under two
   budgets from `.claude/workflow.json`. The two budgets count additions plus
   deletions. The code stays under `pullRequests.maxLines` (400 if it has no
   value). The code plus the `codeExcludes` paths (tests, listed docs) stays
   under `maxTotalLines` (600 if it has no value). The `excludeFromCount` files
   (lockfiles, generated files) count in neither budget. Estimate the size of
   each pull request from the files that you read. If a pull request is over a
   budget, split it by topic or by file group. Do not split it through the
   middle of a behaviour.
   Write a draft of the **acceptance criteria** for each pull request. Each
   criterion is an observable result in given/when/then form. Make each
   criterion specific enough that a test can fail against it. Number the
   criteria AC-1, AC-2 across the full plan. Include the error paths and the
   current behaviour that must not move. The owner will agree to the criteria
   or edit them.
5. **Name each task's tests.** For a task that changes behaviour, name the tests
   that it adds or changes. For each test, give the criterion that it covers and
   the regression that it will catch. Also tell why the test fails against the
   current code. For a task that does not change behaviour, write **No new
   test** and give the reason. Examples: a refactor that the current suite
   keeps green, a bump, a docs edit.
6. **Assign a model per task.**
   - deep 🧠 - the task crosses module boundaries, or touches the subsystem
     that the repo's CLAUDE.md names as risky
   - single-surface ⚙️ - one layer, one view, one service, one spec
   - mechanical 🔧 - the gates alone prove the task: rename, copy fix, version
     bump
   - human 🙋 - a diagram, a merge, a login. Only a human can do these tasks
7. **Draw the scope line.** Name explicitly the out-of-scope areas that are
   attractive.
8. **Attach each question to a task.** A question exists because a task cannot
   start without its answer. Name that task. If a question has no task, the
   decision is already made or is not a problem for this plan.

## Output

The output has four sections. They agree with the four files that the plan goes
into.

- **Scope** - what is in scope, and the attractive areas that are out of scope.
  The constraints. What "done" means.
- **Pull requests** - one block for each pull request. Give the title, the
  branch and the base. Give the estimated size against the two budgets
  (`~N / 400 code · ~M / 600 total`). Also give the task IDs that it holds, what
  the owner will see on GitHub, and the draft acceptance criteria.
- **Tasks** - a table with these columns: ID, pull request, title, category,
  model, files, blocking question IDs, criteria covered. After the table, write
  a short paragraph for each task. Give the approach and the tests. For each
  test, give the criterion and why the test is important. Or give No new test
  and the reason.
- **Open questions** - the decisions that the plan cannot make alone. Number
  them in the order that their tasks need them. Include only a decision that the
  repository could not give you. Do not guess an answer to make the table look
  complete. Never give the owner a question without a recommendation.
  Each question has:
  - the task that it blocks
  - the options, and the cost of each option
  - a **recommendation**, always. The recommendation gives:
    - why it is the best option, with a reference to something that you read,
      and why the other options are not as good;
    - what each option looks like in practice: the copy, the payload, the row
      before and after. For each copy or UX choice, give one example for each
      option;
    - its cost;
    - how easily you can reverse it.
  - a risk mark: **🟦 routine** (a preference or a default; cheap to reverse) or
    **⚠️ critical** (hard, expensive to reverse, specific to this business, high
    priority, or with a security consequence)

  Use ⚠️ if the answer changes who can read or write data. Also use ⚠️ if the
  answer crosses a trust boundary or touches authorization. Examples: an
  unchecked object reference (IDOR), a permission default, a token lifetime, a
  field added to a public response, a rate limit, any data in a log. For these
  questions, write the result of the wrong answer as an incident report does.
  Write "any authenticated user could read another user's invoices by guessing
  the ID", not "a security concern". If you cannot decide between the two marks,
  use ⚠️. The two marks both block their task. Thus, the only cost of a mark
  that is too high is an unnecessary description of a consequence. A mark that
  is too low can let an owner approve a vulnerability. Nobody then tells the
  owner that it is a vulnerability.

- **Findings** - all information that you found that contradicts the request.

Be concrete. A task with no file list is not a planned task. A "refactor the X
layer" task is a heading, not a task.
