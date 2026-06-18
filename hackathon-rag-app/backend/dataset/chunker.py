from typing import List, Dict
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import CHUNK_SIZE, CHUNK_OVERLAP


def split_text(text: str, chunk_size: int, chunk_overlap: int) -> List[str]:
    if chunk_size <= 0:
        raise ValueError("chunk_size must be greater than 0")
    if chunk_overlap >= chunk_size:
        chunk_overlap = max(chunk_size - 1, 0)

    chunks: List[str] = []
    start = 0
    text_length = len(text)

    while start < text_length:
        end = min(start + chunk_size, text_length)
        chunks.append(text[start:end])
        if end == text_length:
            break
        start = max(end - chunk_overlap, 0)

    return chunks


def create_chunks(text: str, metadata: Dict = None) -> List[Dict]:
    chunks = split_text(text, CHUNK_SIZE, CHUNK_OVERLAP)
    return [{
        "content": chunk,
        "metadata": {
            "chunk_index": i,
            "total_chunks": len(chunks),
            **(metadata or {}),
        },
    } for i, chunk in enumerate(chunks)]


def create_chunks_with_context(text: str, metadata: Dict = None) -> List[Dict]:
    base_chunks = create_chunks(text, metadata)
    enhanced = []
    for i, chunk in enumerate(base_chunks):
        prefix = ""
        if i > 0:
            prev = base_chunks[i-1]["content"]
            prefix = f"[Context: ...{prev[-100:]}]\n\n"
        enhanced.append({
            "content": prefix + chunk["content"],
            "metadata": {**chunk["metadata"], "has_context": True},
        })
    return enhanced
