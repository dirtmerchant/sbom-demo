from fastapi import FastAPI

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
