Read when: a decision is hard to reverse, surprising without context, and a real trade-off.

### When a decision should outlive the plan

The plan folder is gitignored or outside the repo. A decision that meets all three of hard to
reverse, surprising without context, and a genuine trade-off belongs in the
repository, not in a file that dies with the project folder.

`.claude/workflow.json` `decisions.adrDir` says where. Write it there as part of
the task's commit, and note in the session log where it landed. When the repo has
no such place, say so once when the decision is made so the owner can choose to
keep it somewhere.
