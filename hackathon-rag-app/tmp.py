import inspect 
from langchain.agents.factory import create_agent 
from langchain_ollama import ChatOllama 
model=ChatOllama(model='nomic-embed-text:latest', base_url='http://127.0.0.1:11434') 
graph=create_agent(model, tools=[]) 
print('graph type', type(graph)) 
print('has invoke', hasattr(graph,'invoke')) 
print('has run', hasattr(graph,'run')) 
print('has stream', hasattr(graph,'stream')) 
print('invoke sig', inspect.signature(graph.invoke)) 
print('invoke annotations', graph.invoke.__annotations__) 
