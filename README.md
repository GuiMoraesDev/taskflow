# Taskflow

[![claude code](https://img.shields.io/badge/claude%20code-plugin-D97757?logo=claude)](https://docs.claude.com/en/docs/claude-code/plugins)
[![python](https://img.shields.io/badge/python-3-3776AB?logo=python)](https://www.python.org/downloads/)
[![github cli](https://img.shields.io/badge/gh-cli-181717?logo=github)](https://cli.github.com/)
[![license](https://img.shields.io/badge/license-MIT-blue)](LICENSE)


## Description of that project 📖

Taskflow is a [Claude Code](https://docs.claude.com/en/docs/claude-code) plugin that
gives Claude a disciplined way to ship work:

- 🗺️ **Plan first.** Claude plans the work as the pull requests that you will review. Each pull request has one topic and a size that is easy to review.
- ✅ **Agree what "done" means.** You approve the acceptance criteria of each pull request before Claude writes any code.
- 🔴🟢 **Red before green.** You see the tests fail for the right reason. After that, Claude writes the implementation.
- 📦 **One task, one commit.** Claude does the tasks of a pull request in order.
- ⚡ **Parallel by default.** Claude works on independent pull requests at the same time, each in its own git worktree. Claude stops only when it needs you.
- 🚦 **Gates before every commit.** Lint, type check, unit tests and, when the change needs them, e2e tests.
- 📚 **Docs stay true.** Claude checks the docs, and the diagrams if your repo has them, before a change counts as done.

The plugin holds the procedure. Your repo keeps its own rules in `CLAUDE.md` and
`.claude/workflow.json`.

## Requirements 🛑

To use it, you need these tools in your environment:

- [Claude Code](https://docs.claude.com/en/docs/claude-code/setup)
- [Python 3](https://www.python.org/downloads/) on your `PATH`, because the hooks are Python scripts
- [Git](https://git-scm.com/downloads) and the [GitHub CLI](https://cli.github.com/), with a login to the remote of your repo, because Taskflow opens and updates your pull requests
- [`gh stack`](https://github.com/github/gh-stack) 0.2.0 or later, for a plan with two or more pull requests: `gh extension install github/gh-stack`
- Lint, type check and test commands that your repo can already run

## Installing the plugin 🧰

Add the marketplace and install the plugin from inside Claude Code:

```sh
/plugin marketplace add GuiMoraesDev/taskflow
/plugin install taskflow@taskflow-tools
```

Then, in the repo where you want to use the plugin, run these commands:

```sh
/init-workflow      # writes .claude/workflow.json with the defaults, and the workflow section of CLAUDE.md
/plan-status        # checks that the config works
```

> 💡 To install from a local checkout, give its path to `/plugin marketplace add`.

## How a piece of work flows 🔁

```
  kickoff  ──▶  run the tasks  ──▶  repeat  ──▶  finish  ──▶  check in
```

1. **Kickoff.** Ask for a plan, for example _"plan the export feature"_. Claude checks
   your setup and asks you every question about the design. Then Claude writes `PLAN.md`
   and one `PR-<n>.md` for each pull request in your plan folder (see Where plans live).
   You agree all the acceptance criteria and all the tests in one sitting. The work starts when you say "go".
2. **Run the tasks.** `/next-task` starts each pull request that nothing blocks, each in
   `.claude/worktrees/`. To run only one task, use `/next-task TASK-3`. Claude
   runs each task in five steps: preflight, build, check, ship and log. Claude stops
   only for the hard stops in `task-run`, for example a security decision or a merge.
3. **Repeat.** The first task of a pull request opens it as a draft. A senior review
   comes after the last task, and Claude fixes the blockers of that review.
4. **Finish.** Claude puts the pull requests into one GitHub stack, runs all the gates on the last
   one and reviews the full plan against each criterion. Then the pull requests become ready.
   The last one has all the changes, with a QA list for you.
   You merge the full stack with one `gh stack merge` command.
5. **Check in.** `/plan-status` shows where you are, the open questions and what they
   block. `/deviation` records each event that did not go as planned.

## What's inside 🎁

### Commands

| Command | What it does |
| --- | --- |
| `/init-workflow` | Creates or updates the workflow config for your repo |
| `/plan-status [project]` | Shows the task list, the open questions, the latest log entries and the next task that you can do |
| `/next-task [TASK-ID]` | Continues the plan until a hard stop. With an ID, runs only that task |
| `/deviation <what changed>` | Logs a deviation from the plan |
| `/review-feedback <pr>` | Judges the review comments of a pull request, logs each comment and suggests a process change |

### Skills

| Skill | What it does |
| --- | --- |
| `init-workflow` | Reads the scripts and the layout of your repo. Writes `.claude/workflow.json` with a default answer for each convention, and the workflow section of `CLAUDE.md`. Asks nothing: you read and edit the file later. If you run it again, it asks only about what changed |
| `plan-start` | Asks you questions about the design. Then writes `PLAN.md` with the overview, the decisions and the pull requests, and one file for each pull request with its progress, questions, criteria, tasks and log. Checks your setup, settles everything in one kickoff and starts the work |
| `task-run` | Runs each task from the tests that fail to the commit and the pull request. Continues until it needs you |
| `bug-red-test` | Proves that a regression test fails against the old behaviour before the fix ships |
| `docs-sync` | Checks your docs checklist. Also checks the glossary and the diagrams if your repo has them |

### Agents

| Agent | Tier | What it does |
| --- | --- | --- |
| `pr-reviewer` | deep | Reviews a pull request against its criteria and your `CLAUDE.md`. Flags ranked issues, tests that someone bent to pass and mistakes that no test catches. At the end, reviews the full plan before Claude marks the pull requests ready |

### Hooks

The first four hooks run on Bash commands. The last three hooks are the
[sensitive data guard](#sensitive-data-guard-).

| Hook | Event | What it blocks or prints |
| --- | --- | --- |
| `guard-bash` | `PreToolUse` | Asks before `git commit --no-verify` and `git branch -D`, and prints why. Denies a git force flag, unless the description of the command says why force is necessary. If the description gives a reason, asks and shows that reason. Also asks before a command reads the clipboard (`pbpaste`, `wl-paste`, `xclip -o`, `xsel -o`, `osascript` on the clipboard), the keychain (`security find-generic-password`, `find-internet-password`, `dump-keychain`) or a password manager (`pass`, `op read`, `op item get`, `bw get`, `gpg -d`) |
| `guard-signature` | `PreToolUse` | Denies `git commit`, `gh pr create`, `gh pr edit` and `gh api` calls that carry an AI `Co-Authored-By` trailer, an `anthropic.com` noreply address or a "Generated with Claude" line. The exception is when `workflow.json` sets `aiSignature: true` (`false` by default) |
| `version-bump` | `PreToolUse` | On `git commit`, bumps the patch version in `.claude-plugin/plugin.json` and stages it, when the version is not above the version on the remote default branch. Then tells you. On `git push`, denies the push if the version is not above the version of the remote. It follows `cd` and `-C`, and does nothing if the folder is not clear. Does nothing in a repo without that manifest |
| `progress-reminder` | `PostToolUse` | After a `git commit`, if a `PR-<n>.md` of a plan still has a 🔄 row, prints a reminder. It names only the file of the branch that got the commit, or each file if no file names that branch. The reminder tells you to change the row to ✅ (or ⚠️ / ❌) and to add a session-log entry |
| `redact-prompt` | `UserPromptSubmit` | Blocks a prompt that carries a secret or a personal identifier. Shows a redacted copy to send instead. Also blocks a prompt that it cannot read |
| `redact-output` | `PostToolUse` | Replaces sensitive values in the output of `Read`, `Bash` and MCP tools with placeholders before Claude sees the output |
| `file-mentions-warning` | `SessionStart` | On a fresh startup, warns that `@file` mentions skip the guard. It does not warn if `CLAUDE_CODE_DISABLE_FILE_MENTIONS=1` is set or the guard is off |

## Sensitive data guard 🔒

The guard does not let secrets and personal identifiers enter the context of the model.
It works on three paths:

- **Prompts.** `redact-prompt` blocks a prompt that carries a sensitive value. It shows a
  redacted version for you to copy, paste and send again. It never shows the original.
- **Tool output.** `redact-output` redacts what `Read`, `Bash` and MCP tools return,
  before Claude sees it. It tells Claude not to ask you for the values.
- **Clipboard, keychain and password managers.** `guard-bash` asks before a command
  reads from them.

At session start, `file-mentions-warning` warns when `@file` mentions bypass
the guard (see Recommended setup).

### What it detects

| Type | Placeholder | Matches |
| --- | --- | --- |
| Private key | `[private_key_N]` | A PEM block, from `BEGIN ... PRIVATE KEY` to its `END` line |
| AWS key | `[aws_key_N]` | `AKIA`/`ASIA` access key IDs and `aws_secret_access_key` values |
| Cloud credential | `[cloud_credential_N]` | A `private_key_id` of a service account, an Azure `AccountKey=` |
| API token | `[api_token_N]` | The token formats of GitHub, GitLab, Slack, Stripe, Anthropic, OpenAI, npm, PyPI, SendGrid and Twilio |
| JWT | `[jwt_N]` | Three base64url parts, with dots between them, that start with `eyJ` |
| Database URL | `[db_url_N]` | A URL with credentials, like `postgres://user:pass@host/db` |
| Env secret | `[env_secret_N]` | The value of a `NAME=value` or `NAME: value` whose name contains `password`, `secret`, `token`, `API_KEY` or a similar word |
| Auth config | `[auth_config_N]` | `.npmrc` `_authToken`/`_auth`/`_password`, netrc `login ... password`, Docker `"auth"`, kubeconfig `client-key-data` |
| Card number | `[card_N]` | 13 to 19 digits that pass the Luhn check |
| US SSN | `[ssn_N]` | `NNN-NN-NNNN` in a valid range |
| CPF | `[cpf_N]` | A Brazilian CPF that passes its check digits |
| CNPJ | `[cnpj_N]` | A Brazilian CNPJ that passes its check digits |
| IBAN | `[iban_N]` | An IBAN that passes the mod-97 check |
| Email | `[email_N]` | Opt-in. See `pii.contact` |
| Phone | `[phone_N]` | Opt-in. See `pii.contact` |

Numbers, UUIDs and hashes that only look like these types fail the checksum. The guard
lets them pass. The guard does not treat values such as `changeme`, `example` and
`$VAR` as secrets.

The guard numbers the placeholders for each type. In one prompt or one output string,
the same value gets the same number. For example, `[cpf_1]` always means the same CPF,
and a second CPF is `[cpf_2]`. The placeholder numbers start again for every prompt and every
output. The guard sends a prompt that carries only placeholders as it is.

### Sending a prompt anyway

Start the prompt with `#allow-sensitive`. Type it yourself, as the very first
characters of the prompt, followed by a space or the end of the prompt. It applies to
that one prompt only, and never to tool output. The guard ignores pasted text or a
mention in any other place in the prompt, and removes it from the suggested copy.
Claude Code marks pasted text. A prompt that opens with a paste does not count as a
prompt that starts with the flag.

### Configuration

The guard reads the `sensitiveData` block of `.claude/workflow.json`. Every key is
optional.

```json
"sensitiveData": {
  "enabled": true,
  "pii": { "contact": false },
  "extraPatterns": [{ "name": "employee_id", "pattern": "EMP-\\d{6}" }],
  "allowPaths": ["**/.env.example", "**/*.sample"]
}
```

| Key | What it holds |
| --- | --- |
| `enabled` | `true` by default. Set it to `false` to disable the guard in this repo. Then every prompt shows a warning that the guard does not scan prompts |
| `pii.contact` | `false` by default. Set it to `true` to also redact emails and phone numbers |
| `extraPatterns` | Your own patterns, each `{ "name", "pattern" }`. The `name` must match `[a-z][a-z0-9_]*`. The `pattern` is a Python regex. They produce `[name_N]` placeholders and rank below the built-in types. The guard skips an invalid entry and shows a warning. The guard runs a user regex as written, so a slow regex makes the hook stop after its time limit |
| `allowPaths` | Globs of paths that `Read` may return unredacted. The defaults are `**/.env.example` and `**/*.sample`. A list that you configure replaces the defaults |

### Recommended setup

Set `CLAUDE_CODE_DISABLE_FILE_MENTIONS=1` in your shell or in the `env` block of
your settings. An `@file` mention sends the file to the model without the `Read`
tool, so `redact-output` never sees it. With mentions off, Claude reads the file
through `Read`, and the guard redacts it.

You can also deny reads of files that usually hold secrets. Do this in `settings.json`:

```json
{
  "permissions": {
    "deny": [
      "Read(./.env)",
      "Read(./.env.local)",
      "Read(~/.ssh/**)",
      "Read(~/.aws/**)",
      "Read(**/*.pem)"
    ]
  }
}
```

This is a best-effort measure. A deny rule covers the paths that you list and no other
paths. It complements the guard. It does not replace the guard.

### Known gaps

- The guard does not scan pasted images.
- `@file` mentions skip the guard, unless `CLAUDE_CODE_DISABLE_FILE_MENTIONS=1`.
- If Claude Code does not mark pasted text, a paste that begins with
  `#allow-sensitive` counts as the typed flag.
- Claude Code can still record a blocked prompt in `history.jsonl` and in the session
  transcript on disk, so a blocked secret can still exist locally.
- If `redact-output` stops after its time limit, Claude sees the raw output. The guard catches a crash
  and replaces the output with a notice.
- `allowPaths` matches the path as written, so it does not recognise a symlink or a
  renamed file.
- A secret that has only letters and more words after it, like
  `password: hunter is my pw`, passes. The guard redacts words with digits after a
  secret-like name, like `token: v1.2 is deprecated`.
- The guard does not match lowercase and hyphenated `auth` and `pwd` names.

## Where plans live 🗂️

Claude writes plans to one of two places:

- **The repo** (the default, and the source of truth). The folder is `projectsDir` in
  `workflow.json`. It is `docs/projects` unless you change it.
- **An Obsidian vault**, chosen for each machine. Set it in `.claude/workflow.env`. `.claude/.gitignore`
  does not let git track this file, so your teammates keep the repo folder.

| Key in `.claude/workflow.env` | What it holds |
| --- | --- |
| `TASKFLOW_PLANS_SOURCE` | `repo` or `obsidian`. Any other value, or no value, means `repo` |
| `TASKFLOW_OBSIDIAN_VAULT` | The folder name of the vault. Claude finds the vault for this name in the vault list of Obsidian |
| `TASKFLOW_OBSIDIAN_VAULT_PATH` | The absolute path of the vault, instead of the name. It wins over the name |
| `TASKFLOW_OBSIDIAN_PATH` | The folder inside the vault, for example `taskflow/my-repo` |

See [`examples/workflow.env.example`](examples/workflow.env.example). Copy it to
`.claude/workflow.env` and set your vault. With Obsidian on, Claude reads and writes plans in the vault only. If
the vault keys in `.claude/workflow.env` are not correct, Claude stops with a message.
It does not use the repo instead.

> 💡 Claude writes plan files in a vault by absolute path, and each write asks for
> permission. To stop the prompts, add the vault to `permissions.additionalDirectories`
> in `.claude/settings.local.json`.

## Configuration ⚙️

One file that you own holds everything specific to your repo: `.claude/workflow.json`.
`/init-workflow` writes it for you. See
[`examples/workflow.example.json`](examples/workflow.example.json) for the full shape.

| Key | What it holds |
| --- | --- |
| `projectsDir` | Where plan folders live in the repo (see Where plans live above) |
| `gates` | Your lint, types, unit and e2e commands |
| `e2eTriggerPaths` | File patterns. A change to a matching file makes the e2e suite run |
| `docsChecklist` | Each doc and what it covers. Claude checks them before a behaviour change is done |
| `decisions` | Where your decision records and glossary live |
| `diagrams` | Whether you keep diagrams, where, in what format and who edits them |
| `pullRequests` | Size guides for an easy review: `maxLines` for code (400) and `maxTotalLines` for code plus `codeExcludes` (600). `codeExcludes` are the test and doc paths that count only in the total (`**/*.test.*`, `**/*.spec.*`). `excludeFromCount` are the paths that count in neither (lockfiles, generated files). It also holds the branch and title prefixes, the labels, the assignee and whether independent pull requests run in parallel (`true` by default) |
| `worktree` | How to prepare the worktree of a pull request: `setup` is the install command, and `copy` lists the ignored files that it needs, for example `.env` |
| `aiSignature` | Whether commits and pull requests may carry an AI signature |
| `sensitiveData` | The sensitive data guard: whether it is on, whether it redacts contact details, your own patterns and the paths that `Read` may return unredacted (see Sensitive data guard above) |
| `commitTypes` | The allowed conventional-commit types |
| `models` | Which model each tier uses, for example `{ "deep": "opus", "surface": "sonnet", "mechanical": "haiku" }` |

> 💡 The `models` map covers the tasks of your plan and the agents of the plugin. You set your cost and speed trade-off one time.

## The rules it follows 📏

1. **No code before the plan.** `PLAN.md` says what may change and what may not change, and lists the decisions. Each `PR-<n>.md` holds the work, the questions and the progress of one pull request.
2. **Plans are pull requests.** Each pull request has one topic. Two size guides keep the review simple: 400 changed lines of code and 600 lines in total. Tests and listed docs count only toward the total. A larger pull request gives the reviewer a reading order. Claude records the title, branch, commits and files of a pull request before any of them exist.
3. **Criteria come first.** You agree the acceptance criteria of each pull request before its tasks start.
4. **One task, one commit.** Each task makes something visibly true. It lists its category, model tier, files and tests. Claude does a wide mechanical change as expand, migrate, contract.
5. **Only real decisions become questions.** Claude reads the repo for anything that it can answer itself. Each question comes with a recommendation, examples, the cost and how to undo it. Claude asks every question at the kickoff. During the work, Claude decides a new question that is cheap to reverse and reports it. Claude stops for a critical question.
6. **Tests before code.** You approve all the tests one time, in the kickoff. Claude watches them fail, then implements until they pass. Claude logs an added test, and stops before it makes an approved test weaker. The pull request carries one-line "Look here:" comments on the critical logic that Claude wrote. Nothing reaches the default branch without a reviewed pull request.
7. **Tests only for logic that can break.** A branch, a loop, a parser, money, security, a data write and each bug fix get a test. Criteria can share one. Each other criterion says why it has no test, and you approve the reason. The test of a bug fix targets how the bug happens.
8. **Docs before done.** Claude checks the docs checklist, and the diagrams if your repo keeps them, before it calls a behaviour change done.
9. **Record surprises.** Claude puts each change from the plan in the log. The plan shows what you expected. The log shows what happened.
10. **One clear language.** Claude writes all output in ASD-STE100 Simplified Technical English. The rules are in `references/ste.md`.

## Project Maintenance 👨‍🔧

- The plugin follows the [Claude Code plugin structure](https://docs.claude.com/en/docs/claude-code/plugins): `skills/`, `agents/`, `commands/` and `hooks/` at the root, with the manifest and the marketplace entry in `.claude-plugin/`.
- Commits follow [Conventional Commits](https://www.conventionalcommits.org/).
- If you install the plugin while you work on it, its `version-bump` hook bumps the patch version in `plugin.json` on the first commit of a branch. It blocks a push that did not bump it.
- When a pull request merges into `main`, the [`Release`](.github/workflows/release.yml) workflow tags the merge commit `v<version>` and publishes a GitHub release.
