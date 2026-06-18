import inspect
from langchain.agents.factory import create_agent, CompiledStateGraph
from langchain_ollama import ChatOllama
print('create_agent sig', inspect.signature(create_agent))
print('CompiledStateGraph invoke sig', inspect.signature(CompiledStateGraph.invoke))
print('CompiledStateGraph has invoke', hasattr(CompiledStateGraph, 'invoke'))
print('ChatOllama type', ChatOllama)