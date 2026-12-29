<!-- Write a maximum of ten lines above <details> when the PR has three criteria
or fewer. Do not write plan-file paths, task IDs, text from the conversation or
an AI signature. Remove each section that has no content. -->

**Intent** - <one or two sentences, from the acceptance criteria>

**Proven by**
- [ ] <criterion> → `<test file>`: <test name>
- [ ] <criterion> → No new test: <reason>

**Sequence** - <n> of <total>, after #<previous>. Merge in this order, with a merge commit. Delete each branch after its merge.

**QA** - <only in the last pull request of a plan: its branch has all the changes>
- [ ] <each criterion of the plan, as an action and its result>

**Reading order** - <the reading order of the files or commits, only when the PR is over the size guide>

**Decided by the agent** - <decision>: <reason>. Reverse it: <how>

**Known limits** - <a limit of the change>: <when to remove it>

**Where to look** - `<path>:<line>` <what to check there>

<details><summary>Agreed behaviour</summary>

- <the system's behaviour as this pull request leaves it, one item per line>

</details>
