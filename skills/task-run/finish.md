# Finish the plan

Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.

Do this procedure when each pull request of the plan is complete. Its result is one
sequence of pull requests. The last one has all the changes, so the owner uses it for QA.

- If a hard stop is open, do not start. Give the stops to the owner.
- A 🙋 row that waits for a merge is not an open stop. Do its dependent work after the merge.
- A skipped pull request (❌) stays out of the sequence. It is a hard stop if a
  later branch already contains the skipped commits: the owner keeps them, or that branch is
  built again.
- Leave out each merged pull request.
- If the plan has one pull request, it needs no stack and its own review is sufficient. Do only the
  steps 4 and 5, with `gh pr ready <n>` in place of `gh stack submit`.

The sequence is one stack of `gh stack`, in the merge order of `PLAN.md`. Until step 4, all the
work is local. Run each `gh stack` command in the worktree of the last pull request.

## 1. Chain

Before the first rebase, fetch and merge its remote branch into each branch that has new commits on
GitHub. If a pull request has no worktree, create it with `worktrees.md`. If the main checkout has
the last branch, use its path. If one stack already has all the branches in this order, omit
`init`. If only some branches are in a stack, first run `gh stack unstack` in a worktree of each stack: it
removes the group, not the pull requests.

```bash
cd .claude/worktrees/<last slug>
gh stack init <all branches, in merge order>
gh stack rebase
```

Exit code 3 is a conflict. Correct the files in the worktree that the message names, and
keep the behaviour of the two pull requests. Then `git add` them, run `gh stack rebase --continue`
and log it. If one criterion must then change, run `gh stack rebase --abort`: it is a hard stop.
`.claude-plugin/plugin.json` keeps the version of the later pull request: `git checkout --theirs`.

## 2. Gates

Run all the `gates` in the worktree of the last pull request. Include e2e, for each change.
If a gate fails, correct the cause on the branch of its pull request. Then do the steps 1 and 2 again.

## 3. Review

Spawn `pr-reviewer` with `model` set to `models.deep`, for a full plan. Give it:

- the worktree path of the last pull request, with the default branch as the base;
- each criterion of the plan, with its pull request, its approved reason for no test and its approved test changes;
- the decisions and the scope of `PLAN.md`, and the path of the repo `CLAUDE.md`.

Correct each blocker on the branch of its pull request. For a real bug, write a test that
fails first. Do the steps 1 and 2 again. Then run the reviewer one more time. A blocker that stays is a hard stop.

## 4. Publish

```bash
gh stack submit --auto --open
```

This pushes the branches, sets each base, makes the stack on GitHub and marks each pull request
ready. The rebase changed the commits, so it pushes with a lease. Never use a force flag.
Update each body with the **Stack** line. Put the **QA** list in the last body. Post the "Look here:"
comments of `task-run` step 4. Set each pull request to 👀 in the plan, with its size against its new base.

- If the push is refused, a branch has new commits on GitHub. Fetch, cherry-pick them and do the steps 1 to 3 again.
- If the repo has no stacks (exit code 9) or the branches are in a fork, run `gh stack push`. Then, for each pull
  request in merge order, run `gh pr edit <n> --base <previous branch>` and `gh pr ready <n>`.
- To correct a published stack, commit on the branch that owns the change. Then run
  `gh stack rebase --upstack` there, the gates on the last branch, and `gh stack push`.

## 5. Clean up

```bash
git worktree remove .claude/worktrees/<slug>
```

Do this for each worktree in `.claude/worktrees/` of this plan. If git refuses,
keep the worktree and tell the owner why. Keep the branches.

Then give the final report of `task-run`. Start it with the QA pull request: its number, its
link and `git switch <last branch>`. Give the owner the command that merges the full stack:
`gh stack merge <last pull request> --merge`. Never run it. GitHub makes one merge commit for the stack.
If there is no stack on GitHub, the owner merges in order with merge commits and deletes each branch after its merge.
