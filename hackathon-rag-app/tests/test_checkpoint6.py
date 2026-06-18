"""Checkpoint 6: Authentication module verification"""
import sys
from pathlib import Path
sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "backend"))

print("=" * 50)
print("  CHECKPOINT 6: Authentication Module")
print("=" * 50)

# Test 1: Password hashing
try:
    from auth.utils import get_password_hash, verify_password
    hashed = get_password_hash("testpassword123")
    assert verify_password("testpassword123", hashed), "Password verification failed"
    assert not verify_password("wrongpassword", hashed), "Wrong password should fail"
    print(f"[PASS] Password hashing works")
    print(f"       Hash: {hashed[:30]}...")
except Exception as e:
    print(f"[FAIL] Password hashing: {e}")
    exit(1)

# Test 2: JWT Token creation
try:
    from auth.utils import create_access_token
    from jose import jwt
    from config import SECRET_KEY, ALGORITHM
    token = create_access_token(data={"sub": "testuser"})
    payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
    assert payload["sub"] == "testuser"
    print(f"[PASS] JWT token creation works")
    print(f"       Token: {token[:30]}...")
except Exception as e:
    print(f"[FAIL] JWT token: {e}")
    exit(1)

# Test 3: User CRUD
try:
    from database.connection import SessionLocal, engine, Base
    from database.models import User
    Base.metadata.create_all(bind=engine)
    from database.crud import create_user, get_user_by_username
    db = SessionLocal()
    # Clean up if exists
    existing = get_user_by_username(db, "checkpoint_test")
    if existing:
        db.delete(existing)
        db.commit()
    user = create_user(db, "checkpoint_test", "cp@test.com", "pass123")
    assert user.id is not None
    fetched = get_user_by_username(db, "checkpoint_test")
    assert fetched.email == "cp@test.com"
    # Cleanup
    db.delete(fetched)
    db.commit()
    db.close()
    print(f"[PASS] User CRUD works (create + read + delete)")
except Exception as e:
    print(f"[FAIL] User CRUD: {e}")
    exit(1)

print("\n✅ CHECKPOINT 6 PASSED!")