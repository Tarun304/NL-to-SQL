from src.nl2sql.answer_formatter import AnswerFormatter
from src.nl2sql.sql_executor import SQLExecutor
from src.nl2sql.sql_generator import SQLGenerator


class NLToSQLPipeline:

    def __init__(self, schema_path: str = "schema_descriptions.txt"):
        # initialize all three components of the pipeline
        self.generator = SQLGenerator(schema_path)
        self.executor = SQLExecutor()
        self.formatter = AnswerFormatter()

    def query(self, question: str, max_retries: int = 2) -> dict:
        # track retry attempts
        attempt = 0
        last_error = None

        while attempt <= max_retries:
            # step 1: generate SQL from natural language
            # on retry, include the previous error as context
            if attempt == 0:
                sql_output = self.generator.generate_sql(question)
            else:
                # regenerate with error feedback
                retry_question = f"{question}\n\nPrevious attempt failed with error: {last_error}\nPlease fix the SQL."
                sql_output = self.generator.generate_sql(retry_question)

            # step 2: execute the SQL against the database
            result = self.executor.execute(sql_output.sql)

            # if execution succeeded, continue to formatting
            if result["success"]:
                # step 3: format the raw result into a human-readable answer
                answer = self.formatter.format(
                    question=question,
                    sql=sql_output.sql,
                    rows=result["rows"],
                    assumptions=sql_output.assumptions,
                )

                # return complete response with all metadata
                return {
                    "success": True,
                    "question": question,
                    "sql": sql_output.sql,
                    "raw_result": result["rows"],
                    "answer": answer,
                    "tables_used": sql_output.tables_used,
                    "joins_used": sql_output.joins_used,
                    "assumptions": sql_output.assumptions,
                    "retry_count": attempt,
                }

            # execution failed - store error and retry if attempts remain
            last_error = result["error"]
            attempt += 1

        # all retries exhausted - return final error
        return {
            "success": False,
            "question": question,
            "error": f"Failed after {max_retries + 1} attempts. Last error: {last_error}",
            "retry_count": attempt - 1,
        }


if __name__ == "__main__":
    pipeline = NLToSQLPipeline()

    print("NL-to-SQL System")
    print("Type 'exit' to quit\n")

    while True:
        question = input("Question: ").strip()

        if question.lower() in ("exit", "quit"):
            break

        if not question:
            continue

        response = pipeline.query(question)

        if response["success"]:
            # show the generated SQL
            print(f"\nGenerated SQL:\n{response['sql']}\n")

            # show the human-readable answer
            print(f"Answer:\n{response['answer']}\n")

            # show metadata
            print(f"Tables Used: {response['tables_used']}")
            print(f"Joins Used: {response['joins_used']}")
            print(f"Assumptions: {response['assumptions']}")
            if response.get("retry_count", 0) > 0:
                print(f"Retries: {response['retry_count']}")
            print()
        else:
            print(f"\nError: {response['error']}")
            if response.get("retry_count", 0) > 0:
                print(f"Retries attempted: {response['retry_count']}")
            print()
