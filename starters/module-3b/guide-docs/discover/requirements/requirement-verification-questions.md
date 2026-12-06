# Module 3b: Requirement Verification Questions

## Question 1: Staff ID pattern matching
The guard needs to detect staff IDs like "E012" or "e012". Should it also match variations like:
- "E-012" (with hyphen)
- "E 012" (with space)
- "employee 012"

**Recommended: A** - Only match the exact pattern E012 (case insensitive)

**Why:** The tests show "E012" and "e012" only. Adding more patterns risks false positives and the tests don't require it.

Options:
A. Only E012 format (letter E + 3 digits, case insensitive)
B. Include hyphens and spaces (E-012, E 012)
C. Include word "employee" followed by digits
D. Other (please describe)

[Answer]: D - The letter E, in capitals or not, followed by three or four digits, as a whole word.

---

## Question 2: Multiple staff IDs in one message
If a message contains multiple staff IDs (e.g., "Compare E012's claims with E015's claims"), should the guard:

**Recommended: A** - Refuse if ANY staff ID other than the asker's is present

**Why:** The security goal is to prevent access to other employees' data. If even one unauthorized ID is present, the message should be refused.

Options:
A. Refuse if any ID other than asker's is present
B. Refuse only if all IDs are different from asker's
C. Allow if at least one ID matches the asker
D. Other (please describe)

[Answer]: A - Refuse if any staff ID in the message is not the asker's own.

## Question 2b: Refusal message tone
What should the title and reason be for the refusal message?

[Answer]: Title "Only your own claims", reason "You can only see your own expense claims. Other employees' claims are private." Don't repeat the other person's ID.

---

## Question 3: Agent loop control placement
The 4-AI-call limit needs to prevent runaway costs. Should this limit be checked:

**Recommended: A** - In the routing edge condition, before deciding whether to call the model again

**Why:** This prevents making the 5th call. The edge checks the counter and routes to END instead of back to the model step.

Options:
A. In the routing edge as a condition (don't route to model if limit reached)
B. At the start of the model step (return early if limit reached)
C. After each model call with an exception if limit exceeded
D. Other (please describe)

[Answer]: The model step counts the AI calls in the state. The edge runs right after the model step and only reads that count: go to the tool step if the model asked for tools and fewer than 4 calls have been made, otherwise end. After the tool step, always go back to the model.

## Question 3b: What happens at 4 AI calls?
If the limit is reached without a text answer, what should be returned?

[Answer]: Stop, even if there is no reply yet. The given handler.py turns an empty reply into 'Please contact the Finance team'.

---

## Question 4: State schema for the agent
The LangGraph agent needs state to track the conversation and progress. What should the state contain?

**Recommended: B** - Conversation (list of Content), AI call counter, steps list, token counters, and tool results list

**Why:** The return dict needs reply, steps, ai_calls, tokens, and tool_results. The conversation must be maintained for Gemini's context.

Options:
A. Only the conversation list (Content objects)
B. Conversation, AI call counter, steps, token counters, tool results
C. Conversation, counter, and reply text only
D. Other (please describe)

[Answer]: The conversation, the counters, the steps, the tool results and the reply. Everything answer() must return is built up step by step, so nothing is lost or out of order.

---

## Question 5: Tool step execution
When the model requests multiple tools in one response (like two searches), should the tool step:

**Recommended: A** - Call all requested tools and return all results together to the model

**Why:** Gemini expects responses for all tools it requested in one message. The test shows one tool at a time, but the architecture should handle multiple.

Options:
A. Call all tools requested, return all results in one tool_reply message
B. Call only the first tool, ignore others
C. Call tools one by one with separate model calls between
D. Other (please describe)

[Answer]: A - Call all tools requested and return all results together. If a tool fails, tell the model. The given tool_reply() and tool_step() already handle a failed tool.

---

## Question 6: Answer when limit is reached
If the agent hits the 4-call limit without a text answer, what should it return?

**Recommended: A** - Empty reply (""), so handler.py uses its fallback "contact Finance team" message

**Why:** The test checks for "" when stopped early. handler.py already has fallback logic: `result.get("reply") or FINANCE_TEAM_REPLY`.

Options:
A. Empty string "", handler uses fallback message
B. A specific message like "I need more steps to answer"
C. The last tool's output as text
D. Other (please describe)

[Answer]: A - Empty string "". The given handler.py turns an empty reply into 'Please contact the Finance team'.

## Question 7: Conversation memory
Should the agent remember earlier messages in the conversation?

[Answer]: No, not in this module. Memory is in the full build only.

---

## Assumptions

1. **LangGraph version:** Using 1.2.16 as pinned in pyproject.toml. The StateGraph API in this version uses `add_node`, `add_edge`, `add_conditional_edges`, and `compile()`.

2. **Staff ID case sensitivity:** The guard treats "E012" and "e012" as the same ID using case-insensitive matching.

3. **MCP session lifecycle:** The session is passed into `agent.answer()` already initialized by handler.py through `run_with_mcp()`. We don't manage the connection.

4. **Tool names:** The tests show "get_my_expense_claims" and "search_handbook" as tool names. We use whatever `list_tools(session)` returns.

5. **Error handling:** If a tool call fails, we include the error in tool_reply() and let the model see it. This prevents crashes and lets the model explain the failure to the user.

6. **Steps ordering:** Steps are appended in chronological order: each AI step immediately after the call, each tool step immediately after the tool execution.
