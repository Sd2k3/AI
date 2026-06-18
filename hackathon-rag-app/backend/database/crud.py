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
