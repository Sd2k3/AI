"""
Test 2: Verify authentication endpoints.
Run: Start server first, then: python ../tests/test_auth.py
"""
import requests

BASE = "http://localhost:8000"

print("=" * 50)
print("  TEST: Authentication Endpoints")
print("=" * 50)

# Test Register
print("\n[TEST] Register new user...")
res = requests.post(f"{BASE}/auth/register", json={
    "username": "testuser",
    "email": "test@example.com",
    "password": "password123"
})
if res.status_code == 200:
    token = res.json()["access_token"]
    print(f"[PASS] Registered! Token: {token[:20]}...")
else:
    print(f"[INFO] {res.json().get('detail', 'Already exists - trying login')}")
    # Try login instead
    res = requests.post(f"{BASE}/auth/login", json={
        "username": "testuser",
        "password": "password123"
    })
    if res.status_code == 200:
        token = res.json()["access_token"]
        print(f"[PASS] Logged in! Token: {token[:20]}...")
    else:
        print(f"[FAIL] Login failed: {res.json()}")
        exit()

# Test Protected Endpoint
print("\n[TEST] Access protected endpoint...")
res = requests.get(f"{BASE}/auth/me", headers={"Authorization": f"Bearer {token}"})
if res.status_code == 200:
    user = res.json()
    print(f"[PASS] Got user: {user['username']} ({user['email']})")
else:
    print(f"[FAIL] Protected endpoint: {res.status_code}")

# Test Unauthorized
print("\n[TEST] Unauthorized access...")
res = requests.get(f"{BASE}/auth/me")
if res.status_code == 401:
    print("[PASS] Correctly rejected unauthorized request")
else:
    print(f"[FAIL] Should be 401, got {res.status_code}")

print("\n" + "=" * 50)
print("  Auth tests complete!")
print("=" * 50)
