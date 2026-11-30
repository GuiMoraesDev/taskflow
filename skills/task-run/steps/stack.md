Read when: `pullRequests.stack` is set.

## Step 1 - the branch

When `pullRequests.stack` names a tool and the pull request sits on a stack,
the tool opens the branch on top of the one below it - `gt create`,
`git town append`, or the commands recorded for it - rather than
`git checkout -b`, so the tool knows the chain it has to restack.

## Step 9 - the pull request

On a stack, the tool submits instead of `gh pr create` - `gt submit --stack
--draft`, `git town propose` - and the labels and the assignee are set on the
pull request it opened with `gh pr edit`.
