from typing import List, Dict
from vectorstore.chroma_store import vector_store


def retrieve_with_reranking(query: str, k: int = 5, relevance_threshold: float = 1.5) -> List[Dict]:
    candidates = vector_store.similarity_search(query, k=max(k * 2, 10))
    relevant = [c for c in candidates if c["similarity_score"] <= relevance_threshold]
    if not relevant:
        relevant = candidates[:k]
    return relevant[:k]


def retrieve_with_context(query: str, k: int = 5) -> str:
    results = retrieve_with_reranking(query, k=k)
    if not results:
        return "No relevant documents found."
    parts = []
    for i, r in enumerate(results, 1):
        source = r["metadata"].get("filename", "Unknown")
        snippet = r["content"].strip()
        if len(snippet) > 240:
            snippet = snippet[:240].rsplit(" ", 1)[0] + "..."
        parts.append(f"[Source {i}: {source}]\n{snippet}")
    return "\n\n---\n\n".join(parts)
