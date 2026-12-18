"""Print a small preview of each CSV without loading the full dataset."""
from pathlib import Path

import pandas as pd

from logging_config import get_logger

ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = ROOT / "data" / "raw"
log = get_logger("profiling")


def main() -> None:
    if not RAW_DIR.is_dir():
        raise FileNotFoundError(f"Raw data folder not found: {RAW_DIR}")

    files = sorted(RAW_DIR.glob("*.csv"))
    if not files:
        raise FileNotFoundError(f"No CSV files found in {RAW_DIR}")

    for path in files:
        try:
            sample = pd.read_csv(
                path,
                dtype=str,
                keep_default_na=False,
                encoding="utf-8-sig",
                nrows=2,
            )
            log.info(
                "CSV preview: %s | columns=%d | sample_rows=%d | headers=%s",
                path.name,
                len(sample.columns),
                len(sample),
                list(sample.columns),
            )
            print(f"\n{path.name} (first two rows)")
            print(sample.to_string(index=False))
        except Exception:
            log.exception("Could not inspect CSV %s", path.name)
            raise


if __name__ == "__main__":
    main()
