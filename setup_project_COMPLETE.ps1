# ═══════════════════════════════════════════════════════════════════════════════
# HACKATHON RAG APP - COMPLETE ONE-SHOT PROJECT CREATOR
# ═══════════════════════════════════════════════════════════════════════════════
# 
# HOW TO USE:
# 1. Open PowerShell
# 2. Navigate: cd C:\Users\GEN_AI_ECO
# 3. Run: .\setup_project_COMPLETE.ps1
# 4. Open in VS Code: code hackathon-rag-app
#
# ═══════════════════════════════════════════════════════════════════════════════

$PROJECT_ROOT = "hackathon-rag-app"

Write-Host "═══════════════════════════════════════════════════════" -ForegroundColor Cyan
Write-Host "  CREATING HACKATHON RAG APP - FULL PROJECT" -ForegroundColor Cyan
Write-Host "═════════════════════════════════════════════════════" -ForegroundColor Cyan

# ─── CREATE ALL DIRECTORIES ───
Write-Host "`n[1/5] Creating directories..." -ForegroundColor Yellow

$directories = @(
    "$PROJECT_ROOT/backend/auth",
    "$PROJECT_ROOT/backend/database",
    "$PROJECT_ROOT/backend/dataset",
    "$PROJECT_ROOT/backend/vectorstore",
    "$PROJECT_ROOT/backend/rag",
    "$PROJECT_ROOT/backend/agents",
    "$PROJECT_ROOT/backend/api",
    "$PROJECT_ROOT/backend/sqlite_db",
    "$PROJECT_ROOT/backend/uploads",
    "$PROJECT_ROOT/backend/chroma_data",
    "$PROJECT_ROOT/frontend/src/components",
    "$PROJECT_ROOT/frontend/src/services",
    "$PROJECT_ROOT/frontend/src/context",
    "$PROJECT_ROOT/frontend/public",
    "$PROJECT_ROOT/data/sample_docs",
    "$PROJECT_ROOT/tests"
)

foreach ($dir in $directories) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
}

Write-Host "  OK All directories created" -ForegroundColor Green

# ═══════════════════════════════════════════════════════════════════════════════
# [2/5] BACKEND FILES
# ═══════════════════════════════════════════════════════════════════════════════
Write-Host "`n[2/5] Creating backend files..." -ForegroundColor Yellow

# ===== requirements.txt =====
$__requirements = @'
fastapi==0.104.1
uvicorn==0.24.0
python-multipart==0.0.6
sqlalchemy==2.0.23
python-jose[cryptography]==3.3.0
passlib[bcrypt]==1.7.4
bcrypt==4.0.1
langchain==0.3.25
langchain-community==0.3.25
langchain-ollama==0.3.3
langchain-chroma==0.2.4
chromadb==0.5.23
pypdf==4.0.1
python-docx==1.1.0
pandas==2.1.4
openpyxl==3.1.2
pydantic==2.5.0
python-dotenv==1.0.0
'@
Set-Content -Path "$PROJECT_ROOT/backend/requirements.txt" -Value $__requirements

# ===== config.py =====
$__config = @'
import os
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent

DATABASE_URL = f"sqlite:///{BASE_DIR}/sqlite_db/app.db"

os.makedirs(BASE_DIR / "sqlite_db", exist_ok=True)
os.makedirs(BASE_DIR / "uploads", exist_ok=True)
os.makedirs(BASE_DIR / "chroma_data", exist_ok=True)

SECRET_KEY = "hackathon-secret-key-change-in-production-2024"
ALGORITHM = "HS256"
ACCESS_TOKEN_EXPIRE_MINUTES = 60

OLLAMA_BASE_URL = "http://localhost:11434"
LLM_MODEL = "gemma3:4b"
EMBEDDING_MODEL = "nomic-embed-text:latest"

CHROMA_PERSIST_DIR = str(BASE_DIR / "chroma_data")
COLLECTION_NAME = "hackathon_docs"

CHUNK_SIZE = 500
CHUNK_OVERLAP = 50

UPLOAD_DIR = str(BASE_DIR / "uploads")
ALLOWED_EXTENSIONS = {".pdf", ".docx", ".txt", ".csv", ".xlsx"}
'@
Set-Content -Path "$PROJECT_ROOT/backend/config.py" -Value $__config

# ===== main.py =====
$__mainpy = @'
from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from database.connection import engine, Base
from auth.routes import router as auth_router
from api.documents import router as docs_router
from api.chat import router as chat_router
from api.analytics import router as analytics_router

Base.metadata.create_all(bind=engine)

app = FastAPI(title="Hackathon RAG Application", version="1.0.0")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["http://localhost:3000", "http://localhost:5173"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.include_router(auth_router)
app.include_router(docs_router)
app.include_router(chat_router)
app.include_router(analytics_router)


@app.get("/")
def root():
    return {"message": "Hackathon RAG API is running!", "docs": "/docs"}


@app.get("/health")
def health_check():
    return {"status": "healthy", "version": "1.0.0"}
'@
Set-Content -Path "$PROJECT_ROOT/backend/main.py" -Value $__mainpy

# ===== database/__init__.py =====
Set-Content -Path "$PROJECT_ROOT/backend/database/__init__.py" -Value '' -Encoding utf8 -Force

# ===== database/connection.py =====
$__content = @'
from sqlalchemy import create_engine
from sqlalchemy.ext.declarative import declarative_base
from sqlalchemy.orm import sessionmaker
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import DATABASE_URL

engine = create_engine(DATABASE_URL, connect_args={"check_same_thread": False})
SessionLocal = sessionmaker(autocommit=False, autoflush=False, bind=engine)
Base = declarative_base()


def get_db():
    db = SessionLocal()
    try:
        yield db
    finally:
        db.close()
'@
Set-Content -Path "$PROJECT_ROOT/backend/database/connection.py" -Value $__content -Encoding utf8 -Force

# ===== database/models.py =====
$__content = @'
from sqlalchemy import Column, Integer, String, DateTime, Text, ForeignKey, Boolean
from sqlalchemy.orm import relationship
from datetime import datetime, timezone
from database.connection import Base


class User(Base):
    __tablename__ = "users"
    id = Column(Integer, primary_key=True, index=True)
    username = Column(String(50), unique=True, index=True, nullable=False)
    email = Column(String(100), unique=True, index=True, nullable=False)
    hashed_password = Column(String(255), nullable=False)
    is_active = Column(Boolean, default=True)
    role = Column(String(20), default="user")
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc))
    documents = relationship("Document", back_populates="owner")
    chats = relationship("ChatHistory", back_populates="user")


class Document(Base):
    __tablename__ = "documents"
    id = Column(Integer, primary_key=True, index=True)
    filename = Column(String(255), nullable=False)
    file_path = Column(String(500), nullable=False)
    file_type = Column(String(10))
    file_size = Column(Integer)
    chunk_count = Column(Integer, default=0)
    status = Column(String(20), default="uploaded")
    uploaded_at = Column(DateTime, default=lambda: datetime.now(timezone.utc))
    owner_id = Column(Integer, ForeignKey("users.id"))
    owner = relationship("User", back_populates="documents")


class ChatHistory(Base):
    __tablename__ = "chat_history"
    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"))
    query = Column(Text, nullable=False)
    response = Column(Text, nullable=False)
    sources = Column(Text)
    response_time = Column(Integer)
    feedback = Column(Integer, default=0)
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc))
    user = relationship("User", back_populates="chats")


class AnalyticsLog(Base):
    __tablename__ = "analytics_logs"
    id = Column(Integer, primary_key=True, index=True)
    event_type = Column(String(50))
    event_data = Column(Text)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=True)
    created_at = Column(DateTime, default=lambda: datetime.now(timezone.utc))
'@
Set-Content -Path "$PROJECT_ROOT/backend/database/models.py" -Value $__content -Encoding utf8 -Force

# ===== database/crud.py =====
$__content = @'
from sqlalchemy.orm import Session
from database.models import User, Document, ChatHistory, AnalyticsLog
from auth.utils import get_password_hash
import json


def create_user(db: Session, username: str, email: str, password: str):
    hashed = get_password_hash(password)
    user = User(username=username, email=email, hashed_password=hashed)
    db.add(user)
    db.commit()
    db.refresh(user)
    return user


def get_user_by_username(db: Session, username: str):
    return db.query(User).filter(User.username == username).first()


def get_user_by_email(db: Session, email: str):
    return db.query(User).filter(User.email == email).first()


def create_document(db: Session, filename: str, file_path: str,
                    file_type: str, file_size: int, owner_id: int):
    doc = Document(filename=filename, file_path=file_path,
                   file_type=file_type, file_size=file_size, owner_id=owner_id)
    db.add(doc)
    db.commit()
    db.refresh(doc)
    return doc


def get_user_documents(db: Session, user_id: int):
    return db.query(Document).filter(Document.owner_id == user_id).all()


def update_document_status(db: Session, doc_id: int, status: str, chunk_count: int = 0):
    doc = db.query(Document).filter(Document.id == doc_id).first()
    if doc:
        doc.status = status
        doc.chunk_count = chunk_count
        db.commit()
    return doc


def save_chat(db: Session, user_id: int, query: str, response: str,
              sources: list = None, response_time: int = 0):
    chat = ChatHistory(user_id=user_id, query=query, response=response,
                       sources=json.dumps(sources) if sources else None,
                       response_time=response_time)
    db.add(chat)
    db.commit()
    db.refresh(chat)
    return chat


def get_chat_history(db: Session, user_id: int, limit: int = 20):
    return db.query(ChatHistory).filter(ChatHistory.user_id == user_id)\
        .order_by(ChatHistory.created_at.desc()).limit(limit).all()


def log_event(db: Session, event_type: str, event_data: dict, user_id: int = None):
    log = AnalyticsLog(event_type=event_type, event_data=json.dumps(event_data), user_id=user_id)
    db.add(log)
    db.commit()
    return log


def get_analytics_summary(db: Session):
    return {
        "total_queries": db.query(ChatHistory).count(),
        "total_documents": db.query(Document).count(),
        "total_users": db.query(User).count()
    }
'@
Set-Content -Path "$PROJECT_ROOT/backend/database/crud.py" -Value $__content -Encoding utf8 -Force

# ===== auth/__init__.py =====
Set-Content -Path "$PROJECT_ROOT/backend/auth/__init__.py" -Value '' -Encoding utf8 -Force

# ===== auth/schemas.py =====
$__content = @'
from pydantic import BaseModel
from datetime import datetime


class UserCreate(BaseModel):
    username: str
    email: str
    password: str


class UserLogin(BaseModel):
    username: str
    password: str


class UserResponse(BaseModel):
    id: int
    username: str
    email: str
    role: str
    is_active: bool
    created_at: datetime

    class Config:
        from_attributes = True


class Token(BaseModel):
    access_token: str
    token_type: str = "bearer"
    user: UserResponse
'@
Set-Content -Path "$PROJECT_ROOT/backend/auth/schemas.py" -Value $__content -Encoding utf8 -Force

# ===== auth/utils.py =====
$__content = @'
from datetime import datetime, timedelta, timezone
from jose import JWTError, jwt
from passlib.context import CryptContext
from fastapi import Depends, HTTPException, status
from fastapi.security import OAuth2PasswordBearer
from sqlalchemy.orm import Session
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import SECRET_KEY, ALGORITHM, ACCESS_TOKEN_EXPIRE_MINUTES
from database.connection import get_db

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")
oauth2_scheme = OAuth2PasswordBearer(tokenUrl="/auth/login")


def get_password_hash(password: str) -> str:
    return pwd_context.hash(password)


def verify_password(plain_password: str, hashed_password: str) -> bool:
    return pwd_context.verify(plain_password, hashed_password)


def create_access_token(data: dict) -> str:
    to_encode = data.copy()
    expire = datetime.now(timezone.utc) + timedelta(minutes=ACCESS_TOKEN_EXPIRE_MINUTES)
    to_encode.update({"exp": expire})
    return jwt.encode(to_encode, SECRET_KEY, algorithm=ALGORITHM)


def get_current_user(token: str = Depends(oauth2_scheme), db: Session = Depends(get_db)):
    credentials_exception = HTTPException(
        status_code=status.HTTP_401_UNAUTHORIZED,
        detail="Could not validate credentials",
        headers={"WWW-Authenticate": "Bearer"},
    )
    try:
        payload = jwt.decode(token, SECRET_KEY, algorithms=[ALGORITHM])
        username: str = payload.get("sub")
        if username is None:
            raise credentials_exception
    except JWTError:
        raise credentials_exception

    from database.crud import get_user_by_username
    user = get_user_by_username(db, username=username)
    if user is None:
        raise credentials_exception
    return user
'@
Set-Content -Path "$PROJECT_ROOT/backend/auth/utils.py" -Value $__content -Encoding utf8 -Force

# ===== auth/routes.py =====
$__content = @'
from fastapi import APIRouter, Depends, HTTPException, status
from sqlalchemy.orm import Session
from database.connection import get_db
from database.crud import create_user, get_user_by_username, get_user_by_email
from auth.schemas import UserCreate, UserLogin, UserResponse, Token
from auth.utils import verify_password, create_access_token, get_current_user

router = APIRouter(prefix="/auth", tags=["Authentication"])


@router.post("/register", response_model=Token)
def register(user_data: UserCreate, db: Session = Depends(get_db)):
    if get_user_by_username(db, user_data.username):
        raise HTTPException(status_code=400, detail="Username already registered")
    if get_user_by_email(db, user_data.email):
        raise HTTPException(status_code=400, detail="Email already registered")
    user = create_user(db, user_data.username, user_data.email, user_data.password)
    access_token = create_access_token(data={"sub": user.username})
    return Token(access_token=access_token, user=UserResponse.model_validate(user))


@router.post("/login", response_model=Token)
def login(user_data: UserLogin, db: Session = Depends(get_db)):
    user = get_user_by_username(db, user_data.username)
    if not user or not verify_password(user_data.password, user.hashed_password):
        raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED,
                            detail="Incorrect username or password")
    access_token = create_access_token(data={"sub": user.username})
    return Token(access_token=access_token, user=UserResponse.model_validate(user))


@router.get("/me", response_model=UserResponse)
def get_me(current_user=Depends(get_current_user)):
    return UserResponse.model_validate(current_user)
'@
Set-Content -Path "$PROJECT_ROOT/backend/auth/routes.py" -Value $__content -Encoding utf8 -Force

# ===== dataset/__init__.py =====
Set-Content -Path "$PROJECT_ROOT/backend/dataset/__init__.py" -Value '' -Encoding utf8 -Force

# ===== dataset/loader.py =====
$__content = @'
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
'@
Set-Content -Path "$PROJECT_ROOT/backend/dataset/loader.py" -Value $__content -Encoding utf8 -Force

# ===== dataset/preprocessor.py =====
$__content = @'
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
'@
Set-Content -Path "$PROJECT_ROOT/backend/dataset/preprocessor.py" -Value $__content -Encoding utf8 -Force

# ===== dataset/chunker.py =====
$__content = @'
from langchain.text_splitter import RecursiveCharacterTextSplitter
from typing import List, Dict
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import CHUNK_SIZE, CHUNK_OVERLAP


def create_chunks(text: str, metadata: Dict = None) -> List[Dict]:
    text_splitter = RecursiveCharacterTextSplitter(
        chunk_size=CHUNK_SIZE, chunk_overlap=CHUNK_OVERLAP,
        length_function=len, separators=["\n\n", "\n", ". ", " ", ""]
    )
    chunks = text_splitter.split_text(text)
    return [{"content": chunk, "metadata": {"chunk_index": i, "total_chunks": len(chunks), **(metadata or {})}}
            for i, chunk in enumerate(chunks)]


def create_chunks_with_context(text: str, metadata: Dict = None) -> List[Dict]:
    base_chunks = create_chunks(text, metadata)
    enhanced = []
    for i, chunk in enumerate(base_chunks):
        prefix = ""
        if i > 0:
            prev = base_chunks[i-1]["content"]
            prefix = f"[Context: ...{prev[-100:]}]\n\n"
        enhanced.append({"content": prefix + chunk["content"],
                        "metadata": {**chunk["metadata"], "has_context": True}})
    return enhanced
'@
Set-Content -Path "$PROJECT_ROOT/backend/dataset/chunker.py" -Value $__content -Encoding utf8 -Force

# ===== vectorstore/__init__.py =====
Set-Content -Path "$PROJECT_ROOT/backend/vectorstore/__init__.py" -Value '' -Encoding utf8 -Force

# ===== vectorstore/embeddings.py =====
$__content = @'
from langchain_ollama import OllamaEmbeddings
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import OLLAMA_BASE_URL, EMBEDDING_MODEL


def get_embedding_function():
    return OllamaEmbeddings(model=EMBEDDING_MODEL, base_url=OLLAMA_BASE_URL)
'@
Set-Content -Path "$PROJECT_ROOT/backend/vectorstore/embeddings.py" -Value $__content -Encoding utf8 -Force

# ===== vectorstore/chroma_store.py =====
$__content = @'
from langchain_chroma import Chroma
from vectorstore.embeddings import get_embedding_function
from typing import List, Dict
import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import CHROMA_PERSIST_DIR, COLLECTION_NAME


class VectorStore:
    def __init__(self):
        self.embedding_function = get_embedding_function()
        self.vectorstore = Chroma(
            collection_name=COLLECTION_NAME,
            embedding_function=self.embedding_function,
            persist_directory=CHROMA_PERSIST_DIR
        )

    def add_documents(self, chunks: List[Dict]) -> int:
        texts = [c["content"] for c in chunks]
        metadatas = [c["metadata"] for c in chunks]
        ids = [f"{metadatas[i].get('filename', 'doc')}_{i}" for i in range(len(chunks))]
        self.vectorstore.add_texts(texts=texts, metadatas=metadatas, ids=ids)
        return len(chunks)

    def similarity_search(self, query: str, k: int = 5, filter_metadata: Dict = None) -> List[Dict]:
        if filter_metadata:
            results = self.vectorstore.similarity_search_with_score(query, k=k, filter=filter_metadata)
        else:
            results = self.vectorstore.similarity_search_with_score(query, k=k)
        return [{"content": doc.page_content, "metadata": doc.metadata,
                 "similarity_score": float(score)} for doc, score in results]

    def get_retriever(self, k: int = 5):
        return self.vectorstore.as_retriever(search_type="similarity", search_kwargs={"k": k})

    def delete_document(self, filename: str):
        collection = self.vectorstore._collection
        collection.delete(where={"filename": filename})

    def get_collection_stats(self) -> Dict:
        collection = self.vectorstore._collection
        return {"total_chunks": collection.count(), "collection_name": COLLECTION_NAME}


vector_store = VectorStore()
'@
Set-Content -Path "$PROJECT_ROOT/backend/vectorstore/chroma_store.py" -Value $__content -Encoding utf8 -Force

# ===== vectorstore/retriever.py =====
$__content = @'
from typing import List, Dict
from vectorstore.chroma_store import vector_store


def retrieve_with_reranking(query: str, k: int = 5, relevance_threshold: float = 1.5) -> List[Dict]:
    candidates = vector_store.similarity_search(query, k=k*2)
    relevant = [c for c in candidates if c["similarity_score"] <= relevance_threshold]
    if not relevant:
        relevant = candidates[:k]
    return relevant[:k]


def retrieve_with_context(query: str, k: int = 5) -> str:
    results = retrieve_with_reranking(query, k=k)
    if not results:
        return "No relevant documents found."
    parts = []
    for i, r in enumerate(results, 1):
        source = r["metadata"].get("filename", "Unknown")
        parts.append(f"[Source {i}: {source}]\n{r['content']}")
    return "\n\n---\n\n".join(parts)
'@
Set-Content -Path "$PROJECT_ROOT/backend/vectorstore/retriever.py" -Value $__content -Encoding utf8 -Force

# ===== rag/__init__.py =====
Set-Content -Path "$PROJECT_ROOT/backend/rag/__init__.py" -Value '' -Encoding utf8 -Force

# ===== rag/prompts.py =====
$__b64 = 'U1lTVEVNX1BST01QVCA9ICIiIllvdSBhcmUgYW4gaW50ZWxsaWdlbnQgQUkgYXNzaXN0YW50IHNwZWNpYWxpemVkIGluIGFuYWx5emluZyBkb2N1bWVudHMgYW5kIHByb3ZpZGQgYWNjdXJhdGVseSwgaGVscGZ1bCBhbnN3ZXJzIGJhc2VkIG9uIHRoZSBwcm92aWRlZCBjb250ZXh0LgoKUnVsZXM6Ci0gQW5zd2VyIE9OTFkgYmFzZWQgb24gdGhlIHByb3ZpZGVkIGNvbnRleHQgZG9jdW1lbnRzCi0gSWYgY29udGV4dCBkb2Vzbid0IGNvbnRhaW4gdGhlIGFuc3dlciwgY2xlYXJseSBzdGF0ZSB0aGF0Ci0gQ2l0ZSBzb3VyY2UgZG9jdW1lbnRzIGluIHlvdXIgYW5zd2VyCi0gQmUgY29uY2lzZSBidXQgdGhvcm91Z2gKLSBVc2UgYnVsbGV0IHBvaW50cyBmb3IgbGlzdHMKLSBORVZFUiBtYWtlIHVwIGluZm9ybWF0aW9uIG5vdCBpbiB0aGUgY29udGV4dAoiIiIKClJBR19QUk9NUFRfVEVNUExBVEUgPSAiIiJCYXNlZCBvbiB0aGUgZm9sbG93aW5nIGNvbnRleHQsIGFuc3dlciB0aGUgdXNlcidzIHF1ZXN0aW9uIGFjY3VyYXRlbHkuCgpDT05URVhUOgp7Y29udGV4dH0KCkNIQVQgSElTVE9SWToKe2NoYXRfaGlzdG9yeX0KClVTRVIgUVVFU1RJT046IHtxdWVzdGlvbn0KCklOU1RSVUNUSU9OUzoKLSBBbnN3ZXIgYmFzZWQgT05MWSBvbiB0aGUgY29udGV4dCBhYm92ZQotIElmIGNvbnRleHQgbGFja3MgaW5mbywgc2F5ICJJIGRvbid0IGhhdmUgZW5vdWdoIGluZm9ybWF0aW9uIGluIHRoZSB1cGxvYWRlZCBkb2N1bWVudHMuIgotIENpdGUgc291cmNlIGRvY3VtZW50cwotIEJlIHNwZWNpZmljIGFuZCBhY3Rpb25hYmxlCgpZT1VSIEFOU1dFUjoiIiIKClNVTU1BUllfUFJPTVBUID0gIiIiU3VtbWFyaXplIHRoZSBmb2xsb3dpbmcgZG9jdW1lbnQgY29uY2lzZWx5OgoxLiBLZXkgdG9waWNzIGNvdmVyZWQKMi4gSW1wb3J0YW50IGZpbmRpbmdzCjMuIE1haW4gY29uY2x1c2lvbnMKCkRPQ1VNRU5UOgp7Y29udGVudH0KClNVTU1BUlk6IiIiCgpBTkFMWVNJU19QUk9NUFQgPSAiIiJBbmFseXplIHRoZSBmb2xsb3dpbmcgZGF0YToKCkRBVEE6CntkYXRhfQoKUVVFU1RJT046IHtxdWVzdGlvbn0KClByb3ZpZGU6CjEuIEtleSBvYnNlcnZhdGlvbnMKMi4gUGF0dGVybnMvdHJlbmRzCjMuIFJlY29tbWVuZGF0aW9ucwo0LiBSaXNrcy9jb25jZXJucwoKQU5BTFlyczoiIiIK' 
$__content = [System.Text.Encoding]::Utf8.GetString([System.Convert]::FromBase64String($__b64))
Set-Content -Path "$PROJECT_ROOT/backend/rag/prompts.py" -Value $__content -Encoding utf8 -Force

# ===== rag/chain.py =====
$__content = @'
from langchain_ollama import ChatOllama
from langchain.prompts import ChatPromptTemplate
from vectorstore.retriever import retrieve_with_context
from rag.prompts import RAG_PROMPT_TEMPLATE, SUMMARY_PROMPT, ANALYSIS_PROMPT
import time, re, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import OLLAMA_BASE_URL, LLM_MODEL


class RAGChain:
    def __init__(self):
        self.llm = ChatOllama(
            model=LLM_MODEL, base_url=OLLAMA_BASE_URL,
            temperature=0.3, num_predict=1024
        )
        self.prompt = ChatPromptTemplate.from_template(RAG_PROMPT_TEMPLATE)

    def query(self, question: str, chat_history: str = "") -> dict:
        start_time = time.time()
        context = retrieve_with_context(question, k=5)
        formatted = self.prompt.format(
            context=context, chat_history=chat_history or "No previous conversation.",
            question=question
        )
        response = self.llm.invoke(formatted)
        response_time = int((time.time() - start_time) * 1000)
        sources = list(set(re.findall(r'\[Source \d+: (.+?)\]', context)))
        return {"answer": response.content, "sources": sources,
                "response_time_ms": response_time, "context_used": context[:500]}

    def summarize(self, content: str) -> str:
        prompt = SUMMARY_PROMPT.format(content=content[:3000])
        return self.llm.invoke(prompt).content

    def analyze(self, data: str, question: str) -> str:
        prompt = ANALYSIS_PROMPT.format(data=data[:3000], question=question)
        return self.llm.invoke(prompt).content


rag_chain = RAGChain()
'@
Set-Content -Path "$PROJECT_ROOT/backend/rag/chain.py" -Value $__content -Encoding utf8 -Force

# ===== rag/response_generator.py =====
$__content = @'
from rag.chain import rag_chain


def generate_response(question: str, user_id: int, chat_history: str = "") -> dict:
    try:
        result = rag_chain.query(question, chat_history)
        return {"success": True, "answer": result["answer"], "sources": result["sources"],
                "response_time_ms": result["response_time_ms"],
                "metadata": {"model": "gemma-3-4b-it", "method": "rag_with_reranking"}}
    except Exception as e:
        return {"success": False, "answer": f"Error: {str(e)}", "sources": [],
                "response_time_ms": 0, "metadata": {"error": str(e)}}
'@
Set-Content -Path "$PROJECT_ROOT/backend/rag/response_generator.py" -Value $__content -Encoding utf8 -Force

# ===== agents/__init__.py =====
Set-Content -Path "$PROJECT_ROOT/backend/agents/__init__.py" -Value '' -Encoding utf8 -Force

# ===== agents/tools.py =====
$__content = @'
from langchain.tools import tool
from vectorstore.chroma_store import vector_store
from vectorstore.retriever import retrieve_with_context
from rag.chain import rag_chain


@tool
def search_documents(query: str) -> str:
    """Search uploaded documents for relevant information. Use for finding specific facts."""
    results = vector_store.similarity_search(query, k=5)
    if not results:
        return "No relevant documents found."
    output = "Found relevant information:\n\n"
    for i, r in enumerate(results, 1):
        source = r["metadata"].get("filename", "Unknown")
        output += f"[{i}] From '{source}':\n{r['content'][:300]}\n\n"
    return output


@tool
def summarize_document(filename: str) -> str:
    """Generate a summary of a specific document. Input: filename."""
    results = vector_store.similarity_search("summarize", k=10,
                                             filter_metadata={"filename": filename})
    if not results:
        return f"Document '{filename}' not found."
    content = "\n".join([r["content"] for r in results])
    return f"Summary of '{filename}':\n\n{rag_chain.summarize(content)}"


@tool
def analyze_data(question: str) -> str:
    """Analyze data from documents for trends, patterns, or comparisons."""
    context = retrieve_with_context(question, k=7)
    return rag_chain.analyze(context, question)


@tool
def get_document_list(query: str = "all") -> str:
    """Get info about documents in the knowledge base."""
    stats = vector_store.get_collection_stats()
    return f"Knowledge base: {stats['total_chunks']} chunks stored."


@tool
def compare_information(query: str) -> str:
    """Compare information from multiple sources. Use for vs/difference questions."""
    context = retrieve_with_context(query, k=8)
    prompt = f"Compare based on:\n{context}\n\nRequest: {query}\n\nProvide similarities, differences, observations."
    return rag_chain.llm.invoke(prompt).content


def get_tools():
    return [search_documents, summarize_document, analyze_data,
            get_document_list, compare_information]
'@
Set-Content -Path "$PROJECT_ROOT/backend/agents/tools.py" -Value $__content -Encoding utf8 -Force

# ===== agents/react_agent.py =====
$__content = @'
from langchain_ollama import ChatOllama
from langchain.agents import AgentExecutor, create_react_agent
from langchain.prompts import PromptTemplate
from agents.tools import get_tools
import time, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import OLLAMA_BASE_URL, LLM_MODEL

REACT_PROMPT = """You are an intelligent AI assistant with access to tools.

You have access to the following tools:
{tools}

Tool names: {tool_names}

Use this format:

Question: the input question
Thought: think about what to do
Action: one of [{tool_names}]
Action Input: input to the action
Observation: result of the action
... (repeat as needed)
Thought: I now know the final answer
Final Answer: the final answer

Important: Always use tools before answering. Be thorough and cite sources.

Begin!

Question: {input}
Thought: {agent_scratchpad}"""


class SmartAgent:
    def __init__(self):
        self.llm = ChatOllama(model=LLM_MODEL, base_url=OLLAMA_BASE_URL,
                              temperature=0.4, num_predict=2048)
        self.tools = get_tools()
        self.prompt = PromptTemplate.from_template(REACT_PROMPT)
        self.agent = create_react_agent(llm=self.llm, tools=self.tools, prompt=self.prompt)
        self.agent_executor = AgentExecutor(
            agent=self.agent, tools=self.tools, verbose=True,
            handle_parsing_errors=True, max_iterations=5,
            return_intermediate_steps=True
        )

    def run(self, question: str) -> dict:
        start_time = time.time()
        try:
            result = self.agent_executor.invoke({"input": question})
            response_time = int((time.time() - start_time) * 1000)
            steps = []
            for step in result.get("intermediate_steps", []):
                action, observation = step
                steps.append({"tool": action.tool, "input": action.tool_input,
                             "output": str(observation)[:200]})
            return {"success": True, "answer": result["output"],
                    "reasoning_steps": steps, "response_time_ms": response_time}
        except Exception as e:
            return {"success": False, "answer": f"Agent error: {str(e)}",
                    "reasoning_steps": [], "response_time_ms": int((time.time() - start_time) * 1000)}


smart_agent = SmartAgent()
'@
Set-Content -Path "$PROJECT_ROOT/backend/agents/react_agent.py" -Value $__content -Encoding utf8 -Force

# ===== api/__init__.py =====
Set-Content -Path "$PROJECT_ROOT/backend/api/__init__.py" -Value '' -Encoding utf8 -Force

# ===== api/documents.py =====
$__content = @'
from fastapi import APIRouter, Depends, UploadFile, File, HTTPException
from sqlalchemy.orm import Session
from database.connection import get_db
from database.crud import create_document, update_document_status, get_user_documents
from auth.utils import get_current_user
from dataset.loader import load_document
from dataset.preprocessor import clean_text
from dataset.chunker import create_chunks_with_context
from vectorstore.chroma_store import vector_store
import os, shutil, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import UPLOAD_DIR, ALLOWED_EXTENSIONS

router = APIRouter(prefix="/documents", tags=["Documents"])


@router.post("/upload")
async def upload_document(file: UploadFile = File(...), db: Session = Depends(get_db),
                          current_user=Depends(get_current_user)):
    ext = Path(file.filename).suffix.lower()
    if ext not in ALLOWED_EXTENSIONS:
        raise HTTPException(status_code=400, detail=f"File type {ext} not supported.")

    file_path = os.path.join(UPLOAD_DIR, file.filename)
    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    doc = create_document(db=db, filename=file.filename, file_path=file_path,
                          file_type=ext.replace(".", ""), file_size=os.path.getsize(file_path),
                          owner_id=current_user.id)
    try:
        doc_data = load_document(file_path)
        cleaned = clean_text(doc_data["content"])
        chunks = create_chunks_with_context(cleaned, metadata={
            "filename": file.filename, "file_type": doc_data["file_type"],
            "doc_id": doc.id, "owner_id": current_user.id
        })
        num_chunks = vector_store.add_documents(chunks)
        update_document_status(db, doc.id, "ready", num_chunks)
        return {"message": "Document processed successfully", "document_id": doc.id,
                "filename": file.filename, "chunks_created": num_chunks, "status": "ready"}
    except Exception as e:
        update_document_status(db, doc.id, "error")
        raise HTTPException(status_code=500, detail=f"Processing error: {str(e)}")


@router.get("/list")
def list_documents(db: Session = Depends(get_db), current_user=Depends(get_current_user)):
    docs = get_user_documents(db, current_user.id)
    return {"documents": [{"id": d.id, "filename": d.filename, "file_type": d.file_type,
                           "file_size": d.file_size, "chunk_count": d.chunk_count,
                           "status": d.status, "uploaded_at": d.uploaded_at.isoformat()} for d in docs]}


@router.delete("/{doc_id}")
def delete_document(doc_id: int, db: Session = Depends(get_db),
                    current_user=Depends(get_current_user)):
    from database.models import Document
    doc = db.query(Document).filter(Document.id == doc_id, Document.owner_id == current_user.id).first()
    if not doc:
        raise HTTPException(status_code=404, detail="Document not found")
    vector_store.delete_document(doc.filename)
    if os.path.exists(doc.file_path):
        os.remove(doc.file_path)
    db.delete(doc)
    db.commit()
    return {"message": f"Document '{doc.filename}' deleted"}
'@
Set-Content -Path "$PROJECT_ROOT/backend/api/documents.py" -Value $__content -Encoding utf8 -Force

# ===== api/chat.py =====
$__content = @'
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from pydantic import BaseModel
from database.connection import get_db
from database.crud import save_chat, get_chat_history, log_event
from auth.utils import get_current_user
from rag.response_generator import generate_response
from agents.react_agent import smart_agent

router = APIRouter(prefix="/chat", tags=["Chat"])


class ChatRequest(BaseModel):
    question: str
    mode: str = "rag"


class ChatResponse(BaseModel):
    answer: str
    sources: list = []
    response_time_ms: int = 0
    reasoning_steps: list = []


@router.post("/ask", response_model=ChatResponse)
def ask_question(request: ChatRequest, db: Session = Depends(get_db),
                 current_user=Depends(get_current_user)):
    recent = get_chat_history(db, current_user.id, limit=5)
    history = "\n".join([f"User: {c.query}\nAI: {c.response}" for c in reversed(recent)])

    if request.mode == "agent":
        result = smart_agent.run(request.question)
        answer, sources, reasoning = result["answer"], [], result.get("reasoning_steps", [])
        response_time = result["response_time_ms"]
    else:
        result = generate_response(request.question, current_user.id, history)
        answer, sources, reasoning = result["answer"], result["sources"], []
        response_time = result["response_time_ms"]

    save_chat(db, current_user.id, request.question, answer, sources, response_time)
    log_event(db, "query", {"mode": request.mode, "time_ms": response_time}, current_user.id)

    return ChatResponse(answer=answer, sources=sources,
                       response_time_ms=response_time, reasoning_steps=reasoning)


@router.get("/history")
def get_history(db: Session = Depends(get_db), current_user=Depends(get_current_user)):
    chats = get_chat_history(db, current_user.id, limit=50)
    return {"history": [{"id": c.id, "query": c.query, "response": c.response,
                         "response_time": c.response_time,
                         "created_at": c.created_at.isoformat()} for c in chats]}
'@
Set-Content -Path "$PROJECT_ROOT/backend/api/chat.py" -Value $__content -Encoding utf8 -Force

# ===== api/analytics.py =====
$__content = @'
from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from database.connection import get_db
from database.crud import get_analytics_summary
from auth.utils import get_current_user
from vectorstore.chroma_store import vector_store

router = APIRouter(prefix="/analytics", tags=["Analytics"])


@router.get("/summary")
def get_summary(db: Session = Depends(get_db), current_user=Depends(get_current_user)):
    db_stats = get_analytics_summary(db)
    vector_stats = vector_store.get_collection_stats()
    return {**db_stats, **vector_stats}
'@
Set-Content -Path "$PROJECT_ROOT/backend/api/analytics.py" -Value $__content -Encoding utf8 -Force

Write-Host "  OK All backend files created (30 files)" -ForegroundColor Green

# ═══════════════════════════════════════════════════════════════════════════════
# [3/5] FRONTEND FILES
# ═══════════════════════════════════════════════════════════════════════════════
Write-Host "`n[3/5] Creating frontend files..." -ForegroundColor Yellow

# ===== package.json =====
$__content = @'
{
    "name": "hackathon-rag-frontend",
    "version": "1.0.0",
    "private": true,
    "dependencies": {
        "react": "^18.2.0",
        "react-dom": "^18.2.0",
        "react-router-dom": "^6.20.0",
        "axios": "^1.6.2",
        "react-markdown": "^9.0.1",
        "react-scripts": "5.0.1"
    },
    "scripts": {
        "start": "react-scripts start",
        "build": "react-scripts build"
    },
    "browserslist": {
        "production": [">0.2%", "not dead", "not op_mini all"],
        "development": ["last 1 chrome version", "last 1 firefox version"]
    }
}
'@
Set-Content -Path "$PROJECT_ROOT/frontend/package.json" -Value $__content -Encoding utf8 -Force

# ===== public/index.html =====
$__content = @'
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="utf-8" />
    <meta name="viewport" content="width=device-width, initial-scale=1" />
    <title>RAG Assistant</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; }
    </style>
</head>
<body>
    <div id="root"></div>
</body>
</html>
'@
Set-Content -Path "$PROJECT_ROOT/frontend/public/index.html" -Value $__content -Encoding utf8 -Force

# ===== src/index.jsx =====
$__content = @'
import React from 'react';
import ReactDOM from 'react-dom/client';
import App from './App';

const root = ReactDOM.createRoot(document.getElementById('root'));
root.render(<React.StrictMode><App /></React.StrictMode>);
'@
Set-Content -Path "$PROJECT_ROOT/frontend/src/index.jsx" -Value $__content -Encoding utf8 -Force

# ===== src/services/api.js =====
$__content = @'
import axios from 'axios';

const API_BASE = 'http://localhost:8000';
const api = axios.create({ baseURL: API_BASE });

api.interceptors.request.use((config) => {
    const token = localStorage.getItem('token');
    if (token) config.headers.Authorization = `Bearer `+token;
    return config;
});

export const authAPI = {
    register: (data) => api.post('/auth/register', data),
    login: (data) => api.post('/auth/login', data),
    getMe: () => api.get('/auth/me'),
};

export const docsAPI = {
    upload: (file) => {
        const formData = new FormData();
        formData.append('file', file);
        return api.post('/documents/upload', formData, {
            headers: { 'Content-Type': 'multipart/form-data' }
        });
    },
    list: () => api.get('/documents/list'),
    remove: (id) => api.delete('/documents/'+id),
};

export const chatAPI = {
    ask: (question, mode) => api.post('/chat/ask', { question, mode: mode || 'rag' }),
    history: () => api.get('/chat/history'),
};

export const analyticsAPI = {
    summary: () => api.get('/analytics/summary'),
};

export default api;
'@
Set-Content -Path "$PROJECT_ROOT/frontend/src/services/api.js" -Value $__content -Encoding utf8 -Force

# ===== src/context/AuthContext.jsx =====
$__content = @'
import React, { createContext, useState, useContext, useEffect } from 'react';
import { authAPI } from '../services/api';

const AuthContext = createContext(null);

export const AuthProvider = ({ children }) => {
    const [user, setUser] = useState(null);
    const [loading, setLoading] = useState(true);

    useEffect(() => {
        const token = localStorage.getItem('token');
        if (token) {
            authAPI.getMe().then(res => setUser(res.data)).catch(() => {
                localStorage.removeItem('token');
            }).finally(() => setLoading(false));
        } else {
            setLoading(false);
        }
    }, []);

    const login = async (username, password) => {
        const res = await authAPI.login({ username, password });
        localStorage.setItem('token', res.data.access_token);
        setUser(res.data.user);
        return res.data;
    };

    const register = async (username, email, password) => {
        const res = await authAPI.register({ username, email, password });
        localStorage.setItem('token', res.data.access_token);
        setUser(res.data.user);
        return res.data;
    };

    const logout = () => {
        localStorage.removeItem('token');
        setUser(null);
    };

    return (
        <AuthContext.Provider value={{ user, login, register, logout, loading }}>
            {children}
        </AuthContext.Provider>
    );
};

export const useAuth = () => useContext(AuthContext);
'@
Set-Content -Path "$PROJECT_ROOT/frontend/src/context/AuthContext.jsx" -Value $__content -Encoding utf8 -Force

# ===== src/components/Login.jsx =====
$__content = @'
import React, { useState } from 'react';
import { useAuth } from '../context/AuthContext';
import { useNavigate, Link } from 'react-router-dom';

export default function Login() {
    const [username, setUsername] = useState('');
    const [password, setPassword] = useState('');
    const [error, setError] = useState('');
    const { login } = useAuth();
    const navigate = useNavigate();

    const handleSubmit = async (e) => {
        e.preventDefault();
        try {
            await login(username, password);
            navigate('/chat');
        } catch (err) {
            setError(err.response?.data?.detail || 'Login failed');
        }
    };

    return (
        <div style={{ maxWidth: 400, margin: '100px auto', padding: 30, borderRadius: 12, boxShadow: '0 4px 20px rgba(0,0,0,0.1)' }}>
            <h2 style={{ textAlign: 'center', marginBottom: 20 }}>Login</h2>
            {error && <p style={{ color: 'red', textAlign: 'center' }}>{error}</p>}
            <form onSubmit={handleSubmit}>
                <input type="text" placeholder="Username" value={username}
                    onChange={e => setUsername(e.target.value)}
                    style={{ width: '100%', padding: 12, marginBottom: 12, borderRadius: 6, border: '1px solid #ddd', fontSize: 14 }} />
                <input type="password" placeholder="Password" value={password}
                    onChange={e => setPassword(e.target.value)}
                    style={{ width: '100%', padding: 12, marginBottom: 12, borderRadius: 6, border: '1px solid #ddd', fontSize: 14 }} />
                <button type="submit" style={{ width: '100%', padding: 12, background: '#4CAF50', color: 'white', border: 'none', borderRadius: 6, fontSize: 16, cursor: 'pointer' }}>
                    Login
                </button>
            </form>
            <p style={{ textAlign: 'center', marginTop: 15 }}>No account? <Link to="/register">Register</Link></p>
        </div>
    );
}
'@
Set-Content -Path "$PROJECT_ROOT/frontend/src/components/Login.jsx" -Value $__content -Encoding utf8 -Force

# ===== src/components/Register.jsx =====
$__content = @'
import React, { useState } from 'react';
import { useAuth } from '../context/AuthContext';
import { useNavigate, Link } from 'react-router-dom';

export default function Register() {
    const [username, setUsername] = useState('');
    const [email, setEmail] = useState('');
    const [password, setPassword] = useState('');
    const [error, setError] = useState('');
    const { register } = useAuth();
    const navigate = useNavigate();

    const handleSubmit = async (e) => {
        e.preventDefault();
        try {
            await register(username, email, password);
            navigate('/chat');
        } catch (err) {
            setError(err.response?.data?.detail || 'Registration failed');
        }
    };

    return (
        <div style={{ maxWidth: 400, margin: '100px auto', padding: 30, borderRadius: 12, boxShadow: '0 4px 20px rgba(0,0,0,0.1)' }}>
            <h2 style={{ textAlign: 'center', marginBottom: 20 }}>Register</h2>
            {error && <p style={{ color: 'red', textAlign: 'center' }}>{error}</p>}
            <form onSubmit={handleSubmit}>
                <input type="text" placeholder="Username" value={username}
                    onChange={e => setUsername(e.target.value)}
                    style={{ width: '100%', padding: 12, marginBottom: 12, borderRadius: 6, border: '1px solid #ddd', fontSize: 14 }} />
                <input type="email" placeholder="Email" value={email}
                    onChange={e => setEmail(e.target.value)}
                    style={{ width: '100%', padding: 12, marginBottom: 12, borderRadius: 6, border: '1px solid #ddd', fontSize: 14 }} />
                <input type="password" placeholder="Password" value={password}
                    onChange={e => setPassword(e.target.value)}
                    style={{ width: '100%', padding: 12, marginBottom: 12, borderRadius: 6, border: '1px solid #ddd', fontSize: 14 }} />
                <button type="submit" style={{ width: '100%', padding: 12, background: '#2196F3', color: 'white', border: 'none', borderRadius: 6, fontSize: 16, cursor: 'pointer' }}>
                    Register
                </button>
            </form>
            <p style={{ textAlign: 'center', marginTop: 15 }}>Have an account? <Link to="/login">Login</Link></p>
        </div>
    );
}
'@
Set-Content -Path "$PROJECT_ROOT/frontend/src/components/Register.jsx" -Value $__content -Encoding utf8 -Force

# ===== src/components/Navbar.jsx =====
$__content = @'
import React from 'react';
import { Link, useNavigate } from 'react-router-dom';
import { useAuth } from '../context/AuthContext';

export default function Navbar() {
    const { user, logout } = useAuth();
    const navigate = useNavigate();

    const handleLogout = () => { logout(); navigate('/login'); };

    const navStyle = { display: 'flex', justifyContent: 'space-between', alignItems: 'center', padding: '12px 24px', background: '#1a1a2e', color: 'white' };
    const linkStyle = { color: 'white', textDecoration: 'none', marginLeft: 20 };

    return (
        <nav style={navStyle}>
            <h3 style={{ margin: 0 }}>RAG Assistant</h3>
            <div style={{ display: 'flex', alignItems: 'center' }}>
                {user ? (
                    <>
                        <Link to="/chat" style={linkStyle}>Chat</Link>
                        <Link to="/upload" style={linkStyle}>Upload</Link>
                        <Link to="/dashboard" style={linkStyle}>Dashboard</Link>
                        <span style={{ marginLeft: 20 }}>Hi, {user.username}</span>
                        <button onClick={handleLogout} style={{ marginLeft: 15, background: '#e74c3c', color: 'white', border: 'none', padding: '6px 12px', borderRadius: 4, cursor: 'pointer' }}>Logout</button>
                    </>
                ) : (
                    <>
                        <Link to="/login" style={linkStyle}>Login</Link>
                        <Link to="/register" style={linkStyle}>Register</Link>
                    </>
                )}
            </div>
        </nav>
    );
}
'@
Set-Content -Path "$PROJECT_ROOT/frontend/src/components/Navbar.jsx" -Value $__content -Encoding utf8 -Force

# ===== src/components/ChatInterface.jsx =====
$__content = @'
import React, { useState, useRef, useEffect } from 'react';
import { chatAPI } from '../services/api';
import ReactMarkdown from 'react-markdown';

export default function ChatInterface() {
    const [messages, setMessages] = useState([]);
    const [input, setInput] = useState('');
    const [loading, setLoading] = useState(false);
    const [mode, setMode] = useState('rag');
    const messagesEnd = useRef(null);

    useEffect(() => { messagesEnd.current?.scrollIntoView({ behavior: 'smooth' }); }, [messages]);

    const sendMessage = async (e) => {
        e.preventDefault();
        if (!input.trim()) return;
        const userMsg = { role: 'user', content: input };
        setMessages(prev => [...prev, userMsg]);
        setInput('');
        setLoading(true);
        try {
            const res = await chatAPI.ask(input, mode);
            const aiMsg = { role: 'assistant', content: res.data.answer,
                sources: res.data.sources, time: res.data.response_time_ms,
                steps: res.data.reasoning_steps };
            setMessages(prev => [...prev, aiMsg]);
        } catch (err) {
            setMessages(prev => [...prev, { role: 'assistant', content: 'Error: Could not get response.' }]);
        }
        setLoading(false);
    };

    return (
        <div style={{ maxWidth: 850, margin: '20px auto', padding: 20 }}>
            <div style={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', marginBottom: 15 }}>
                <h2>Chat</h2>
                <select value={mode} onChange={e => setMode(e.target.value)} style={{ padding: 8, borderRadius: 6 }}>
                    <option value="rag">RAG Mode (Fast)</option>
                    <option value="agent">Agent Mode (Smart)</option>
                </select>
            </div>
            <div style={{ height: 500, overflowY: 'auto', border: '1px solid #e0e0e0', borderRadius: 12, padding: 20, background: '#fafafa' }}>
                {messages.length === 0 && <p style={{ textAlign: 'center', color: '#999', marginTop: 200 }}>Upload documents and start asking questions!</p>}
                {messages.map((msg, i) => (
                    <div key={i} style={{ marginBottom: 15, textAlign: msg.role === 'user' ? 'right' : 'left' }}>
                        <div style={{ display: 'inline-block', maxWidth: '75%', padding: 12, borderRadius: 12,
                            background: msg.role === 'user' ? '#4CAF50' : '#ffffff',
                            color: msg.role === 'user' ? 'white' : '#333',
                            border: msg.role === 'assistant' ? '1px solid #e0e0e0' : 'none',
                            boxShadow: '0 1px 3px rgba(0,0,0,0.1)' }}>
                            {msg.role === 'assistant' ? <ReactMarkdown>{msg.content}</ReactMarkdown> : <p style={{margin:0}}>{msg.content}</p>}
                            {msg.sources && msg.sources.length > 0 && (
                                <div style={{ fontSize: 11, color: '#666', marginTop: 8, borderTop: '1px solid #eee', paddingTop: 5 }}>
                                    Sources: {msg.sources.join(', ')}
                                </div>
                            )}
                            {msg.time && <div style={{ fontSize: 11, color: '#999', marginTop: 3 }}>{msg.time}ms</div>}
                            {msg.steps && msg.steps.length > 0 && (
                                <details style={{ fontSize: 11, marginTop: 5 }}>
                                    <summary style={{ cursor: 'pointer', color: '#666' }}>Agent Reasoning ({msg.steps.length} steps)</summary>
                                    {msg.steps.map((s, j) => <div key={j} style={{ marginTop: 3 }}><b>{s.tool}</b>: {s.output.substring(0, 100)}...</div>)}
                                </details>
                            )}
                        </div>
                    </div>
                ))}
                {loading && <div style={{ textAlign: 'center', color: '#999', padding: 20 }}>Thinking...</div>}
                <div ref={messagesEnd} />
            </div>
            <form onSubmit={sendMessage} style={{ display: 'flex', marginTop: 12, gap: 10 }}>
                <input value={input} onChange={e => setInput(e.target.value)}
                    placeholder="Ask a question about your documents..."
                    style={{ flex: 1, padding: 14, borderRadius: 8, border: '1px solid #ddd', fontSize: 14 }} />
                <button type="submit" disabled={loading}
                    style={{ padding: '14px 28px', background: loading ? '#ccc' : '#4CAF50', color: 'white', border: 'none', borderRadius: 8, fontSize: 14, cursor: loading ? 'not-allowed' : 'pointer' }}>
                    Send
                </button>
            </form>
        </div>
    );
}
'@
Set-Content -Path "$PROJECT_ROOT/frontend/src/components/ChatInterface.jsx" -Value $__content -Encoding utf8 -Force


# ===== src/components/FileUpload.jsx (COMPLETE) =====
$__content = @'
import React, { useState, useEffect } from 'react';
import { docsAPI } from '../services/api';

export default function FileUpload() {
    const [documents, setDocuments] = useState([]);
    const [uploading, setUploading] = useState(false);
    const [message, setMessage] = useState('');

    useEffect(() => { loadDocs(); }, []);

    const loadDocs = async () => {
        try {
            const res = await docsAPI.list();
            setDocuments(res.data.documents);
        } catch (err) { console.error(err); }
    };

    const handleUpload = async (e) => {
        const file = e.target.files[0];
        if (!file) return;
        setUploading(true);
        setMessage('');
        try {
            const res = await docsAPI.upload(file);
            setMessage('Uploaded: ' + res.data.filename + ' (' + res.data.chunks_created + ' chunks created)');
            loadDocs();
        } catch (err) {
            setMessage('Error: ' + (err.response?.data?.detail || 'Upload failed'));
        }
        setUploading(false);
    };

    const handleDelete = async (id) => {
        if (!window.confirm('Delete this document?')) return;
        try {
            await docsAPI.remove(id);
            setMessage('Document deleted');
            loadDocs();
        } catch (err) { setMessage('Delete failed'); }
    };

    const formatSize = (bytes) => {
        if (bytes < 1024) return bytes + ' B';
        if (bytes < 1048576) return (bytes / 1024).toFixed(1) + ' KB';
        return (bytes / 1048576).toFixed(1) + ' MB';
    };

    return (
        <div style={{ maxWidth: 700, margin: '20px auto', padding: 20 }}>
            <h2>Document Management</h2>

            <div style={{ border: '2px dashed #ccc', borderRadius: 12, padding: 40, textAlign: 'center', marginBottom: 20, background: '#fafafa' }}>
                <p style={{ marginBottom: 10, color: '#666' }}>Upload PDF, DOCX, TXT, CSV, or XLSX files</p>
                <input type="file" onChange={handleUpload} disabled={uploading}
                    accept=".pdf,.docx,.txt,.csv,.xlsx"
                    style={{ fontSize: 14 }} />
                {uploading && <p style={{ marginTop: 10, color: '#2196F3' }}>Processing document...</p>}
            </div>

            {message && <div style={{ padding: 12, borderRadius: 6, marginBottom: 15,
                background: message.startsWith('Error') ? '#ffebee' : '#e8f5e9',
                color: message.startsWith('Error') ? '#c62828' : '#2e7d32' }}>{message}</div>}

            <h3 style={{ marginBottom: 10 }}>Uploaded Documents ({documents.length})</h3>
            {documents.length === 0 ? (
                <p style={{ color: '#999' }}>No documents uploaded yet.</p>
            ) : (
                <table style={{ width: '100%', borderCollapse: 'collapse' }}>
                    <thead>
                        <tr style={{ background: '#f5f5f5' }}>
                            <th style={{ padding: 10, textAlign: 'left', borderBottom: '1px solid #ddd' }}>File</th>
                            <th style={{ padding: 10, textAlign: 'left', borderBottom: '1px solid #ddd' }}>Type</th>
                            <th style={{ padding: 10, textAlign: 'left', borderBottom: '1px solid #ddd' }}>Size</th>
                            <th style={{ padding: 10, textAlign: 'left', borderBottom: '1px solid #ddd' }}>Chunks</th>
                            <th style={{ padding: 10, textAlign: 'left', borderBottom: '1px solid #ddd' }}>Status</th>
                            <th style={{ padding: 10, textAlign: 'left', borderBottom: '1px solid #ddd' }}>Action</th>
                        </tr>
                    </thead>
                    <tbody>
                        {documents.map(doc => (
                            <tr key={doc.id}>
                                <td style={{ padding: 10, borderBottom: '1px solid #eee' }}>{doc.filename}</td>
                                <td style={{ padding: 10, borderBottom: '1px solid #eee' }}>{doc.file_type.toUpperCase()}</td>
                                <td style={{ padding: 10, borderBottom: '1px solid #eee' }}>{formatSize(doc.file_size)}</td>
                                <td style={{ padding: 10, borderBottom: '1px solid #eee' }}>{doc.chunk_count}</td>
                                <td style={{ padding: 10, borderBottom: '1px solid #eee' }}>
                                    <span style={{ padding: '2px 8px', borderRadius: 4, fontSize: 12,
                                        background: doc.status === 'ready' ? '#e8f5e9' : '#fff3e0',
                                        color: doc.status === 'ready' ? '#2e7d32' : '#e65100' }}>
                                        {doc.status}
                                    </span>
                                </td>
                                <td style={{ padding: 10, borderBottom: '1px solid #eee' }}>
                                    <button onClick={() => handleDelete(doc.id)}
                                        style={{ background: '#e74c3c', color: 'white', border: 'none', padding: '4px 10px', borderRadius: 4, cursor: 'pointer', fontSize: 12 }}>
                                        Delete
                                    </button>
                                </td>
                            </tr>
                        ))}
                    </tbody>
                </table>
            )}
        </div>
    );
}
'@
Set-Content -Path "$PROJECT_ROOT/frontend/src/components/FileUpload.jsx" -Value $__content -Encoding utf8 -Force

# ===== src/components/Dashboard.jsx =====
$__content = @'
import React, { useState, useEffect } from 'react';
import { analyticsAPI, chatAPI } from '../services/api';

export default function Dashboard() {
    const [stats, setStats] = useState(null);
    const [recentChats, setRecentChats] = useState([]);

    useEffect(() => {
        analyticsAPI.summary().then(res => setStats(res.data)).catch(console.error);
        chatAPI.history().then(res => setRecentChats(res.data.history?.slice(0, 10) || [])).catch(console.error);
    }, []);

    const StatCard = ({ label, value, color }) => (
        <div style={{ flex: 1, padding: 20, borderRadius: 12, background: color, color: 'white', textAlign: 'center', minWidth: 150 }}>
            <div style={{ fontSize: 32, fontWeight: 'bold' }}>{value}</div>
            <div style={{ fontSize: 14, marginTop: 5, opacity: 0.9 }}>{label}</div>
        </div>
    );

    return (
        <div style={{ maxWidth: 800, margin: '20px auto', padding: 20 }}>
            <h2>Dashboard</h2>

            {stats && (
                <div style={{ display: 'flex', gap: 15, marginTop: 20, marginBottom: 30, flexWrap: 'wrap' }}>
                    <StatCard label="Total Queries" value={stats.total_queries} color="#4CAF50" />
                    <StatCard label="Documents" value={stats.total_documents} color="#2196F3" />
                    <StatCard label="Users" value={stats.total_users} color="#9C27B0" />
                    <StatCard label="Vector Chunks" value={stats.total_chunks} color="#FF9800" />
                </div>
            )}

            <h3 style={{ marginBottom: 10 }}>Recent Conversations</h3>
            {recentChats.length === 0 ? (
                <p style={{ color: '#999' }}>No conversations yet.</p>
            ) : (
                <div style={{ maxHeight: 400, overflowY: 'auto' }}>
                    {recentChats.map((chat, i) => (
                        <div key={i} style={{ padding: 12, marginBottom: 8, borderRadius: 8, border: '1px solid #eee', background: '#fafafa' }}>
                            <div style={{ fontWeight: 'bold', color: '#333' }}>Q: {chat.query}</div>
                            <div style={{ color: '#666', marginTop: 5, fontSize: 13 }}>A: {chat.response?.substring(0, 150)}...</div>
                            <div style={{ color: '#999', fontSize: 11, marginTop: 5 }}>
                                {chat.response_time}ms | {new Date(chat.created_at).toLocaleString()}
                            </div>
                        </div>
                    ))}
                </div>
            )}
        </div>
    );
}
'@
Set-Content -Path "$PROJECT_ROOT/frontend/src/components/Dashboard.jsx" -Value $__content -Encoding utf8 -Force

# ===== src/App.jsx =====
$__content = @'
import React from 'react';
import { BrowserRouter as Router, Routes, Route, Navigate } from 'react-router-dom';
import { AuthProvider, useAuth } from './context/AuthContext';
import Navbar from './components/Navbar';
import Login from './components/Login';
import Register from './components/Register';
import ChatInterface from './components/ChatInterface';
import FileUpload from './components/FileUpload';
import Dashboard from './components/Dashboard';

function ProtectedRoute({ children }) {
    const { user, loading } = useAuth();
    if (loading) return <div style={{ textAlign: 'center', marginTop: 100 }}>Loading...</div>;
    return user ? children : <Navigate to="/login" />;
}

function AppRoutes() {
    const { user } = useAuth();
    return (
        <>
            <Navbar />
            <Routes>
                <Route path="/login" element={user ? <Navigate to="/chat" /> : <Login />} />
                <Route path="/register" element={user ? <Navigate to="/chat" /> : <Register />} />
                <Route path="/chat" element={<ProtectedRoute><ChatInterface /></ProtectedRoute>} />
                <Route path="/upload" element={<ProtectedRoute><FileUpload /></ProtectedRoute>} />
                <Route path="/dashboard" element={<ProtectedRoute><Dashboard /></ProtectedRoute>} />
                <Route path="/" element={<Navigate to={user ? "/chat" : "/login"} />} />
            </Routes>
        </>
    );
}

export default function App() {
    return (
        <Router>
            <AuthProvider>
                <AppRoutes />
            </AuthProvider>
        </Router>
    );
}
'@
Set-Content -Path "$PROJECT_ROOT/frontend/src/App.jsx" -Value $__content -Encoding utf8 -Force

Write-Host "  OK All frontend files created (11 files)" -ForegroundColor Green

# ═══════════════════════════════════════════════════════════════════════════════
# [4/5] TEST FILES
# ═══════════════════════════════════════════════════════════════════════════════
Write-Host "`n[4/5] Creating test files..." -ForegroundColor Yellow

# ===== tests/test_setup.py =====
$__content = @'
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
'@
Set-Content -Path "$PROJECT_ROOT/tests/test_setup.py" -Value $__content -Encoding utf8 -Force

# ===== tests/test_auth.py =====
$__content = @'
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
'@
Set-Content -Path "$PROJECT_ROOT/tests/test_auth.py" -Value $__content -Encoding utf8 -Force

# ===== tests/test_rag.py =====
$__content = @'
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
'@
Set-Content -Path "$PROJECT_ROOT/tests/test_rag.py" -Value $__content -Encoding utf8 -Force

Write-Host "  OK All test files created (3 files)" -ForegroundColor Green

# ═══════════════════════════════════════════════════════════════════════════════
# [5/5] SAMPLE DATA & README
# ═══════════════════════════════════════════════════════════════════════════════
Write-Host "`n[5/5] Creating sample data and README..." -ForegroundColor Yellow

# ===== Sample document =====
$__content = @'
AI-Powered Retail Store Layout Optimization

Executive Summary:
This document outlines the approach for using artificial intelligence to optimize
retail store layouts based on customer behavior patterns, sales data, and foot traffic analysis.

Key Findings:
1. Stores with AI-optimized layouts saw 23% increase in average transaction value
2. Customer dwell time increased by 15% in optimized zones
3. Cross-selling opportunities improved by 31% with strategic product placement
4. Peak hour congestion reduced by 40% through flow optimization

Methodology:
- Heat map analysis of customer movement patterns
- Association rule mining for product placement
- Reinforcement learning for dynamic layout suggestions
- A/B testing framework for measuring impact

Recommendations:
- Place high-margin items at eye level in high-traffic zones
- Create discovery zones near checkout for impulse purchases
- Use digital signage to dynamically redirect traffic during peak hours
- Implement seasonal layout rotation based on purchasing patterns

Data Sources:
- POS transaction data (2 years)
- In-store camera foot traffic analysis
- Customer loyalty program data
- Seasonal sales patterns
'@
Set-Content -Path "$PROJECT_ROOT/data/sample_docs/retail_layout_optimization.txt" -Value $__content -Encoding utf8 -Force

