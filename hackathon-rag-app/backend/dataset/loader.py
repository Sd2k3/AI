from pathlib import Path
import os


def load_pdf(file_path: str) -> str:
    from pypdf import PdfReader
    reader = PdfReader(file_path)
    text = ""
    for page in reader.pages:
        page_text = page.extract_text()
        if page_text:
            text += page_text + "\n"
    return text


def load_docx(file_path: str) -> str:
    from docx import Document
    doc = Document(file_path)
    return "\n".join([p.text for p in doc.paragraphs if p.text.strip()])


def load_txt(file_path: str) -> str:
    with open(file_path, "r", encoding="utf-8", errors="ignore") as f:
        return f.read()


def load_csv(file_path: str) -> str:
    import pandas as pd
    df = pd.read_csv(file_path)
    cols = ', '.join([str(c) for c in df.columns.tolist()])
    text = 'Dataset with ' + str(len(df)) + ' rows and ' + str(len(df.columns)) + ' columns.\n'
    text += 'Columns: ' + cols + '\n\n'
    text += df.head(100).to_string(index=False)
    return text


def load_xlsx(file_path: str) -> str:
    import pandas as pd
    df = pd.read_excel(file_path)
    cols = ', '.join([str(c) for c in df.columns.tolist()])
    text = 'Dataset with ' + str(len(df)) + ' rows and ' + str(len(df.columns)) + ' columns.\n'
    text += 'Columns: ' + cols + '\n\n'
    text += df.head(100).to_string(index=False)
    return text


def load_document(file_path: str) -> dict:
    path = Path(file_path)
    ext = path.suffix.lower()
    loaders = {".pdf": load_pdf, ".docx": load_docx, ".txt": load_txt,
               ".csv": load_csv, ".xlsx": load_xlsx}
    if ext not in loaders:
        raise ValueError(f"Unsupported file type: {ext}")
    content = loaders[ext](file_path)
    return {"filename": path.name, "content": content,
            "file_type": ext.replace(".", ""), "file_size": os.path.getsize(file_path)}
