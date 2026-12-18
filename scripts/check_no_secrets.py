"""Scan text project files for possible hard-coded credentials.

The real .env is deliberately excluded. This script never prints matched values.
Run from the project root: python scripts/check_no_secrets.py
Exit status is 1 when possible credentials are found.
"""
import re
import sys
from pathlib import Path

from logging_config import get_logger

ROOT = Path(__file__).resolve().parents[1]
log = get_logger("security")
SKIP_DIRS = {
    "venv", ".venv", ".git", "__pycache__", ".ipynb_checkpoints",
    "raw", "processed",
}
SKIP_FILES = {".env"}
URL_WITH_PASSWORD = re.compile(
    r"[a-z][a-z0-9+.-]*://[^\s:/@'\"]+:([^\s@'\"]+)@", re.I
)
PLACEHOLDER = re.compile(
    r"^(<.*>|YOUR_?PASSWORD|\*+|PASSWORD|CHANGE_?ME|x+)$", re.I
)
PASSWORD_ASSIGN = re.compile(
    r"[\"']?(?:password|passwd|pwd)[\"']?\s*[:=]\s*[\"']([^\"']+)[\"']",
    re.I,
)


def main() -> None:
    problems = []
    for path in ROOT.rglob("*"):
        relative = path.relative_to(ROOT)
        if not path.is_file() or path.name in SKIP_FILES:
            continue
        if any(part in SKIP_DIRS for part in relative.parts):
            continue
        try:
            contents = path.read_text(encoding="utf-8")
        except (UnicodeDecodeError, OSError):
            continue

        for line_number, line in enumerate(contents.splitlines(), 1):
            for pattern in (URL_WITH_PASSWORD, PASSWORD_ASSIGN):
                for match in pattern.finditer(line):
                    if not PLACEHOLDER.match(match.group(1)):
                        problems.append(f"{relative}:{line_number}")

    if problems:
        unique_problems = sorted(set(problems))
        log.error(
            "Possible hard-coded credentials found in %d location(s); values hidden.",
            len(unique_problems),
        )
        for item in unique_problems:
            log.error("Review location: %s", item)
        sys.exit(1)

    log.info("No possible hard-coded credentials found; .env was excluded by design.")


if __name__ == "__main__":
    main()
