# Module 3b Requirements: The Guard and the Agent

## Goal
Add two safety features to FinnacleDesk: a staff ID guard that runs before any AI call, and a LangGraph agent that stops after 4 AI calls to prevent runaway costs.

## Functional Requirements

### FR1: Staff ID Guard (guard.py)
The function `guard.refusal_for(text, asker_id)` checks the message text before any AI call. It detects staff IDs (the letter E, in capitals or not, followed by three or four digits, as a whole word) and refuses the message if any staff ID other than the asker's own is present.

**Returns:**
- `None` if the message may proceed (no staff IDs, or only the asker's own ID)
- `{"title": "Only your own claims", "reason": "You can only see your own expense claims. Other employees' claims are private."}` if any other employee's ID is detected

**Examples:**
- "Show me E012's claims" asked by E017 → refused
- "show me e012's claims" asked by E017 → refused (case insensitive)
- "What is my last claim?" asked by E017 → allowed (no ID)
- "Show me E017's claims" asked by E017 → allowed (asker's own ID)

**Test:** `test_the_guard_refuses_another_employees_id` checks "E012" and "e012" are caught; `test_the_guard_lets_through_no_id_or_the_askers_own` checks the asker's ID is allowed.

### FR2: Scope Guard (System Instruction)
The agent stays within its purpose: answering FinWorks Finance policy questions from the handbook and questions about the employee's own expense claims. For off-topic questions (sport, news, general knowledge), the system instruction in `model_tools.py` tells the model to reply: "I only handle FinWorks expense and Finance policy questions from the handbook. This question is outside my scope."

**Examples:**
- "What is my meal limit?" → searches handbook, cites FIN-001
- "What is the status of my last claim?" → calls get_my_expense_claims tool
- "Who won the World Cup?" → off-topic response from system instruction

**How enforced:** The SYSTEM_INSTRUCTION constant in model_tools.py (given, don't change) includes: "Only if the question has nothing to do with FinWorks rules, expenses or claims (for example sport, news or general knowledge), say instead: 'I only handle FinWorks expense and Finance policy questions from the handbook. This question is outside my scope.'"

**Test:** Not tested in this module's tests, but can be verified manually with `uv run ask.py "What is the weather today?" --as E012`.

### FR3: LangGraph Agent (agent.py)
The function `agent.answer(session, text, asker_id)` builds a LangGraph StateGraph with three parts:
1. **Model step**: Calls `call_model()` with the conversation and tools, increments the AI call counter, appends the AI step to the steps list, and updates token counters.
2. **Tool step**: Calls all tools the model requested using `call_tool()`, appends a tool step for each call, collects the tool results, and appends a tool_reply message to the conversation.
3. **Routing edge**: After the model step, routes to the tool step if the model asked for tools AND fewer than 4 AI calls have been made, otherwise END. After the tool step, always routes back to the model.

**Returns a dict with:**
- `reply`: the model's final text answer, or "" if stopped at the limit
- `steps`: AI and tool steps in the order they happened
- `ai_calls`, `input_tokens`, `output_tokens`, `total_tokens`: summed over all AI calls
- `tool_results`: a list of `{"name": tool_name, "data": tool_data_or_error}`

**Test:** `test_the_agent_calls_the_tool_then_answers` checks one tool call; `test_the_steps_are_in_the_order_they_happened` checks step ordering; `test_the_agent_stops_after_four_ai_calls` checks the limit.

## Guardrails (Enforced in Code)

### G1: Staff ID Check Before AI Call
The guard runs in `handler.py` before any AI call. A refused message never reaches the AI model and makes no tool call. This prevents prompt injection: an attacker cannot talk the model into ignoring the rule, because the model never sees the request.

**Code enforcement:** `handler.py` calls `guard.refusal_for()` first; if it returns a refusal, `handler.handle()` returns immediately with a refusal response and no call to `agent.answer()`.

**Test:** `test_a_refused_message_makes_no_ai_call_and_no_tool_call` checks that the fake model's call count is 0 and the steps contain only ["refusal"].

### G2: Maximum 4 AI Calls Per Message
The agent stops after at most 4 AI calls, even if the model wants to call more tools. This prevents a confused or malicious model from looping and spending money on API calls.

**Code enforcement:** The model step increments `state["ai_calls"]` after each call. The routing edge checks this counter: if `state["ai_calls"] >= MAX_AI_CALLS` (4), route to END, not to the tool step. The check happens in the edge, so the edge reads the count that the model step just incremented.

**Test:** `test_the_agent_stops_after_four_ai_calls` gives the agent a fake model that never stops asking for tools, and checks that the real model's call count is at most 4.

### G3: Scope Restriction (System Instruction)
The agent only answers questions about FinWorks Finance policies and the employee's own expense claims. Off-topic questions are deflected by the system instruction, not by code in guard.py or agent.py.

**Prompt enforcement:** The SYSTEM_INSTRUCTION in model_tools.py (given file, unchanged) instructs the model to stay on topic. This is not enforced in code because the user's intent requires judgment: "What is my meal limit?" is on-topic, while "What is the weather?" is off-topic. The model decides, using the instruction.

**Why not in code:** Unlike the staff ID check (G1), which has a clear pattern to match, scope requires understanding intent. We trust the system instruction for this, while enforcing access control (G1) and cost control (G2) in code.

## How Requirements Are Tested

1. **Guard refuses other IDs (capitals and lower case):** Parametrized test with "E012", "e012", "E013".
2. **Guard allows no ID or asker's own:** Parametrized test with no ID, "E017", "e017".
3. **Refused message makes no AI call:** Fake model call count is 0, steps contain only "refusal".
4. **Scope restriction (off-topic questions):** Manual test with `uv run ask.py "What is the weather today?" --as E012` → expects off-topic deflection message.
5. **Agent calls tools and answers:** Fake model asks for one tool, then answers; check reply, ai_calls=2, tool ran.
6. **Steps in chronological order:** Check step kinds are ["ai", "tool", "ai"].
7. **Tokens summed:** Two AI calls with 100+20 tokens each → 200+40=240 total.
8. **Agent stops after 4 calls:** Fake model that never stops → real call count ≤ 4.
9. **Through chat page route:** Two POST requests in a row, each opens its own MCP session and returns "EXP-0033".

## Out of Scope (Not in This Module)
- Conversation memory across messages (full build only)
- Questions back to the user for clarification (full build only)
- YAML allow-list of approved questions (full build only)
- Changing any given files (handler.py, model_tools.py, mcp_runtime.py, tests/test_module3b.py)
