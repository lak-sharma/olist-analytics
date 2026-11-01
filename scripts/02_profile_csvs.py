from pathlib import Path
import pandas as pd

raw_dir = Path(__file__).resolve().parents[1]/ "data" / "raw"
for path in sorted(raw_dir.glob('*.csv')):
  print(f"\n=== {path.name} ===")
  df= pd.read_csv(path, dtype=str,keep_default_na=False, encoding="utf-8-sig")
  print("shape:", df.shape)
  print("Columns:", list(df.columns))
  print("Empty-string count:")
  print((df == "").sum().sort_values(ascending=False).head(20).to_string())
  print("Extra dublicate rows:", int(df.duplicated().sum()))
  for col in df.columns:
    if col.endswith("_id") or col in ("order_id", "seller_id","Customer_id"):
      print(f"{col}: distinct rows  = {df[col].nunique(dropna=False)}")