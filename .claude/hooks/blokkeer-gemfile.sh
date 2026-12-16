#!/usr/bin/env bash
# PreToolUse-hook (matcher Bash): blokkeert `git add`/`git commit` die een
# Gemfile of Gemfile.lock in een commit zetten. Zie "Gemfile: NOOIT committen"
# in CLAUDE.md. Hook-JSON op stdin (tool_input.command, cwd).
# Exit 2 = blokkeren; exit 0 = doorlaten (ook bij fouten in de invoer).
set -euo pipefail

invoer=$(cat)
project="${CLAUDE_PROJECT_DIR:-$(cd "$(dirname "$0")/../.." && pwd)}"

exec python3 - "$invoer" "$project" <<'PYEOF'
import os
import re
import shlex
import subprocess
import sys
import json

BEWAAKT = {"Gemfile", "Gemfile.lock"}
# Globale git-opties met een waarde (zoals in voor-push.sh)
GLOBAL_MET_WAARDE = {"-C", "-c", "--git-dir", "--work-tree", "--namespace",
                     "--exec-path", "--super-prefix", "--config-env"}
# commit-opties die een waarde krijgen (die waarde is geen pad)
COMMIT_MET_WAARDE = {"-m", "-F", "-C", "-c", "-t", "--message", "--file",
                     "--author", "--date", "--template", "--cleanup", "--fixup",
                     "--squash", "--trailer", "--reuse-message",
                     "--reedit-message", "--pathspec-from-file"}
# add-opties die interactief zijn: niet meegeven aan de dry-run (zou blokkeren)
ADD_INTERACTIEF = {"-p", "--patch", "-i", "--interactive", "-e", "--edit"}


def splits(cmd):
    """Splits op ; & | ( ) en nieuwe regel, buiten aanhalingstekens."""
    segs, cur, q, i = [], "", None, 0
    while i < len(cmd):
        c = cmd[i]
        if q:
            cur += c
            if c == "\\" and q == "\"" and i + 1 < len(cmd):
                i += 1
                cur += cmd[i]
            elif c == q:
                q = None
        elif c == "\\" and i + 1 < len(cmd):
            cur += c + cmd[i + 1]
            i += 1
        elif c in "\"'":
            q = c
            cur += c
        elif c in ";&|()\n":
            segs.append(cur)
            cur = ""
        else:
            cur += c
        i += 1
    segs.append(cur)
    return segs


def git_lijst(args, cwd):
    try:
        uit = subprocess.run(["git"] + args, cwd=cwd, capture_output=True,
                             text=True, timeout=20).stdout
    except Exception:
        return []
    return [r for r in uit.splitlines() if r.strip()]


def check_add(args, cwd):
    # Letterlijk pad met basename Gemfile(.lock), ook met -f of ./ of sub/
    for a in args:
        if not a.startswith("-") and os.path.basename(a) in BEWAAKT:
            return ["git add " + a]
    # Dry-run: vangt `git add -f .`, `git add -A` en dergelijke
    dr_args = [a for a in args if a not in ADD_INTERACTIEF]
    for regel in git_lijst(["add", "--dry-run"] + dr_args, cwd):
        if regel.startswith("add '") and regel.endswith("'"):
            naam = regel[len("add '"):-1]
            if os.path.basename(naam) in BEWAAKT:
                return ["git add (zou " + naam + " stagen)"]
    return []


def check_commit(args, cwd):
    gevonden = []
    for regel in git_lijst(["diff", "--cached", "--name-only"], cwd):
        if os.path.basename(regel) in BEWAAKT:
            gevonden.append("staged: " + regel)
    heeft_a = any(a in ("-a", "--all") or
                  (re.match(r"^-[A-Za-z]+$", a) and "a" in a[1:])
                  for a in args)
    if heeft_a:
        for regel in git_lijst(["diff", "--name-only", "HEAD"], cwd):
            if os.path.basename(regel) in BEWAAKT:
                gevonden.append("commit -a: " + regel)
    # Pad-argumenten: `git commit Gemfile`
    i = 0
    while i < len(args):
        a = args[i]
        if a in COMMIT_MET_WAARDE:
            i += 2
            continue
        if not a.startswith("-") and os.path.basename(a) in BEWAAKT:
            gevonden.append("pad: " + a)
        i += 1
    return gevonden


def analyseer(cmd, cwd, diepte=0):
    problemen = []
    if diepte > 3:
        return problemen
    for s in splits(cmd):
        try:
            t = shlex.split(s)
        except Exception:
            t = s.split()
        while t and "=" in t[0] and not t[0].startswith("-") \
                and t[0].split("=")[0].replace("_", "").isalnum():
            t = t[1:]
        if t and t[0] == "env":
            t = t[1:]
            while t and "=" in t[0] and not t[0].startswith("-"):
                t = t[1:]
        if not t:
            continue
        # bash -c '...' / sh -c '...' / eval '...': zelfde check op de inhoud
        if t[0] in ("bash", "sh", "zsh", "eval"):
            if t[0] == "eval":
                inhoud = " ".join(t[1:])
            elif "-c" in t and t.index("-c") + 1 < len(t):
                inhoud = t[t.index("-c") + 1]
            else:
                inhoud = ""
            if inhoud:
                problemen += analyseer(inhoud, cwd, diepte + 1)
            continue
        if t[0] != "git":
            continue
        t = t[1:]
        gcwd = cwd
        while t and t[0].startswith("-"):
            o = t[0]
            t = t[1:]
            if o == "-C" and t:
                gcwd = os.path.join(gcwd, t[0])
                t = t[1:]
            elif o in GLOBAL_MET_WAARDE and t:
                t = t[1:]
        if not t:
            continue
        sub, args = t[0], t[1:]
        if sub == "add":
            problemen += check_add(args, gcwd)
        elif sub == "commit":
            problemen += check_commit(args, gcwd)
    return problemen


try:
    invoer = json.loads(sys.argv[1])
    cmd = (invoer.get("tool_input") or {}).get("command") or ""
    cwd = invoer.get("cwd") or sys.argv[2]
except Exception:
    sys.exit(0)

if not cmd or "git" not in cmd:
    sys.exit(0)

problemen = analyseer(cmd, cwd)
if problemen:
    sys.stderr.write(
        "Geblokkeerd: Gemfile of Gemfile.lock mag nooit in een commit "
        "(zie 'Gemfile: NOOIT committen' in CLAUDE.md).\n"
        "Gevonden: " + "; ".join(problemen) + "\n")
    sys.exit(2)
sys.exit(0)
PYEOF
