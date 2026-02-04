from sqlalchemy import create_engine, text

from src.config import config


class SQLExecutor:

    def __init__(self):
        # build PostgreSQL connection URI from config values
        uri = (
            f"postgresql+psycopg2://{config.DB_USER}:"
            f"{config.DB_PASSWORD}@{config.DB_HOST}:"
            f"{config.DB_PORT}/{config.DB_NAME}"
        )

        # create SQLAlchemy engine for DB connections
        self.engine = create_engine(uri)

    def execute(self, sql: str) -> dict:
        # block any non-SELECT statements before hitting the DB
        # this prevents accidental updates/deletes/drops from LLM output
        cleaned = sql.strip().upper()
        if not cleaned.startswith("SELECT"):
            return {"success": False, "error": "Only SELECT queries are allowed."}

        try:
            # open a database connection
            with self.engine.connect() as conn:
                # execute SQL using SQLAlchemy text wrapper
                result = conn.execute(text(sql))

                # extract column names from result metadata
                columns = list(result.keys())

                # fetch all returned rows
                rows = result.fetchall()

            # return rows as list of dictionaries for easier downstream use
            return {
                "success": True,
                "columns": columns,
                "rows": [dict(zip(columns, row)) for row in rows],
            }

        except Exception as e:
            # catch and return DB or SQL errors safely
            return {"success": False, "error": str(e)}


if __name__ == "__main__":
    # simple CLI runner for manual testing of generator + executor
    from src.nl2sql.sql_generator import SQLGenerator

    generator = SQLGenerator("schema_descriptions.txt")
    executor = SQLExecutor()

    while True:
        # read natural language query from user
        q = input("\nAsk NL query (or 'exit'): ")

        # exit condition
        if q.lower() == "exit":
            break

        # generate SQL using NL → SQL generator
        output = generator.generate_sql(q)

        # print generated SQL for inspection
        print("\nSQL:")
        print(output.sql)
        print("Assumptions:", output.assumptions)

        # execute generated SQL against database
        result = executor.execute(output.sql)

        # print execution results
        if result["success"]:
            print("\nResult:")
            if not result["rows"]:
                print("  No data found.")
            else:
                for row in result["rows"]:
                    print(" ", row)
        else:
            # print execution error if failed
            print(f"\nError: {result['error']}")
