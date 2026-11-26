import os
import psycopg2

conn = psycopg2.connect(
    dbname="postgres",
    user="postgres",
    password=os.environ["PGPASSWORD"],
    host="localhost",
)
conn.autocommit = True

with conn.cursor() as cur:
    cur.execute("SELECT 1 FROM pg_database WHERE datname = %s", ("blinkit_dw",))
    if not cur.fetchone():
        cur.execute("CREATE DATABASE blinkit_dw")
        print("Created database blinkit_dw!")
    else:
        print("Database blinkit_dw already exists!")

conn.close()