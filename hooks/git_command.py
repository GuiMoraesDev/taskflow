"""Match git commands, with or without -C and -c options, and find their folder."""

import os
import re
import shlex

VALUE = r"""(?:"(?:\\[\s\S]|[^"\\])*"|'[^']*'|\\.|[^\s"'\\])+"""
SEPARATOR = r"(?:\s|\\\n)+"
OPTION = rf"(?:-[Cc]{SEPARATOR}{VALUE}|(?!-[Cc](?:\s|\\))-{VALUE})"


def git_pattern(subcommand):
    return rf"\bgit{SEPARATOR}(?P<options>(?:{OPTION}{SEPARATOR})*)(?:{subcommand})\b"


def target_folder(match, cwd):
    options = (match and match.groupdict().get("options")) or ""
    for flag, value in re.findall(rf"-([Cc]){SEPARATOR}({VALUE})", options):
        if flag != "C":
            continue
        try:
            path = shlex.split(value)[0]
        except ValueError:
            continue
        cwd = os.path.join(cwd, os.path.expanduser(os.path.expandvars(path)))
    return cwd
