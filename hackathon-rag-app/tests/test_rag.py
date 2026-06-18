"""
Test 3: Verify RAG pipeline end-to-end.
Run: Start server + Ollama first, then: python ../tests/test_rag.py
"""
import requests
import os

BASE = "http://localhost:8000"

print("=" * 50)
print("  TEST: RAG Pipeline End-to-End")
print("=" * 50)

# Login first
res = requests.post(f"{BASE}/auth/login", json={"username": "testuser", "password": "password123"})
if res.status_code != 200:
    res = requests.post(f"{BASE}/auth/register", json={"username": "testuser", "email": "test@example.com", "password": "password123"})
token = res.json()["access_token"]
headers = {"Authorization": f"Bearer {token}"}
print("[PASS] Authenticated")

# Create a test document
print("\n[TEST] Creating test document...")
test_content = """
Artificial Intelligence in Healthcare:
AI is transforming healthcare through improved diagnostics, personalized treatment plans,
and drug discovery. Machine learning algorithms can analyze medical images with accuracy
comparable to experienced radiologists. Natural language processing helps extract insights
from clinical notes. The global AI in healthcare market is expected to reach $45.2 billion
by 2026, growing at a CAGR of 44.9%.

Key Applications:
1. Medical Imaging Analysis - detecting tumors, fractures, and anomalies
2. Drug Discovery - reducing development time from 12 years to 3-4 years
3. Virtual Health Assistants - 24/7 patient support
4. Predictive Analytics - identifying at-risk patients
5. Robotic Surgery - precision beyond human capability
"""

# Save test file
test_file_path = "test_document.txt"
with open(test_file_path, "w") as f:
    f.write(test_content)

# Upload
print("[TEST] Uploading document...")
with open(test_file_path, "rb") as f:
    res = requests.post(f"{BASE}/documents/upload", headers=headers, files={"file": ("test_document.txt", f, "text/plain")})

if res.status_code == 200:
    print(f"[PASS] Uploaded! Chunks: {res.json()['chunks_created']}")
else:
    print(f"[WARN] Upload: {res.json().get('detail', res.status_code)}")

# Ask a question (RAG mode)
print("\n[TEST] Asking question (RAG mode)...")
res = requests.post(f"{BASE}/chat/ask", headers=headers, json={
    "question": "What is the expected market size of AI in healthcare?",
    "mode": "rag"
})
if res.status_code == 200:
    data = res.json()
    print(f"[PASS] Got answer ({data['response_time_ms']}ms)")
    print(f"       Answer: {data['answer'][:150]}...")
    print(f"       Sources: {data['sources']}")
else:
    print(f"[FAIL] Chat: {res.status_code} - {res.text}")

# Ask with Agent mode
print("\n[TEST] Asking question (Agent mode)...")
res = requests.post(f"{BASE}/chat/ask", headers=headers, json={
    "question": "List all key applications of AI in healthcare mentioned in the documents",
    "mode": "agent"
})
if res.status_code == 200:
    data = res.json()
    print(f"[PASS] Agent answered ({data['response_time_ms']}ms)")
    print(f"       Answer: {data['answer'][:150]}...")
    print(f"       Steps: {len(data['reasoning_steps'])} reasoning steps")
else:
    print(f"[FAIL] Agent: {res.status_code} - {res.text}")

# Check analytics
print("\n[TEST] Checking analytics...")
res = requests.get(f"{BASE}/analytics/summary", headers=headers)
if res.status_code == 200:
    stats = res.json()
    print(f"[PASS] Analytics: {stats}")
else:
    print(f"[FAIL] Analytics: {res.status_code}")

# Cleanup
os.remove(test_file_path)

print("\n" + "=" * 50)
print("  RAG pipeline tests complete!")
print("=" * 50)
