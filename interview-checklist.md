# Your interview checklist

Eight questions an interviewer is likely to ask about a project like this. At the end of each module, fill in the rows that module covers, **from your own build**: the file that does it, what you saw in a done check, and one number from the steps under a reply or from LangSmith. By the end of Module 6, this page is your script.

Page 01 copies this file into your `FinnacleDesk` project; fill it in there. Git saves it with your work, and the starters never overwrite it.

Some answers come from what **you** built, and some from the full FinnacleDesk your facilitator shows. Say which is which: "I built the claims tool; the full version adds an allow-list of tools" is a strong, honest answer.

| # | The question | Modules that give you the answer | What to point to |
|---|---|---|---|
| 1 | Walk me through your architecture. Why this many parts? | 1, 3a, 3b, 6 | The chat page, the server, `handle()`, the agent and its tools; what you would not add, and why |
| 2 | How do you know the AI's answer is right? | 2, 6 | The rule ID quoted from the search; the code that removes a made-up rule ID; your evals |
| 3 | What is the agent not allowed to do, and how is that enforced? | 3a, 3b, 4, 5 | The claims tool with no employee-ID input; the refusal before any AI call; the 4-call limit; the code deciding the claim; the manager's approval |
| 4 | What happens when the model's API fails or limits you? | 1 | Three tries with a growing wait, then an apology; the Wi-Fi done check |
| 5 | What data goes to the model, and should it? | 1, 3a | Made-up data only; keys in `.env`; the asker never taken from the message |
| 6 | Which data structure or algorithm does your system rely on, and why? | 2, 3b, 4, 5 | See the table below |
| 7 | What does one answer cost, and how slow is it? | 1 to 4, 6 | The tokens and seconds under a reply; the cost in LangSmith; why Module 3b needs two or three AI calls; the cost and latency lines in your eval report |
| 8 | What did you build, and how did you work? | All | Your Git tags; the piece you built in each module and what was given; Kiro's notes in `guide-history`; one Kiro recommendation you rejected, and why |

## The data structures and algorithms in your build (question 6)

| Module | Where | What it is | Why it matters |
|---|---|---|---|
| 1 | The retries | A wait that doubles each time (exponential backoff) | Gives a busy service room to recover |
| 2 | The handbook search | Vectors compared by similarity; the best k kept (top-k) | Finds meaning, not matching words |
| 2 | The rule-ID check | A set of the IDs the search returned | Membership is checked in one step, however many rules there are |
| 3b | The agent | A graph: a model step, a tool step, and an edge that checks the limits | The path is fixed and testable; it can't loop forever |
| 3b | The guard | A pattern match on staff IDs, before any AI call | No wording can reach the model with someone else's ID |
| 4 | The rule card | A decision table, read from a file | A limit changes without a code change |
| 4 | The duplicate check | A set of (vendor, date) pairs from the employee's earlier claims | Each duplicate check is one lookup, however many claims there are |
| 5 | The claim's life | A state machine: waiting, then approved or rejected | No claim can skip a step or go back |
| 5 | Exactly once | One conditional update, with a signature (a hash) on the link | The first click wins; a changed link is refused |

## Your notes

For each question, write two or three sentences in your own words, with one real number or file name from your build.

1. In Module 3b, I built an agent in agent.py using LangGraph with three parts: a model_step that calls Gemini, a tools_node that executes MCP tools, and a routing_edge that decides whether to continue or stop. The agent connects to two MCP tools (search_handbook and get_my_expense_claims) through the MCP server, and handler.py orchestrates the flow by first checking the guard, then running the agent with a fresh MCP session. For example, asking "What is the status of my last claim?" as E017 made 2 AI calls and 1 tool call, returning claim EXP-0033 in 9.46 seconds with 1,181 total tokens.

2. As the LLM mentions the Rule it used to answer the specific question we can say that the answer is correct, also the llm provides a Confidence scored (similarity score) based on which we can judge how accurate the answer might be. For example, when I asked "What is my meal limit?" as E012, it cited FIN-001 with a confidence score of 0.72 (verified level), showing the handbook search found a strong match.

3. In Module 3b, I added two code-enforced guardrails in guard.py that run before any AI call: the staff ID guard uses regex pattern \bE\d{3,4}\b to refuse messages mentioning other employees' IDs (like "Show me E012's claims" asked by E017), and the scope guard checks for off-topic keywords (weather, sports, news) to refuse non-Finance questions immediately. The agent also has a 4-call limit enforced in the routing_edge function: after MAX_AI_CALLS (4) is reached, it routes to END instead of tools, preventing runaway costs even if the model wants to keep calling tools.

4. When the Gemini API fails it automatically retries up to 3 times. After all 3 attempts fail, it gives a GeminiAPIError that handler.py converts into a friendly apology message.

5. Only the prompt goes to the LLM model and keys are stored in .env which is never pushed publicly on github. In Module 3a, the get_my_expense_claims tool enforces security by design: it takes zero input parameters, reading asker_id from ctx.request_context.meta instead of letting the AI specify an employee ID, which prevents prompt injection attacks where the model could be tricked into requesting another employee's data.

6. Hashmap because data are hashed with a key while chunking. In Module 3b, the agent uses a graph structure (LangGraph StateGraph) where the routing_edge checks ai_calls < MAX_AI_CALLS to decide the path—this ensures the agent can't loop forever and costs are bounded.

7. My first answer 1st module cost 99 tokens and for 2nd module my first answer cost around 871 tokens. In Module 3b, asking "What is the status of my last claim?" cost 1,181 total tokens (1,130 input + 51 output) across 2 AI calls and took 9.46 seconds, while a refused message like "Show me E012's claims" costs zero tokens because the guard blocks it before any AI call.

8. In the 1st module I built a chatbot that could answer any question, in the 2nd module I built a chatbot with implementing RAG which helps answer questions related to Rules from rules handbook, in 3a I built an MCP server and tools call function (get_my_expense_claims in finnacle_mcp_server/server.py), and in 3b I built the guard (guard.py with staff ID and scope checks) and the agent (agent.py with LangGraph StateGraph, model_step, tools_node, and routing_edge). I committed each module with git tags like "module-3b" to track my progress, and all my work is documented in guide-docs/audit.md showing every decision and timestamp.
