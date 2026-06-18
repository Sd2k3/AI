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
