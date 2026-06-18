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
