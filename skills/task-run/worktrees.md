# Parallel pull requests

Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.

Use this procedure when `pullRequests.parallel` is `true`. Each pull request has its
own worktree, so that the subagents cannot change the files of each other.

## Start

A pull request is **complete** when each task is ✅ or ❌ and its review has no blocker. A
⚠️ task counts only when the owner accepts it.
A skipped pull request (❌) counts as complete.
A 🙋 row that waits for a merge, and the tasks that depend on it, do not count.
A pull request is **active** from its worktree until it is complete, also when a task is 🚧.

A pull request can start when all of these conditions are true:

- its criteria and tests are agreed;
- each pull request that it depends on is complete. A merge by the owner is not necessary;
- no active pull request has a file of its tasks, except `.claude-plugin/plugin.json`.

Start each pull request that can start. Do this again each time that one is complete.

If `init-workflow` wrote files in this run, do this first in the main checkout: create the
branch of the first pull request in merge order and commit these files on it. That pull
request then works in the main checkout.
Its setup commit is the base of each pull request that starts from the default branch.

Create its worktree from the root of the repo. `<slug>` is the branch with each `/` changed to `-`.
`<base>` is `origin/<default branch>`, or the branch of the last pull request in merge order
that it depends on, that is not merged and that is not skipped:

```bash
git fetch origin
git worktree add --no-track -b <branch> .claude/worktrees/<slug> <base>
```

- If the branch exists, use `git worktree add .claude/worktrees/<slug> <branch>`. If the
  worktree exists, use it. If the main checkout has the branch, work there.
- If the pull request depends on more than one, merge the other branches that are not skipped.
  If one of them is already merged and `<base>` is the branch of a pull request, merge `origin/<default branch>` in its place.
- In a merge, only resolve conflicts. Put each other correction in its own commit after it: the
  rebase of `finish.md` drops merge commits.
- After each merge of a different pull request, tell the reviewer to ignore the merged commits.
- Copy each file of `worktree.copy` with `cp`. Never read these files: they can have secrets.
- Run the `worktree.setup` command in the worktree. A failure is a failed gate.

## Work

- Run each subagent and each long gate in the background. When one ends, do the next
  step of its pull request immediately. Do not wait for the other pull requests.
- When two or more pull requests are active, a subagent writes each change, also when the
  session runs the model of the task.
- Give the subagent the absolute path of its worktree. It changes files only there.
- Only the main session commits, pushes and writes plan files. The plan files are in the
  main checkout.
- Run each command of a pull request in its worktree: the gates, `docs-sync` and `pr-size.js`.
  Use `git -C <path>` and `gh pr create --head <branch>`. Give the worktree path to `pr-reviewer`.
- Run only one e2e run at a time, because two runs can use the same port or database.
- In one pull request, the tasks stay in order.

## A common file

If a pull request that is complete and not skipped changed the file that a task needs,
merge its branch first, as step 2 tells.

If a task needs a file of a different active pull request, do not change the file. The version
in `.claude-plugin/plugin.json` is the one exception.

1. Mark the task `🚧 waits for PR-<n>` and log the deviation. Continue the other work.
2. When that pull request is complete, merge its branch into this one. Add it to
   **Depends on** in the plan. If it is later in merge order, move this pull request after it
   and give it the next free version.
   If that pull request is skipped, continue without its branch.
3. Set the task to ⬜.

If two pull requests wait for each other, the first in merge order takes the file.

In a merge, `.claude-plugin/plugin.json` keeps the version of the pull request that is
later in merge order.
