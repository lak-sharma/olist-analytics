#Building Connect
from dotenv import load_dotenv
from sqlalchemy import create_engine, text
import os
load_dotenv()
db_url = os.getenv("DB_URL")

#Checking connection 
if not db_url:
  raise RuntimeError("DB_URL is missing the URL. Please check .env file in the project")

#Building the connection by using the create engine function in sqlalchemy
engine = create_engine(db_url,pool_pre_ping=True)

checks = {
   "DUblicate Order_ids": """ 
   SELECT COUNT(*) FROM(
   SELECT order_id FROM staging.orders
   GROUP BY order_id HAVING COUNT(*) > 1 
   ) 
   """,
   "Invalid Order_ids": """ 
   SELECT COUNT(*) FROM staging.order_reviews
   WHERE review_score IS NOT NULL AND review_score NOT BETWEEN 1 AND 5
    """
}

with engine.connect() as conn:
  for name, sql in checks.items():
    count = conn.execute(text(sql)).scalar_one()
    print(f"{name} :{count}")
    