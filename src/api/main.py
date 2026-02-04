from fastapi import FastAPI, HTTPException
from pydantic import BaseModel

from src.nl2sql.pipeline import NLToSQLPipeline

# initialize FastAPI app
app = FastAPI(title="NL-to-SQL API")

# initialize pipeline once at startup
pipeline = NLToSQLPipeline()


# request model
class QueryRequest(BaseModel):
    question: str


# response model for successful queries
class QueryResponse(BaseModel):
    success: bool
    question: str
    sql: str
    answer: str
    raw_result: list
    tables_used: list
    joins_used: list
    assumptions: list


# response model for errors
class ErrorResponse(BaseModel):
    success: bool
    question: str
    error: str


@app.post("/query", response_model=QueryResponse | ErrorResponse)
def query_endpoint(request: QueryRequest):
    """
    Takes a natural language question and returns:
    - Generated SQL
    - Human-readable answer
    - Raw query results
    - Metadata (tables, joins, assumptions)
    """
    # validate input
    if not request.question.strip():
        raise HTTPException(status_code=400, detail="Question cannot be empty")

    # run the pipeline
    response = pipeline.query(request.question)

    # return the response as-is (already has all required fields)
    return response


@app.get("/health")
def health_check():
    """Simple health check endpoint"""
    return {"status": "ok"}


if __name__ == "__main__":
    import uvicorn

    # run the server
    uvicorn.run(app, host="0.0.0.0", port=8000)
