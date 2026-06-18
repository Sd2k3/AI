import requests

targets = [
    'http://localhost:8000/health',
    'http://127.0.0.1:8000/health',
    'http://localhost:8000/auth/login',
    'http://127.0.0.1:8000/auth/login',
]

for url in targets:
    try:
        if url.endswith('/auth/login'):
            res = requests.post(url, json={'username': 'testuser_cp11', 'password': 'securepass123'}, timeout=5)
        else:
            res = requests.get(url, timeout=5)
        print(url, res.status_code, res.headers.get('access-control-allow-origin'), res.text[:200].replace('\n', ' '))
    except Exception as e:
        print(url, 'ERROR', type(e).__name__, e)
