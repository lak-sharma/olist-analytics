"""Profile all CSV files in data/raw using chunked reads.

Reports full-file row and empty-cell totals. Duplicate counts are explicitly
reported as duplicates found within each individual chunk; duplicates spanning
different chunks are not included in that metric.
"""
from pathlib import Path

import pandas as pd

from logging_config import get_logger

ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = ROOT / "data" / "raw"
CHUNKSIZE = 50_000
log = get_logger("profiling")


def profile_file(path: Path) -> None:
    total_rows = 0
    duplicate_rows_within_chunks = 0
    empty_counts = None
    columns = None

    log.info("Starting profile: %s", path.name)
    try:
        for chunk in pd.read_csv(
            path,
            dtype=str,
            keep_default_na=False,
            encoding="utf-8-sig",
            chunksize=CHUNKSIZE,
        ):
            if columns is None:
                columns = list(chunk.columns)
                empty_counts = pd.Series(0, index=columns, dtype="int64")

            total_rows += len(chunk)
            empty_counts = empty_counts.add((chunk == "").sum(), fill_value=0)
            duplicate_rows_within_chunks += int(chunk.duplicated().sum())

        if columns is None:
            # Empty CSV with headers: retrieve its schema without loading rows.
            empty_frame = pd.read_csv(
                path, dtype=str, keep_default_na=False,
                encoding="utf-8-sig", nrows=0
            )
            columns = list(empty_frame.columns)
            empty_counts = pd.Series(0, index=columns, dtype="int64")

        log.info("File=%s rows=%d columns=%d", path.name, total_rows, len(columns))
        log.info(
            "Empty cells by column for %s: %s",
            path.name,
            empty_counts.sort_values(ascending=False).head(20).to_dict(),
        )
        log.info(
            "Duplicate rows within individual chunks for %s: %d "
            "(cross-chunk duplicates are not counted)",
            path.name,
            duplicate_rows_within_chunks,
        )
    except Exception:
        log.exception("Profiling failed for %s", path.name)
        raise


def main() -> None:
    if not RAW_DIR.is_dir():
        raise FileNotFoundError(f"Raw data folder does not exist: {RAW_DIR}")
    files = sorted(RAW_DIR.glob("*.csv"))
    if not files:
        raise FileNotFoundError(f"No CSV files found in {RAW_DIR}")

    for path in files:
        profile_file(path)
    log.info("CSV profiling completed for %d files", len(files))


if __name__ == "__main__":
    main()
