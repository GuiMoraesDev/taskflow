# Parallel pull requests

Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.

Use this procedure when `pullRequests.parallel` is `true`. Each pull request has its
own worktree, so that the subagents cannot change the files of each other.

## Start

A pull request can start when all of these conditions are true:

- its criteria and tests are agreed;
- each pull request that it depends on is complete: its tasks are ✅ and its review has
  no blocker. A merge by the owner is not necessary;
- no active pull request has a file of its tasks.

Start each pull request that can start. Do this again each time that one is complete.

Create its worktree from the root of the repo. `<slug>` is the last part of the branch.
`<base>` is the base branch in the plan:

```bash
git worktree add -b <branch> .claude/worktrees/<slug> <base>
```

- If the branch exists, use `git worktree add .claude/worktrees/<slug> <branch>`. If the
  worktree exists, use it.
- If the pull request depends on more than one, merge the other branches into it.
- Copy each file of `worktree.copy` with `cp`. Never read these files: they can have secrets.
- Run the `worktree.setup` command in the worktree. A failure is a failed gate.

## Work

- Run each subagent and each long gate in the background. When one ends, do the next
  step of its pull request immediately. Do not wait for the other pull requests.
- When two or more pull requests are active, a subagent writes each change, also when the
  session runs the model of the task.
- Give the subagent the absolute path of its worktree. It changes files only there.
- Only the main session commits, pushes and writes plan files. The plan files are in the
  main checkout. Use `git -C <path>` for each git command.
- Run the gates of a pull request in its worktree. Run only one e2e run at a time,
  because two runs can use the same port or database.
- In one pull request, the tasks stay in order.

## A common file

If a task needs a file of a different active pull request, do not change the file.

1. Mark the task `🚧 waits for PR-<n>` and log the deviation. Continue the other work.
2. When that pull request is complete, merge its branch into this one. Add it to
   **Depends on** in the plan.
3. Set the task to ⬜.

If two pull requests wait for each other, the first in merge order takes the file.

In a merge, `.claude-plugin/plugin.json` keeps the version of the pull request that is
later in merge order.
