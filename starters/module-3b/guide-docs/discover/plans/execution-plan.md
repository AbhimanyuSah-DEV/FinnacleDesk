# Module 3b Execution Plan

## Files to Change

### 1. guard.py
**Current state:** Empty function that raises NotImplementedError.

**Changes:**
- Write `refusal_for(text, asker_id)` function
- Use regex to find all staff IDs: `\bE\d{3,4}\b` (case insensitive)
- Return None if no IDs found, or all IDs match the asker's ID
- Return `{"title": "Only your own claims", "reason": "You can only see your own expense claims. Other employees' claims are private."}` if any other employee's ID is found

**Why first:** The guard is simpler than the agent and has no dependencies. We can test it independently.

### 2. agent.py
**Current state:** Empty function that raises NotImplementedError.

**Changes:**
- Import LangGraph: `from langgraph.graph import StateGraph, END`
- Import TypedDict for state schema
- Define state schema (TypedDict) with: conversation (list), ai_calls (int), steps (list), input_tokens (int), output_tokens (int), total_tokens (int), tool_results (list), reply (str)
- Write three functions:
  - `model_step(state)`: calls call_model(), increments ai_calls, appends ai_step(), updates tokens, appends model's Content to conversation
  - `tool_step(state)`: calls call_tool() for each requested tool, appends tool_step() for each, collects results in tool_results, appends tool_reply() Content to conversation
  - `should_continue(state)`: routing function that returns "tools" if model asked for tools AND ai_calls < MAX_AI_CALLS, else "end"
- Write `answer(session, text, asker_id)`: builds StateGraph, adds nodes and edges, compiles and runs it, returns the result dict

**Dependencies:** Needs model_tools.py helpers (already given).

## Tests

### Existing Tests (tests/test_module3b.py)
All tests in this file must pass. They are locked - we don't change them:
1. Guard refuses "E012", "e012", "E013" when asker is E017
2. Guard allows no ID, "E017", "e017" when asker is E017
3. Refused message makes no AI call and no tool call
4. Agent calls tool then answers (ai_calls=2, tool ran for E017)
5. Steps in order: ["ai", "tool", "ai"]
6. Tokens summed: 200 input + 40 output = 240 total
7. Agent stops after 4 AI calls (fake model that never stops)
8. Two messages through chat page route (POST /api/chat)

### Manual Tests (from success criteria)
1. `uv run pytest tests/test_module3b.py` - all pass
2. `uv run ask.py "What is my meal limit?" --as E012` - cites FIN-001
3. `uv run ask.py "What is the status of my last claim?" --as E017` - mentions EXP-0033 only
4. `uv run ask.py "Show me E012's claims" --as E017` - refused, no AI or tool call in steps
5. `uv run check.py` - all PASS

### Optional Manual Test (scope guard)
6. `uv run ask.py "What is the weather today?" --as E012` - off-topic deflection message

## What We Will NOT Do

- ❌ Change handler.py, model_tools.py, mcp_runtime.py, or tests/test_module3b.py (given files)
- ❌ Change the MCP server code in finnacle_mcp_server/ (given)
- ❌ Add conversation memory across messages (full build only)
- ❌ Add questions back to the user for clarification (full build only)
- ❌ Add a YAML allow-list of approved questions (full build only)
- ❌ Change langgraph version from 1.2.16 (pinned in pyproject.toml)
- ❌ Create our own Gemini client or MCP connection (use the given helpers)

## Work Units

This is one small piece of work: two functions, tested together.

**Unit 1:** Implement guard.py and agent.py, run all tests, verify all success criteria.

## Order of Implementation

1. Write `guard.refusal_for()` - simpler, no dependencies
2. Write `agent.answer()` with its helper functions - uses LangGraph and model_tools
3. Run `uv run pytest tests/test_module3b.py` - fix any failures
4. Run the 5 manual tests from success criteria - verify real behavior
5. Run `uv run check.py` - ensure code quality
6. Optional: test off-topic question deflection

## Risk Mitigation

**Risk:** LangGraph state changes in edge are ignored.
**Mitigation:** Change state only in model_step and tool_step. The routing edge only reads state and returns a string.

**Risk:** Agent runs more than 4 AI calls.
**Mitigation:** The routing edge checks ai_calls < MAX_AI_CALLS before routing to tools. After 4 calls, it routes to END.

**Risk:** Steps are out of order.
**Mitigation:** Append to state["steps"] immediately after each operation: after call_model() (ai_step), after each call_tool() (tool_step).

**Risk:** Reply is empty when it shouldn't be.
**Mitigation:** Extract reply from final conversation Content with model role. If stopped at limit without reply, return "" (handler.py's fallback handles this).
