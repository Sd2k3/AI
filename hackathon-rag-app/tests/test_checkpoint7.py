"""Checkpoint 7: Document processing pipeline"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "backend"))

print("=" * 50)
print("  CHECKPOINT 7: Document Processing Pipeline")
print("=" * 50)

# Test 1: Text file loading
try:
    from dataset.loader import load_document
    sample_path = str(Path(__file__).resolve().parent.parent / "data" / "sample_docs" / "retail_layout_optimization.txt")
    result = load_document(sample_path)
    assert result["filename"] == "retail_layout_optimization.txt"
    assert len(result["content"]) > 100
    print(f"[PASS] Document loader works")
    print(f"       File: {result['filename']}")
    print(f"       Content length: {len(result['content'])} chars")
except Exception as e:
    print(f"[FAIL] Document loader: {e}")
    exit(1)

# Test 2: Text preprocessing
try:
    from dataset.preprocessor import clean_text
    dirty = "  Hello   world  \n\n\n  This   is   a   test  document  with   extra   spaces  "
    cleaned = clean_text(dirty)
    assert "   " not in cleaned  # No triple spaces
    print(f"[PASS] Text preprocessor works")
    print(f"       Before: {len(dirty)} chars → After: {len(cleaned)} chars")
except Exception as e:
    print(f"[FAIL] Preprocessor: {e}")
    exit(1)

# Test 3: Chunking
try:
    from dataset.chunker import create_chunks, create_chunks_with_context
    long_text = "This is a test sentence about AI in retail. " * 100
    chunks = create_chunks(long_text, {"filename": "test.txt"})
    assert len(chunks) > 1
    assert all("content" in c and "metadata" in c for c in chunks)
    print(f"[PASS] Chunker works")
    print(f"       Input: {len(long_text)} chars → {len(chunks)} chunks")
    print(f"       Chunk 1 size: {len(chunks[0]['content'])} chars")

    # Context-enhanced chunks
    enhanced = create_chunks_with_context(long_text, {"filename": "test.txt"})
    assert len(enhanced) == len(chunks)
    print(f"[PASS] Context-enhanced chunking works")
except Exception as e:
    print(f"[FAIL] Chunker: {e}")
    exit(1)

# Test 4: Full pipeline (load → clean → chunk)
try:
    from dataset.loader import load_document
    from dataset.preprocessor import clean_text
    from dataset.chunker import create_chunks_with_context

    sample_path = str(Path(__file__).resolve().parent.parent / "data" / "sample_docs" / "retail_layout_optimization.txt")
    doc = load_document(sample_path)
    cleaned = clean_text(doc["content"])
    chunks = create_chunks_with_context(cleaned, {"filename": doc["filename"]})
    print(f"[PASS] Full pipeline: Load → Clean → Chunk")
    print(f"       {doc['filename']} → {len(cleaned)} chars → {len(chunks)} chunks")
except Exception as e:
    print(f"[FAIL] Full pipeline: {e}")
    exit(1)

print("\n✅ CHECKPOINT 7 PASSED!")