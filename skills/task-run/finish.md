# Finish the plan

Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.

Do this procedure when each pull request of the plan is complete. Its result is one
sequence of pull requests. The last one has all the changes, so the owner uses it for QA.

- If a hard stop is open, do not start. Give the stops to the owner.
- A 🙋 row that waits for a merge is not an open stop. Do its dependent work after the merge.
- A skipped pull request (❌) stays out of the sequence. It is a hard stop if a
  later branch already contains the skipped commits: the owner keeps them, or that branch is
  built again.
- Leave out each merged pull request. Before the chain, fetch and
  merge the default branch into the first open one. That one has the default branch as its base.
- If the plan has one pull request, its own review is sufficient. Do only the steps 4 and 5.

The sequence has the merge order of `PLAN.md`. Until step 4, all the work is local.

## 1. Chain

For each pull request, fetch and merge its remote branch first, if it has new commits. Then, for
each one after the first, in merge order, merge the branch before it. If a pull request has no
worktree, create it with `worktrees.md`. If the main checkout has the branch, use its path:

```bash
git -C .claude/worktrees/<slug> merge --no-edit <previous branch>
```

Complete each merge before the next one. If there is a conflict, keep the behaviour of
the two pull requests and log it. If one criterion must then change, it is a hard stop.
`.claude-plugin/plugin.json` keeps the version of the later pull request.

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

First push each branch in merge order. Then do this for each pull request, in the same order:

```bash
gh pr edit <n> --base <previous branch>
gh pr ready <n>
```

The first pull request keeps the default branch as its base. Update each body with the
**Sequence** line. Put the **QA** list in the last body. Post the "Look here:" comments of
`task-run` step 4. Set each pull request to 👀 in the plan, with its size against its new base.

If a push is refused, do the steps 1 to 3 again. Do not use a force flag.

## 5. Clean up

```bash
git worktree remove .claude/worktrees/<slug>
```

Do this for each worktree in `.claude/worktrees/` of this plan. If git refuses,
keep the worktree and tell the owner why. Keep the branches.

Then give the final report of `task-run`. Start it with the QA pull request: its number, its
link and `git switch <last branch>`. Tell the owner to merge in sequence with merge commits,
because a squash merge causes conflicts in the next pull request. After each merge, the owner must
delete its branch: GitHub then moves the next pull request to the default branch.
