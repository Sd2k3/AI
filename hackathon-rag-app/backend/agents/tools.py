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
