#!/usr/bin/env bash
# Checks the structure of skills/task-run/SKILL.md, one test per acceptance criterion.
# SKILL_FILE overrides the file under test; REVIEWER_FILE overrides agents/pr-reviewer.md.
#
# Stop-tag convention (AC-2): the "## Hard stops" section lists every stop as a
# list item carrying an id in backticks of the form `stop:<name>`, e.g.
#   - `stop:criteria` - criteria still 📋 in discussion
# Outside that section, every line containing "**stop", "**Stop" or "stops the
# run" must carry one of those listed ids, in backticks, on the same line.
#
# To add a test: write a function that echoes nothing on success and a reason on
# failure, then call `check "<name>" <function>` at the bottom.

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
SKILL_FILE="${SKILL_FILE:-$ROOT/skills/task-run/SKILL.md}"
REVIEWER_FILE="${REVIEWER_FILE:-$ROOT/agents/pr-reviewer.md}"
NEXT_TASK_FILE="${NEXT_TASK_FILE:-$ROOT/commands/next-task.md}"
GRILLING_FILE="${GRILLING_FILE:-$ROOT/skills/plan-start/grilling.md}"
PLAN_START_FILE="${PLAN_START_FILE:-$ROOT/skills/plan-start/SKILL.md}"

failures=0

# check <name> <function>: the function prints a reason when the test fails
check() {
  local name="$1" out
  out="$("$2" 2>&1)"
  if [ -z "$out" ]; then
    echo "PASS $name"
  else
    echo "FAIL $name"
    echo "$out" | sed 's/^/    /'
    failures=$((failures + 1))
  fi
}

# section <heading>: the lines under a "## " heading, up to the next "## " heading
section() {
  awk -v h="$1" '
    /^## / { inside = ($0 == h || index($0, h " ") == 1); next }
    inside { print }
  ' "$SKILL_FILE"
}

stage_table() {
  awk '
    function trim(s) { gsub(/^[ \t*`]+|[ \t*`]+$/, "", s); return s }
    /^\|/ {
      n = split($0, c, "|")
      if (!have) {
        for (i = 2; i < n; i++) col[trim(c[i])] = i
        if (("Needs" in col) && ("Exit" in col) && ("Stop" in col) && ("Chat" in col)) { have = 1; next }
        delete col
        next
      }
      st = trim(c[2])
      ok = 1
      split("Needs Exit Stop Chat", names, " ")
      for (k = 1; k <= 4; k++) if (trim(c[col[names[k]]]) == "") ok = 0
      if (ok) filled[st] = 1
      next
    }
    have && !/^\|/ { done = 1 }
    END {
      if (!have) { print "no table with columns Needs, Exit, Stop and Chat"; exit }
      split("GATE SETUP RED GREEN VERIFY SHIP REVIEW LOG NEXT", s, " ")
      for (k = 1; k <= 9; k++) if (!(s[k] in filled)) print "stage " s[k] " missing or has an empty cell"
    }
  ' "$SKILL_FILE"
}

stops_listed() {
  if ! grep -q '^## Hard stops' "$SKILL_FILE"; then
    echo 'no "## Hard stops" section'
    return
  fi
  local ids
  ids="$(section "## Hard stops" | grep -E '^[[:space:]]*[-*] ' | grep -oE '`stop:[a-z0-9-]+`' | sort -u)"
  [ -n "$ids" ] || { echo 'Hard stops lists no `stop:<id>` items'; return; }
  awk '
    /^## / { inside = (index($0, "## Hard stops") == 1) }
    !inside { print NR ": " $0 }
  ' "$SKILL_FILE" | grep -E '\*\*[Ss]top|stops the run' | while IFS= read -r line; do
    local hit=0 id
    for id in $ids; do
      case "$line" in *"$id"*) hit=1 ;; esac
    done
    [ "$hit" = 1 ] || echo "untagged stop at line $line"
  done
}

step_headings() {
  local nums n
  nums="$(section "## The cycle" | awk '/^```/ { f++; next } f == 1 && /^[0-9]+\. / { sub(/\..*/, ""); print }')"
  [ -n "$nums" ] || { echo "no numbered steps in the cycle block"; return; }
  for n in $nums; do
    grep -qE "^## Step $n( |$)" "$SKILL_FILE" || echo "step $n has no \"## Step $n\" heading"
  done
}

no_stop_example() {
  awk '
    tolower($0) ~ /no-stop example/ && !fence { armed = 1; next }
    armed && /^[[:space:]]*$/ && !fence { next }
    armed && /^```/ && !fence { fence = 1; count = 0; next }
    fence && /^```/ { found = 1; exit }
    fence { count++; next }
    { armed = 0 }
    END {
      if (!found) print "no fenced block after a \"no-stop example\" line"
      else if (count > 5) print "the no-stop example has " count " lines, over 5"
    }
  ' "$SKILL_FILE"
}

steps_links() {
  local dir links name
  dir="$(dirname "$SKILL_FILE")"
  links="$(grep -oE '\]\(steps/[^)#]+\.md' "$SKILL_FILE" | sed 's/^](//' | sort -u)"
  for name in parallel stack codex knot adr; do
    printf '%s\n' "$links" | grep -qx "steps/$name.md" || echo "steps/$name.md is not linked"
  done
  for name in $links; do
    [ -f "$dir/$name" ] || echo "link $name does not resolve"
  done
  local slugs anchor
  slugs="$(grep -E '^#+ ' "$SKILL_FILE" | sed -E 's/^#+ +//' | tr '[:upper:]' '[:lower:]' \
    | LC_ALL=C sed -E 's/[^a-z0-9 -]//g; s/ /-/g')"
  for anchor in $(grep -oE '\]\(#[^)]+\)' "$SKILL_FILE" | sed -E 's/^\]\(#//; s/\)$//' | sort -u); do
    printf '%s\n' "$slugs" | grep -qx -- "$anchor" || echo "anchor #$anchor does not resolve"
  done
}

no_rare_terms() {
  awk '
    /^## / { inside = (index($0, "## Routing") == 1) }
    !inside && /worktree|gt create|codex-rescue|adrDir|Parallel pull requests/ { print "line " NR ": " $0 }
  ' "$SKILL_FILE"
}

summary_first() {
  local body
  body="$(section "## Step 0")"
  printf '%s\n' "$body" | grep -q 'summary table' || echo 'no "summary table"'
  printf '%s\n' "$body" | grep '⚠️' | grep -q 'in full' || echo 'no line with both "⚠️" and "in full"'
  printf '%s\n' "$body" | grep 'changed test' | grep -qE 'in full|expanded' || echo 'no "changed test" line with "in full" or "expanded"'
  printf '%s\n' "$body" | grep -q '"ok"' || echo 'no "ok" reply'
  printf '%s\n' "$body" | grep 'name' | grep -q 'rows' || echo 'no line naming the rows to open'
}

# sub_step <prefix>: the lines from a "### <prefix>" heading in Step 9 to the next heading
sub_step() {
  section "## Step 9" | awk -v p="### $1" '
    /^#/ { inside = (index($0, p) == 1) }
    inside { print }
  '
}

step9_substeps() {
  local pair id word body
  for pair in 9a:review 9b:fix 9c:publish; do
    id="${pair%%:*}" word="${pair#*:}"
    body="$(sub_step "$id")"
    if [ -z "$body" ]; then
      echo "no \"### $id\" heading in Step 9"
    elif ! printf '%s\n' "$body" | grep -qi "$word"; then
      echo "### $id does not mention \"$word\""
    fi
  done
}

reviewer_output() {
  [ -f "$REVIEWER_FILE" ] || { echo "missing $REVIEWER_FILE"; return; }
  local label
  for label in "Criteria" "Blocking" "Top 3"; do
    grep -qE "^(#+ +)?$label\b" "$REVIEWER_FILE" || echo "pr-reviewer has no \"$label\" heading or label"
  done
  section "## Step 9" | grep -q 'reviews/PR-' || echo 'Step 9 does not mention "reviews/PR-"'
}

next_task_no_blanket_stop() {
  [ -f "$NEXT_TASK_FILE" ] || { echo "missing $NEXT_TASK_FILE"; return; }
  awk '
    /Stop after it|Do not begin/ && $0 !~ /\$1|explicit/ { print "line " NR ": " $0 }
  ' "$NEXT_TASK_FILE"
}

next_task_explicit_id_stops() {
  [ -f "$NEXT_TASK_FILE" ] || { echo "missing $NEXT_TASK_FILE"; return; }
  grep -E '\$1|explicit' "$NEXT_TASK_FILE" | grep -E 'only that|one task' | grep -qi 'stop' \
    || echo 'no line tying an explicit ID (`$1`) to running only that task and stopping'
}

grilling_exit_test() {
  [ -f "$GRILLING_FILE" ] || { echo "missing $GRILLING_FILE"; return; }
  grep -qE '^#.*Exit test' "$GRILLING_FILE" || echo 'grilling.md has no heading containing "Exit test"'
}

plan_start_handback_limit() {
  [ -f "$PLAN_START_FILE" ] || { echo "missing $PLAN_START_FILE"; return; }
  awk '/^## / { inside = (index($0, "## 11.") == 1); next } inside { print }' "$PLAN_START_FILE" \
    | grep -qiE '10 lines|ten lines' || echo 'step 11 does not mention "10 lines"'
}

[ -f "$SKILL_FILE" ] || { echo "FAIL missing $SKILL_FILE"; exit 1; }

check "stage table has all 9 stages with 4 filled columns" stage_table
check "every \"stop\" phrase in a step appears in Hard stops" stops_listed
check "every step in the cycle block has a ## Step N heading" step_headings
check "the no-stop chat example is 5 lines or fewer" no_stop_example
check "every steps/*.md link in SKILL.md resolves" steps_links
check "SKILL.md has no \"worktree\", \"gt create\", \"codex-rescue\" or \"adrDir\" outside the routing table" no_rare_terms
check "Step 0 specifies a summary table, expansion of ⚠️ and changed tests, and the \"ok\" reply" summary_first
check "Step 9 has 9a review, 9b fix, 9c publish" step9_substeps
check "pr-reviewer output names Criteria, Blocking, Top 3 and the report file" reviewer_output
check "next-task has no unconditional \"Stop after it\"" next_task_no_blanket_stop
check "next-task says an explicit ID runs one task" next_task_explicit_id_stops
check "grilling.md has an \"Exit test\" section" grilling_exit_test
check "plan-start step 11 states the 10-line limit" plan_start_handback_limit

[ "$failures" -eq 0 ] || { echo "$failures failed"; exit 1; }
echo "all passed"
