Read when: `pullRequests.parallel` is `true`.

## Parallel pull requests

Only when `pullRequests.parallel` is `true`, and only across pull requests that
are **independent**: no **Depends on** between them, not on the same stack, and
no file in common. Two tasks that touch one file are not parallel, whatever the
plan says - take them one after the other.

- One worktree per pull request, on its branch:
  `git worktree add ../<repo>-<branch> <branch>`. The subagent works there and
  nowhere else, and its prompt names the path.
- Spawn the red subagents together in one message, and later the green ones and
  the `gate-runner`s. Each runs on its own task's model.
- Every owner stop stays in this session and takes **one pull request at a
  time**, named at the top: the sitting, a new question or test, a size over
  budget, a reviewer blocker. A second pull request waits at its stop until the
  first is through it - the owner never sits for two pull requests in one
  message.
- Commit and push from each worktree with `git -C <path>`. Remove a worktree only
  after its task is logged, and only after asking the owner.

Report each pull request's outcome on its own lines. A failure in one stops that
one, not the others.
