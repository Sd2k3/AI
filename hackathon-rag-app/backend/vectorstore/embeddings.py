from langchain_ollama import OllamaEmbeddings
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import OLLAMA_BASE_URL, EMBEDDING_MODEL


def get_embedding_function():
    return OllamaEmbeddings(model=EMBEDDING_MODEL, base_url=OLLAMA_BASE_URL)
