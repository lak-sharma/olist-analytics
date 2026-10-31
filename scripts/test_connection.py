from dotenv import load_dotenv
from sqlalchemy import create_engine,text
import os

load_dotenv()
db_url = os.getenv("DB_URL")
if not db_url:
  raise RuntimeError("DB_URL is missing.check that .env is in the project root.")
engine = create_engine(db_url,pool_pre_ping=True)
with engine.connect() as conn:
  print(conn.execute(text("select current_database() ")).scalar_one())
print("Connection test completed")