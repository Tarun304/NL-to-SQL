from langchain.chat_models import init_chat_model
from langchain_core.output_parsers import StrOutputParser
from langchain_core.prompts import ChatPromptTemplate
from sqlalchemy import create_engine, inspect

from src.config import config


class SchemaDescriber:

    def __init__(self):
        self.llm = init_chat_model(
            model=config.LLM_MODEL,
            model_provider=config.LLM_PROVIDER,
            temperature=0,
        )

        self.engine = None
        self.inspector = None

    def connect_db(self):
        uri = (
            f"postgresql+psycopg2://{config.DB_USER}:"
            f"{config.DB_PASSWORD}@{config.DB_HOST}:"
            f"{config.DB_PORT}/{config.DB_NAME}"
        )

        self.engine = create_engine(uri)
        self.inspector = inspect(self.engine)

    def build_schema_context(self):
        tables = sorted(self.inspector.get_table_names())
        schema_blocks = []

        for table in tables:
            columns = self.inspector.get_columns(table)
            pk = self.inspector.get_pk_constraint(table)
            fks = self.inspector.get_foreign_keys(table)

            pk_cols = set(pk.get("constrained_columns", []))

            fk_map = {}
            for fk in fks:
                for col, ref_col in zip(
                    fk["constrained_columns"],
                    fk["referred_columns"],
                ):
                    fk_map[col] = (fk["referred_table"], ref_col)

            col_lines = []
            for col in columns:
                name = col["name"]

                tags = []

                if name in pk_cols:
                    tags.append("PRIMARY KEY")

                if name in fk_map:
                    ref_table, ref_col = fk_map[name]
                    tags.append(f"FOREIGN KEY -> {ref_table}.{ref_col}")

                tag_text = f" ({', '.join(tags)})" if tags else ""
                col_lines.append(f"  - {name}{tag_text}")

            block = f"TABLE: {table}\n" + "\n".join(col_lines)
            schema_blocks.append(block)

        relationships = []
        for table in tables:
            for fk in self.inspector.get_foreign_keys(table):
                for col, ref_col in zip(
                    fk["constrained_columns"],
                    fk["referred_columns"],
                ):
                    relationships.append(
                        f"{table}.{col} = {fk['referred_table']}.{ref_col}"
                    )

        rel_text = "\n".join(relationships)

        return "\n\n".join(schema_blocks) + "\n\nRELATIONSHIPS:\n" + rel_text

    def generate_descriptions(self, schema_text):

        prompt = ChatPromptTemplate.from_messages(
            [
                (
                    "system",
                    "You are a senior data architect producing schema guidance for an NL-to-SQL engine.",
                ),
                (
                    "human",
                    """
                    Create concise SQL-oriented semantic documentation from the database schema.

                    Strict output format per table:

                    TABLE: <table_name>
                    PURPOSE:
                    2–3 short sentences describing what the table represents and what business questions it helps answer.

                    JOINS:
                    List explicit join paths using exact equality conditions:
                    table.col = other_table.col — include when this join should be used.

                    COLUMNS:
                    - column_name — business meaning and query usage
                    Include tags when present:
                    [PK] for primary key
                    [FK -> referenced_table.column] for foreign keys
                    Also include usage hints like:
                    (filter), (group), (aggregate), (join), (sort)

                    Rules:
                    - Use only the provided schema and relationships
                    - Do not invent joins or columns
                    - Do not include data types
                    - One line per column
                    - Keep wording compact and query-focused
                    - Optimize descriptions for accurate SQL generation

                    Schema:
                    {schema_text}
                    """,
                ),
            ]
        )

        chain = prompt | self.llm | StrOutputParser()
        return chain.invoke({"schema_text": schema_text})

    def save_to_txt(self, text, path="schema_descriptions.txt"):
        with open(path, "w", encoding="utf-8") as f:
            f.write(text)

    def run(self):
        self.connect_db()
        schema_context = self.build_schema_context()
        descriptions = self.generate_descriptions(schema_context)
        self.save_to_txt(descriptions)
        print("Schema descriptions saved to schema_descriptions.txt")


if __name__ == "__main__":
    SchemaDescriber().run()
