---
name: init-workflow
description: Set up the plan-and-task workflow in a repo that does not have it. It writes .claude/workflow.json from the repo's real scripts and layout, with a default answer for each convention, and asks no question. The owner reads and changes the file later. It adds the workflow section to CLAUDE.md. Use it when you install this plugin into a new project, or when the gate commands, the model tiers or the docs checklist are no longer correct. A re-run is safe. It reconciles an existing config and never overwrites it.
---

# init-workflow

Each other skill in this plugin reads `.claude/workflow.json`. This skill writes it.

Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.

A first run asks no question. It writes the default answers, and the owner changes the file later.

## 0. If the config already exists, this is a re-run

Do the detection of step 1. Then compare the result with `.claude/workflow.json`
and `.claude/workflow.env`. Keep each value that the owner did not ask you to change.
This includes the values that the owner edited by hand. A default is never a
difference: compare only the values that the repo shows.

| What you found | What to do |
| -------------- | ---------- |
| Detection agrees with the files | Say so and stop. The expected result of a re-run is no change |
| A difference: a renamed script, a doc that is not there now, an absent key | Ask only about the differences, through `AskUserQuestion`. Show each one as `current -> found` |
| The owner names a change | Make only that change |

## 1. Detect the values and use the defaults

Detect each value from the repo. If the repo does not show it, use the default.
Do not invent a script, a label or a folder.

| Key | How to detect it | Default |
| --- | ---------------- | ------- |
| `projectsDir` | The folder where the plans are now, for example `.planning` | `docs/projects` |
| `gates` | The lint, types, unit and e2e **script names that exist**, in `package.json`, `Makefile`, `justfile`, `Cargo.toml` or `pyproject.toml` | Omit a gate with no script |
| `e2eTriggerPaths` | The paths that the e2e suite covers | The source folders if there is an e2e gate. If not, `[]` |
| `docsChecklist` | One row for each doc that must stay correct, with the content that it owns. Read the docs first | `CLAUDE.md` and `README.md`, if they exist |
| `decisions` | The decision records and the glossary that the repo **already has**. See below | `{}` |
| `diagrams` | The tracked diagram files. See below | `{ "maintain": false }` |
| `pullRequests` | The history of the repo. See step 2 | Step 2 |
| `worktree` | `setup`: the install command of the lockfile, for example `npm ci`. `copy`: the env files that `git ls-files -oi --exclude-standard '*.env*'` shows, without the dependency folders. List the names. Do not read the files | `{ "setup": "", "copy": [] }` |
| `aiSignature` | Do not detect it. It controls each `Co-Authored-By` trailer and each "Generated with" line | `false` |
| `sensitiveData` | Do not detect it | `{ "enabled": true }` |
| `commitTypes` | `git log --format=%s -n 40` | `feat`, `fix`, `refactor`, `chore`, `docs`, `test` |
| `models` | Do not detect it | `{ "deep": "opus", "surface": "sonnet", "mechanical": "haiku" }` |

- **`models`:** if the repo has no unit suite, set `mechanical` to `sonnet`. The gates
  cannot prove the work of a smaller model there. A tier can also have `fable`, or a Codex
  model id if the Codex plugin is installed.
- **`decisions`:** find the files with the command below. Omit a key with no file. Do not
  create a folder. In the report, say that a hard decision then stays only in the
  gitignored plan folder.

  ```bash
  git ls-files | grep -iE '(^|/)(adr|decisions)/|(^|/)(CONTEXT|GLOSSARY)\.md$'
  ```

- **`diagrams`:** use `git ls-files`, because `find` also counts dependencies and worktree
  copies. If there are files, set `maintain` to `true` with their `glob` and `format`. Set
  `editedBy` to `human` for a canvas format (excalidraw, drawio) and to `agent` for a text
  format (mermaid, d2, plantuml).

  ```bash
  git ls-files '*.excalidraw' '*.drawio' '*.mmd' '*.d2' '*.puml'
  ```

- **Plan source:** the repo folder. The owner can select an Obsidian vault later:
  copy `${CLAUDE_PLUGIN_ROOT}/examples/workflow.env.example` to `.claude/workflow.env`. The rule is in
  plan-start's [Where plans live](../plan-start/SKILL.md#where-plans-live).

## 2. The pull-request conventions

Read the history first:

```bash
gh pr list --state merged -L 30 --json title,headRefName,labels,assignees
gh label list -L 100 --json name
git branch -r --format='%(refname:short)' | head -40
```

Without `gh` or a GitHub remote, read only the branch names. Say that you did
not detect the other conventions.

| Key | How to detect it | Default |
| --- | ---------------- | ------- |
| `maxLines`, `maxTotalLines` | Do not detect them | 400, 600 |
| `codeExcludes` | The test globs of the test runner, and each doc path. Do not use all `*.md`: the skills of a plugin are code | `**/*.test.*`, `**/*.spec.*` |
| `excludeFromCount` | The lockfile, and each snapshot or generated folder | The lockfile |
| `branchPrefix` | A prefix that most merged branches have. Write `{ticket}` for a ticket number | `""` |
| `titlePrefix` | A prefix that most merged titles have. Write `{ticket}` for a ticket number | `""` |
| `labels` | Map each commit type to a label that exists, for example `fix` to `bug` | `"always": []`, `"onMissing": "ask"`. The other value, `"create"`, creates a missing label |
| `assignOwner` | Do not detect it | `true` |
| `stack` | `graphite`, if `gt` is on `PATH` and `.git/.graphite_repo_config` exists. `git-town`, if `git config --get-regexp '^git-town\.'` prints a line. Use `"scope": "dependent"`. The other value, `"all"`, makes one chain | `null` |
| `parallel` | Do not detect it | `true`: independent pull requests run at the same time. `false`: one at a time |

## 3. Write `.claude/workflow.json`

`examples/workflow.example.json` gives the shape. Each value in it is a
placeholder. Replace all of them with the values of steps 1 and 2. In a re-run,
change only the fields that step 0 settled. Make sure that `.claude/.gitignore`
exists and lists `workflow.env` and `worktrees/`.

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
!<projectsDir>/examples/PLAN.md
!<projectsDir>/examples/PR-1.md
!<projectsDir>/<any other committed doc>
```

Skip all of this step when `projectsDir` is already ignored. A re-run of this
skill must not add a second copy of the rule.

## 4. Put the workflow section in CLAUDE.md

**Read CLAUDE.md first.** A second account of the workflow with small differences
is worse than no account, because a reader cannot tell which account binds.

| What you find | What to do |
| ------------- | ---------- |
| No workflow section | Add `templates/CLAUDE-workflow-section.md` at the end, with the values in it |
| A workflow section that matches the plugin | Keep it. Add only the items that are not there, usually the tier table and the `.claude/workflow.json` pointer |
| A workflow section that contradicts the plugin | Change nothing. Name each conflict in the report. The text of the repo binds until the owner changes it |
| The workflow lives in its own doc | Do not copy it into CLAUDE.md. Add a pointer to that doc, and say so in the report |

Put in the detected commands, the model tiers and the docs that the repo really
has. The 🧠 row names the subsystem where a mistake is expensive. Usually it is the
module with the most state that other modules use. If diagrams are off, remove the
diagram line. Do not repeat the skill bodies of the plugin.

## 5. Enforce what prose cannot

A rule in prose becomes useless the first time that a person edits the code and
does not read the rule.

- **Dependency direction**: if the repo has directional layers, propose in the report
  the lint rule that fails the import (`no-restricted-imports` or the equivalent).
- **Commit and command discipline**: the hooks of the plugin ask the owner before
  `--no-verify`, `git branch -D` and each git force flag. They refuse a force flag
  with no reason in the description of the call. Use `/hooks` to make sure that the
  hooks are active.

## 6. Report

List each default with the key that changes it and the other permitted values, and say that the owner can edit
`.claude/workflow.json` at any time. Then give the values that you detected, the
gates that are not there, the subsystem of the 🧠 row, the conflicts in CLAUDE.md
and what you gitignored. If a different skill started this run, continue that skill.
