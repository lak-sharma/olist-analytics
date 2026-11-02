"""Look for connection strings that contain a password in project files (never prints the password).

Run from anywhere:   python scripts/check_no_secrets.py
Skips: .env (where the secret belongs), venv folders, .git, data/raw, binary files.
Placeholders such as YOUR_PASSWORD or <PASSWORD> are allowed.
Exit code 1 if anything suspicious is found.
"""
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
SKIP_DIRS = {"venv", ".venv", ".git", "__pycache__", ".ipynb_checkpoints", "raw"}
SKIP_FILES = {".env"}
URL_WITH_PASSWORD = re.compile(r"[a-z][a-z0-9+.-]*://[^\s:/@'\"]+:([^\s@'\"]+)@", re.I)
PLACEHOLDER = re.compile(r"^(<.*>|YOUR_?PASSWORD|\*+|PASSWORD|CHANGE_?ME|x+)$", re.I)
PASSWORD_ASSIGN = re.compile(r"""["']?(?:password|passwd|pwd)["']?\s*[:=]\s*["']([^"']+)["']""", re.I)

problems = []
for path in ROOT.rglob("*"):
    if not path.is_file() or path.name in SKIP_FILES:
        continue
    if any(part in SKIP_DIRS for part in path.relative_to(ROOT).parts):
        continue
    try:
        text = path.read_text(encoding="utf-8")
    except (UnicodeDecodeError, OSError):
        continue
    for number, line in enumerate(text.splitlines(), 1):
        for regex in (URL_WITH_PASSWORD, PASSWORD_ASSIGN):
            for match in regex.finditer(line):
                if not PLACEHOLDER.match(match.group(1)):
                    problems.append(f"{path.relative_to(ROOT)}:{number}")

if problems:
    print("Possible credentials found (values not shown):")
    for item in sorted(set(problems)):
        print("  ", item)
    sys.exit(1)
print("No credentials found in project files (.env and venv are excluded by design).")
