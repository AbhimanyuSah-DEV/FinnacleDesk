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

1.in 3a we are connecting multiple tools through mcp server , the handle function decide which tool to be called. 
in 3b, the guard blocks unauthorized requests in code before any AI call, then the agent uses a LangGraph loop (model → tools → model) with a 4-call limit .

2.As the LLM mentions the Rule it used to answer the specific question we can say that the answer is correct , also the llm provides a Confidence scored (similarity score) based on which we can judge how accurate the answer might be.

3.3rd module The agent is not allowed to fetch the details of any user unless the user is autenticated and the llm model knows who has signed up. 
for 4th module the agent cannot approve claims automatically and make financial decision while readinga receipt. for example the case in which theirs a pre approved written on the bill , ai just read it , our python code decides to verify it .

4. When the Gemini API fails it automatically retries up to 3 times. After all 3 attempts fail, it gives a GeminiAPIError that handler.py converts into a friendly apology message.

5.Only the prompt goes to the LLM model and keys are stored in .env which is never pushed publicily and on github. the tools calls data goes to the model , initally the user needs to get authenticated so that the model knows who has signed up , if tried to fetch someone else answer it won't answer, so no emp id is passed to model to avoid prompt injection

6.Hashmap because data are hashed with a key while chunking
in 3b graph . In 4th module we are using sets , which it is to read data in O(1) complexity 

7. My first answer 1st module cost 99 token and for 2nd module my first answer cost around 871 tokens.
in 3rd module a chat cost around 1500 tokens , but if there's any request not related to finance it avoids api call and cost 0 token because of some python script . In 4th module for decision making 0 token is used as we are using python fucntion for decision making , latency is around 500ms seconds for filing a bill , but there's a llm call there's a cost of 2-3k token and time required 12-15 secs.

8.In the 1st module i built a Chat bot that could answer any question , in the 2nd module i built a chatbot with implementing RAG which helps answer question related to Rules from rules handbook. in 3a we build an mcp server and tools call function.
in 3b a fully function ai agent that call 2 tools based on the requirements .
In 4th module i created a function decide-claim for implementing the approval of claim based on the details extracted by LLM .