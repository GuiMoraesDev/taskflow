#!/usr/bin/env bash
# Feeds hooks/guard-signature.py PreToolUse payloads from a throwaway repo whose
# .claude/workflow.json sets aiSignature false, one case per acceptance criterion.

GUARD="$(cd "$(dirname "$0")" && pwd)/guard-signature.py"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

mkdir -p "$WORK/.claude" && cd "$WORK" || exit 1
echo '{"aiSignature":false}' > .claude/workflow.json
printf 'Short body.\n\nCo-Authored-By: Claude <noreply@anthropic.com>\n' > body.md

failures=0

# check <id> <deny|allow> <command> [session folder]: the guard denies by printing permissionDecision "deny"
check() {
  local id="$1" want="$2" command="$3" payload out got
  payload="$(python3 -c 'import json,sys; print(json.dumps({"tool_name":"Bash","tool_input":{"command":sys.argv[1]},"cwd":sys.argv[2]}))' "$command" "${4:-$WORK}")"
  out="$(printf '%s' "$payload" | python3 "$GUARD" 2>&1)"
  case "$out" in *'"permissionDecision": "deny"'*) got=deny ;; *) got=allow ;; esac
  if [ "$got" = "$want" ]; then
    echo "PASS $id"
  else
    echo "FAIL $id: wanted $want, got $got"
    failures=$((failures + 1))
  fi
}

check "AC-12 gh api comment with a Co-Authored-By trailer" deny \
  'gh api repos/o/r/pulls/1/comments -f body="Look here. Co-Authored-By: Claude <noreply@anthropic.com>"'
check "regression gh pr edit --body with a Generated line" deny \
  'gh pr edit 1 --body "Short body. 🤖 Generated with [Claude Code](https://claude.com/claude-code)"'
check "regression gh pr edit --body-file with a Co-Authored-By trailer" deny \
  'gh pr edit 1 --body-file body.md'
check "AC-12 gh api -F body=@file with a Co-Authored-By trailer" deny \
  'gh api repos/o/r/pulls/1/comments -F body=@body.md'
check "AC-12 gh api --input file with a Co-Authored-By trailer" deny \
  'gh api repos/o/r/pulls/1/comments --input body.md'
check "AC-12 clean gh api comment" allow \
  'gh api repos/o/r/pulls/1/comments -f body="Look here: the threshold is the business rule."'
check "regression gh pr create with a Generated line" deny \
  'gh pr create --title "feat: x" --body "Body. Generated with Claude Code"'
check "regression clean git commit" allow \
  'git commit -m "feat: x"'

mkdir -p strict open/.claude
echo '{"aiSignature":true}' > open/.claude/workflow.json
cp body.md strict/message.md
cp body.md open/message.md
SIGNED='-m "feat: x. Co-Authored-By: Claude <noreply@anthropic.com>"'

check "AC-2 -C commit -m signature in a strict repo" deny "git -C strict commit $SIGNED"
check "AC-2 -C commit -F signature in a strict repo" deny 'git -C strict commit -F message.md'
check "AC-2 -C commit -m signature in an opted-in repo" allow "git -C open commit $SIGNED"
check "AC-2 -C commit -F signature in an opted-in repo" allow 'git -C open commit -F message.md'
CHAIN='git -C open commit -m x &&'
check "chain with a strict -C commit" deny "$CHAIN git -C strict commit $SIGNED"
check "chain with a session commit" deny "$CHAIN git commit $SIGNED"
check "chain with gh pr create" deny "$CHAIN gh pr create --title x --body 'Generated with Claude Code'"
check "cd into a strict repo denies a signature" deny "cd ../strict && git commit $SIGNED" "$WORK/open"
check "an unclear cd keeps the session folder setting" allow "cd \"\$DIR\" && git commit $SIGNED" "$WORK/open"
mkdir -p open/sub
check "cd into a subfolder keeps the setting of its repo" allow "cd sub && git commit $SIGNED" "$WORK/open"
check "cd into a folder that does not exist yet keeps the session setting" allow "cd missing && git commit $SIGNED" "$WORK/open"
check "a quoted -C commit in a strict repo is denied" deny "bash -c \"git -C ../strict commit -m 'Generated with Claude Code'\"" "$WORK/open"
check "an unclear cd keeps a relative -C" deny "cd \"\$DIR\" && git -C ../strict commit $SIGNED" "$WORK/open"

[ "$failures" -eq 0 ] || { echo "$failures failed"; exit 1; }
