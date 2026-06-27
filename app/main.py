from fastapi import FastAPI
import pandas as pd

app = FastAPI(title="Quote Service", version="1.0.0")


@app.get("/health")
def health():
    return {"status": "ok"}


@app.get("/quote")
def quote():
    return {
        "quote": "The only way to do great work is to love what you do.",
        "author": "Steve Jobs",
        "year": 2005,
    }


@app.get("/quote/styled")
def quote_styled():
    """AI-agent-added endpoint: formats quote with metadata using pandas."""
    data = {
        "field": ["quote", "author", "year", "style"],
        "value": [
            "The only way to do great work is to love what you do.",
            "Steve Jobs",
            "2005",
            "inspirational",
        ],
    }
    df = pd.DataFrame(data)
    return {
        "styled": df.to_dict(orient="records"),
        "format": "tabular",
        "generator": "pandas",
    }
