#!/usr/bin/env bash
# Checks the plugin's command manifests against the directory's rules, one check per acceptance criterion.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
failures=0

# tools_of <file>: the allowed-tools entries of a command, one per line, split on top-level commas
tools_of() {
  awk '/^allowed-tools:/ { sub(/^allowed-tools:[ \t]*/, ""); print; exit }' "$1" \
    | awk '{ depth = 0; cur = ""
             for (i = 1; i <= length($0); i++) { c = substr($0, i, 1)
               if (c == "(") depth++
               if (c == ")") depth--
               if (c == "," && depth == 0) { print cur; cur = "" } else cur = cur c }
             print cur }' \
    | sed 's/^[[:space:]]*//; s/[[:space:]]*$//' | grep -v '^$'
}

# AC-1: no command lists a bare Bash, Edit or Write
bare=0
for f in "$ROOT"/commands/*.md; do
  for tool in $(tools_of "$f"); do
    case "$tool" in
      Bash|Edit|Write) echo "FAIL AC-1 $(basename "$f") lists bare $tool"; bare=1 ;;
    esac
  done
done
if [ "$bare" = 0 ]; then echo "ok AC-1 no bare Bash, Edit or Write in commands/"; else failures=$((failures + 1)); fi

# AC-2: review-feedback's only shell entries are gh repo view and gh api
got="$(tools_of "$ROOT/commands/review-feedback.md" | grep '^Bash' | sort)"
want="$(printf '%s\n' 'Bash(gh api:*)' 'Bash(gh repo view:*)')"
if [ "$got" = "$want" ]; then
  echo "ok AC-2 review-feedback shell entries are exactly gh repo view and gh api"
else
  echo "FAIL AC-2 review-feedback shell entries were: ${got:-none} (wanted: Bash(gh api:*), Bash(gh repo view:*))"
  failures=$((failures + 1))
fi

# AC-3: plugin.json's icon names a square PNG inside the plugin, 512-2048 px per side, under 2 MB
icon="$(node -e 'const i = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).icon; if (typeof i === "string") process.stdout.write(i)' "$ROOT/.claude-plugin/plugin.json" 2>/dev/null)"
ac3="$(node -e '
const fs = require("fs"), path = require("path");
const root = process.argv[1], icon = process.argv[2];
if (!icon) { console.log("plugin.json has no icon"); process.exit(0); }
const file = path.resolve(root, icon);
if (path.relative(root, file).startsWith("..") || path.isAbsolute(path.relative(root, file))) { console.log("icon " + icon + " is outside the plugin"); process.exit(0); }
if (!fs.existsSync(file) || !fs.statSync(file).isFile()) { console.log("icon " + icon + " does not exist"); process.exit(0); }
const buf = fs.readFileSync(file);
const sig = Buffer.from([0x89, 0x50, 0x4e, 0x47, 0x0d, 0x0a, 0x1a, 0x0a]);
if (buf.length < 24 || !buf.subarray(0, 8).equals(sig)) { console.log("icon " + icon + " is not a PNG"); process.exit(0); }
const w = buf.readUInt32BE(16), h = buf.readUInt32BE(20);
if (w !== h) { console.log("icon is " + w + "x" + h + ", not square"); process.exit(0); }
if (w < 512 || w > 2048) { console.log("icon is " + w + " px per side, outside 512-2048"); process.exit(0); }
if (buf.length >= 2097152) { console.log("icon is " + buf.length + " bytes, not under 2097152"); process.exit(0); }
' "$ROOT" "$icon")"
if [ -z "$ac3" ]; then
  echo "ok AC-3 icon is a square PNG, 512-2048 px per side, under 2 MB"
else
  echo "FAIL AC-3 $ac3"
  failures=$((failures + 1))
fi


# normalised_prose <file>: the file's text with blockquote markers removed and each whitespace run collapsed to one space
normalised_prose() {
  sed 's/^[[:space:]]*>[[:space:]]\{0,1\}//' "$1" | tr -s '[:space:]' ' '
}

ste_rule='Write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`.'
output_files="skills/plan-start/SKILL.md skills/task-run/SKILL.md skills/init-workflow/SKILL.md skills/docs-sync/SKILL.md skills/bug-red-test/SKILL.md commands/deviation.md commands/review-feedback.md commands/plan-status.md commands/next-task.md agents/pr-reviewer.md"
files_without_rule=""
for output_file in $output_files; do
  awk '/^## / { exit } { print }' "$ROOT/$output_file" | grep -qxF "$ste_rule" || files_without_rule="$files_without_rule $output_file"
done
if [ -z "$files_without_rule" ]; then
  echo "ok each output file has the STE rule before its first section heading"
else
  echo "FAIL no STE rule before the first section heading in:$files_without_rule"
  failures=$((failures + 1))
fi

files_with_setting="$(cd "$ROOT" && grep -rl 'writingStyle' skills commands agents references examples README.md CLAUDE.md .claude/workflow.json | tr '\n' ' ')"
if [ -z "$files_with_setting" ]; then
  echo "ok no shipped file names writingStyle"
else
  echo "FAIL writingStyle is still in: $files_with_setting"
  failures=$((failures + 1))
fi

# references/ste.md has the content rules, the STE rules and the text that STE does not change, each under its own heading
ste_rules_file="$ROOT/references/ste.md"
if [ ! -f "$ste_rules_file" ]; then
  echo "FAIL references/ste.md does not exist"
  failures=$((failures + 1))
else
  missing_headings=""
  for required_heading in '## Content rules' '## STE rules' '## Text that STE does not change'; do
    grep -qxF "$required_heading" "$ste_rules_file" || missing_headings="$missing_headings '$required_heading'"
  done
  if [ -z "$missing_headings" ]; then
    echo "ok references/ste.md has the content rules, STE rules and unchanged-text headings"
  else
    echo "FAIL references/ste.md is missing headings:$missing_headings"
    failures=$((failures + 1))
  fi
fi

# references/ste.md points to the ASD-STE100 specification for the approved words
if [ -f "$ste_rules_file" ] && grep -q 'ASD-STE100' "$ste_rules_file"; then
  echo "ok references/ste.md refers to the ASD-STE100 specification"
else
  echo "FAIL references/ste.md does not refer to the ASD-STE100 specification"
  failures=$((failures + 1))
fi

# grilling.md round format gives each question the ask, the need, the options and the four recommendation lines
grilling_file="$ROOT/skills/plan-start/grilling.md"
grilling_format="$(awk '/^```/ { inside = !inside; next } inside' "$grilling_file")"
missing_fields=""
for field in '❓ **Q1** · 🟦' '**The ask:**' '**What it needs:**' '**Options:**' '➡️ **I recommend' '**Why:**' '**What it looks like:**' '**What it costs:**' '**Reversible by:**'; do
  printf '%s\n' "$grilling_format" | grep -qF -- "$field" || missing_fields="$missing_fields $field"
done
if [ -z "$missing_fields" ]; then
  echo "ok grilling.md format has the ask, the need, the options and the four recommendation lines"
else
  echo "FAIL grilling.md format is missing:$missing_fields"
  failures=$((failures + 1))
fi

# grilling.md format starts a critical question with its consequence and gives each option a consequence
critical_question="$(printf '%s\n' "$grilling_format" | awk '/❓ \*\*Q2\*\* · ⚠️/ { found = 1 } found')"
if printf '%s\n' "$critical_question" | sed -n 3p | grep -qF '**Consequence of getting this wrong:**' \
  && [ "$(printf '%s\n' "$critical_question" | grep -cF 'Consequence:')" -ge 2 ]; then
  echo "ok grilling.md format starts a critical question with its consequence"
else
  echo "FAIL grilling.md format has no critical question that starts with its consequence and gives each option one"
  failures=$((failures + 1))
fi

# grilling.md and task-run collect the answers through the AskUserQuestion dialog
for question_file in "$ROOT/skills/plan-start/grilling.md" "$ROOT/skills/task-run/SKILL.md"; do
  question_file_name="${question_file#"$ROOT"/}"
  if grep -qF 'AskUserQuestion' "$question_file" \
    && grep -qF '(Recommended)' "$question_file" \
    && grep -qF 'maximum of four questions' "$question_file"; then
    echo "ok $question_file_name collects the answers through AskUserQuestion"
  else
    echo "FAIL $question_file_name does not collect the answers through AskUserQuestion with the recommendation first and the four-question cap"
    failures=$((failures + 1))
  fi
done

# grilling.md gives the four rules for a round
missing_rules=""
for rule in 'Never ask a shorter question' 'Answer a question from the owner first' 'Tell why a recommendation changed' 'Ask a conflict as a new question'; do
  grep -qF -- "**$rule.**" "$grilling_file" || missing_rules="$missing_rules [$rule]"
done
if [ -z "$missing_rules" ]; then
  echo "ok grilling.md gives the four round rules"
else
  echo "FAIL grilling.md is missing the round rules:$missing_rules"
  failures=$((failures + 1))
fi

report() {
  local label="$1" problem="$2"
  if [ -z "$problem" ]; then
    echo "ok $label"
  else
    echo "FAIL $label: $problem"
    failures=$((failures + 1))
  fi
}

missing_lines() {
  local file="$1"; shift
  [ -f "$file" ] || { printf ' %s does not exist' "$(basename "$file")"; return; }
  for wanted_line in "$@"; do
    grep -qF -- "$wanted_line" "$file" || printf ' [%s]' "$wanted_line"
  done
}

plan_start="$ROOT/skills/plan-start"
shipped_files=("$ROOT"/skills "$ROOT"/commands "$ROOT"/agents "$ROOT"/hooks "$ROOT"/examples "$ROOT/README.md" "$ROOT/CLAUDE.md")

report "templates/PLAN.md starts with the overview" \
  "$(missing_lines "$plan_start/templates/PLAN.md" '## Overview' '**Goal:**' '**In scope:**' '**Out of scope:**' '**Constraints:**' '**Done:**' '## Decisions' '## Pull requests')"
report "templates/PR.md has the progress, questions, criteria, tasks and log" \
  "$(missing_lines "$plan_start/templates/PR.md" '## Progress' '## Questions' '**The ask:**' '**What it needs:**' '**Recommendation:**' '## Acceptance criteria' '## Tasks' '## Log')"

old_plan_names='(SCOPE|TASKS|QUESTIONS|PROGRESS)\.md'
old_name_files="$(grep -rlE "$old_plan_names" "${shipped_files[@]}" --exclude='*.test.sh' | grep -vxF "$plan_start/SKILL.md")"
old_name_lines="$(awk '/^##/ { convert = ($0 == "### Convert an old plan") } !convert' "$plan_start/SKILL.md" | grep -E "$old_plan_names")"
report "only the conversion rule names the old plan files" "$old_name_files$old_name_lines"
report "plan-start converts an old plan one time" \
  "$(missing_lines "$plan_start/SKILL.md" '### Convert an old plan' 'convert it one time' 'Write `PLAN.md` last' 'Keep the old files')"
report "next-task and task-run convert an old plan" \
  "$(for entry in commands/next-task.md skills/task-run/SKILL.md; do normalised_prose "$ROOT/$entry" | grep -qF 'If the plan has no `PLAN.md`, first do **Convert an old plan**' || printf ' %s' "$entry"; done)"
report "the four old templates do not exist" \
  "$(for name in SCOPE TASKS QUESTIONS PROGRESS; do [ ! -e "$plan_start/templates/$name.md" ] || printf ' %s.md' "$name"; done)"
report "plan-start numbers the tasks and questions across the full plan" \
  "$(missing_lines "$plan_start/SKILL.md" 'Number `TASK-n` and `Q-n` across the full plan')"

missing_steps=""
for step in 'Preflight' 'Kickoff' 'Start'; do
  grep -qE "^## [0-9]+\. $step" "$plan_start/SKILL.md" || missing_steps="$missing_steps $step"
done
report "plan-start has the preflight, kickoff and start steps" "$missing_steps"

late_questions=""
while IFS= read -r shipped_file; do
  normalised_prose "$shipped_file" | grep -qiE 'ask late|not before|do not ask them yet' && late_questions="$late_questions ${shipped_file#"$ROOT"/}"
done < <(find "${shipped_files[@]}" -name '*.md')
report "no file delays a question to its task" "$late_questions"

plan_start_lines="$(wc -l < "$plan_start/SKILL.md" | tr -d ' ')"
report "plan-start/SKILL.md has 200 lines or fewer" "$([ "$plan_start_lines" -le 200 ] || echo "$plan_start_lines lines")"

size_stops="$(grep -rnEi 'over (the|a) budget|stop before you|below the (limit|budget)|size over|line budget' "$ROOT"/skills "$ROOT"/commands "$ROOT/README.md" "$ROOT/CLAUDE.md")"
if [ -z "$size_stops" ] \
  && normalised_prose "$ROOT/skills/task-run/SKILL.md" | grep -qF 'The size never stops the run' \
  && grep -qF 'reading order' "$ROOT/skills/task-run/SKILL.md" \
  && grep -qF 'reading order' "$ROOT/skills/task-run/templates/PR-body.md"; then
  echo "ok the pull request size is a guide with a reading order, not a stop"
else
  echo "FAIL the pull request size still stops a run or has no reading order: ${size_stops:-no stop text}"
  failures=$((failures + 1))
fi

task_run="$ROOT/skills/task-run/SKILL.md"
expected_steps='## Step 1 - preflight
## Step 2 - build
## Step 3 - check
## Step 4 - ship
## Step 5 - log'
actual_steps="$(grep '^## Step ' "$task_run")"
report "task-run has exactly five steps" "$([ "$actual_steps" = "$expected_steps" ] || echo "$actual_steps")"

hard_stops_headings="$(grep -ciE '^#+ .*hard stops' "$task_run")"
report "task-run has one hard-stops list" "$([ "$hard_stops_headings" = 1 ] || echo "$hard_stops_headings headings")"

task_run_lines="$(wc -l < "$task_run" | tr -d ' ')"
report "task-run/SKILL.md has 250 lines or fewer" "$([ "$task_run_lines" -le 250 ] || echo "$task_run_lines lines")"

report "task-run has the rules for reversible decisions, weaker tests and added tests" \
  "$(missing_lines "$task_run" 'agent, reversible' '| Criteria or tests that are not `✅ agreed`' 'An added test is not a stop' 'Set each 🚧 task with settled blockers to ⬜')"
report "task-run stops for each critical, out-of-scope and test event" \
  "$(missing_lines "$task_run" 'Only the events in this table stop work' '| A ⚠️ critical decision' '| Work that is out of the scope' '| An approved or existing test that must become weaker')"
report "task-run holds a whole pull request with no agreed criteria or tests, and restarts after an answer" \
  "$(missing_lines "$task_run" 'blocks all the tasks of its pull request' 'return its 🚧 tasks to ⬜')"

next_task="$ROOT/commands/next-task.md"
report "next-task continues without an ID" \
  "$(normalised_prose "$next_task" | grep -oiE 'stop after the task|do not start the next row')$(missing_lines "$next_task" '**Without an argument:**' 'Continue through the')"
report "next-task with an ID runs one task" "$(missing_lines "$next_task" 'run only the task that `$1` names')"

init_workflow="$ROOT/skills/init-workflow/SKILL.md"
first_run_steps="$(awk '/^## / { first_run = !/re-run/ } first_run' "$init_workflow")"
report "init-workflow asks no question in a first run" \
  "$(printf '%s\n' "$first_run_steps" | grep -nE 'AskUserQuestion|\*\*Ask')$(missing_lines "$init_workflow" 'A first run asks no question')"
config_keys="$(node -p 'Object.keys(JSON.parse(require("fs").readFileSync(process.argv[1], "utf8"))).join(" ")' "$ROOT/examples/workflow.example.json")"
report "init-workflow has a default for each key of the config" \
  "$(for key in $config_keys; do grep -qE "^\| \`$key\`" "$init_workflow" || printf ' %s' "$key"; done)"
report "init-workflow reports each default with its key" \
  "$(missing_lines "$init_workflow" 'List each default with the key that changes it')"
report "init-workflow keeps the owner's values in a re-run" \
  "$(missing_lines "$init_workflow" 'Keep each value that the owner did not ask you to change' 'Ask only about the differences' 'A default is never a')"
report "init-workflow keeps a CLAUDE.md workflow that contradicts the plugin" \
  "$(missing_lines "$init_workflow" 'Change nothing. Name each conflict in the report')"
report "plan-start creates a missing config and continues" \
  "$(missing_lines "$plan_start/SKILL.md" 'run `init-workflow` first and continue in the same turn' 'except for the files that `init-workflow` wrote')"

agreement_step="$(awk '/^## / { inside = /agreement/ } inside' "$plan_start/SKILL.md")"
report "the kickoff shows and approves the test table of each pull request" \
  "$(for wanted in 'The test table of each pull request' 'grilling-code.md' '"Go" approves the criteria and the tests of the full plan'; do printf '%s\n' "$agreement_step" | grep -qF -- "$wanted" || printf ' [%s]' "$wanted"; done)"
late_approvals=""
while IFS= read -r shipped_file; do
  normalised_prose "$shipped_file" | grep -qiE 'show their table|test table of the first|at the first task of a pull request, (you|collect)|one session with you for each pull request|approves all the tests of a pull request' && late_approvals="$late_approvals ${shipped_file#"$ROOT"/}"
done < <(find "${shipped_files[@]}" -name '*.md')
report "no file delays the approval of the tests to a later pull request" "$late_approvals"

report "one marker shows that the criteria and the tests are agreed" \
  "$(missing_lines "$plan_start/templates/PR.md" '## Acceptance criteria and tests: 📋 in discussion')$(missing_lines "$plan_start/SKILL.md" 'Mark both `✅ agreed <date>` in each')$(missing_lines "$task_run" 'mark both `✅ agreed <date>`' 'with agreed criteria and tests')$(missing_lines "$ROOT/commands/plan-status.md" 'agreed criteria and tests')"

report "PLAN.md shows what each pull request depends on" \
  "$(missing_lines "$plan_start/templates/PLAN.md" '| Status | PR | Title | Branch | Depends on | Size |' 'merge order')"
report "plan-start separates the files of independent pull requests" \
  "$(missing_lines "$plan_start/SKILL.md" 'neither depends on the other and they share no file' 'The version in `.claude-plugin/plugin.json` is the one exception')"
report "plan-start prefers separate files and a short chain" \
  "$(missing_lines "$plan_start/SKILL.md" 'Prefer the split with separate files and the shortest chain')"

worktrees="$ROOT/skills/task-run/worktrees.md"
report "parallel is on by default" \
  "$(for config in .claude/workflow.json examples/workflow.example.json; do grep -qF '"parallel": true' "$ROOT/$config" || printf ' %s' "$config"; done)$(grep -qE '^\| `parallel` .*\| `true`' "$init_workflow" || printf ' init-workflow')"

worktree_block="$(awk '/^```bash/ { inside = 1; next } /^```/ { if (inside) exit } inside' "$worktrees" 2>/dev/null)"
worktree_problem="no command block"
if [ -n "$worktree_block" ]; then
  sandbox="$(mktemp -d)"
  commit_empty() { git -C "$1" -c user.name=t -c user.email=t@t -c core.hooksPath=/dev/null -c commit.gpgsign=false commit -q --allow-empty -m "$2"; }
  git init -q -b main "$sandbox/origin"
  commit_empty "$sandbox/origin" old
  git clone -q "$sandbox/origin" "$sandbox/repo"
  commit_empty "$sandbox/origin" new
  worktree_problem="$(cd "$sandbox/repo" && printf '%s\n' "$worktree_block" | sed 's|<branch>|feat/export|g; s|<slug>|export|g; s|<base>|origin/main|g' | bash 2>&1 >/dev/null | grep -i fatal)"
  export_tree="$sandbox/repo/.claude/worktrees/export"
  [ "$(git -C "$export_tree" branch --show-current 2>/dev/null)" = feat/export ] || worktree_problem="no worktree on the new branch $worktree_problem"
  [ "$(git -C "$export_tree" log -1 --format=%s 2>/dev/null)" = new ] || worktree_problem="$worktree_problem starts from an old commit"
  [ -z "$(git -C "$export_tree" for-each-ref --format='%(upstream)' refs/heads/feat/export 2>/dev/null)" ] || worktree_problem="$worktree_problem tracks the base"
  rm -rf "$sandbox"
fi
report "worktrees.md creates a worktree on a new branch" "$worktree_problem"
report "worktrees.md keeps the pull requests moving and apart" \
  "$(missing_lines "$worktrees" 'in the background' 'Do not wait for the other pull requests' 'Only the main session commits, pushes and writes plan files' 'waits for PR-<n>' 'A merge by the owner is not necessary' 'one e2e run at a time')"
report "task-run uses the worktrees" "$(missing_lines "$task_run" 'worktrees.md')"
report "a worktree gets its dependencies and stays out of git" \
  "$(missing_lines "$ROOT/examples/workflow.example.json" '"worktree"' '"setup"' '"copy"')$(missing_lines "$ROOT/.claude/.gitignore" 'worktrees/')$(missing_lines "$init_workflow" 'lists `workflow.env` and `worktrees/`' '| `worktree`')"

sandbox="$(mktemp -d)"
git -C "$sandbox" init -q -b main
git -C "$sandbox" -c user.name=t -c user.email=t@t -c core.hooksPath=/dev/null -c commit.gpgsign=false commit -q --allow-empty -m base
git -C "$sandbox" -c core.hooksPath=/dev/null worktree add -q -b linked "$sandbox/linked"
printf '#!/bin/sh\ntouch ran\n' > "$sandbox/.git/hooks/pre-push"
chmod +x "$sandbox/.git/hooks/pre-push"
hook_problem="$(for checkout in main:. worktree:linked; do
  (cd "$sandbox/${checkout#*:}" && sh "$ROOT/.husky/pre-push"; [ -f ran ]) || printf ' not run in the %s' "${checkout%:*}"
done)"
rm -rf "$sandbox"
report "the local pre-push hook runs in a worktree and in the main checkout" "$hook_problem"

report "worktrees.md defines what can start, and runs each command in the worktree" \
  "$(missing_lines "$worktrees" 'except `.claude-plugin/plugin.json`' '**complete**' '**active**' 'gh pr create --head <branch>' 'Give the worktree path to `pr-reviewer`' 'with each `/` changed to `-`' 'the next free version' 'After each merge of a different pull request')"
report "task-run waits for background work and lets worktrees.md create the branches" \
  "$(missing_lines "$task_run" 'no task is 🔄' '`worktrees.md` creates the branch' 'complete one pull request before you start the next')"

finish="$ROOT/skills/task-run/finish.md"
finish_steps="$(grep '^## ' "$finish" 2>/dev/null | tr '\n' ' ')"
report "finish.md chains, checks and reviews before it publishes" \
  "$([ "$finish_steps" = '## 1. Chain ## 2. Gates ## 3. Review ## 4. Publish ## 5. Clean up ' ] || echo "${finish_steps:-no steps}")"

chain_commands="$(awk '/^```bash/ { inside = 1; next } /^```/ { if (inside) exit } inside' "$finish" 2>/dev/null)"
chain_problem() {
  local files="$1" sandbox
  [ -n "$chain_commands" ] || { echo "no command block"; return; }
  sandbox="$(mktemp -d)"
  (
    export GIT_CONFIG_GLOBAL="$sandbox/gitconfig" GIT_EDITOR=true
    git config --global user.name t
    git config --global user.email t@t
    git config --global "url.$sandbox/origin.git.insteadOf" https://github.com/taskflow/sandbox.git
    git init -q --bare "$sandbox/origin.git"
    git init -q -b main "$sandbox/repo"
    cd "$sandbox/repo" || exit
    git remote add origin https://github.com/taskflow/sandbox.git
    echo 0 > version
    git add version
    git commit -q -m base
    git push -q -u origin main
    for name in one two three; do
      git worktree add -q --no-track -b "feat/$name" ".claude/worktrees/feat-$name" origin/main
      cd ".claude/worktrees/feat-$name" || exit
      for file in $files; do echo "$name" > "${file/own/$name}"; done
      git add .
      git commit -q -m "$name"
      cd "$sandbox/repo" || exit
    done
    printf '%s\n' "$chain_commands" | sed 's|<last slug>|feat-three|g; s|<all branches, in merge order>|feat/one feat/two feat/three|g' | bash
    for name in two three; do
      [ -n "$(git -C ".claude/worktrees/feat-$name" ls-files -u)" ] || continue
      git -C ".claude/worktrees/feat-$name" checkout --theirs version
      git -C ".claude/worktrees/feat-$name" add version
      (cd .claude/worktrees/feat-three && gh stack rebase --continue)
    done
  ) > /dev/null 2>&1 < /dev/null
  [ "$(git -C "$sandbox/repo" log --format=%s feat/three | paste -sd' ' -)" = "three two one base" ] || printf ' the last branch is not a linear chain of all the changes'
  case "$files" in *version*) [ "$(git -C "$sandbox/repo" show feat/three:version)" = three ] || printf ' the last version is lost' ;; esac
  rm -rf "$sandbox"
}
if gh stack --version > /dev/null 2>&1; then
  report "the chain gives a last branch with all the changes" "$(chain_problem own)"
  report "the chain keeps the last version after a conflict in each branch" "$(chain_problem 'own version')"
else
  echo "skip the chain checks: gh stack is not installed"
fi
report "finish.md uses no force flag" "$([ -f "$finish" ] || echo 'no file')$(grep -nE '(--force|git (push|worktree remove)[^`]* -f)' "$finish" 2>/dev/null)"
report "finish.md handles a blocker, an open stop, a skipped pull request and a plan with one pull request" \
  "$(missing_lines "$finish" 'on the branch of its pull request' 'one more time' 'If a hard stop is open, do not start' 'A skipped pull request (❌) stays out' 'one pull request')"
report "finish.md publishes the sequence and names the QA pull request" \
  "$(missing_lines "$finish" 'gh stack submit --auto --open' 'gh pr edit <n> --base <previous branch>' 'gh stack merge <last pull request> --merge' 'git worktree remove' 'QA pull request')$(missing_lines "$ROOT/skills/task-run/templates/PR-body.md" '**QA**')"
report "task-run leaves the pull requests as drafts until finish.md" \
  "$(grep -nF 'gh pr ready' "$task_run")$(missing_lines "$task_run" 'finish.md')"
report "pr-reviewer accepts a full plan" "$(missing_lines "$ROOT/agents/pr-reviewer.md" 'a full plan')"

report "standards-review does not exist and no shipped file names it" \
  "$([ ! -e "$ROOT/skills/standards-review" ] || printf ' the skill exists')$(grep -rniE 'standards[- ]review' "${shipped_files[@]}" "$ROOT/.claude-plugin" --exclude='*.test.sh' --exclude-dir=standards-review)"
report "gh stack is the only stack tool that a shipped file names" \
  "$(grep -rniE 'graphite|git[- ]town|gt (submit|create)|stack settings|pullRequests\.stack|"stack"' "${shipped_files[@]}" "$ROOT/.claude/workflow.json" --exclude='*.test.sh')"

report "finish.md keeps the sequence complete when the normal path fails" \
  "$(missing_lines "$finish" 'fetch and merge its remote branch' 'do the steps 1 to 3 again' 'already contains the skipped commits' 'waits for a merge is not an open stop' 'Leave out each merged pull request' '--continue' 'If a gate fails')"
report "a dependent pull request does not start from a skipped branch" \
  "$(missing_lines "$worktrees" 'that is not skipped' 'merge the other branches that are not skipped')"
report "the full review blocks on a decision that the code does not follow" \
  "$(awk '/^## Severity/ { inside = 1; next } /^## / { inside = 0 } inside' "$ROOT/agents/pr-reviewer.md" | grep -qF 'a plan decision that the code does not follow' || echo 'not in Severity')"

report "a task that waits for a merge does not keep its pull request incomplete" \
  "$(missing_lines "$worktrees" 'A 🙋 row that waits for a merge, and the tasks that depend on it, do not count')"

report "the setup files of a first run get into each worktree" \
  "$(missing_lines "$worktrees" 'If `init-workflow` wrote files in this run' 'Its setup commit is the base')"
report "a shared file never causes a conflict between two pull requests" \
  "$(missing_lines "$plan_start/SKILL.md" 'If two pull requests share a file, the later one depends on the earlier one')$(missing_lines "$worktrees" 'If a pull request that is complete and not skipped changed the file' 'If that pull request is skipped, continue without its branch')"
report "each pull request has its version in the plan" \
  "$(missing_lines "$plan_start/templates/PR.md" '**Version:**')$(missing_lines "$task_run" 'set the version of the plan in the first commit')"
report "a skipped pull request counts as complete" "$(missing_lines "$worktrees" 'A skipped pull request (❌) counts as complete')"
report "plan-status shows the work of a parallel run" \
  "$(missing_lines "$ROOT/commands/plan-status.md" 'can start' 'waits for a different pull request' '`finish.md`')"

[ "$failures" -eq 0 ]
