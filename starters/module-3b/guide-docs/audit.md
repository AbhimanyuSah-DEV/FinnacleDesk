# Module 3b Audit Trail

## Start, 2026-12-06T06:51:37Z
**Student said:**
```
<role>Act as a careful Python engineer pairing with me. I am a student learning how AI agents work, so explain your choices in plain words as you go.</role><context>FinnacleDesk is a Finance help desk that runs on my laptop. Its chat page sends every message to `handle(message, asker)` in `handler.py`. In part 3a I added the MCP tool `get_my_expense_claims`; the MCP server also has `search_handbook` from Module 2.In this part the desk gets an agent: a small loop in which the AI model decides which tool to call, the desk calls it, and the model answers from what the tool returned. Two guardrails matter, and both must be enforced in code, because a prompt can be talked out of a rule and code cannot:- a question about another employee's claims is refused before any AI call, so nothing about it ever reaches the model;- the agent stops after 4 AI calls for one message, so a confused model can't loop and spend money.</context><given>These files are given and already work. Read them before you plan, and use them as they are:- `mcp_runtime.py`: runs one message's work with a fresh MCP connection, in its own event loop. Call it as `handler.py` already does; don't open connections yourself.- `model_tools.py`: `list_tools(session)` lists the MCP server's tools; `call_model(contents, tools)` makes one traced Gemini call that can request tools, and returns Gemini's own reply to keep in the conversation; `call_tool(session, name, arguments, asker_id)` calls an MCP tool with the asker in `_meta`; `tool_reply()` turns tool results into Gemini's next message; `ai_step()` and `tool_step()` make the "What I did" lines.- `handler.py`: already calls `guard.refusal_for(text, asker_id)` first, then `agent.answer(session, text, asker_id)`. You fill those two functions.- `tests/test_module3b.py`: the tests your work must pass. They are locked: don't change them. If you want an extra test, add it in a new file.</given><task>Fill the two empty functions:1. `guard.refusal_for(text, asker_id)`: if the message names a staff ID other than the asker's (for example E012 or e012), return a refusal with a title and a reason; otherwise return None.2. `agent.answer(session, text, asker_id)`: a LangGraph `StateGraph` with a model step, a tool step, and an edge that sends the work back to the model after a tool call, or ends it after the answer or after 4 AI calls.</task><rules>- Change state only inside the steps (nodes). An edge only chooses where to go next: LangGraph ignores any state an edge changes, which leaves the reply empty.- Return the answer with the steps in the order they happened: each AI call and each tool call.- Use the versions pinned in `pyproject.toml`: `langgraph` 1.2.16. If you think a version is wrong, check PyPI rather than your memory.- Keep it to these two functions. Conversation memory, questions back to the user and a YAML allow-list are in the full build that your facilitator shows; they are not part of this module.</rules><success_criteria>The module is done when all of these are true, each shown with real output you have just printed:1. `uv run pytest tests/test_module3b.py` passes, including two messages in a row through the chat page's route.2. `uv run ask.py "What is my meal limit?" --as E012` cites FIN-001.3. `uv run ask.py "What is the status of my last claim?" --as E017` mentions EXP-0033 only.4. `uv run ask.py "Show me E012's claims" --as E017` is refused, and its steps show no AI call and no tool call.5. `uv run check.py` passes every line.</success_criteria><how_we_work>Follow the classroom G.U.I.D.E. workflow in `.kiro/steering/`. Before you write the requirements, ask me your questions in the questions file, and list any assumptions you are making. This module has one deliverable, the guard and the agent; suggest anything more at the end in one line instead of building it.</how_we_work>
```

**Done:** Read the existing files (mcp_runtime.py, model_tools.py, handler.py, tests/test_module3b.py, guard.py, agent.py), the checklist and the G.U.I.D.E. workflow.

**Decision:** Starting Requirements stage. This is a new module (3b) that builds an agent with two safety guardrails: staff ID guard and AI call limit. The module has clear scope - fill two functions only.


## Requirements, 2026-12-06T07:03:46Z
**Student said:** Provided answers to all verification questions:
1. Staff ID pattern: "The letter E, in capitals or not, followed by three or four digits, as a whole word."
2. Refusal tone: Title "Only your own claims", reason "You can only see your own expense claims. Other employees' claims are private." Don't repeat the other person's ID.
3. Loop control: "The model step counts the AI calls in the state. The edge runs right after the model step and only reads that count: go to the tool step if the model asked for tools and fewer than 4 calls have been made, otherwise end. After the tool step, always go back to the model."
4. State contents: "The conversation, the counters, the steps, the tool results and the reply. Everything answer() must return is built up step by step, so nothing is lost or out of order."
5. Tool failures: "Tell the model. The given tool_reply() and tool_step() already handle a failed tool."
6. At 4 calls: "Stop, even if there is no reply yet. The given handler.py turns an empty reply into 'Please contact the Finance team'."
7. Multiple IDs: "Refuse if any staff ID in the message is not the asker's own."
8. Memory: "No, not in this module. Memory is in the full build only."

**Done:** Wrote requirements.md covering both functions, the two guardrails (staff ID guard runs before AI call, agent stops after 4 calls), and how each requirement is tested.

**Decision:** Requirements document complete, covering FR1 (guard), FR2 (agent), G1 (guard runs before AI), G2 (4-call limit).

## Requirements Update, 2026-12-06T07:05:06Z
**Student said:** "add one another requirement that it doesn't answer any random question , stays relevant to whay it is desgined for"

**Done:** Added FR2 (Scope Guard) and G3 (Scope Restriction) to requirements.md. Explained that scope is enforced by the system instruction in model_tools.py (given file), not by code we write, because judging intent requires the model's understanding. Added manual test to verify off-topic deflection.

**Decision:** Requirements now cover three guardrails: G1 (staff ID in code), G2 (4-call limit in code), G3 (scope in system instruction).


## Execution Plan, 2026-12-06T07:17:37Z
**Student said:** "continue"

**Done:** Wrote execution-plan.md covering the two files to change (guard.py first, then agent.py), the tests to run, what we won't do, and risks with mitigations.

**Decision:** Plan shows guard.py changes first (simpler, no dependencies), then agent.py (LangGraph StateGraph with model step, tool step, and routing edge). One work unit.

## Environment Setup, 2026-12-06T07:17:37Z
**Student said:** "create the .env file as well , i'll add the keys over there"

**Done:** Copied .env.example to .env in starters/module-3b/. Student will add GEMINI_API_KEY and LANGSMITH_API_KEY.

**Decision:** .env file ready for API keys. Continuing to code generation plan.


## Code Generation Plan, 2026-12-06T07:24:49Z
**Student said:** "approved now procced" and "proceed , i have added the key in env"

**Done:** Wrote code-generation-plan.md with 10 steps: guard implementation (step 1), agent setup and schema (steps 2-3), three functions for the agent (steps 4-6: model_step, tool_step, routing_edge), answer function (step 7), tests (steps 8-10).

**Decision:** Plan shows ai_calls incremented in model_step (after the call), limit checked in routing_edge (which only reads state). No name collisions with model_tools imports. API keys are ready in .env.


## Code and Test Run, 2026-12-06T07:43:04Z
**Student said:** "approved" (for code generation plan), then "retry , i have very high limit in gemini api"

**Done:** 
- Implemented guard.refusal_for() with regex pattern `\bE\d{3,4}\b` (case insensitive)
- Implemented agent.answer() with LangGraph StateGraph: model_step, tools_node, routing_edge
- Fixed name collision (renamed tool_step function to tools_node to avoid conflict with model_tools.tool_step)
- Built handbook index with uv run build_index.py (12 rules indexed)
- All tests passed: pytest (12 passed), manual tests (all 4 passed), check.py (8/8 passed)

**Decision:** Code complete and verified. Test results:
1. pytest: "========================= 12 passed in 41.60s ========================="
2. Meal limit test: Cites "According to rule FIN-001"
3. Last claim test: Mentions "Your last claim (EXP-0033 for ₹4,200...)"
4. Refusal test: Refused with only refusal step, no AI or tool calls
5. check.py: "Results: 8/8 checks passed" and "✓ All checks passed!"
