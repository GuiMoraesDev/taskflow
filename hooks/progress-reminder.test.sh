#!/usr/bin/env bash
HOOK="$(cd "$(dirname "$0")" && pwd)/progress-reminder.py"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

PLAN="$WORK/docs/projects/login"
mkdir -p "$PLAN"
LEGEND='Status: ⬜ pending · 🔄 in progress · ✅ done'

failures=0

check() {
  local id="$1" want="$2" command="$3" payload out ok=1
  payload="$(python3 -c 'import json,sys; print(json.dumps({"tool_input":{"command":sys.argv[1]},"cwd":sys.argv[2]}))' "$command" "$WORK")"
  out="$(printf '%s' "$payload" | python3 "$HOOK" 2>&1)" || ok=0
  if [ -z "$want" ]; then
    [ -z "$out" ] || ok=0
  else
    case "$out" in *"$want"*) ;; *) ok=0 ;; esac
  fi
  if [ "$ok" = 1 ]; then echo "PASS $id"; else echo "FAIL $id: got ${out:-no output}"; failures=$((failures + 1)); fi
}

printf '%s\n\n| ✅ done | TASK-1 |\n| ⬜ pending | TASK-2 |\n' "$LEGEND" > "$PLAN/PR-1.md"
check "silent when only the legend has the marker" "" "git commit -m x"

printf '%s\n\n| 🔄 in progress | TASK-3 |\n' "$LEGEND" > "$PLAN/PR-2.md"
check "names the pull request file with a row in progress" "docs/projects/login/PR-2.md still has" "git commit -m x"
check "silent for a command that is not a commit" "" "git status"

for n in two:2 three:3; do
  printf '**Branch:** `fix/%s` → `main`\n\n| 🔄 in progress | TASK-1 |\n' "${n%:*}" > "$PLAN/PR-${n#*:}.md"
done
git init -q -b fix/three "$WORK/wt"
git -C "$WORK/wt" -c user.name=t -c user.email=t@t -c core.hooksPath=/dev/null -c commit.gpgsign=false commit -q --allow-empty -m x
check "names only the file of the commit branch" "and docs/projects/login/PR-3.md still has" "git -C $WORK/wt commit -m x"
git -C "$WORK/wt" checkout -q -b fix/none
check "names each file when none names the branch" "docs/projects/login/PR-2.md, docs/projects/login/PR-3.md still has" "git -C $WORK/wt commit -m x"

[ "$failures" -eq 0 ]
