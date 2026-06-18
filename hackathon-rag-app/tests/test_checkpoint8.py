"""Checkpoint 8: Vector Store - Embeddings + ChromaDB"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "backend"))

print("=" * 50)
print("  CHECKPOINT 8: Vector Store (Embeddings + ChromaDB)")
print("=" * 50)
print("  ⚠️  Requires Ollama running with nomic-embed-text model")
print("=" * 50)

# Test 1: Embedding function
try:
    from vectorstore.embeddings import get_embedding_function
    embed_fn = get_embedding_function()
    test_embedding = embed_fn.embed_query("Hello world test")
    assert len(test_embedding) > 0
    print(f"[PASS] Embedding function works")
    print(f"       Vector dimension: {len(test_embedding)}")
except Exception as e:
    print(f"[FAIL] Embeddings: {e}")
    print(f"       → Is Ollama running? Is nomic-embed-text model available?")
    exit(1)

# Test 2: ChromaDB store + add documents
try:
    from vectorstore.chroma_store import vector_store
    test_chunks = [
        {"content": "AI is transforming retail through personalized recommendations", "metadata": {"filename": "test_cp8.txt", "chunk_index": 0}},
        {"content": "Machine learning helps predict customer buying patterns", "metadata": {"filename": "test_cp8.txt", "chunk_index": 1}},
        {"content": "Natural language processing enables chatbot customer service", "metadata": {"filename": "test_cp8.txt", "chunk_index": 2}},
    ]
    count = vector_store.add_documents(test_chunks)
    assert count == 3
    print(f"[PASS] ChromaDB add_documents works ({count} chunks added)")
except Exception as e:
    print(f"[FAIL] ChromaDB add: {e}")
    exit(1)

# Test 3: Similarity search
try:
    results = vector_store.similarity_search("customer recommendations AI", k=2)
    assert len(results) > 0
    assert "content" in results[0]
    assert "similarity_score" in results[0]
    print(f"[PASS] Similarity search works")
    print(f"       Query: 'customer recommendations AI'")
    print(f"       Top result: '{results[0]['content'][:60]}...'")
    print(f"       Score: {results[0]['similarity_score']:.4f}")
except Exception as e:
    print(f"[FAIL] Similarity search: {e}")
    exit(1)

# Test 4: Collection stats
try:
    stats = vector_store.get_collection_stats()
    assert stats["total_chunks"] >= 3
    print(f"[PASS] Collection stats: {stats}")
except Exception as e:
    print(f"[FAIL] Stats: {e}")
    exit(1)

# Test 5: Delete test documents (cleanup)
try:
    vector_store.delete_document("test_cp8.txt")
    print(f"[PASS] Document deletion works (cleaned up test data)")
except Exception as e:
    print(f"[WARN] Cleanup: {e} (non-critical)")

print("\n✅ CHECKPOINT 8 PASSED!")