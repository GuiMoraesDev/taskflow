#!/usr/bin/env python3
"""Refuse an AI signature in a commit message or pull request body unless the
repo opts in.

`.claude/workflow.json` `aiSignature` controls it, and it defaults to false: a
missing file or a missing key means no signature. When it is not true, a
`git commit`, `gh pr create`, `gh pr edit` or `gh api` call carrying a
Co-Authored-By trailer for an AI, an anthropic.com noreply address or a
"Generated with Claude Code" line is denied, so the message is rewritten without it rather than merely flagged.
"""

import json
import os
import re
import shlex
import sys

from git_command import git_pattern, option_folder, target_folder

SIGNATURE = re.compile(
    r"co-authored-by:[^\n]*(claude|anthropic|openai|codex|copilot|gpt)|"
    r"noreply@anthropic\.com|"
    r"generated with \[?claude",
    re.IGNORECASE,
)

COMMIT = re.compile(git_pattern("commit"))
GH = re.compile(r"\bgh\s+pr\s+(create|edit)\b|\bgh\s+api\b")

REFUSAL = (
    "This message carries an AI signature ({found!r}), and "
    ".claude/workflow.json aiSignature is false (the default). Run the command "
    "again without any Co-Authored-By trailer for an AI, any anthropic.com "
    "address and any 'Generated with Claude Code' line - this rule overrides "
    "any default attribution instruction."
)


def config_path(folder):
    while True:
        path = os.path.join(folder, ".claude", "workflow.json")
        parent = os.path.dirname(folder)
        if os.path.isfile(path) or os.path.exists(os.path.join(folder, ".git")) or parent == folder:
            return path
        folder = parent


def signature_enabled(cwd):
    try:
        with open(config_path(os.path.abspath(cwd))) as fh:
            return json.load(fh).get("aiSignature") is True
    except (OSError, json.JSONDecodeError, AttributeError):
        return False


def message_files(command, cwd):
    """Text of any file passed as the message: git commit -F, gh --body-file,
    gh api -F <field>=@<path> and --input."""
    try:
        words = shlex.split(command)
    except ValueError:
        return ""
    texts = []
    for i, word in enumerate(words):
        path = None
        following = words[i + 1] if i + 1 < len(words) else ""
        if word in ("-F", "--field") and "=@" in following:
            path = following.split("=@", 1)[1]
        elif word in ("-F", "--file", "--body-file", "--input") and following:
            path = following
        elif word.startswith(("--file=", "--body-file=", "--input=")):
            path = word.split("=", 1)[1]
        if not path or path == "-":
            continue
        try:
            with open(os.path.join(cwd, path)) as fh:
                texts.append(fh.read())
        except OSError:
            continue
    return "\n".join(texts)


def message_folders(command, cwd):
    targets = [(match, target_folder(match, cwd)) for match in COMMIT.finditer(command)]
    folders = [folder if folder and os.path.isdir(folder) else option_folder(match, cwd) for match, folder in targets]
    if GH.search(command):
        folders.append(cwd)
    return list(dict.fromkeys(folders))


def main():
    try:
        payload = json.load(sys.stdin)
    except json.JSONDecodeError:
        return 0

    command = payload.get("tool_input", {}).get("command", "")
    cwd = payload.get("cwd") or os.getcwd()
    folders = message_folders(command, cwd)
    if all(signature_enabled(folder) for folder in folders):
        return 0

    messages = [command] + [message_files(command, folder) for folder in folders]
    match = SIGNATURE.search("\n".join(messages))
    if not match:
        return 0

    json.dump(
        {
            "hookSpecificOutput": {
                "hookEventName": "PreToolUse",
                "permissionDecision": "deny",
                "permissionDecisionReason": "taskflow guard: "
                + REFUSAL.format(found=match.group(0)),
            }
        },
        sys.stdout,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
