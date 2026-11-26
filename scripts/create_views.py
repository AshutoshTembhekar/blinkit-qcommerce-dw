import os
from sqlalchemy import create_engine, text

DB_USER = os.getenv("PGUSER", "postgres")
DB_PASS = os.environ["PGPASSWORD"]
DB_HOST = os.getenv("PGHOST", "localhost")
DB_PORT = os.getenv("PGPORT", "5432")
DB_NAME = os.getenv("PGDATABASE", "blinkit_dw")

engine = create_engine(
    f"postgresql+psycopg2://{DB_USER}:{DB_PASS}@{DB_HOST}:{DB_PORT}/{DB_NAME}"
)

with open("sql/02_analytics_views.sql", "r", encoding="utf-8") as f:
    views_sql = f.read()

with engine.begin() as conn:
    conn.execute(text(views_sql))

print("Analytical views created successfully!")