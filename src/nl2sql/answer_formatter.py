from langchain.chat_models import init_chat_model
from langchain_core.output_parsers import StrOutputParser
from langchain_core.prompts import ChatPromptTemplate

from src.config import config


class AnswerFormatter:

    def __init__(self):
        # initialize LLM for result-to-answer conversion
        # temperature=0 keeps responses deterministic and consistent
        self.llm = init_chat_model(
            model=config.LLM_MODEL, model_provider=config.LLM_PROVIDER, temperature=0
        )

        # build prompt template to convert SQL results into user-friendly answers
        self.prompt = ChatPromptTemplate.from_template(
            """
            You are a helpful assistant that converts database query results into clear, concise answers.

            RULES:
            - Answer directly based only on the data provided. Do not make up or assume anything.
            - If the result is a single number, state it in a natural sentence.
            - If the result is multiple rows, summarize them clearly (use a short list if needed).
            - If assumptions were made during SQL generation, mention them briefly at the end.
            - Keep the answer short and to the point.

            ORIGINAL QUESTION:
            {question}

            SQL THAT WAS RUN:
            {sql}

            QUERY RESULT:
            {rows}

            ASSUMPTIONS MADE:
            {assumptions}
            """
        )

        # compose LCEL chain: prompt → model → string output
        self.chain = self.prompt | self.llm | StrOutputParser()

    def format(self, question: str, sql: str, rows: list, assumptions: list) -> str:
        # handle empty result set without calling LLM
        if not rows:
            return "No data was found for your query. This could mean no matching records exist in the database."

        # invoke LLM chain to produce final natural-language answer
        return self.chain.invoke(
            {
                "question": question,
                "sql": sql,
                "rows": rows,
                "assumptions": assumptions,
            }
        )


if __name__ == "__main__":
    # CLI runner for manual testing of full flow
    from src.nl2sql.sql_executor import SQLExecutor
    from src.nl2sql.sql_generator import SQLGenerator

    generator = SQLGenerator("schema_descriptions.txt")
    executor = SQLExecutor()
    formatter = AnswerFormatter()

    while True:
        # read natural language question
        q = input("\nAsk NL query (or 'exit'): ")

        # exit condition
        if q.lower() == "exit":
            break

        # generate SQL from NL query
        output = generator.generate_sql(q)

        # show generated SQL
        print("\nSQL:")
        print(output.sql)

        # execute SQL
        result = executor.execute(output.sql)

        # handle execution errors
        if not result["success"]:
            print(f"\nError: {result['error']}")
            continue

        # format result rows into human-readable answer
        answer = formatter.format(q, output.sql, result["rows"], output.assumptions)

        # print final answer
        print("\nAnswer:")
        print(answer)
