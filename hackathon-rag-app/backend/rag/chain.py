from langchain_ollama import ChatOllama
from langchain_core.prompts import ChatPromptTemplate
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
