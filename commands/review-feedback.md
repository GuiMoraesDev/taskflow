---
description: Judge a pull request's review comments, log each one, and suggest a process change
argument-hint: "<pr number>"
allowed-tools: Read, Glob, Grep, Bash(gh repo view:*), Bash(gh api:*)
---

Learn from the review of pull request `$1`. Read GitHub. Write nothing to
GitHub.

When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE:
follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style.
With any other value, keep the plain style and tell the owner one time that the value is not known.

1. **Fetch.** Find `{owner}/{repo}` with `gh repo view --json nameWithOwner`.
   Read the pull request (`gh api repos/{owner}/{repo}/pulls/$1`: title, head
   branch, body). Read its inline comments
   (`gh api repos/{owner}/{repo}/pulls/$1/comments`) and its reviews
   (`gh api repos/{owner}/{repo}/pulls/$1/reviews`). Keep only the reviews that
   have a body that is not empty. A reply is part of the thread that it answers.

2. **Set pointers aside.** A comment that the workflow posted itself is a
   pointer, not feedback. A pointer is one sentence that starts with
   "Look here:", as `task-run` step 9 writes them. List it as `pointer`, and do
   not judge its content. A reply under a pointer is feedback.

3. **Nothing to learn.** When no feedback remains, report
   `PR #$1: nothing to learn`. Add the pointer count, if there are pointers.
   Then stop. Change no file.

4. **Find the plan.** Find the plan dir as the `plan-start` skill's **Where
   plans live** section says. Then find the project whose `TASKS.md` names the
   head branch or the number of the pull request. If no plan names the branch
   or the number, stop. Ask the owner which plan the pull request belongs to.
   Write nothing until the owner answers. Read the criteria of the plan for
   this pull request and the `CLAUDE.md` of the repo. Also read the code that
   each comment refers to, at the head of the pull request.

5. **Judge each comment** against those three items: the criteria, the code and
   `CLAUDE.md`. Never accept a comment only because a reviewer wrote it. A
   reviewer can be wrong.

   | Verdict | When |
   | ------- | ---- |
   | **valid** | The comment is correct, and the change that it asks for belongs in this pull request |
   | **partly valid** | Part of the comment is correct. Say which part |
   | **not applicable** | The comment is wrong, the comment is already handled, it is out of scope, or it contradicts an agreed criterion or `CLAUDE.md` |

   Give each comment a reason of one line and a cause:

   | Cause | The miss was in |
   | ----- | --------------- |
   | spec gap | the criteria never said it |
   | test gap | the criteria said it, but no test proved it |
   | implementation | the test passed, but the code is still wrong |
   | review miss | `pr-reviewer` or the self-check had to find it, and did not |
   | taste | a preference that no rule decides |

6. **Log.** For each comment, add one session-log entry at the end of the
   `PROGRESS.md` of the plan. Use the shape that its template shows:

   - the link of the comment
   - the verdict
   - the cause
   - the fix (the new task) or the reason for no action

7. **Tasks.** Each valid comment becomes a new task on the branch of the same
   pull request. The valid part of a partly valid comment also becomes a new
   task. Add each new task to `TASKS.md` and to the rows of the pull request in
   `PROGRESS.md` as ⬜. Give it a model tier in the same way as `plan-start`.
   Do not start the new tasks.

8. **Report**, and nothing else:

   ```
   PR #<n> - <k> comments, <p> pointers

   | Comment | Verdict | Cause | Action |
   | ------- | ------- | ----- | ------ |
   | <path:line or review>: <gist> | valid | test gap | TASK-9 |

   Process change: <skill> <step or section>: <the change>.
   ```

   Give at least one process change. Get it from the causes, and put the most
   frequent cause first. Name the skill and the section to change, for example
   "plan-start step 7: add an example input and output to each criterion".
   Suggest the change. Do not edit a skill. If each comment in a run is taste,
   the run can say "none - every comment was taste". A nothing-to-learn run
   (step 3) does not suggest a process change.

Reply to nothing on GitHub. If a reply can help, write a draft of it in the
report. Post the reply only when the owner approves it.
