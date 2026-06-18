from fastapi import APIRouter, Depends, UploadFile, File, HTTPException
from sqlalchemy.orm import Session
from database.connection import get_db
from database.crud import create_document, update_document_status, get_user_documents
from auth.utils import get_current_user
from dataset.loader import load_document
from dataset.preprocessor import clean_text
from dataset.chunker import create_chunks_with_context
from vectorstore.chroma_store import vector_store
import os, shutil, sys, time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from config import UPLOAD_DIR, ALLOWED_EXTENSIONS

router = APIRouter(prefix="/documents", tags=["Documents"])


@router.post("/upload")
async def upload_document(file: UploadFile = File(...), db: Session = Depends(get_db),
                          current_user=Depends(get_current_user)):
    original_name = Path(file.filename).name
    if original_name != file.filename or not original_name:
        raise HTTPException(status_code=400, detail="Invalid file name provided.")

    ext = Path(original_name).suffix.lower()
    if ext not in ALLOWED_EXTENSIONS:
        raise HTTPException(status_code=400, detail=f"File type {ext} not supported.")

    os.makedirs(UPLOAD_DIR, exist_ok=True)
    file_path = os.path.join(UPLOAD_DIR, original_name)
    if os.path.exists(file_path):
        base, extension = os.path.splitext(original_name)
        file_path = os.path.join(UPLOAD_DIR, f"{base}_{int(time.time())}{extension}")

    with open(file_path, "wb") as buffer:
        shutil.copyfileobj(file.file, buffer)

    doc = create_document(db=db, filename=Path(file_path).name, file_path=file_path,
                          file_type=ext.replace(".", ""), file_size=os.path.getsize(file_path),
                          owner_id=current_user.id)
    try:
        doc_data = load_document(file_path)
        content = doc_data.get("content", "")
        if not content.strip():
            raise ValueError("Uploaded document contains no readable text.")

        cleaned = clean_text(content)
        chunks = create_chunks_with_context(cleaned, metadata={
            "filename": Path(file_path).name, "file_type": doc_data["file_type"],
            "doc_id": doc.id, "owner_id": current_user.id
        })
        if not chunks:
            raise ValueError("No document chunks were generated.")

        num_chunks = vector_store.add_documents(chunks)
        update_document_status(db, doc.id, "ready", num_chunks)
        return {"message": "Document processed successfully", "document_id": doc.id,
                "filename": Path(file_path).name, "chunks_created": num_chunks, "status": "ready"}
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
