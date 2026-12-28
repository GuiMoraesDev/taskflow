"""Match git commands, with or without -C and -c options, and find their folder."""

import os
import re
import shlex

VALUE = r"""(?:"[^"]*"|'[^']*'|\\.|[^\s"'\\])+"""


def pattern(subcommand):
    return rf"\bgit\s+(?P<options>(?:-[Cc]\s+{VALUE}\s+)*)(?:{subcommand})\b"


def target_folder(match, cwd):
    options = (match and match.groupdict().get("options")) or ""
    for flag, value in re.findall(rf"-([Cc])\s+({VALUE})", options):
        if flag == "C":
            cwd = os.path.join(cwd, os.path.expanduser(shlex.split(value)[0]))
    return cwd
