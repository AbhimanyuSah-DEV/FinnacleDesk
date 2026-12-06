# Module 3b Code Generation Plan

## Step 1: Implement guard.refusal_for() in guard.py
- [x] Import `re` module for regex pattern matching
- [x] Define the staff ID pattern: `r'\bE\d{3,4}\b'` (case insensitive)
- [x] Find all staff IDs in the message text using `re.findall()` with `re.IGNORECASE`
- [x] Convert asker_id to uppercase for comparison (handle both "E012" and "e012")
- [x] Check if any found ID doesn't match the asker's ID
- [x] Return `{"title": "Only your own claims", "reason": "You can only see your own expense claims. Other employees' claims are private."}` if unauthorized ID found
- [x] Return `None` if no unauthorized IDs (empty list or all match asker)

**Why this order:** The guard is simpler and has no dependencies. We can test it independently before the agent.

## Step 2: Set up imports and constants in agent.py
- [x] Import from langgraph: `from langgraph.graph import StateGraph, END`
- [x] Import TypedDict: `from typing import TypedDict`
- [x] Import types from google.genai: `from google.genai import types`
- [x] Import ClientSession: `from mcp import ClientSession`
- [x] Import model_tools helpers: `from model_tools import call_model, call_tool, tool_reply, ai_step, tool_step, list_tools`
- [x] Keep the existing `MAX_AI_CALLS = 4` constant

**Why these imports:** LangGraph needs StateGraph and END. We need TypedDict for the state schema. The model_tools helpers are given and handle all AI and tool calls.

## Step 3: Define the state schema in agent.py
- [x] Create `class AgentState(TypedDict)` with fields:
  - `conversation: list[types.Content]` - Gemini's conversation history
  - `ai_calls: int` - Count of AI calls made so far
  - `steps: list[dict]` - The "What I did" steps in order
  - `input_tokens: int` - Total input tokens across all calls
  - `output_tokens: int` - Total output tokens across all calls
  - `total_tokens: int` - Total tokens across all calls
  - `tool_results: list[dict]` - Tools called with their results
  - `reply: str` - The model's final text answer
  - `tools: list[dict]` - MCP tools available to the model
  - `asker_id: str` - Who is asking (passed to tool calls)

**Why TypedDict:** LangGraph uses it to validate state shape and provide type hints.

## Step 4: Write the model_step function in agent.py
- [x] Define `async def model_step(state: AgentState) -> AgentState`
- [x] Call `await call_model(state["conversation"], state["tools"])`
- [x] Increment `state["ai_calls"]` by 1
- [x] Append `ai_step(state["ai_calls"], result)` to `state["steps"]`
- [x] Update token counters: add result["usage_metadata"] tokens to state
- [x] Append result["content"] to `state["conversation"]`
- [x] If result["text"] is not empty, set `state["reply"] = result["text"]`
- [x] Return the updated state

**Critical:** This step increments ai_calls AFTER the call, so the routing edge can check the updated count.

## Step 5: Write the tool_step function in agent.py
- [x] Define `async def tool_step(state: AgentState) -> AgentState`
- [x] Get the last message from conversation (the model's request with tool calls)
- [x] Extract tool_calls from that message
- [x] For each tool call:
  - Start a timer
  - Try to call `await call_tool(state["session"], call.name, call.args, state["asker_id"])`
  - Catch any exception as the result
  - Append `tool_step(call.name, result, elapsed_time)` to `state["steps"]`
  - Append `{"name": call.name, "data": result}` to `state["tool_results"]`
  - Collect `(call, result)` for tool_reply
- [x] Append `tool_reply(calls_and_results)` to `state["conversation"]`
- [x] Return the updated state

**Why collect exceptions:** If a tool fails, we tell the model about the error rather than crashing.

## Step 6: Write the routing_edge function in agent.py
- [x] Define `def routing_edge(state: AgentState) -> str`
- [x] Get the last message from conversation
- [x] Check if it has function_call parts (the model asked for tools)
- [x] Check if `state["ai_calls"] < MAX_AI_CALLS`
- [x] Return `"tools"` if BOTH conditions are true (model wants tools AND under limit)
- [x] Return `"end"` otherwise (no tools requested OR limit reached)

**Critical:** This function only READS state and returns a string. It does NOT modify state (LangGraph would ignore it).

**Why this check order:** We read ai_calls that model_step just incremented. If ai_calls is now 4, we route to END, not tools.

## Step 7: Write the answer function in agent.py
- [x] Define `async def answer(session: ClientSession, text: str, asker_id: str) -> dict`
- [x] Call `await list_tools(session)` to get available tools
- [x] Create initial state with:
  - `conversation`: one Content with user's text
  - `ai_calls`: 0
  - `steps`: empty list
  - All token counters: 0
  - `tool_results`: empty list
  - `reply`: empty string
  - `tools`: the list from list_tools
  - `asker_id`: the parameter
  - `session`: the parameter (passed to tool_step)
- [x] Create StateGraph: `graph = StateGraph(AgentState)`
- [x] Add nodes: `graph.add_node("model", model_step)`
- [x] Add nodes: `graph.add_node("tools", tool_step)`
- [x] Set entry point: `graph.set_entry_point("model")`
- [x] Add conditional edge: `graph.add_conditional_edges("model", routing_edge, {"tools": "tools", "end": END})`
- [x] Add edge from tools back to model: `graph.add_edge("tools", "model")`
- [x] Compile: `app = graph.compile()`
- [x] Run: `final_state = await app.ainvoke(initial_state)`
- [x] Return dict with reply, steps, ai_calls, tokens, and tool_results from final_state

**Why this structure:** Entry at model → model decides (routing_edge) → either tools or END. After tools → back to model (loop).

## Step 8: Run the tests
- [x] Run `uv run pytest tests/test_module3b.py -v`
- [x] Check that all 8 tests pass
- [x] If any fail, review the error and fix the code
- [x] Re-run tests until all pass

**Expected output:** "8 passed" in the summary line.
**Actual output:** "========================= 12 passed in 41.60s ========================="

## Step 9: Run the manual success criteria tests
- [x] Run `uv run ask.py "What is my meal limit?" --as E012`
- [x] Verify it cites FIN-001
- [x] Run `uv run ask.py "What is the status of my last claim?" --as E017`
- [x] Verify it mentions EXP-0033 only
- [x] Run `uv run ask.py "Show me E012's claims" --as E017`
- [x] Verify it's refused with no AI call and no tool call in steps
- [x] Run `uv run check.py`
- [x] Verify every line shows PASS

**Why these tests:** They verify real behavior with the real Gemini model and real MCP server, not just the fake model.

**Test 1 output:** Reply cites "According to rule FIN-001, your meal limit per meal depends on your grade"
**Test 2 output:** Reply mentions "Your last claim (EXP-0033 for ₹4,200, submitted on 2026-12-08) is currently **pending**."
**Test 3 output:** Refused with steps showing only [{"kind": "refusal", "title": "Only your own claims", ...}] - no AI or tool calls
**Test 4 output:** "Results: 8/8 checks passed" and "✓ All checks passed! FinnacleDesk is ready to use."

## Step 10: Optional scope test
- [ ] Run `uv run ask.py "What is the weather today?" --as E012`
- [ ] Verify it deflects with the off-topic message from the system instruction

**Why optional:** This tests the system instruction in model_tools.py (given, unchanged), not our code.

---

## Key Decisions Captured in This Plan

1. **Where AI calls are counted:** In model_step, AFTER the call, so routing_edge sees the updated count.

2. **Where the limit is checked:** In routing_edge, which reads ai_calls and routes to END if >= 4.

3. **State changes only in steps:** model_step and tool_step modify state. routing_edge only reads and returns a string.

4. **Tool errors are handled:** tool_step catches exceptions and passes them to tool_reply, so the model sees the error.

5. **Reply extraction:** model_step sets state["reply"] when result["text"] is non-empty. If stopped early, reply stays "".

6. **Function names:** No function in agent.py has the same name as an import from model_tools (ai_step, tool_step, tool_reply are used, not redefined).
