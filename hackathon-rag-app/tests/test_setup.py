"""
Test 1: Verify project setup is correct.
Run: cd backend && python ../tests/test_setup.py
"""
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "backend"))

print("=" * 50)
print("  TEST: Project Setup Verification")
print("=" * 50)

# Test 1: Config loads
try:
    from config import DATABASE_URL, LLM_MODEL, EMBEDDING_MODEL
    print(f"[PASS] Config loaded")
    print(f"       DB: {DATABASE_URL}")
    print(f"       LLM: {LLM_MODEL}")
    print(f"       Embeddings: {EMBEDDING_MODEL}")
except Exception as e:
    print(f"[FAIL] Config: {e}")

# Test 2: Database connection
try:
    from database.connection import engine, Base
    from database.models import User, Document, ChatHistory
    Base.metadata.create_all(bind=engine)
    print("[PASS] Database tables created")
except Exception as e:
    print(f"[FAIL] Database: {e}")

# Test 3: Auth utils
try:
    from auth.utils import get_password_hash, verify_password
    hashed = get_password_hash("test123")
    assert verify_password("test123", hashed)
    print("[PASS] Password hashing works")
except Exception as e:
    print(f"[FAIL] Auth: {e}")

# Test 4: Chunker
try:
    from dataset.chunker import create_chunks
    chunks = create_chunks("This is a test document. " * 50, {"filename": "test.txt"})
    print(f"[PASS] Chunker works - created {len(chunks)} chunks")
except Exception as e:
    print(f"[FAIL] Chunker: {e}")

print("\n" + "=" * 50)
print("  Setup verification complete!")
print("=" * 50)
