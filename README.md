## NL to SQL: 

A schema-aware NL-to-SQL system that converts natural language questions into safe PostgreSQL queries using an LLM with validation, retries, and natural-language answer generation.

This project provides an NL-to-SQL pipeline for a vehicle inspection and repair analytics dataset. It exposes a simple HTTP API and CLI that let you ask natural language questions about vehicle cards, damage detections, repairs, and quotes, and returns:

- **Generated SQL** targeting a PostgreSQL database
- **Executed query results**
- **A natural-language answer**
- **Metadata** about tables, joins, and assumptions used

The system is composed of:

- **FastAPI service** (`src/api/main.py`) exposing a `/query` endpoint
- **Pipeline orchestration** (`src/nl2sql/pipeline.py`) tying generation, execution, and answer formatting together
- **SQL generator** (`src/nl2sql/sql_generator.py`) using a large language model with structured output
- **SQL executor** (`src/nl2sql/sql_executor.py`) validating and running queries against PostgreSQL
- **Answer formatter** (`src/nl2sql/answer_formatter.py`) turning raw rows into a short, user-facing answer
- **Schema tools** (`src/schema/schema_describer.py`, `schema_descriptions.txt`) for schema-aware generation
- **Database loader** (`src/db/load_excel_to_db.py`, `clearquote_db.sql`, `data/…`) to create and populate the demo database

### Project Architecture

High-level folder layout:

```text
NL-to-SQL/
├─ README.md
├─ LICENSE
├─ requirements.txt
├─ clearquote_db.sql              # Optional SQL schema file (if used)
├─ schema_descriptions.txt        # LLM-generated schema guidance for SQLGenerator
├─ data/
│  └─ ClearQuote Sample Dataset.xlsx
└─ src/
   ├─ __init__.py
   ├─ config.py                   # Loads DB + LLM settings from environment
   ├─ api/
   │  ├─ __init__.py
   │  └─ main.py                  # FastAPI app and HTTP endpoints
   ├─ db/
   │  └─ load_excel_to_db.py      # Creates tables and loads sample data into PostgreSQL
   ├─ nl2sql/
   │  ├─ __init__.py
   │  ├─ pipeline.py              # Orchestrates generator → executor → formatter
   │  ├─ sql_generator.py         # LLM-based NL-to-SQL generation
   │  ├─ sql_executor.py          # SQL validation and execution (SQLAlchemy)
   │  └─ answer_formatter.py      # Turns rows + assumptions into a short answer
   └─ schema/
      └─ schema_describer.py      # Uses LLM to build schema_descriptions.txt
```

### System Flow (End-to-End)

- **1. HTTP request / CLI question**:
  - A user sends a question either via `POST /query` (FastAPI) or via one of the CLI entry points.
- **2. Pipeline entry**:
  - `NLToSQLPipeline.query` receives the natural language `question` and starts a retry loop (default `max_retries=2`).
- **3. SQL generation**:
  - `SQLGenerator.generate_sql`:
    - Reads `schema_descriptions.txt` and formats a prompt with schema + question (and on retries, the previous error message).
    - Calls the LLM with structured output, returning `sql`, `tables_used`, `joins_used`, and `assumptions`.
- **4. SQL validation and execution**:
  - `SQLExecutor.execute`:
    - Validates that the query is a `SELECT`, checks for dangerous keywords, and uses live database introspection to ensure referenced tables/columns exist.
    - If validation passes, executes the query via SQLAlchemy and returns `rows` (list of dictionaries) and `columns`.
    - If validation or execution fails, returns an error message to the pipeline.
- **5. Retry on failure**:
  - If execution fails, `NLToSQLPipeline`:
    - Stores the error, increments the attempt counter, and calls `SQLGenerator` again with the original question plus error feedback.
    - After exceeding `max_retries`, returns a structured error response with the last error and `retry_count`.
- **6. Answer formatting**:
  - On success, `AnswerFormatter.format`:
    - If `rows` is empty, directly returns a fixed “no data found” message.
    - Otherwise, calls an LLM chain with `question`, `sql`, `rows`, and `assumptions` to generate a concise natural-language `answer`.
- **7. HTTP response / CLI output**:
  - For the API:
    - `src/api/main.py` returns a JSON payload including `success`, `question`, `sql`, `answer`, `raw_result`, `tables_used`, `joins_used`, `assumptions`, and `retry_count`.
  - For CLI tools:
    - The respective `__main__` blocks print the SQL, answer, and metadata to the console.

### Features

- **Natural language to SQL**: Converts English questions into PostgreSQL `SELECT` queries using a schema-aware LLM prompt.
- **Safe SQL execution**: Enforces a `SELECT`-only policy, blocks destructive keywords, and validates table/column names against the live database schema.
- **Schema-guided generation**: Uses `schema_descriptions.txt` created from the actual database schema to constrain generation.
- **Deterministic behaviour**: LLM temperature is set to `0` for reproducible SQL and answers.
- **Retry mechanism**: If SQL execution fails, the pipeline retries generation with error feedback up to a configurable limit.
- **Human-readable answers**: Converts raw query results and assumptions into concise responses.

---

## Project Structure

- **`src/api/main.py`**: FastAPI app exposing:
  - `POST /query` — accepts a JSON body with `question` and returns either a successful response (SQL, answer, raw result, metadata) or an error payload.
  - `GET /health` — simple health check.
- **`src/nl2sql/pipeline.py`**:
  - Class `NLToSQLPipeline` wires together:
    - `SQLGenerator` → generates SQL + metadata from an NL question.
    - `SQLExecutor` → runs the SQL safely against PostgreSQL.
    - `AnswerFormatter` → turns rows into a natural-language answer.
  - Implements a retry loop: on failure it sends the error back to the generator as additional context and tries again.
  - Provides a CLI loop when the module is run directly.
- **`src/nl2sql/sql_generator.py`**:
  - Loads `schema_descriptions.txt` (LLM-generated semantic schema guide).
  - Uses LangChain’s `init_chat_model` and `ChatPromptTemplate` with `with_structured_output` bound to `SQLGenerationOutput`.
  - Enforces strict rules in the prompt:
    - Use only defined tables/columns and allowed joins.
    - Respect semantic tags (filter / group / sort / aggregate).
    - Use `ILIKE` only for `panel_name` (to handle informal panel references).
    - Use fixed allowed values for categorical columns.
    - Prefer `COUNT(DISTINCT card_id)` when the question is about vehicles.
    - Never generate anything other than a `SELECT` statement.
  - Exposes a CLI for manual testing.
- **`src/nl2sql/sql_executor.py`**:
  - Builds a SQLAlchemy engine from environment-based configuration.
  - Introspects the database to collect valid table and column names.
  - Validates generated SQL:
    - Must start with `SELECT`.
    - Rejects destructive keywords (e.g. `DROP`, `DELETE`, `INSERT`, `UPDATE`, `ALTER`, `TRUNCATE`, `EXEC`).
    - Extracts tables and aliases from `FROM`/`JOIN` clauses and verifies they exist.
    - Extracts `table.column` (or `alias.column`) pairs and verifies columns exist for those tables.
  - Executes validated SQL via SQLAlchemy and returns a list of row dictionaries, or an error message.
  - Provides a CLI that runs generation + execution end-to-end.
- **`src/nl2sql/answer_formatter.py`**:
  - Uses an LLM with a prompt that:
    - Answers only based on provided rows.
    - Summarizes single numbers or multiple rows succinctly.
    - Mentions assumptions made during SQL generation.
  - Skips the LLM call entirely for empty result sets and returns a fixed message.
  - Also includes a CLI for testing the full flow.
- **`src/schema/schema_describer.py`**:
  - Connects to PostgreSQL using configuration from `src/config.py`.
  - Introspects tables, primary keys, and foreign keys.
  - Builds a compact schema representation including relationships.
  - Uses an LLM to generate semantic descriptions optimized for NL-to-SQL, and writes them to `schema_descriptions.txt`.
- **`src/db/load_excel_to_db.py`**:
  - Connects directly to PostgreSQL with `psycopg2`.
  - Creates tables (`vehicle_cards`, `damage_detections`, `repairs`, `quotes`) if they do not exist.
  - Loads the Excel workbook in `data/ClearQuote Sample Dataset.xlsx` and bulk-inserts rows into the corresponding tables.
- **`src/config.py`**:
  - Loads environment variables via `python-dotenv` and exposes them through a `Config` object (database and LLM settings).

---

## Requirements

Python 3.10+ is recommended.

Python dependencies are listed in `requirements.txt` and include FastAPI, LangChain, SQLAlchemy, psycopg2, pandas, and dotenv utilities.

You will also need:

- **PostgreSQL** running and accessible.
- An Excel file at `data/ClearQuote Sample Dataset.xlsx` (present in this repository).
- Credentials and configuration for your chosen LLM provider supported by `langchain` (for example, `langchain-google-genai` via `google-generativeai`), provided via environment variables.

---

## Configuration

Environment variables (typically defined in a local `.env` file) are read by `src/config.py`:

- **Database**
  - `DB_HOST`
  - `DB_PORT`
  - `DB_NAME`
  - `DB_USER`
  - `DB_PASSWORD`
- **LLM**
  - `LLM_MODEL` (e.g. model name)
  - `LLM_PROVIDER` (e.g. provider identifier used by `langchain.chat_models.init_chat_model`)

Example `.env` (values are placeholders you must adjust for your environment):

```bash
DB_HOST=localhost
DB_PORT=5432
DB_NAME=clearquote_db
DB_USER=postgres
DB_PASSWORD=your_password_here

LLM_MODEL=your-llm-model-name
LLM_PROVIDER=your-llm-provider-id
GOOGLE_API_KEY= your-api-key-here
```

---

## Setting Up the Database

1. **Start PostgreSQL** and create an empty database (for example `clearquote_db`).
2. **Set `DB_*` variables** in your `.env` so that both the data loader and the main app can connect.
3. **Load schema and sample data** using the Excel loader:

```bash
python -m src.db.load_excel_to_db
```

This script will:

- Create the main tables if they do not already exist.
- Load data from `data/ClearQuote Sample Dataset.xlsx` into the corresponding tables.

Alternatively, if you have your own schema file (e.g. `clearquote_db.sql`), you can apply it manually via `psql` or your preferred PostgreSQL client before running the loader or instead of it.

4. **Generate semantic schema descriptions** (optional but recommended for accurate SQL generation):

```bash
python -m src.schema.schema_describer
```

This creates or updates `schema_descriptions.txt`, which is used by the SQL generator.

---

## Running the API Server

1. Install dependencies:

```bash
pip install -r requirements.txt
```

2. Ensure PostgreSQL is running and `.env` is correctly configured.

3. Start the FastAPI app with Uvicorn:

```bash
uvicorn src.api.main:app --reload --host 0.0.0.0 --port 8000
```

4. Send a query:

```bash
curl -X POST "http://localhost:8000/query" ^
  -H "Content-Type: application/json" ^
  -d "{\"question\": \"What is the average repair cost for severe damage on front bumpers?\"}"
```

The response will include:

- `success`: boolean
- `question`: original question
- `sql`: generated SQL
- `answer`: human-readable explanation
- `raw_result`: list of row objects
- `tables_used`: tables referenced
- `joins_used`: join conditions used
- `assumptions`: list of assumptions

You can also check the health endpoint:

```bash
curl http://localhost:8000/health
```

---

## Using the CLI Flows

Several modules can be run directly for interactive testing:

- **Full pipeline** (`src/nl2sql/pipeline.py`):

```bash
python -m src.nl2sql.pipeline
```

You will be prompted for questions; each query prints SQL, answer, and metadata.

- **SQL generator only** (`src/nl2sql/sql_generator.py`):

```bash
python -m src.nl2sql.sql_generator
```

This prints the generated SQL plus tables, joins, and assumptions.

- **Generator + executor + formatter** (`src/nl2sql/answer_formatter.py` and `src/nl2sql/sql_executor.py` main blocks):

```bash
python -m src.nl2sql.sql_executor
python -m src.nl2sql.answer_formatter
```

These flows allow testing each stage independently.

---

## Error Handling and Validation

- The `/query` endpoint:
  - Rejects empty questions with HTTP 400.
  - Returns either a success payload or an error structure with a message and `retry_count`.
- The pipeline:
  - Retries SQL generation when execution fails, injecting the last error into the LLM prompt as feedback.
  - After all retries are exhausted, returns a structured error with the last error message.
- The executor:
  - Validates queries before running them and returns clear error messages on invalid tables, columns, or forbidden keywords.
- The formatter:
  - Returns a specific message when no rows are found and avoids calling the LLM in that case.

---

## Customization

- **Schema and data**: You can replace the Excel file and/or underlying schema with your own, then regenerate `schema_descriptions.txt` using `SchemaDescriber`.
- **Prompt behaviour**: You can tweak the prompts in:
  - `SQLGenerator` (for how SQL is generated and how assumptions are tracked).
  - `AnswerFormatter` (for how answers are phrased).
- **Retry policy**: Adjust `max_retries` in `NLToSQLPipeline.query` to control how many times generation is retried after errors.

---

## License

See `LICENSE` for licensing details.

