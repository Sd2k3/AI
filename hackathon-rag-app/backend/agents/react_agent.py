from langchain_ollama import ChatOllama
from langchain.agents import create_agent
import time, sys
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))
from agents.tools import get_tools
from config import OLLAMA_BASE_URL, LLM_MODEL

REACT_PROMPT = """You are an intelligent AI assistant with access to tools.

You have access to the following tools:
{tools}

Tool names: {tool_names}

When given a question, use the following process:

Question: <the input question>
Thought: <what to do next>
Action: one of [{tool_names}]
Action Input: <input to the action>
Observation: <result of the action>
... (repeat as needed)
Thought: I now know the final answer
Final Answer: <the final answer>

Important: Always use tools before answering. Be thorough and cite sources.
"""


class SmartAgent:
    def __init__(self):
        self.llm = ChatOllama(model=LLM_MODEL, base_url=OLLAMA_BASE_URL,
                              temperature=0.4, num_predict=2048)
        self.tools = get_tools()
        tool_names = ", ".join(getattr(tool, "name", getattr(tool, "__name__", "tool")) for tool in self.tools)
        tool_details = "\n".join(
            f"{getattr(tool, 'name', getattr(tool, '__name__', 'tool'))}: {getattr(tool, 'description', '') or tool.__doc__ or ''}"
            for tool in self.tools
        )
        self.system_prompt = REACT_PROMPT.format(tools=tool_details, tool_names=tool_names)
        self.agent = create_agent(
            model=self.llm,
            tools=self.tools,
            system_prompt=self.system_prompt,
            debug=False,
            name="react_agent",
        )

    def run(self, question: str) -> dict:
        start_time = time.time()
        try:
            result = self.agent.invoke({"input": question})
            response_time = int((time.time() - start_time) * 1000)
            steps = []
            for step in result.get("intermediate_steps", []):
                action, observation = step
                steps.append({"tool": action.tool, "input": action.tool_input,
                             "output": str(observation)[:200]})
            return {"success": True, "answer": result["output"],
                    "reasoning_steps": steps, "response_time_ms": response_time}
        except Exception as e:
            return {"success": False, "answer": f"Agent error: {str(e)}",
                    "reasoning_steps": [], "response_time_ms": int((time.time() - start_time) * 1000)}


smart_agent = SmartAgent()
