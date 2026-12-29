#!/usr/bin/env bash
# Feeds hooks/version-bump.py commit and push commands against throwaway plugin
# repos, each with a bare origin at version 1.0.0.

HOOK="$(cd "$(dirname "$0")" && pwd)/version-bump.py"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT
MANIFEST=.claude-plugin/plugin.json

failures=0

save() {
  echo "{\"version\":\"$2\"}" > "$1/$MANIFEST"
  git -C "$1" add -A
  git -C "$1" commit -q -m "$2"
}

make_repo() {
  local repo="$WORK/$1"
  git init -q --bare -b main "$repo.git"
  git init -q -b main "$repo"
  git -C "$repo" config user.name t
  git -C "$repo" config user.email t@t
  git -C "$repo" config core.hooksPath /dev/null
  git -C "$repo" config commit.gpgsign false
  git -C "$repo" remote add origin "$repo.git"
  mkdir "$repo/.claude-plugin"
  save "$repo" 1.0.0
  git -C "$repo" push -q origin main
}

run_hook() {
  python3 -c 'import json,sys; print(json.dumps({"tool_input":{"command":sys.argv[1]},"cwd":sys.argv[2]}))' "$2" "$WORK/$1" | python3 "$HOOK" 2>&1
}

state() {
  echo "$(cat "$WORK/$1/$MANIFEST") staged:$(git -C "$WORK/$1" diff --cached --name-only)"
}

decision() {
  case "$(run_hook "$@")" in *'"permissionDecision": "deny"'*) echo deny ;; *) echo allow ;; esac
}

check() {
  if [ "$3" = "$2" ]; then echo "PASS $1"; else echo "FAIL $1: wanted $2, got $3"; failures=$((failures + 1)); fi
}

BUMPED="{\"version\":\"1.0.1\"} staged:$MANIFEST"
UNTOUCHED='{"version":"1.0.0"} staged:'

make_repo session
make_repo target
make_repo ahead
save "$WORK/ahead" 1.0.1

run_hook session "git -C ../target commit -m x" > /dev/null
check "AC-3 -C commit bumps and stages at the target" "$BUMPED" "$(state target)"
check "AC-3 -C commit leaves the session repo alone" "$UNTOUCHED" "$(state session)"
check "AC-3 -C push with an old version is denied" deny "$(decision ahead "git -C ../target push")"

run_hook session "git commit -m x" > /dev/null
check "AC-5 commit bumps and stages at the session repo" "$BUMPED" "$(state session)"
check "AC-5 push with an old version is denied" deny "$(decision session "git push")"

for repo in first second third stale both; do make_repo "$repo"; done

run_hook session "git -C ../first commit -m x && git -C ../second commit -m x" > /dev/null
check "chain bumps the first target" "$BUMPED" "$(state first)"
check "chain bumps the second target" "$BUMPED" "$(state second)"
check "chain denies a push of an old target" deny "$(decision session "git -C ../third commit -m x && git -C ../stale push")"
check "commit and push of one repo are not denied" allow "$(decision both "git commit -m x && git push")"

make_repo untouched
make_repo unpushed
run_hook ahead "git -C ../untouched commit -m x && git -C ../unpushed push" > /dev/null
check "AC-3 a denied chain bumps nothing" "$UNTOUCHED" "$(state untouched)"

make_repo cdsession
make_repo cdtarget
run_hook cdsession "cd ../cdtarget && git commit -m x" > /dev/null
check "cd commit bumps the target and leaves the session repo alone" "$BUMPED / $UNTOUCHED" "$(state cdtarget) / $(state cdsession)"

unclear() {
  make_repo "$1"
  make_repo "$1-other"
  run_hook "$1" "$3" > /dev/null
  check "an unclear cd bumps nothing: $2" "$UNTOUCHED / $UNTOUCHED" "$(state "$1") / $(state "$1-other")"
}

unclear var variable "cd \"\$DIR\" && git commit -m x"
unclear sub 'command substitution' "cd \$(echo ../sub-other) && git commit -m x"
unclear closed 'closed subshell' "(cd ../closed-other && ls); git commit -m x"

make_repo heredoc
run_hook heredoc $'cat > notes.md <<\'EOF\'\ngit commit -m x\nEOF' > /dev/null
check "commit words in a heredoc bump nothing" "$UNTOUCHED" "$(state heredoc)"

make_repo after
run_hook after $'cat > notes.md <<\'EOF\'\ndon\'t\nEOF\ngit commit -m x' > /dev/null
check "a commit after a heredoc still bumps" "$BUMPED" "$(state after)"

pair() {
  make_repo "$1"
  make_repo "$1-b"
  run_hook "$1" "$2" > /dev/null
}

pair comment $'# Don\'t skip\ncd \'../comment-b\' && git commit -m x'
check "a comment with an apostrophe does not hide a cd" "$UNTOUCHED / $BUMPED" "$(state comment) / $(state comment-b)"
pair quoted 'git commit -m "fix: follow (cd ../quoted-b && git commit)"'
check "a cd in a quoted message does not count" "$BUMPED / $UNTOUCHED" "$(state quoted) / $(state quoted-b)"
pair echoed 'echo "run: x; cd ../echoed-b && git commit"'
check "a cd in echoed text does not count" "$UNTOUCHED" "$(state echoed-b)"

make_repo mark
check "an unclosed heredoc mark hides nothing" deny "$(decision mark $'grep -n \'<<EOF\' f\ngit push')"

pair condition 'if cd ../condition-b; then git commit -m x; fi'
check "a cd in a condition counts" "$UNTOUCHED / $BUMPED" "$(state condition) / $(state condition-b)"

unclear pushd pushd 'pushd ../pushd-other && git commit -m x'

make_repo dashed
run_hook dashed $'cat <<\'END-IT\'\ngit commit -m x\nEND-IT' > /dev/null
check "a heredoc with a quoted dashed mark bumps nothing" "$UNTOUCHED" "$(state dashed)"
make_repo escaped
run_hook escaped $'cat <<\\EOF\ngit commit -m x\nEOF' > /dev/null
check "a heredoc with an escaped mark bumps nothing" "$UNTOUCHED" "$(state escaped)"

[ "$failures" -eq 0 ]
