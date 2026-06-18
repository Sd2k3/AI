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
    question = request.question.strip()
    if not question:
        raise HTTPException(status_code=400, detail="Question cannot be empty.")

    recent = get_chat_history(db, current_user.id, limit=5)
    history = "\n".join([f"User: {c.query}\nAI: {c.response}" for c in reversed(recent)])

    mode = request.mode.lower() if request.mode else "rag"
    if mode not in {"rag", "agent"}:
        mode = "rag"

    try:
        if mode == "agent":
            result = smart_agent.run(question)
            answer = result.get("answer", "Error: Agent did not return an answer.")
            sources = result.get("sources", []) or []
            reasoning = result.get("reasoning_steps", []) or []
            response_time = result.get("response_time_ms", 0)
        else:
            result = generate_response(question, current_user.id, history)
            answer = result.get("answer", "Error: Failed to generate response.")
            sources = result.get("sources", []) or []
            reasoning = []
            response_time = result.get("response_time_ms", 0)
    except Exception as e:
        answer = f"Error: {str(e)}"
        sources = []
        reasoning = []
        response_time = 0

    save_chat(db, current_user.id, question, answer, sources, response_time)
    log_event(db, "query", {"mode": mode, "time_ms": response_time}, current_user.id)

    return ChatResponse(answer=answer, sources=sources,
                       response_time_ms=response_time, reasoning_steps=reasoning)


@router.get("/history")
def get_history(db: Session = Depends(get_db), current_user=Depends(get_current_user)):
    chats = get_chat_history(db, current_user.id, limit=50)
    return {"history": [{"id": c.id, "query": c.query, "response": c.response,
                         "response_time": c.response_time,
                         "created_at": c.created_at.isoformat()} for c in chats]}
