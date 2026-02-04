from src.nl2sql.answer_formatter import AnswerFormatter
from src.nl2sql.sql_executor import SQLExecutor
from src.nl2sql.sql_generator import SQLGenerator


class NLToSQLPipeline:

    def __init__(self, schema_path: str = "schema_descriptions.txt"):
        # initialize all three components of the pipeline
        self.generator = SQLGenerator(schema_path)
        self.executor = SQLExecutor()
        self.formatter = AnswerFormatter()

    def query(self, question: str) -> dict:
        # step 1: generate SQL from natural language
        sql_output = self.generator.generate_sql(question)

        # step 2: execute the SQL against the database
        result = self.executor.execute(sql_output.sql)

        # if execution failed, return error immediately
        if not result["success"]:
            return {
                "success": False,
                "question": question,
                "error": result["error"],
            }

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
            print(f"Assumptions: {response['assumptions']}\n")
        else:
            print(f"\nError: {response['error']}\n")
