---
name: init-workflow
description: Set up the plan-and-task workflow in a repo that does not have it. It writes .claude/workflow.json from the repo's real scripts and layout. It asks which model takes each difficulty tier and asks the pull-request conventions (branch and title prefixes, labels, assignee, stacks, parallel runs). It adds the workflow section to CLAUDE.md. Use it when you install this plugin into a new project, or when the gate commands, the model tiers or the docs checklist are no longer correct. A re-run is safe. It reconciles an existing config and never overwrites it.
---

# init-workflow

Each other skill in this plugin reads `.claude/workflow.json`. This skill writes it.

When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE:
follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style.
With any other value, keep the plain style and tell the owner one time that the value is not known.

## 0. If the config already exists, this is a re-run

Read `.claude/workflow.json` and `.claude/workflow.env` before you do other work.
If one of the two files is there, the owner gave the answers before. **Do not ask
all the questions again from the start. Do not overwrite a file silently.**

Do the detection in step 1 anyway. Then report the current values of the two
files next to the values that you found. Ask one question: keep the config as it
is, or change it.

| What you found | What to do |
| -------------- | ---------- |
| The config has no `writingStyle` key | This is drift. Ask the writing-style question in step 4. Write the key in step 5 |
| Detection agrees with the file | Say so and stop. The expected result of a re-run is no change |
| Detection found drift: a renamed script, a doc that is not there now, a new diagram folder | List each difference as `current -> found`. For each field, ask which value to keep |
| The owner wants a change to a tier, the diagram decision, the plan source or a pull-request convention | Ask **only** those questions again. Make the current value the first option, with the label `(current)` |

Keep each field that the owner did not ask you to change. This includes the
fields that the owner edited by hand after the last run. Write the file only
after you get all the answers.

## 1. Detect, do not assume

| Field             | How to fill it                                                                                                                                                                                                          |
| ----------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| `projectsDir`     | The current plan folder, if the repo has one (`docs/projects`, `.planning`, or the folder where the plans are now). If not, `docs/projects`. **Ask** the owner if plans live there or in an Obsidian vault. See below |
| `gates`           | Read the `package.json` scripts, or the `Makefile`, `justfile`, `Cargo.toml`, `pyproject.toml`. Map lint / types / unit / e2e to the **script names that exist**. If the repo has no script for a gate, omit the gate. Do not invent a script |
| `e2eTriggerPaths` | The paths where a change needs the slow suite. If the paths are not clear, ask                                                                                                                                         |
| `docsChecklist`   | One row for each doc that must stay correct, each with the content that it owns. Read the repo's docs before you write rows                                                                                            |
| `decisions`       | The location of the repo's decision records and of its glossary, if the repo keeps them. **Detect them. Do not create them. See below**                                                                              |
| `diagrams`        | **You do not decide this. Ask in step 3.** First find the candidates, but not the copies. See the command below                                                                                                       |
| `pullRequests`    | **Ask** the conventions (prefixes, labels, assignee, stack, parallel runs) **in step 4**. Use the history to find the recommended answers. `maxLines` is 400 (the code budget) and `maxTotalLines` is 600 (code plus `codeExcludes`), unless the owner gives other numbers. `codeExcludes`: the repo's real test globs (read the config of the test runner) and its doc paths. List the doc paths. Do not use all `*.md`, because the skills of a plugin are markdown and count as code. The default is `**/*.test.*`, `**/*.spec.*`. `excludeFromCount`: the lockfile and each snapshot or generated folder. These count toward neither budget. Thus the code budget measures the code that a reviewer must think about |
| `commitTypes`     | The conventional-commit types that the repo uses now. Examine `git log --format=%s -n 40`                                                                                                                             |
| `models`          | **You cannot detect this. Ask in step 2.**                                                                                                                                                                             |

Find diagram candidates with `git ls-files`, not `find`. `git ls-files` excludes
build output, dependencies and the untracked worktree copies. Without that
exclusion, the count can be three times too large:

```bash
git ls-files '*.excalidraw' '*.drawio' '*.mmd' '*.d2' '*.puml'
```

### `decisions` - detect only

`decisions.adrDir` is the location for a hard decision that is important to keep
after the plan folder. `decisions.glossary` is the doc that gives the terms for
the plan to use. Both point to locations that the repo **already has**:

```bash
git ls-files | grep -iE '(^|/)(adr|decisions)/|(^|/)(CONTEXT|GLOSSARY)\.md$'
```

Record the locations that you find. Omit the locations that you do not find. To
create an ADR folder in a repo that does not keep one is a practice decision, and
that decision belongs to the owner. In your report, say that the key is not set
and what that costs. A hard decision from a plan then stays only in the
gitignored plan folder, and the decision is lost with that folder.

### Where plans live - ask

The rule is in plan-start's [Where plans live](../plan-start/SKILL.md#where-plans-live).
The repo folder stays the default source of truth. A vault is the owner's choice.
List the vaults that this machine knows:

```bash
jq -r '.vaults[].path' "$HOME/Library/Application Support/obsidian/obsidian.json"
```

Ask with a separate `AskUserQuestion` call, with one option for each item:

- the repo folder (`projectsDir` from above), with the label `(Recommended)`;
- each vault that you found. The label is the folder basename, and the
  description is the path. If there is no `obsidian.json`, offer no vault;
- an absolute vault path, which the owner types through Other.

If the owner selects a vault, ask a second question for the path in the vault.
The default is `taskflow/<repo-name>`.

Then tell the owner in a few lines how the Obsidian setup works:

- `.claude/workflow.env` holds the keys for this machine only, and no commit
  includes it. `projectsDir` in `workflow.json` keeps the repo folder.
- `TASKFLOW_PLANS_SOURCE` selects the source of truth. The source is `repo`
  unless the key says `obsidian`. The workflow reads only that source.
- The workflow writes plan files in the vault by absolute path, and each write
  shows a permission prompt. If you add the vault to
  `permissions.additionalDirectories` in `.claude/settings.local.json`, the
  prompts stop. Offer to do it.

## 2. Ask which model takes each tier

Each task in a plan declares a difficulty tier, and the tier binds the runner.
The runner of the task changes to that model first. Thus the repo owner must
decide the mapping, not you. The mapping is the owner's cost and latency budget.

**Ask before you write the config.** One `AskUserQuestion` call has all four
questions: these three and the question of step 3. Thus the owner answers one
time. Put the recommended option first, with the label `(Recommended)`. On a
re-run (step 0), ask only the questions for the changes. Make the current value
the first option, with the label `(current)`.

| Tier              | What lands here                                                                                                                        | Recommend | Also offer        |
| ----------------- | -------------------------------------------------------------------------------------------------------------------------------------- | --------- | ----------------- |
| 🧠 **deep**       | A task that crosses module boundaries, or touches the subsystem where a mistake is expensive. Plans, task order, PR splits and findings also run here | `opus`    | `fable`, `sonnet` |
| ⚙️ **surface**    | One layer, one view, one service, one spec. Most of the tasks in a plan                                                                | `sonnet`  | `opus`, `haiku`   |
| 🔧 **mechanical** | The gates alone prove the task: rename, copy fix, version bump, dependency bump                                                        | `haiku`   | `sonnet`, a Codex model |

In the option description, say what each choice costs, so that the owner has the
information for the answer:

- **deep → `opus`**: the default. Use `sonnet` here only in a small or low-risk
  repo where no task crosses module boundaries.
- **surface → `sonnet`**: for a repo with strict standards, the usual upgrade is
  `opus`. If you move this tier to `haiku`, the work reliably fails the
  standards review.
- **mechanical → `haiku`**: this is safe because the gates decide if the task is
  done, not the model. If the repo has no unit suite, there are no gates to do
  this work. Then recommend `sonnet` and say why. Offer a Codex model, for
  example `gpt-6-luna`, only when the Codex plugin is present. The tier then runs
  through `codex:codex-rescue`.

The 🙋 **human** tier is fixed and has no model: a merge, a login, a credential.
It exists so that the plan records those steps and does not assume them.

The mapping also controls `pr-reviewer`, on `deep`, not only the task rows. Thus
an answer here is a long-term cost decision, not a decision for one task.

One `AskUserQuestion` call can have a maximum of four questions. The three tiers
and step 3 use all four. Thus one item that you cannot infer needs a **second,
separate question**: **which subsystem makes a task deep in this repo.** Propose
the answer from the files that you read. Usually it is the module with the most
state that goes across modules, or the module that the tests mock everywhere.
Let the owner correct it. A
plain question in your reply is sufficient. It does not need a separate tool
call. The answer goes into the CLAUDE.md section as the scope of the 🧠 row.

If the owner dismisses one of the two questions, use the recommended options.
Say in your report that you did this, and name the file to edit. Do not stop the
setup for this.

## 3. Ask whether this repo keeps diagrams

A diagram has a real maintenance cost. A repo that will not pay that cost is
better with no diagram than with an old, incorrect diagram. Thus the owner
decides. You do not decide, and the presence of a file does not decide.

Ask, and recommend from what you found in step 1:

| Answer | Recommend it when | Config |
| ------ | ----------------- | ------ |
| **Maintain them** | Diagram files exist and look current | `{ "maintain": true, "glob": "...", "format": "...", "editedBy": "..." }` |
| **Adopt them** | No diagram files, but the owner wants the practice from now on. Agree on the folder and the format before you write the glob | same, with the agreed glob |
| **None** | No diagram files, or the files that you found are old and nobody keeps them correct | `{ "maintain": false }` |

If the owner keeps diagrams, two more values come from the format, not from
another question. Say which values you inferred:

- `format`: `excalidraw`, `drawio`, `mermaid`, `d2`, `plantuml`.
- `editedBy`: `human` for canvas formats (excalidraw, drawio). An agent can read
  labels, but a text edit does not change the layout, so the text goes outside
  the box. `agent` for text formats (mermaid, d2, plantuml). Their diffs and
  renders work like source code.

If the owner selects **None**, say clearly what stops: `docs-sync` skips its
diagram section and examines only the prose.

## 4. Ask the pull-request conventions

Each pull request that this workflow opens has a branch name, a title, labels and
an assignee. A repo with a house style rejects a pull request that ignores that
style. Those conventions belong to the owner, so ask. But first read the history,
so that each question has the answer that the repo already gives:

```bash
gh pr list --state merged -L 30 --json title,headRefName,labels,assignees
gh label list -L 100 --json name
git branch -r --format='%(refname:short)' | head -40
```

Without `gh` or a GitHub remote, read only the branch names. Say that you did
not detect the other conventions.

Then find a stacking tool. A stack is a chain of pull requests. Each pull request
has the pull request below it as its base. The tool rebases and submits the
chain together:

| Tool | Detected by | Opens a branch on the stack | Submits |
| ---- | ----------- | --------------------------- | ------- |
| Graphite | `gt` on `PATH` and `.git/.graphite_repo_config` | `gt create <branch> -m "<message>"` | `gt submit --stack --draft` |
| git-town | `git config --get-regexp '^git-town\.'` prints a line | `git town append <branch>` | `git town propose` |

If the repo uses another stacking tool (`spr`, `ghstack`, Sapling), record its
name with the commands that the owner gives you. A tool that is installed but not
configured for this repo is not in use.

**A second `AskUserQuestion` call** has the first four questions. A third call
has the questions that follow from them, because one call can have a maximum of
four. Recommend what the history shows. When the history shows nothing,
recommend the plain option.

| # | Question | Options | Config |
| - | -------- | ------- | ------ |
| 1 | Does a branch name carry a prefix? | None - `<type>/<slug>` · the prefix the history shows, such as `gm/` or `{ticket}/` · Other | `branchPrefix` |
| 2 | Does a pull-request title carry a prefix? | None - the conventional title as is · the prefix the history shows, such as `[{ticket}] ` · Other | `titlePrefix` |
| 3 | Which labels does a pull request get? | By commit type, mapped to the labels that exist (`fix` → `bug`) · one fixed set on every pull request · None | `labels.byType`, `labels.always` |
| 4 | Is the owner assigned to every pull request? | Yes - `--assignee @me` · No | `assignOwner` |

The third call:

| # | Asked when | Question | Options | Config |
| - | ---------- | -------- | ------- | ------ |
| 5 | Question 3 chose labels | A label is not in the repo when a pull request opens. Create it, or ask which existing one to use instead? | Ask (Recommended) - a label created by an agent is noise every other pull request inherits · Create | `labels.onMissing`: `ask`, `create` |
| 6 | A stacking tool was detected | Is the stack the standard? | Stack the pull requests that depend on each other (Recommended) · stack every pull request in a plan, one chain · Do not use the stack - plain branches with a base | `stack`: `{ "tool": "graphite", "scope": "dependent" }`, `"scope": "all"`, or `null` |
| 7 | Always | When a plan has pull requests that do not depend on each other - outside any stack - may their tasks run in parallel subagents? | No (Recommended) - one task at a time, the owner's attention on one diff · Yes - one subagent per pull request, each in its own worktree | `parallel`: `false`, `true` |
| 8 | Always | Which writing style does the plugin use for its output? | plain (Recommended) - the default, the current output · ste - ASD-STE100 Simplified Technical English, with the rules in `${CLAUDE_PLUGIN_ROOT}/references/ste.md` | `writingStyle`: `plain`, `ste` |

`{ticket}` in a prefix is a placeholder. The plan records the ticket of each pull
request. A pull request without a ticket gets a question at its first task. If a
prefix is the same on each pull request, write it as literal text.

In its option, say what the parallel answer costs. The subagents do their work at
the same time. But each owner stop (the sitting and the hard stops after it)
stays in the main session, one pull request at a time. It saves wall time on the
text and the gates. It does not save attention.

Question 8 is a 🟦 routine question. Always write the key, for example
`"writingStyle": "plain"`, so that the owner can see the setting. On a re-run,
keep the value that the config has now.

On a re-run, ask only the conventions that change. Put the current value first,
with the label `(current)`. If the owner dismisses a question, use the
recommended options and say so in the report.

## 5. Write `.claude/workflow.json`

`examples/workflow.example.json` gives the shape. Each value in it is a
placeholder. Replace all of them with what steps 1 to 4 found. On a re-run, start
from the current file and change only the fields that step 0 settled. Record
the model answers as the aliases that the harness accepts. If a tier runs on
Codex, record the Codex model id:

```json
"models": { "deep": "opus", "surface": "sonnet", "mechanical": "haiku" }
```

Keep `projectsDir` as step 1 found it, for each plan source.

On a vault choice, write `.claude/workflow.env` with only the keys that
plan-start allows. Write `TASKFLOW_PLANS_SOURCE=obsidian`. For a listed vault
with a basename that no other vault has, write
`TASKFLOW_OBSIDIAN_VAULT=<basename>`. For a typed path or a shared basename,
write `TASKFLOW_OBSIDIAN_VAULT_PATH=<path>`. Write
`TASKFLOW_OBSIDIAN_PATH=<inner path>`. On a re-run, change only the keys that the
owner asked about. A move back to the repo sets `TASKFLOW_PLANS_SOURCE=repo` and
keeps the vault keys. Make sure that `.claude/.gitignore` exists and lists
`workflow.env`.

Write `"aiSignature": false` unless the owner asked for AI attribution in
commits. This key controls each `Co-Authored-By` trailer and each "Generated
with" line that the workflow writes. If the key is not there, the value is
`false`.

Gitignore the plan folders of each project. Skip this for a vault source,
because the vault is outside the repo. Plans are temporary work documents. If
you commit them, code and commit messages can cite them, and a citation to a
gitignored file points to nothing.

The negation applies to each file, not to each folder. Thus **list each
committed file under `projectsDir`**: the templates, and each flow or convention
doc in that folder. Before you write the rule, examine
`git ls-files <projectsDir>`. After you write the rule, verify it with
`git check-ignore -v <a committed doc>`. This command must print nothing.

```
<projectsDir>/
!<projectsDir>/examples/
!<projectsDir>/examples/SCOPE.md
!<projectsDir>/examples/TASKS.md
!<projectsDir>/examples/QUESTIONS.md
!<projectsDir>/examples/PROGRESS.md
!<projectsDir>/<any other committed doc>
```

Skip all of this step when `projectsDir` is already ignored. A re-run of this
skill must not add a second copy of the rule.

## 6. Put the workflow section in CLAUDE.md

**Read CLAUDE.md first.** If a repo already describes a workflow, reconcile it.
Do not add a second account at the end. A second account of the cycle with small
differences is worse than no account, because a reader cannot tell which account
binds.

| What you find | What to do |
| ------------- | ---------- |
| No workflow section | Add `templates/CLAUDE-workflow-section.md` at the end, with the values in it |
| A workflow section that matches the plugin | Keep it. Add only the items that are not there, usually the tier table and the `.claude/workflow.json` pointer |
| A workflow section that contradicts the plugin | Change nothing. Report each conflict as a question: which text must bind? The repo's own text wins until the owner decides differently |
| The workflow lives in its own doc | Do not copy it into CLAUDE.md. Add a pointer to that doc, and say so in your report |

Put in the detected commands, the answers from steps 2 and 3, and the docs that
the repo really has. If diagrams are off, remove the diagram line. Do not repeat
the plugin's skill bodies. CLAUDE.md has the repo's rules, and the plugin has the
procedure.

## 7. Enforce what prose cannot

A rule in prose becomes useless the first time that a person edits the code and
does not read the rule.

- **Dependency direction**: if the repo has directional layers, add the lint rule
  that fails the import (`no-restricted-imports` or the equivalent). Do not write
  a paragraph that asks for it.
- **Commit and command discipline**: the plugin's hooks stop and ask the owner
  before these commands:
  - `--no-verify` and `git add -A`
  - bare `npx`-style calls of the gate binaries
  - branch deletes and renames
  - force pushes and each other git force flag

  The hooks refuse a git force flag unless the description of the call says
  why the force is necessary. Use `/hooks` to make sure that the hooks are
  active.

Report the tier mapping, the diagram decision and the selected pull-request
conventions. Report the gates that you detected and the gates that are not
there. Report where plans live and what you gitignored.
