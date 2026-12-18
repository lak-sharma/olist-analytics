"""Shared logging configuration for the Olist analytics project.

Exactly five named log files are permitted. Files are appended to (not rotated),
so repeated runs do not create additional backup log files.
"""
import logging
from pathlib import Path
    
ROOT = Path(__file__).resolve().parents[1]
LOG_DIR = ROOT / "logs"

LOG_FILES = {
    "raw_load": "raw_load.log",
    "profiling": "profiling.log",
    "quality": "quality_check.log",
    "database": "database.log",
    "security": "security_check.log",
}


def get_logger(name: str) -> logging.Logger:
    """Return a console + file logger using one of the five approved log files."""
    if name not in LOG_FILES:
        raise ValueError(
            f"Unknown logger {name!r}. Allowed loggers: {', '.join(LOG_FILES)}"
        )

    LOG_DIR.mkdir(parents=True, exist_ok=True)
    logger = logging.getLogger(f"olist.{name}")
    logger.setLevel(logging.INFO)
    logger.propagate = False

    # Prevent duplicate lines if a script requests the same logger more than once.
    if not logger.handlers:
        formatter = logging.Formatter(
            "%(asctime)s | %(levelname)s | %(message)s",
            datefmt="%Y-%m-%d %H:%M:%S",
        )
        file_handler = logging.FileHandler(
            LOG_DIR / LOG_FILES[name], mode="a", encoding="utf-8"
        )
        file_handler.setFormatter(formatter)

        console_handler = logging.StreamHandler()
        console_handler.setFormatter(formatter)

        logger.addHandler(file_handler)
        logger.addHandler(console_handler)

    return logger
