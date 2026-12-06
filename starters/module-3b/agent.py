"""Module 3b: the agent. The AI model decides which tool to call; the desk calls it; the model answers.

Use the helpers in model_tools.py: list_tools(), call_model(), call_tool(), tool_reply(),
ai_step() and tool_step().
"""

import time
from typing import TypedDict

from google.genai import types
from langgraph.graph import StateGraph, END
from mcp import ClientSession

from model_tools import call_model, call_tool, tool_reply, ai_step, tool_step, list_tools

MAX_AI_CALLS = 4  # a confused model must not loop and spend money


class AgentState(TypedDict):
    """State schema for the LangGraph agent."""
    conversation: list[types.Content]
    ai_calls: int
    steps: list[dict]
    input_tokens: int
    output_tokens: int
    total_tokens: int
    tool_results: list[dict]
    reply: str
    tools: list[dict]
    asker_id: str
    session: ClientSession


async def model_step(state: AgentState) -> AgentState:
    """Call the AI model with the current conversation and tools."""
    result = await call_model(state["conversation"], state["tools"])
    
    # Increment AI call counter
    state["ai_calls"] += 1
    
    # Append AI step to steps list
    state["steps"].append(ai_step(state["ai_calls"], result))
    
    # Update token counters
    usage = result["usage_metadata"]
    state["input_tokens"] += usage["input_tokens"]
    state["output_tokens"] += usage["output_tokens"]
    state["total_tokens"] += usage["total_tokens"]
    
    # Append model's response to conversation
    state["conversation"].append(result["content"])
    
    # If model provided a text answer, save it
    if result["text"]:
        state["reply"] = result["text"]
    
    return state


async def tools_node(state: AgentState) -> AgentState:
    """Call all tools the model requested and return their results."""
    # Get the last message (the model's request with tool calls)
    last_message = state["conversation"][-1]
    tool_calls = [part.function_call for part in last_message.parts if part.function_call]
    
    calls_and_results = []
    
    for call in tool_calls:
        start_time = time.time()
        
        try:
            # Call the tool through MCP
            result = await call_tool(state["session"], call.name, call.args, state["asker_id"])
        except Exception as e:
            # If tool fails, capture the error
            result = e
        
        elapsed = time.time() - start_time
        
        # Append tool step to steps list
        state["steps"].append(tool_step(call.name, result, elapsed))
        
        # Append to tool results
        state["tool_results"].append({
            "name": call.name,
            "data": result
        })
        
        # Collect for tool_reply
        calls_and_results.append((call, result))
    
    # Append tool results to conversation
    state["conversation"].append(tool_reply(calls_and_results))
    
    return state


def routing_edge(state: AgentState) -> str:
    """Decide where to go next: to tools, or end."""
    # Get the last message from the model
    last_message = state["conversation"][-1]
    
    # Check if model asked for tools
    has_tool_calls = any(part.function_call for part in last_message.parts)
    
    # Check if we're under the AI call limit
    under_limit = state["ai_calls"] < MAX_AI_CALLS
    
    # Go to tools if model wants them AND we're under the limit
    if has_tool_calls and under_limit:
        return "tools"
    else:
        return "end"


async def answer(session: ClientSession, text: str, asker_id: str) -> dict:
    """Answer one message with a LangGraph StateGraph: a model step, a tool step, and a routing edge.

    Start the conversation with the employee's message:
        [types.Content(role="user", parts=[types.Part(text=text)])]
    After the model step, the edge goes to the tool step if the model asked for tools (and fewer
    than MAX_AI_CALLS calls have been made), otherwise it ends. After the tool step, go back to the
    model. Change state only inside the steps; LangGraph ignores state changed in an edge.

    Return a dict with:
    - reply: the model's final text ("" if it stopped at the limit without one);
    - steps: the "What I did" lines in the order they happened (use ai_step() and tool_step());
    - ai_calls, input_tokens, output_tokens, total_tokens: summed over the AI calls;
    - tool_results: a list of {"name": tool name, "data": what the tool returned}.
    """
    # Get available tools from MCP server
    tools = await list_tools(session)
    
    # Create initial state
    initial_state: AgentState = {
        "conversation": [types.Content(role="user", parts=[types.Part(text=text)])],
        "ai_calls": 0,
        "steps": [],
        "input_tokens": 0,
        "output_tokens": 0,
        "total_tokens": 0,
        "tool_results": [],
        "reply": "",
        "tools": tools,
        "asker_id": asker_id,
        "session": session,
    }
    
    # Build the graph
    graph = StateGraph(AgentState)
    
    # Add nodes
    graph.add_node("model", model_step)
    graph.add_node("tools", tools_node)
    
    # Set entry point
    graph.set_entry_point("model")
    
    # Add conditional edge from model
    graph.add_conditional_edges(
        "model",
        routing_edge,
        {
            "tools": "tools",
            "end": END
        }
    )
    
    # Add edge from tools back to model
    graph.add_edge("tools", "model")
    
    # Compile and run
    app = graph.compile()
    final_state = await app.ainvoke(initial_state)
    
    # Return the result
    return {
        "reply": final_state["reply"],
        "steps": final_state["steps"],
        "ai_calls": final_state["ai_calls"],
        "input_tokens": final_state["input_tokens"],
        "output_tokens": final_state["output_tokens"],
        "total_tokens": final_state["total_tokens"],
        "tool_results": final_state["tool_results"],
    }
