import re


def clean_text(text: str) -> str:
    text = re.sub(r'\s+', ' ', text)
    text = re.sub(r'[^\w\s.,;:!?\x27\x22()\-/]', '', text)
    lines = text.split('\n')
    lines = [line.strip() for line in lines if len(line.strip()) > 10]
    return '\n'.join(lines).strip()


def normalize_text(text: str) -> str:
    text = text.replace("e.g.", "for example")
    text = text.replace("i.e.", "that is")
    return text
