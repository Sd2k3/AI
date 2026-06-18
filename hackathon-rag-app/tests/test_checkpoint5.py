"""Checkpoint 5: Config + Database verification"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "backend"))

print("=" * 50)
print("  CHECKPOINT 5: Config + Database")
print("=" * 50)

# Test 1: Config loads
try:
    from config import DATABASE_URL, LLM_MODEL, EMBEDDING_MODEL, CHUNK_SIZE
    print(f"[PASS] Config loaded successfully")
    print(f"       LLM Model: {LLM_MODEL}")
    print(f"       Embedding Model: {EMBEDDING_MODEL}")
    print(f"       Chunk Size: {CHUNK_SIZE}")
    print(f"       DB URL: {DATABASE_URL}")
except Exception as e:
    print(f"[FAIL] Config error: {e}")
    exit(1)

# Test 2: Database tables create
try:
    from database.connection import engine, Base
    from database.models import User, Document, ChatHistory, AnalyticsLog
    Base.metadata.create_all(bind=engine)
    print(f"[PASS] Database tables created (4 tables)")
except Exception as e:
    print(f"[FAIL] Database error: {e}")
    exit(1)

# Test 3: Can create a session
try:
    from database.connection import SessionLocal
    db = SessionLocal()
    db.close()
    print(f"[PASS] Database session works")
except Exception as e:
    print(f"[FAIL] Session error: {e}")
    exit(1)

print("\n✅ CHECKPOINT 5 PASSED!")