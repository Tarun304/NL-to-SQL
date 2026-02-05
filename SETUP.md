# SETUP.md — NL to SQL Vehicle Inspection Analytics

This guide explains how to set up and run the NL-to-SQL Vehicle Inspection Analytics project on a fresh machine.

The system converts natural language questions into SQL, runs them on a PostgreSQL database, and returns structured answers via CLI or API.

---

## ✅ Prerequisites

Please install the following first:

* **Python 3.10 or higher**
* **PostgreSQL 14+**
* **Git** (optional, if cloning instead of using ZIP)

Verify installs:

```bash
python --version
psql --version
```

---

## ✅ Step 1 — Unzip the Project

Unzip the submitted project folder:

```
NL-to-SQL/
```

Open a terminal inside this folder. 
All commands below should be run from the project root directory.

---

## ✅ Step 2 — Create Virtual Environment

**Windows**

```bash
python -m venv venv
venv\Scripts\activate
```

**Mac / Linux**

```bash
python -m venv venv
source venv/bin/activate
```

---

## ✅ Step 3 — Install Dependencies

```bash
pip install -r requirements.txt
```

---

## ✅ Step 4 — Setup PostgreSQL Database

Start PostgreSQL service.

Create a new database:

```bash
createdb clearquote_db
```

OR using psql:

```sql
CREATE DATABASE clearquote_db;
```
If `createdb` is not available, open psql and run: CREATE DATABASE clearquote_db;

No tables are required yet — they will be created automatically by the loader script.

---

## ✅ Step 5 — Create Environment Configuration

Copy `.env.example` to `.env` and edit it.


```bash
# Database Configuration
DB_HOST=localhost
DB_PORT=5432
DB_NAME=clearquote_db
DB_USER=postgres
DB_PASSWORD=your_postgres_password

# LLM Configuration
LLM_MODEL=your-model-name
LLM_PROVIDER=openai|google_genai|anthropic
```

**Important Notes:**
- The system uses LangChain's `init_chat_model` which supports multiple providers (OpenAI, Anthropic, Google, etc.)
- You must set the appropriate API key environment variable for your chosen provider:
  - For OpenAI: Set `OPENAI_API_KEY=sk-...`
  - For Google: Set `GOOGLE_API_KEY=...`
  - For Anthropic: Set `ANTHROPIC_API_KEY=...`
- Example for Google:
  ```bash
  LLM_PROVIDER=google_genai
  LLM_MODEL=gemini-2.5-flash
  GOOGLE_API_KEY=your_api_key
  ```

---

## ✅ Step 6 — Load Database Tables + Data

**Option 1: Using the Excel Loader (Recommended)**

Run the database loader:

```bash
python -m src.db.load_excel_to_db
```

This will:
* Create required tables (`vehicle_cards`, `damage_detections`, `repairs`, `quotes`)
* Read the Excel dataset from `data/ClearQuote Sample Dataset.xlsx`
* Insert all rows into PostgreSQL

You should see: `Data loaded successfully`

**Option 2: Using SQL Schema File (Alternative)**

If a `clearquote_db.sql` file is provided, you can load it directly:

```bash
psql -d clearquote_db -f clearquote_db.sql
```

This creates the tables and may include sample data depending on the SQL file contents.

---

## ✅ Step 7 — Generate Schema Descriptions

Run:

```bash
python -m src.schema.schema_describer
```

This creates:

```
schema_descriptions.txt
```

This file is used by the NL-to-SQL generator for schema-aware SQL generation. It contains table purposes, columns, and join relationships.

**Note:** This file significantly improves SQL generation accuracy. This step is strongly recommended and expected for correct SQL generation.


---

## ✅ Step 8 — Test Full NL→SQL Pipeline (CLI)

Run:

```bash
python -m src.nl2sql.pipeline
```

Try sample questions like:

```
How many vehicles had severe front panel damages?
What is the average repair cost for rear bumper damages in last 30 days?
Which car models have the highest repair cost variance?
```

You should see:
* **Generated SQL**
* **Answer** (human-readable)
* **Tables Used**
* **Joins Used**
* **Assumptions**
* **Retries** (only if > 0)

---

## ✅ Step 9 — Run API Server

Start FastAPI server:

```bash
uvicorn src.api.main:app --reload
```

Or alternatively:

```bash
python -m src.api.main
```

Server will run at:

```
http://localhost:8000
```

---

## ✅ Step 10 — Test API Endpoint

**Health Check**

```bash
curl http://localhost:8000/health
```

Expected response:
```json
{"status": "ok"}
```

**Query Endpoint**

```bash
curl -X POST http://localhost:8000/query \
  -H "Content-Type: application/json" \
  -d '{"question": "What is the average repair cost for severe damage?"}'
```

Response includes:
* `success` (boolean)
* `question` (original question)
* `sql` (generated SQL query)
* `answer` (human-readable response)
* `raw_result` (database rows)
* `tables_used` (list)
* `joins_used` (list)
* `assumptions` (list)

---

## ✅ Common Issues & Fixes

### Database connection error

Check:
* `.env` credentials are correct
* PostgreSQL service is running
* Database `clearquote_db` exists

### Tables not found error

You likely skipped:

```bash
python -m src.db.load_excel_to_db
```

Run it again.

### `schema_descriptions.txt` missing

Run:

```bash
python -m src.schema.schema_describer
```

### LLM errors

Verify:
* API key is set correctly in `.env`
* Correct `LLM_PROVIDER` value
* Correct model name (e.g., `gpt-4o`, not `gpt-4o-preview`)
* You have API credits/quota available

### Import errors

Make sure you're in the project root directory and the virtual environment is activated.

---

## 📋 Notes for Reviewers

* Database is recreated locally using the included loader script — no external DB dump required.
* System uses schema-guided NL→SQL generation with retry logic for self-correction.
* **Only SELECT queries are allowed** — validated before execution to prevent data modification.
* SQL validation includes:
  - SELECT-only enforcement
  - Dangerous keyword blocking (DROP, DELETE, etc.)
  - Table and column name validation against actual schema
  - Alias resolution support
* Retry mechanism: Up to 3 attempts (initial + 2 retries) with error feedback to the LLM.

---

## 🎯 Quick Test Commands Summary

```bash
# 1. Load data
python -m src.db.load_excel_to_db

# 2. Generate schema
python -m src.schema.schema_describer

# 3. Test CLI
python -m src.nl2sql.pipeline

# 4. Test API
python -m src.api.main
# Then in another terminal:
curl -X POST http://localhost:8000/query -H "Content-Type: application/json" -d '{"question": "How many vehicles had severe damages?"}'
```