"""Model configuration for AI-powered quote analysis.

Declares a dependency on a HuggingFace model for sentiment/style
classification of quotes. The model is referenced by ID — it does
not need to be downloaded at runtime for the demo.
"""

MODEL_CONFIG = {
    "model_id": "google-bert/bert-base-uncased",
    "model_type": "text-classification",
    "provider": "huggingface",
    "purpose": "Quote style and sentiment analysis",
    "version": "86b5e0934494bd15c9632b12f734a8a67f723594",
}


def get_model_info():
    return MODEL_CONFIG
