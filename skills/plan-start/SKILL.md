---
name: plan-start
description: Plan new work in one kickoff before you change any code. The plan folder has PLAN.md (the overview, the decisions and the pull requests) and one PR-<n>.md for each pull request (its progress, questions, acceptance criteria, tasks and log). The owner agrees all decisions and criteria in one sitting. Then the work starts. Use this skill when you start a feature, a refactor or a bug batch. Also use it when the user says "plan this" or "start a project", or names a project folder that does not exist yet.
---

# plan-start

Do not change code before the plan files exist and the owner says "go".

Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.

## 1. Read the config

`.claude/workflow.json` gives `projectsDir` and the model of each tier. If this file is missing,
run `init-workflow` first and continue in the same turn. It writes the defaults and asks nothing.

The plan folder is `<plan dir>/<project-name>/`. Write the project name in kebab case from the words of the
user. If the folder exists, read it and continue that plan. Do not overwrite it.

| File        | Owns                                                                                       |
| ----------- | ------------------------------------------------------------------------------------------ |
| `PLAN.md`   | The overview (goal, scope, constraints, done), the decisions of the plan and the list of pull requests |
| `PR-<n>.md` | One pull request: its progress, questions, acceptance criteria, tasks and log              |

### Where plans live

`.claude/workflow.json` `projectsDir` (default `docs/projects`) is the repo plan folder. The untracked
`.claude/workflow.env` file can override it. It can use only these keys:

| Key                            | Meaning                                                              |
| ------------------------------ | -------------------------------------------------------------------- |
| `TASKFLOW_PLANS_SOURCE`        | `repo` or `obsidian`. A missing value or any other value means `repo` |
| `TASKFLOW_OBSIDIAN_VAULT`      | The vault folder name. It must be the same as a basename of `vaults.*.path` in `~/Library/Application Support/obsidian/obsidian.json` |
| `TASKFLOW_OBSIDIAN_VAULT_PATH` | The absolute vault path. It has priority over the name               |
| `TASKFLOW_OBSIDIAN_PATH`       | The path in the vault. It must not contain `..` or start with `/`    |

When the source is `obsidian`, the plan dir is `<vault>/<TASKFLOW_OBSIDIAN_PATH>`. Otherwise, it is
`<repo>/<projectsDir>`. Stop and tell the user in these conditions:

- no vault key is set;
- the vault name matches no vault, or more than one vault;
- the inner path is not valid.

Never use the repo as a silent fallback.

Read and write plan files in a vault by their absolute path. Claude Code then asks for permission, unless
`permissions.additionalDirectories` lists the vault.

### Convert an old plan

An old plan has `SCOPE.md`, `TASKS.md`, `QUESTIONS.md` and `PROGRESS.md`. When the owner continues an
unfinished old plan, convert it one time. Move each pull request, with its rows, questions and log entries,
into its `PR-<n>.md`. Keep each ID, status, answer and agreement date. Write `PLAN.md` last, with the scope as
the overview. Put the questions that belong to no single pull request in its decisions, and
such log entries in a `## Log` section at its end. If `PLAN.md`
exists, the plan is already converted. Keep the old files until the owner deletes them. Do not convert a
finished plan.

## 2. Survey

Read the code that the work affects. A plan that comes from the request alone gives incorrect tasks. If the
work affects more than two files, follow `survey.md` in the folder of this skill.

If `decisions.glossary` names a glossary, use its terms in all of the plan. If the work contradicts a
current decision record, tell the owner in the kickoff.

## 3. Preflight

Do these checks before the kickoff. Repair each problem that you can repair with no risk to the work of the
owner. Put the other problems into the kickoff, each with the action that the owner must do.

- `gh auth status` shows a login, and the remote answers.
- The working tree is clean, except for the files that `init-workflow` wrote in this turn. Those go into the
  first commit of the plan. Never stash or discard the changes of the owner.
- Each command in `gates` passes on the base branch. Record the counts as the baseline.
- Each label of the plan is in `gh label list`. `labels.onMissing` tells what to do with a missing label.
- For two or more pull requests, `gh stack --version` shows 0.2.0 or later: older versions fail with worktrees. If
  not, the action is `gh extension install github/gh-stack` or `gh extension upgrade stack`.
- The model of each tier is available. A Codex model needs the Codex plugin.

## 4. Kickoff: the decisions

Follow `grilling.md` in the folder of this skill. Ask the owner in rounds until no decision is open.

- **Harvest first.** Find the decisions that already exist in this conversation, in earlier design sessions
  and in decision records. Record each one with its source. Never ask an answered question again.
- **Ask only decisions.** If the repository can answer a question, read the answer there.
- **Ask everything now.** Include the questions of the last task. A question that you delay stops
  the run.
- **Always give a recommendation**, with the four lines of the round format.
- **Keep a lasting decision in the repo.** If a decision is hard to reverse, surprising without context and a
  real trade-off, write it in `decisions.adrDir`, in the commit of its first task. If that key is not set, tell
  the owner one time.

### The mark of a question

- **🟦 routine:** a preference, a name or a default. It is cheap to reverse.
- **⚠️ critical:** it is hard, expensive to reverse, specific to this business or high priority, **or it has
  any security consequence**. Start with the consequence of a wrong answer, in the words of an incident report.

Use ⚠️ if the answer changes who can read or write data, crosses a trust boundary or affects authorization.
Examples: an unchecked object reference (IDOR), a permission default, a token lifetime, a field added to a
public response, a rate limit, any data in a log. If you are not sure, use ⚠️.

The mark also controls the run. If a new 🟦 question occurs during the run, the agent decides it, logs it and
reports it. A new ⚠️ question stops the run.

## 5. Write the plan files

Copy `templates/PLAN.md` one time and `templates/PR.md` one time for each pull request. Write the files
before the owner agrees, with the criteria marked `📋 in discussion`. A lost session then does not lose the
work.

### The scope

Name the areas that the plan can change. Also name the attractive areas that it must not change. If a task
needs a change out of scope, stop and tell the owner. Do not make the plan wider.

### The pull requests

A pull request is one **topic**. Two topics are two pull requests, also when they are small. The size
guides of `pullRequests` make the review easy. They are not a limit. `maxLines` (400) counts the code.
`maxTotalLines` (600) also counts the `codeExcludes` paths. `excludeFromCount` paths count in neither. If an
estimate is over a guide, look for a second topic and split there. Never cut a behaviour in half. One topic
can go over the guide. Then give the reviewer a reading order.

- **Title:** the conventional-commit title that GitHub will show, after `titlePrefix`.
- **Branch:** `<type>/<slug>` after `branchPrefix`, and its base. The base is the default branch, or the
  branch of the pull request that it depends on.
- **Ticket:** only if a prefix has `{ticket}`. If you do not know the ticket, ask in the kickoff.
- **Labels:** `labels.always`, and `labels.byType` for its type.
- **Depends on and merge order:** two pull requests are independent only if neither depends on the other and they share no file.
  `task-run` starts each pull request when those that it depends on are complete. The rows of `PLAN.md` are in merge order.
  The version in `.claude-plugin/plugin.json` is the one exception: give each pull request its own version, in
  merge order.

Prefer the split with separate files and the shortest chain, because independent pull requests run at the
same time. First try to move the changes of a shared file into one pull request.
If two pull requests share a file, the later one depends on the earlier one.

### The acceptance criteria

Number the criteria `AC-1`, `AC-2` across the full plan. Each criterion is one observable result in
given/when/then form that a reviewer can find true or false. Write "Given five failed logins in a minute, when a
sixth arrives, then it is refused with 429". Do not write "login is rate-limited". Include the error paths,
the boundaries and the current behaviour that must not move. A pull request that changes no behaviour says so
in the place of the criteria.

### The tasks

**One task is one commit.** If one commit message cannot describe a task, it is two tasks. Each task leaves
the tree green. Do not write a task whose only reason is "we will need it later".
Number `TASK-n` and `Q-n` across the full plan. An ID then names one item only.

- **Category:** 🔴 bug · 🟡 refactor · 🟢 chore · 🔍 investigation (gives a finding, not a commit).
- **Model:** 🧠 deep · ⚙️ single-surface · 🔧 mechanical · 🙋 human-only, with the model from `models`.
- **Files:** the real paths, with the tests. A task with no file list is not planned yet.
- **Tests:** a test, red first, only for logic that can break: a branch, a loop, a parser, money, security, a
  data write or a bug fix. Each test gives its criteria and why it is important. Criteria can share a test.
- **No new test:** each other criterion, and each task with no criterion, has this mark and the reason. The owner approves it with the tests.
  Examples: a fixed text, an instruction, a refactor that the current suite proves, a version bump, a 🙋 step.

**Cut vertically.** A task carries one behaviour through each layer that it affects. Ask what is true after
the commit that was not true before it. "Add the column" is a layer, not a task.

**Wide mechanical changes are the exception.** When one change breaks call sites across the codebase, no
vertical slice stays green. Use three phases, each with its own tasks:

1. **Expand:** add the new form next to the old form.
2. **Migrate:** move the call sites in batches. Each batch stays green alone.
3. **Contract:** delete the old form. Each migrate task blocks this task. Write that in its Progress row.

## 6. Kickoff: the agreement

Send one message with all of the plan, so that the owner agrees to it in one sitting:

1. The preflight result: the baseline counts, and each action that the owner must do.
2. Each pull request: the title, the branch, the version if there is one, the estimated size, its criteria and its tasks.
3. The test table of each pull request, with the columns of `templates/PR.md`, and each **No new test** with its reason. For a changed test, tell what it
   asserted before and why that changes. Put the questions of `../task-run/grilling-code.md` next to their rows.
4. The items that stop the run, from the hard stops of `task-run`.

Tell the owner the cost of each criterion that makes the work wider. Then ask for "go" through
`AskUserQuestion`: approve and start, or change something first. Take each edit, write it into the files and
ask again. Silence is not agreement. A reply about a different subject is not agreement.

"Go" approves the criteria and the tests of the full plan. Mark both `✅ agreed <date>` in each
`PR-<n>.md`.

## 7. Start

In the same turn, run `task-run` on each pull request that can start. Do not ask "should I start?". The tests are
already approved, so do not show them again.
