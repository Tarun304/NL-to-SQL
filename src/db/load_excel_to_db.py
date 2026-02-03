import os

import pandas as pd
import psycopg2
from dotenv import load_dotenv

load_dotenv()

conn = psycopg2.connect(
    host="localhost",
    dbname="clearquote_db",
    user="postgres",
    password=os.getenv("DB_PASSWORD"),
    port=5432,
)

cur = conn.cursor()

# CREATE TABLES

cur.execute(
    """
CREATE TABLE IF NOT EXISTS vehicle_cards (
card_id INT PRIMARY KEY,
vehicle_type TEXT,
manufacturer TEXT,
model TEXT,
manufacture_year INT,
created_at DATE
);
"""
)

cur.execute(
    """
CREATE TABLE IF NOT EXISTS damage_detections (
damage_id INT PRIMARY KEY,
card_id INT,
panel_name TEXT,
damage_type TEXT,
severity TEXT,
confidence FLOAT,
detected_at DATE
);
"""
)

cur.execute(
    """
CREATE TABLE IF NOT EXISTS repairs (
repair_id INT PRIMARY KEY,
card_id INT,
panel_name TEXT,
repair_action TEXT,
repair_cost FLOAT,
approved BOOLEAN,
created_at DATE
);
"""
)

cur.execute(
    """
CREATE TABLE IF NOT EXISTS quotes (
quote_id INT PRIMARY KEY,
card_id INT,
total_estimated_cost FLOAT,
currency TEXT,
generated_at DATE
);
"""
)

conn.commit()

# LOAD EXCEL

xls = pd.ExcelFile("data/ClearQuote Sample Dataset.xlsx")

for table in xls.sheet_names:
    df = xls.parse(table)

    cols = ",".join(df.columns)
    placeholders = ",".join(["%s"] * len(df.columns))

    for row in df.itertuples(index=False):
        cur.execute(f"INSERT INTO {table} ({cols}) VALUES ({placeholders})", tuple(row))

conn.commit()
cur.close()
conn.close()

print("Data loaded successfully")
