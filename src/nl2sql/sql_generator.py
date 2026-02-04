from pathlib import Path
from typing import List

from langchain.chat_models import init_chat_model
from langchain_core.prompts import ChatPromptTemplate
from pydantic import BaseModel, Field

from src.config import config


# structured output model for SQL generation
class SQLGenerationOutput(BaseModel):
    sql: str = Field(..., description="Final PostgreSQL SQL query")
    tables_used: List[str] = Field(..., description="Tables referenced in the query")
    joins_used: List[str] = Field(
        ...,
        description="Join conditions used, e.g. 'repairs.card_id = vehicle_cards.card_id'",
    )
    assumptions: List[str] = Field(
        ...,
        description="Every assumption or default applied — missing time range, synonym resolution, ambiguous terms. Must be populated whenever any interpretation was made.",
    )


class SQLGenerator:
    def __init__(self, schema_path: str):
        # load schema description text once
        self.schema_text = Path(schema_path).read_text(encoding="utf-8")

        # initialize deterministic LLM for SQL generation
        self.llm = init_chat_model(
            model=config.LLM_MODEL, model_provider=config.LLM_PROVIDER, temperature=0
        )

        #  bind structured output model
        self.structured_llm = self.llm.with_structured_output(SQLGenerationOutput)

        # build prompt template
        self.prompt = ChatPromptTemplate.from_template(
            """
            You are a PostgreSQL NL-to-SQL generator for a vehicle inspection analytics system.

            STRICT RULES:
            - Use ONLY tables and columns present in the schema
            - Follow column semantic tags: (filter), (group), (sort), (aggregate)
            - Only use joins explicitly listed in JOINS section
            - For panel_name, use ILIKE with positional keywords (front, rear, left, right) since users refer to panels informally
            - For all other categorical columns (severity, damage_type, repair_action, vehicle_type, currency), use exact match (=) against the ALLOWED VALUES below. Do NOT use ILIKE on these.
            - Prefer COUNT(DISTINCT card_id) when question asks about vehicles
            - If no time range is mentioned in the question, do NOT add a time filter. Log this in assumptions.
            - Always populate the assumptions field with every interpretation or mapping you made. If none, write ["None"].
            - For cost/monetary aggregations, cast to numeric then round: ROUND(CAST(value AS NUMERIC), 2)
            - Never generate anything other than a SELECT statement

            ALLOWED VALUES:
            severity:      ['low', 'moderate', 'severe']
            damage_type:   ['scratch', 'dent', 'crack', 'dent_and_scratch', 'corrosion']
            repair_action: ['paint', 'replace', 'buff', 'repair', 'polish']
            vehicle_type:  ['sedan', 'SUV', 'hatchback', 'convertible', 'van']
            currency:      ['EUR', 'USD', 'GBP']
            panel_name:    ['front_bumper', 'rear_bumper', 'front_hood', 'rear_hood', 'left_door', 'right_door', 'left_fender', 'right_fender', 'roof', 'windshield']

            SCHEMA:
            {schema}

            USER QUESTION:
            {question}
            """
        )

    # main generation function
    def generate_sql(self, question: str) -> SQLGenerationOutput:

        #  format prompt with schema + user query
        messages = self.prompt.format_messages(
            schema=self.schema_text, question=question
        )

        # call structured LLM
        result = self.structured_llm.invoke(messages)

        return result


#  CLI test runner
if __name__ == "__main__":
    generator = SQLGenerator("schema_descriptions.txt")

    while True:
        q = input("\nAsk NL query (or 'exit'): ")

        if q.lower() == "exit":
            break

        output = generator.generate_sql(q)

        print("\nSQL:")
        print(output.sql)

        print("\nTables Used:", output.tables_used)
        print("Joins Used:", output.joins_used)
        print("Assumptions:", output.assumptions)


r"""
Avenv) PS C:\Users\tkbeh\OneDrive\Documents\My Documents\X\Projects_Self\NL to SQL> python -m src.nl2sql.sql_generator

Ask NL query (or 'exit'): How many vehicles had severe front panel damages?

SQL:
SELECT COUNT(DISTINCT card_id) FROM damage_detections WHERE severity ILIKE '%severe%' AND panel_name ILIKE '%front%'

Tables Used: ['damage_detections']
Joins Used: []
Assumptions: ["Used ILIKE with '%severe%' for severity and '%front%' for panel_name to capture relevant records based on user wording."]
"""
