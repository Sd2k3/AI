import inspect 
from langchain.agents.factory import create_agent 
graph=create_agent('gpt-4o-mini', tools=[]) 
print('type', type(graph)) 
print('has invoke', hasattr(graph, 'invoke')) 
print('has run', hasattr(graph, 'run')) 
print('has stream', hasattr(graph, 'stream')) 
print('invoke sig', inspect.signature(graph.invoke)) 
print('run sig', inspect.signature(graph.run) if hasattr(graph, 'run') else 'no run') 
print('stream sig', inspect.signature(graph.stream) if hasattr(graph, 'stream') else 'no stream') 
