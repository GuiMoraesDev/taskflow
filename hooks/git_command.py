"""Match git commands, with or without -C and -c options, and find their folder."""

import os
import re
import shlex

VALUE = r"""(?:"(?:\\[\s\S]|[^"\\])*"|'[^']*'|\\.|[^\s"'\\])+"""
SEPARATOR = r"(?:\s|\\\n)+"
OPTION = rf"(?:-[Cc]{SEPARATOR}{VALUE}|(?!-[Cc](?:\s|\\))-{VALUE})"
WORD = r"""(?:"(?:\\[\s\S]|[^"\\])*"|'[^']*'|\\[\s\S]|[^\s"'\\;&|()<>])+"""
TOKEN = re.compile(rf"(?<![^\s;&|()<>])#[^\n]*|[;&|()\n]|{WORD}")
HEREDOC = re.compile(r"""(?m)(?<!<)(<<-?[ \t]*(['"]?)\\?([A-Za-z_][\w-]*)\2[^\n]*\n)([\s\S]*?)(?=^\t*\3$)""")
STARTERS = {";", "&", "|", "(", ")", "\n", "{", "then", "do", "else", "if", "elif", "while", "until", "!"}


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


def tokens_before(command, start):
    tokens = []
    for token in TOKEN.finditer(command.replace("\\\n", "  ")):
        if token.end() <= start:
            tokens.append(token[0])
        elif set("\"'#") & set(command[token.start() : start]):
            return None
        else:
            break
    return [token for token in tokens if not token.startswith("#")]


def folder_after_cds(tokens, cwd):
    folder, moves, groups, previous = cwd, 0, [], ";"
    for token, following in zip(tokens, tokens[1:] + [";"]):
        if token in ("(", "{"):
            groups.append(moves)
        elif token in (")", "}") and groups and groups.pop() < moves:
            folder = None
        elif token in ("cd", "pushd", "popd") and previous in STARTERS:
            path = literal_path(following) if token == "cd" else None
            folder = None if path is None else join(folder, path)
            moves += 1
        previous = token
    return folder


def target_folder(match, cwd):
    tokens = tokens_before(blank_heredocs(match.string), match.start())
    if tokens is None:
        return None
    return option_folder(match, folder_after_cds(tokens, cwd))


def option_folder(match, cwd):
    for flag, value in re.findall(rf"-([Cc]){SEPARATOR}({VALUE})", match["options"]):
        if flag != "C":
            continue
        try:
            path = shlex.split(value)[0]
        except ValueError:
            continue
        cwd = join(cwd, os.path.expanduser(os.path.expandvars(path)))
    return cwd
