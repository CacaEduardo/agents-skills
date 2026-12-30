#!/usr/bin/env python3
"""Bloqueia, nos agentes do orquestrador, comandos que saem do worktree ou gravam fora dele.

Regras do projeto ficam em .claude/guard.json (opcional):

  {
    "allow": ["db_client", "http_write"],
    "block": [
      {
        "commands": ["terraform"],         nomes ou expressões regulares
        "except": ["plan"],                primeiro argumento que continua liberado
        "only_in": ["infra"],              só bloqueia se o comando ou o diretório citar a pasta
        "allow_in": ["sandbox"],           não bloqueia se citar a pasta
        "reason": "o que fazer no lugar"
      }
    ]
  }

É uma trava contra engano, não um sandbox: o que um script faz por dentro não é visto.
"""
import json
import os
import re
import shlex
import sys

CONFIG = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "guard.json")
OPTIONAL = {"db_client", "http_write"}
RULE_KEYS = {"commands", "except", "only_in", "allow_in", "reason"}
WRAPPERS = {"env", "sudo", "time", "nohup", "command", "exec", "xargs", "timeout", "nice", "then", "do", "else", "if", "while", "until", "!", "{"}
SHELLS = {"bash", "sh", "zsh", "eval"}
DB_CLIENTS = {
    "mysql", "mysqldump", "mysqladmin", "mysqlimport", "mariadb", "mycli",
    "psql", "pg_dump", "pg_restore", "pgcli", "createdb", "dropdb",
    "mongosh", "mongo", "mongodump", "mongorestore", "redis-cli", "sqlcmd", "sqlplus",
}
GIT_VALUE_OPTIONS = {"-C", "-c", "--git-dir", "--work-tree", "--namespace"}
CURL_WRITE = re.compile(r"^(-d.*|--data.*|--json.*|-F.*|--form.*|-T.*|--upload-file.*)$")
WRITE_METHODS = {"POST", "PUT", "PATCH", "DELETE"}
SEPARATORS = set(";&|()\n")


def segments(command):
    lexer = shlex.shlex(command, posix=True, punctuation_chars=";&|()\n")
    lexer.whitespace = " \t\r"
    lexer.whitespace_split = True
    lexer.commenters = ""
    current = []
    for token in lexer:
        if token and set(token) <= SEPARATORS:
            yield current
            current = []
        else:
            current.append(token)
    yield current


def strip_wrappers(tokens):
    wrapped = False
    while tokens:
        head = tokens[0]
        if re.match(r"^[A-Za-z_]\w*=", head):
            tokens = tokens[1:]
        elif os.path.basename(head) in WRAPPERS:
            wrapped, tokens = True, tokens[1:]
        elif wrapped and re.match(r"^(-.*|\d+[smh]?)$", head):
            tokens = tokens[1:]
        else:
            break
    return tokens


def git_subcommand(args):
    i = 0
    while i < len(args):
        if args[i] in GIT_VALUE_OPTIONS:
            i += 2
        elif args[i].startswith("-"):
            i += 1
        else:
            return args[i]
    return ""


def curl_writes(args):
    for i, arg in enumerate(args):
        if CURL_WRITE.match(arg) and "-G" not in args and "--get" not in args:
            return True
        method = ""
        if arg in ("-X", "--request") and i + 1 < len(args):
            method = args[i + 1]
        elif arg.startswith("-X"):
            method = arg[2:]
        elif arg.startswith("--request="):
            method = arg.split("=", 1)[1]
        if method.upper() in WRITE_METHODS:
            return True
    return False


def string_list(value):
    return isinstance(value, list) and all(isinstance(item, str) and item for item in value)


def load_config():
    if not os.path.exists(CONFIG):
        return {"allow": [], "block": []}
    with open(CONFIG, encoding="utf-8") as file:
        config = json.load(file)
    if not isinstance(config, dict) or set(config) - {"allow", "block"}:
        raise ValueError("use só as chaves allow e block")
    allow, block = config.get("allow", []), config.get("block", [])
    if not string_list(allow) or set(allow) - OPTIONAL:
        raise ValueError("allow aceita só: " + ", ".join(sorted(OPTIONAL)))
    if not isinstance(block, list):
        raise ValueError("block deve ser uma lista")
    for rule in block:
        if not isinstance(rule, dict) or set(rule) - RULE_KEYS or not rule.get("commands"):
            raise ValueError("regra de block inválida: %s" % rule)
        if not all(string_list(rule.get(key, [])) for key in RULE_KEYS - {"reason"}):
            raise ValueError("commands, except, only_in e allow_in devem ser listas de texto")
        for pattern in rule["commands"]:
            re.compile(pattern)
    return {"allow": allow, "block": block}


def mentions(folders, context):
    return any(re.search(r"(^|[/\s'\"=])%s([/\s'\";]|$)" % re.escape(f), context) for f in folders)


def project_block(name, args, context, rules):
    for rule in rules:
        if not any(re.fullmatch(pattern, name) for pattern in rule["commands"]):
            continue
        if args and args[0] in rule.get("except", []):
            continue
        if rule.get("only_in") and not mentions(rule["only_in"], context):
            continue
        if mentions(rule.get("allow_in", []), context):
            continue
        return rule.get("reason") or "%s é proibido neste projeto (.claude/guard.json)." % name
    return ""


def check(command, context, config):
    for inner in re.findall(r"\$\(([^()]*)\)", command) + re.findall(r"`([^`]*)`", command):
        reason = check(inner, context, config)
        if reason:
            return reason
    try:
        parts = list(segments(command))
    except ValueError:
        parts = [line.split() for line in re.split(r"[;&|\n]+", command)]
    for tokens in parts:
        tokens = strip_wrappers(tokens)
        if not tokens:
            continue
        name, args = os.path.basename(tokens[0]), tokens[1:]
        for flag in ("-exec", "-execdir"):
            if name == "find" and flag in args:
                reason = check(shlex.join(args[args.index(flag) + 1:]), context, config)
                if reason:
                    return reason
        if name in SHELLS:
            for arg in args:
                if " " in arg:
                    reason = check(arg, context, config)
                    if reason:
                        return reason
        if name == "git" and git_subcommand(args) == "push":
            return "git push é proibido: a entrega é a branch local, e quem publica é o dev."
        if name == "gh" and not (len(args) > 1 and args[1] in {"view", "list", "diff", "checks", "status"}):
            return "gh só pode ser usado para leitura."
        if name in DB_CLIENTS and "db_client" not in config["allow"]:
            return "acesso direto ao banco é proibido. Entregue o SQL ao dev."
        if name == "curl" and "http_write" not in config["allow"] and curl_writes(args):
            return "chamada HTTP que pode gravar é proibida. Registre como validação manual do dev."
        reason = project_block(name, args, context, config["block"])
        if reason:
            return reason
    return ""


def main():
    data = json.load(sys.stdin)
    command = data.get("tool_input", {}).get("command", "")
    try:
        config = load_config()
    except (ValueError, OSError, re.error) as error:
        print("Bloqueado: .claude/guard.json inválido (%s). O dev precisa corrigir." % error, file=sys.stderr)
        sys.exit(2)
    reason = check(command, "%s\n%s" % (data.get("cwd", ""), command), config)
    if reason:
        print("Bloqueado: " + reason, file=sys.stderr)
        sys.exit(2)


if __name__ == "__main__":
    main()
