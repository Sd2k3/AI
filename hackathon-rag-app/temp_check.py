import requests
from requests.exceptions import RequestException


def try_get(url):
    try:
        r = requests.get(url, timeout=5)
        print('GET', url, r.status_code)
        print(r.text)
    except RequestException as e:
        print('GET ERROR', url, e)


def try_post(url, data):
    try:
        r = requests.post(url, json=data, timeout=5)
        print('POST', url, r.status_code)
        print(r.text)
    except RequestException as e:
        print('POST ERROR', url, e)


if __name__ == '__main__':
    try_get('http://localhost:8000/health')
    try_post('http://localhost:8000/auth/login', {'username': 'testuser_cp11', 'password': 'securepass123'})

