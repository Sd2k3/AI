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
