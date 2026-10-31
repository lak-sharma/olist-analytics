from pathlib import Path 
import pandas as pd 

RAW_DIR = Path(r"C:\Users\dell\OneDrive\Desktop\Data Analyst Project\Project\olist-analytics\data\raw")
if not RAW_DIR.is_dir():
  raise FileNotFoundError(f"Raw: Data Folder not found: {RAW_DIR.resolve()}")
files = sorted(RAW_DIR.glob('*.csv'))
if not files:
  raise FileNotFoundError(f"No CSV file found:{RAW_DIR.resolve()}")
for path in files:
  sample = pd.read_csv(path, dtype= str, keep_default_na = False, encoding="utf-8-sig")
  print(f"\n{path.name}: rows {len(sample)}, columns {len(sample.columns)}")
  print("columns: ",list(sample.columns))
  print(sample.head(2).to_string(index=False))