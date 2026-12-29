# Survey

Survey the code that the work touches before you write the plan. Do not change code during the survey.

You find the facts. The owner makes the decisions. Read the code, the config, the git history, the lockfile
and the CI workflow. Ask the owner only for a preference, a priority, a trade-off or an intent.

## Method

1. **Map the ground.** Find each file that the work probably touches, and the tests that cover these files.
   Report paths, not impressions.
2. **Find what the request did not know.** Find the parts that are already done, the parts that are
   impossible, and the parts that depend on something that the request does not mention. This is the most
   valuable result of the survey.
3. **Cut into commits and pull requests.** Use the rules of `SKILL.md` step 5. Compare the files of the pull
   requests, because only those with separate files can run at the same time. Estimate the size of each
   pull request from the files that you read.
4. **Write draft criteria.** Include the error paths and the current behaviour that must not move.
5. **Name the tests of each task.** For each test, give its criterion, the regression that it catches and the
   reason that it fails against the current code. Only logic that can break gets a test, as `SKILL.md` step 5
   tells. For each other criterion, write **No new test** and the reason.
6. **Give each task a model tier.**
   - 🧠 deep: it crosses module boundaries, or it touches the subsystem that `CLAUDE.md` names as risky.
   - ⚙️ single-surface: one layer, one view, one service, one spec.
   - 🔧 mechanical: the gates alone prove it, for example a rename, a copy fix or a version bump.
   - 🙋 human: only a person can do it, for example a merge or a login.
7. **Draw the scope line.** Name the attractive areas that are out of scope.
8. **Find each open decision.** Go through every task to the last one. Find the decisions that the run would
   need later, because the kickoff asks all of them. Name the task that needs each decision.

## Output

- **For `PLAN.md`:** the overview, the decisions that already exist with their sources, and the list of pull
  requests.
- **For each `PR-<n>.md`:** the branch and base, the size estimate, the draft criteria and the tasks with
  their files, model and tests.
- **For the kickoff:** each open decision with its mark, its options and a recommendation, in the round format
  of `grilling.md`. Do not guess an answer.
- **Findings:** all information that contradicts the request.

A task with no file list is not a planned task. "Refactor the X layer" is a heading, not a task.
