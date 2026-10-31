from pathlib import Path 
import logging
import os 
import sys 
import pandas as pd 
from dotenv import load_dotenv
from sqlalchemy import create_engine,text

ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = ROOT / "data" / "raw"
LOG_DIR = ROOT / "LOGS"
LOG_DIR.mkdir(parents=True, exist_ok=True)
logging.basicConfig(
  level= logging.INFO,
  format = "%(asctime)s %(levelname)s %(message)s",
  handlers=[
    logging.FileHandler(LOG_DIR/ "raw_load.log", encoding ="utf-8"),
    logging.StreamHandler(sys.stdout),
  ],
)
log = logging.getLogger(__name__)

#Explicit mapping: only these expected files are loaded.abs
File_To_Table = {
    "olist_orders_dataset.csv": "orders",
    "olist_order_items_dataset.csv": "order_items",
    "olist_order_payments_dataset.csv": "order_payments",
    "olist_order_reviews_dataset.csv": "order_reviews",
    "olist_customers_dataset.csv": "customers",
    "olist_sellers_dataset.csv": "sellers",
    "olist_products_dataset.csv": "products",
    "olist_geolocation_dataset.csv": "geolocation",
    "product_category_name_translation.csv": "category_translation",
}
CHUNKSIZE = 50_000

def main():
  load_dotenv(ROOT / ".env")
  db_url = os.getenv("DB_URL")
  if not db_url:
    raise RuntimeError("DB_URL missing: create .env in the project root.")
  if not RAW_DIR.is_dir():
    raise FileNotFoundError(f"Raw Folder does not exist:{RAW_DIR}")
  
  found = {p.name for p in RAW_DIR.glob("*.csv")}
  expected = set(File_To_Table)
  missing = sorted(expected - found)
  unexpected = sorted(found - expected)
  if missing:
    raise FileNotFoundError("Missing expected csv files:" + ",".join(missing))
  if unexpected:
    log.warning("Unexpected CSV file (not loaded): %s",", ".join(unexpected))
  
  engine = create_engine(db_url,pool_pre_ping=True)
  summary = []
  with engine.begin() as conn:
    conn.execute(text("CREATE SCHEMA IF NOT EXISTS raw"))

  try:
    for filename,table_name in File_To_Table.items():
      path = RAW_DIR / filename
      log.info("loading %s -> raw.%s", filename, table_name)
      #count souce data rows using pandas chunks; all columns start as strings.
      source_rows = 0 
      first_chunk = True
      temp_table = f"load[table_name]_temp"
      #clean up only this loader's temporary table,never arbitary tables.
      with engine.begin() as conn:
        conn.execute(text(f'DROP TABLE IF EXISTS raw."{temp_table}"'))
      
      for chunk in pd.read_csv(
        path,dtype =str, keep_default_na = False,
        encoding ="utf -8-sig",chunksize=CHUNKSIZE
      ):
        # Blank CSV fields remain empty sting in raw storage 
        #SQLALCHEMY handles tables/columns creation; source headers are reained.
        chunk.to_sql(
          temp_table,engine,schema ="raw", if_exists ="append",
          index = False,chunksize = 5_000, method = 'multi'
        )
        source_rows += len(chunk)
        first_chunk = False
      if source_rows == 0:
        #empty file: create a table with its headers so the issue is visible.
        empty = pd.read_csv(path,dtype=str, keep_default_na =False,
                            encoding ="utf -8-sig", nrows=0)
        empty.to_sql(temp_table,engine,schema="raw",
                      if_exists ="replace",index =False)
      with engine.connect() as conn:
        db_rows = conn.execute(
          text(f'SELECT COUNT(*) FROM raw."{temp_table}"')
        ).scalar_one()
      if source_rows != db_rows:
        raise RuntimeError(
          f"Row mismatch for {filename}: CSV ={source_rows},DB={db_rows}."
          "Old target table has not been replaced.")
      #replace target only after the temporary table has loaded and validated.
      with engine.begin() as conn:
        conn.execute(text(f'DROP TABLE IF EXISTS raw."{table_name}"'))
        conn.execute(text(
            f'ALTER TABLE raw."{temp_table}" RENAME TO "{table_name}"'
        ))
      
      summary.append((filename,table_name,source_rows,db_rows))
      log.info("validated %s: CSV =%d DB =%d",table_name,source_rows,db_rows)
    report = ROOT / "docs" / "raw_load_validation.csv"
    report.parent.mkdir(parents=True,exist_ok=True)
    pd.DataFrame(summary,columns=[
       "source_file", "raw_table", "CSV_rows", "database_rows"
    ]).to_csv(report,index=False)
    log.info("Load finished. Validation report: %s",report)
  finally :
    engine.dispose()
if __name__ =="__main__":
  main()