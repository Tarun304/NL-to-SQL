import re

from sqlalchemy import create_engine, inspect, text

from src.config import config


class SQLExecutor:

    def __init__(self):
        uri = (
            f"postgresql+psycopg2://{config.DB_USER}:"
            f"{config.DB_PASSWORD}@{config.DB_HOST}:"
            f"{config.DB_PORT}/{config.DB_NAME}"
        )
        self.engine = create_engine(uri)

        # load valid tables and columns from the database schema
        self._load_schema()

    def _load_schema(self):
        # extract valid table and column names from the actual database
        inspector = inspect(self.engine)
        # normalize to lowercase for case-insensitive comparison
        self.valid_tables = {t.lower() for t in inspector.get_table_names()}

        # build a map of table -> set of column names (all lowercase)
        self.valid_columns = {}
        for table in inspector.get_table_names():
            columns = inspector.get_columns(table)
            self.valid_columns[table.lower()] = {col["name"].lower() for col in columns}

    def _validate_sql(self, sql: str) -> dict:
        # step 1: check it starts with SELECT
        cleaned = sql.strip().upper()
        if not cleaned.startswith("SELECT"):
            return {"valid": False, "error": "Only SELECT queries are allowed."}

        # step 2: block dangerous keywords even in weird positions
        dangerous = ["DROP", "DELETE", "INSERT", "UPDATE", "ALTER", "TRUNCATE", "EXEC"]
        for keyword in dangerous:
            if re.search(rf"\b{keyword}\b", cleaned):
                return {
                    "valid": False,
                    "error": f"Forbidden keyword detected: {keyword}",
                }

        # step 3: extract table names from FROM and JOIN clauses
        # step 3: extract table names and aliases from FROM and JOIN clauses
        # pattern matches: FROM table_name [AS] alias or JOIN table_name [AS] alias
        from_pattern = r"FROM\s+(\w+)(?:\s+(?:AS\s+)?(\w+))?"
        join_pattern = r"JOIN\s+(\w+)(?:\s+(?:AS\s+)?(\w+))?"

        found_tables = set()
        alias_map = {}  # maps alias -> actual table name

        # extract from FROM clauses
        for match in re.finditer(from_pattern, cleaned):
            table_name = match.group(1)
            alias = match.group(2)
            found_tables.add(table_name)
            if alias:
                alias_map[alias.lower()] = table_name.lower()

        # extract from JOIN clauses
        for match in re.finditer(join_pattern, cleaned):
            table_name = match.group(1)
            alias = match.group(2)
            found_tables.add(table_name)
            if alias:
                alias_map[alias.lower()] = table_name.lower()

        # convert to lowercase for comparison (PostgreSQL is case-insensitive)
        found_tables_lower = {t.lower() for t in found_tables}

        # check all extracted tables are valid
        invalid_tables = found_tables_lower - self.valid_tables
        if invalid_tables:
            return {
                "valid": False,
                "error": f"Invalid table(s): {', '.join(invalid_tables)}",
            }

        # step 4: extract column references (table.column or alias.column pattern)
        col_pattern = r"\b(\w+)\.(\w+)\b"
        matches = re.findall(col_pattern, cleaned)

        for table_or_alias, column in matches:
            table_lower = table_or_alias.lower()
            column_lower = column.lower()

            # resolve alias to actual table name if it's an alias
            actual_table = alias_map.get(table_lower, table_lower)

            # check if table exists
            if actual_table not in self.valid_tables:
                return {
                    "valid": False,
                    "error": f"Invalid table reference: {table_or_alias}",
                }

            # check if column exists in that table
            if column_lower not in self.valid_columns.get(actual_table, set()):
                return {
                    "valid": False,
                    "error": f"Invalid column '{column}' in table '{table_or_alias}'",
                }

        return {"valid": True}

    def execute(self, sql: str) -> dict:
        # validate SQL before execution
        validation = self._validate_sql(sql)
        if not validation["valid"]:
            return {"success": False, "error": validation["error"]}

        # execute the validated query

        try:
            with self.engine.connect() as conn:
                result = conn.execute(text(sql))
                columns = list(result.keys())
                rows = result.fetchall()

            return {
                "success": True,
                "columns": columns,
                "rows": [dict(zip(columns, row)) for row in rows],
            }

        except Exception as e:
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
