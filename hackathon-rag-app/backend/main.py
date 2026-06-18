import sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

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
    allow_origins=[
        "http://localhost:3000",
        "http://127.0.0.1:3000",
        "http://localhost:3001",
        "http://127.0.0.1:3001",
        "http://localhost:5173",
        "http://127.0.0.1:5173",
    ],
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
