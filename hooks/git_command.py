"""Match git commands, with or without -C and -c options, and find their folder."""

import os
import re
import shlex

VALUE = r"""(?:"(?:\\[\s\S]|[^"\\])*"|'[^']*'|\\.|[^\s"'\\])+"""
SEPARATOR = r"(?:\s|\\\n)+"
OPTION = rf"(?:-[Cc]{SEPARATOR}{VALUE}|(?!-[Cc](?:\s|\\))-{VALUE})"
WORD = r"""(?:"(?:\\[\s\S]|[^"\\])*"|'[^']*'|\\[\s\S]|[^\s"'\\;&|()<>])+"""
TOKEN = re.compile(rf"\\\n|[;&|()\n]|{WORD}")
HEREDOC = re.compile(r"""(?m)(?<!<)(<<-?[ \t]*(['"]?)([A-Za-z_]\w*)\2[^\n]*\n)([\s\S]*?)(?=^\t*\3$|\Z)""")
STARTERS = {";", "&", "|", "(", ")", "\n", "{", "then", "do", "else"}


def git_pattern(subcommand):
    return rf"\bgit{SEPARATOR}(?P<options>(?:{OPTION}{SEPARATOR})*)(?:{subcommand})\b"


def blank_heredocs(command):
    return HEREDOC.sub(lambda m: m[1] + re.sub(r"[^\n]", " ", m[4]), command)


def join(folder, path):
    if folder is None and not os.path.isabs(path):
        return None
    return os.path.join(folder or "", path)


def literal_path(word):
    if word in STARTERS or word.startswith("-") or "$" in word or "`" in word:
        return None
    try:
        return os.path.expanduser(shlex.split(word)[0])
    except (ValueError, IndexError):
        return None


def folder_after_cds(command, cwd):
    tokens = [token for token in TOKEN.findall(command) if token != "\\\n"]
    folder, moves, groups, previous = cwd, 0, [], ";"
    for token, following in zip(tokens, tokens[1:] + [";"]):
        if token in ("(", "{"):
            groups.append(moves)
        elif token in (")", "}") and groups and groups.pop() < moves:
            folder = None
        elif token == "cd" and previous in STARTERS:
            path = literal_path(following)
            folder = None if path is None else join(folder, path)
            moves += 1
        previous = token
    return folder


def target_folder(match, cwd):
    cwd = folder_after_cds(blank_heredocs(match.string)[: match.start()], cwd)
    for flag, value in re.findall(rf"-([Cc]){SEPARATOR}({VALUE})", match["options"]):
        if flag != "C":
            continue
        try:
            path = shlex.split(value)[0]
        except ValueError:
            continue
        cwd = join(cwd, os.path.expanduser(os.path.expandvars(path)))
    return cwd
