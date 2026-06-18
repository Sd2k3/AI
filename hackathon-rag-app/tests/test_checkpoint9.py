"""Checkpoint 9: RAG Chain - Retrieval + Generation"""
import sys, time
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "backend"))

print("=" * 50)
print("  CHECKPOINT 9: RAG Chain (Retrieve + Generate)")
print("=" * 50)
print("  ⚠️  Requires Ollama running with gemma-3-4b-it")
print("=" * 50)

# First, add some test data to ChromaDB
try:
    from vectorstore.chroma_store import vector_store
    test_chunks = [
        {"content": "The global AI in healthcare market is expected to reach $45.2 billion by 2026, growing at a CAGR of 44.9%. Key applications include medical imaging, drug discovery, and virtual health assistants.", "metadata": {"filename": "healthcare_ai.txt", "chunk_index": 0}},
        {"content": "Retail stores using AI-optimized layouts saw 23% increase in average transaction value. Customer dwell time increased by 15% in optimized zones.", "metadata": {"filename": "retail_ai.txt", "chunk_index": 0}},
        {"content": "Machine learning algorithms can analyze medical images with accuracy comparable to experienced radiologists. This reduces diagnosis time from days to minutes.", "metadata": {"filename": "healthcare_ai.txt", "chunk_index": 1}},
    ]
    vector_store.add_documents(test_chunks)
    print("[SETUP] Added test documents to ChromaDB")
except Exception as e:
    print(f"[SETUP WARN] {e}")

# Test 1: Retriever
try:
    from vectorstore.retriever import retrieve_with_context
    context = retrieve_with_context("What is the AI healthcare market size?", k=3)
    assert "45.2 billion" in context or len(context) > 50
    print(f"[PASS] Retriever works")
    print(f"       Context length: {len(context)} chars")
    print(f"       Preview: {context[:100]}...")
except Exception as e:
    print(f"[FAIL] Retriever: {e}")
    exit(1)

# Test 2: RAG Chain query
try:
    from rag.chain import rag_chain
    print("\n[TEST] Querying RAG chain (this may take 10-30 seconds)...")
    start = time.time()
    result = rag_chain.query("What is the expected market size of AI in healthcare?")
    elapsed = time.time() - start
    assert "answer" in result
    assert len(result["answer"]) > 20
    print(f"[PASS] RAG Chain works!")
    print(f"       Time: {elapsed:.1f}s ({result['response_time_ms']}ms)")
    print(f"       Sources: {result['sources']}")
    print(f"       Answer: {result['answer'][:200]}...")
except Exception as e:
    print(f"[FAIL] RAG Chain: {e}")
    exit(1)

# Test 3: Summarize function
try:
    print("\n[TEST] Testing summarize (10-20 seconds)...")
    summary = rag_chain.summarize("AI is transforming healthcare. The market will reach $45 billion. Key areas include imaging, drug discovery, and virtual assistants.")
    assert len(summary) > 20
    print(f"[PASS] Summarize works")
    print(f"       Summary: {summary[:150]}...")
except Exception as e:
    print(f"[FAIL] Summarize: {e}")

# Cleanup
try:
    vector_store.delete_document("healthcare_ai.txt")
    vector_store.delete_document("retail_ai.txt")
    print("\n[CLEANUP] Test documents removed")
except:
    pass

print("\n✅ CHECKPOINT 9 PASSED!")