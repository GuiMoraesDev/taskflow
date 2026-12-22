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

# Each output file tells the agent when to write in STE, when to keep the plain style and what to do with an unknown value
writing_style_sentence='When `.claude/workflow.json` sets `writingStyle` to `"ste"`, write all the output of this file in STE: follow `${CLAUDE_PLUGIN_ROOT}/references/ste.md`. With no value or `"plain"`, keep the plain style. With any other value, keep the plain style and tell the owner one time that the value is not known.'
output_files="skills/plan-start/SKILL.md skills/task-run/SKILL.md skills/init-workflow/SKILL.md skills/standards-review/SKILL.md skills/docs-sync/SKILL.md skills/bug-red-test/SKILL.md commands/deviation.md commands/review-feedback.md commands/plan-status.md agents/pr-reviewer.md"
files_without_sentence=""
for output_file in $output_files; do
  if [ ! -f "$ROOT/$output_file" ]; then
    files_without_sentence="$files_without_sentence $output_file(missing)"
  elif ! normalised_prose "$ROOT/$output_file" | grep -qF "$writing_style_sentence"; then
    files_without_sentence="$files_without_sentence $output_file"
  fi
done
if [ -z "$files_without_sentence" ]; then
  echo "ok each output file has the writingStyle sentence"
else
  echo "FAIL writingStyle sentence missing from:$files_without_sentence"
  failures=$((failures + 1))
fi

# In each output file the writingStyle sentence starts before the first section heading, so it covers the whole file
writing_style_start='When `.claude/workflow.json` sets `writingStyle`'
files_with_late_sentence=""
for output_file in $output_files; do
  [ -f "$ROOT/$output_file" ] || continue
  sentence_line="$(grep -nF "$writing_style_start" "$ROOT/$output_file" | head -1 | cut -d: -f1)"
  first_section_line="$(grep -n '^## ' "$ROOT/$output_file" | head -1 | cut -d: -f1)"
  if [ -z "$sentence_line" ]; then
    files_with_late_sentence="$files_with_late_sentence $output_file(no-sentence)"
  elif [ -n "$first_section_line" ] && [ "$sentence_line" -ge "$first_section_line" ]; then
    files_with_late_sentence="$files_with_late_sentence $output_file(line-$sentence_line-after-heading-$first_section_line)"
  fi
done
if [ -z "$files_with_late_sentence" ]; then
  echo "ok each output file has the writingStyle sentence before its first section heading"
else
  echo "FAIL writingStyle sentence is not before the first section heading in:$files_with_late_sentence"
  failures=$((failures + 1))
fi

# section_of <file> <heading prefix>: the lines from the heading that starts with the prefix to the next section heading
section_of() {
  awk -v prefix="$2" 'index($0, prefix) == 1 { inside = 1; print; next } inside && /^## / { exit } inside { print }' "$1"
}

# init-workflow's re-run step treats a config with no writingStyle key as drift
if section_of "$ROOT/skills/init-workflow/SKILL.md" '## 0.' | grep -qF 'writingStyle'; then
  echo "ok init-workflow re-run step names writingStyle"
else
  echo "FAIL init-workflow step 0 does not name writingStyle, so a config with no writingStyle key never gets it"
  failures=$((failures + 1))
fi

# init-workflow asks the writing-style question with the other conventions in step 4
if section_of "$ROOT/skills/init-workflow/SKILL.md" '## 4.' | grep -qF 'writingStyle'; then
  echo "ok init-workflow asks the writing-style question in step 4"
else
  echo "FAIL init-workflow step 4 has no writing-style question"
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

# examples/workflow.example.json shows the writingStyle key with the default value
example_style="$(node -e 'const v = JSON.parse(require("fs").readFileSync(process.argv[1], "utf8")).writingStyle; if (typeof v === "string") process.stdout.write(v)' "$ROOT/examples/workflow.example.json" 2>/dev/null)"
if [ "$example_style" = "plain" ]; then
  echo "ok examples/workflow.example.json sets writingStyle to plain"
else
  echo "FAIL examples/workflow.example.json writingStyle was: ${example_style:-missing} (wanted: plain)"
  failures=$((failures + 1))
fi

# init-workflow writes the writingStyle key with the default value into the config
if normalised_prose "$ROOT/skills/init-workflow/SKILL.md" | grep -qF '"writingStyle": "plain"'; then
  echo "ok init-workflow writes writingStyle with the default plain"
else
  echo "FAIL init-workflow has no step that writes \"writingStyle\": \"plain\""
  failures=$((failures + 1))
fi

# The README configuration table has a writingStyle row
if grep -q '^| `writingStyle` |' "$ROOT/README.md"; then
  echo "ok README configuration table has a writingStyle row"
else
  echo "FAIL README configuration table has no writingStyle row"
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

# templates/QUESTIONS.md open questions use the ask and the need, not "Why it is open"
questions_template="$ROOT/skills/plan-start/templates/QUESTIONS.md"
if [ "$(grep -cF '**The ask:**' "$questions_template")" -ge 2 ] \
  && [ "$(grep -cF '**What it needs:**' "$questions_template")" -ge 2 ] \
  && ! grep -qF '**Why it is open:**' "$questions_template"; then
  echo "ok templates/QUESTIONS.md open questions use the ask and the need"
else
  echo "FAIL templates/QUESTIONS.md open questions do not use the ask and the need in place of Why it is open"
  failures=$((failures + 1))
fi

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

[ "$failures" -eq 0 ]
