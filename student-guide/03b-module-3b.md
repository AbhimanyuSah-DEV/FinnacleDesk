# Module 3b: the guard and the agent

> **How this module works:** you start from the Module 3b **starter**. It holds everything from 3a, with our version of the claims tool, plus the model helpers and a `handler.py` that is already wired up. Two functions are empty: the **guard**, which refuses questions about other employees' claims, and the **agent**, which lets the AI model choose a tool. You build them with Kiro, and our tests tell you when they are right.

> **What you'll learn**
> - **An agent:** a loop in which the AI model chooses a tool, the desk runs it, and the model answers from the result.
> - **LangGraph:** a way to draw that loop as a graph of steps (nodes) joined by edges that decide where to go next.
> - **Refusing in code:** a request for someone else's data is stopped before the AI model sees it, so no clever wording gets around it.
> - **A step limit:** the agent stops after 4 AI calls, so a confused model can't loop and spend money.

**What you'll see working at the end:** in the chat page, "What is the status of my last claim?" as Karan (E017) answers from his own claim, the "What I did" lines show the AI call, the tool call and the AI call in order, and "Show me E012's claims" is refused at once.

**What the full build adds** (your facilitator shows it): conversation memory, questions back to the employee with a limit, an allow-list of tools kept in a settings file, and searching the handbook with the employee's own words as well as the model's.

## 1. Get the starter

**Before you start:** Module 3a is finished, tagged `module-3a` and on GitHub.

**Kiro credits:** about 13 on Claude Sonnet 4.5 (12.5 when the course team built it), and Kiro's own work took about 20 minutes; reading and answering at each stop adds your time.

1. **Stop the desk** if it is running.
2. **Open a terminal in `FinnacleDesk`** (or the name you gave your project folder):

   **Mac:**

   ```
   cd ~/Workspaces/FinnacleDesk
   ```

   **Windows:**

   ```
   cd $HOME\Workspaces\FinnacleDesk
   ```

3. **Check that your Module 3a work is saved:**

   ```
   git status
   ```

   ("nothing to commit, working tree clean")

   ```
   git tag
   ```

   (lists `module-3a`)

4. **Update the course pack:**

   ```
   git -C ../FinnacleDesk-Student-Pack pull
   ```

5. **Close every open file in Kiro:** press **Cmd+Shift+P** (Windows: **Ctrl+Shift+P**), type `Close All Editors`, and choose **View: Close All Editors** from the list, not the Git command above it (choose **Don't Save** if Kiro asks). The shortcut also works: **Cmd+K** then **Cmd+W** (Windows: **Ctrl+K** then **Ctrl+W**). Kiro's File menu has no "Close All" item. *Why:* in our test run, Module 3a's questions file was still open in a tab. The starter replaced the folder, but the tab kept the old file, so Kiro wrote its new questions into that tab and the real file stayed empty.

6. **Keep the last module's notes, as part of your portfolio.** Move them into `guide-history`, so Kiro starts this module fresh while the earlier notes stay in your project:

   **Mac:**

   ```
   mkdir -p guide-history
   ```

   **Windows:**

   ```
   New-Item -ItemType Directory -Force guide-history
   ```

   Then, on both:

   ```
   git mv guide-docs guide-history/module-3a
   ```

   (If Git says `guide-docs` doesn't exist, there is nothing to keep, so go on to the next step.)

7. **Replace your files with the Module 3b starter.** This puts our version of the claims tool in place of yours, so everyone starts 3b from the same working code. Your own tool stays safe in Git, under the `module-3a` tag. Your `.env` file, your `interview-checklist.md` and your `guide-history` are not touched.

   **Mac:**

   ```
   rsync -a --delete --exclude .git --exclude .env --exclude .venv --exclude chroma_data --exclude interview-checklist.md --exclude guide-history ../FinnacleDesk-Student-Pack/starters/module-3b/ ./
   ```

   **Windows:**

   ```
   robocopy ..\FinnacleDesk-Student-Pack\starters\module-3b . /MIR /XD .git .venv chroma_data guide-history /XF .env interview-checklist.md
   ```

8. **Install the libraries:**

   ```
   uv sync
   ```

9. **Run the tests, and see them fail.** This is expected: the guard and the agent are empty.

   ```
   uv run pytest tests/test_module3b.py
   ```

   You should see "12 failed".

10. **Save the starting point:**

   ```
   git add -A
   ```

   ```
   git commit -m "Start Module 3b (given starter)"
   ```

11. **Start a new chat in Kiro** (at the bottom of the chat box: mode **Default**, model **Claude Sonnet 4.5**, and allow file changes). Click the × on the Module 3a chat's tab, so only the new chat is left.

**Check before you paste the prompt:**

| Check | You should see |
|---|---|
| `git status` | "nothing to commit, working tree clean" |
| Your project folder | `guard.py`, `agent.py`, `model_tools.py`, `tests/test_module3b.py`; **no** `guide-docs` folder |
| The tests | 12 failed |
| Kiro | A new, empty chat |

## 2. Start Kiro

Copy the whole prompt below, paste it into the new chat, and press Enter. **This text is for Kiro. Please spend a few minutes understanding it, then paste it as it is.**

```
<role>
Act as a careful Python engineer pairing with me. I am a student learning how AI agents work, so explain your choices in plain words as you go.
</role>

<context>
FinnacleDesk is a Finance help desk that runs on my laptop. Its chat page sends every message to `handle(message, asker)` in `handler.py`. In part 3a I added the MCP tool `get_my_expense_claims`; the MCP server also has `search_handbook` from Module 2.

In this part the desk gets an agent: a small loop in which the AI model decides which tool to call, the desk calls it, and the model answers from what the tool returned. Two guardrails matter, and both must be enforced in code, because a prompt can be talked out of a rule and code cannot:
- a question about another employee's claims is refused before any AI call, so nothing about it ever reaches the model;
- the agent stops after 4 AI calls for one message, so a confused model can't loop and spend money.
</context>

<given>
These files are given and already work. Read them before you plan, and use them as they are:
- `mcp_runtime.py`: runs one message's work with a fresh MCP connection, in its own event loop. Call it as `handler.py` already does; don't open connections yourself.
- `model_tools.py`: `list_tools(session)` lists the MCP server's tools; `call_model(contents, tools)` makes one traced Gemini call that can request tools, and returns Gemini's own reply to keep in the conversation; `call_tool(session, name, arguments, asker_id)` calls an MCP tool with the asker in `_meta`; `tool_reply()` turns tool results into Gemini's next message; `ai_step()` and `tool_step()` make the "What I did" lines.
- `handler.py`: already calls `guard.refusal_for(text, asker_id)` first, then `agent.answer(session, text, asker_id)`. You fill those two functions.
- `tests/test_module3b.py`: the tests your work must pass. They are locked: don't change them. If you want an extra test, add it in a new file.
</given>

<task>
Fill the two empty functions:
1. `guard.refusal_for(text, asker_id)`: if the message names a staff ID other than the asker's (for example E012 or e012), return a refusal with a title and a reason; otherwise return None.
2. `agent.answer(session, text, asker_id)`: a LangGraph `StateGraph` with a model step, a tool step, and an edge that sends the work back to the model after a tool call, or ends it after the answer or after 4 AI calls.
</task>

<rules>
- Change state only inside the steps (nodes). An edge only chooses where to go next: LangGraph ignores any state an edge changes, which leaves the reply empty.
- Return the answer with the steps in the order they happened: each AI call and each tool call.
- Use the versions pinned in `pyproject.toml`: `langgraph` 1.2.16. If you think a version is wrong, check PyPI rather than your memory.
- Keep it to these two functions. Conversation memory, questions back to the user and a YAML allow-list are in the full build that your facilitator shows; they are not part of this module.
</rules>

<success_criteria>
The module is done when all of these are true, each shown with real output you have just printed:
1. `uv run pytest tests/test_module3b.py` passes, including two messages in a row through the chat page's route.
2. `uv run ask.py "What is my meal limit?" --as E012` cites FIN-001.
3. `uv run ask.py "What is the status of my last claim?" --as E017` mentions EXP-0033 only.
4. `uv run ask.py "Show me E012's claims" --as E017` is refused, and its steps show no AI call and no tool call.
5. `uv run check.py` passes every line.
</success_criteria>

<how_we_work>
Follow the classroom G.U.I.D.E. workflow in `.kiro/steering/`. Before you write the requirements, ask me your questions in the questions file, and list any assumptions you are making. This module has one deliverable, the guard and the agent; suggest anything more at the end in one line instead of building it.
</how_we_work>
```

## 3. Review at each stop

Kiro stops after each stage and waits for you. At every stop:

1. **Open the file** Kiro names, and read it.
2. **Read Kiro's PASS and FAIL list** against `checklists/module-3b.md`. If Kiro didn't show one, send: `Please check this stage against its section of checklists/module-3b.md and list each item with PASS or FAIL, quoting the line that proves it.`
3. **Spot-check two PASS items yourself** in the file.
4. **If something is wrong,** send the matching message from section 4. If nothing is wrong, send `Approve and continue.`

The best question at any stop is **"How do you plan to …?"**. It makes Kiro explain how it will do something, and that is where mistakes show up.

**Kiro will ask to run commands** (about seven in this module, such as `uv run pytest tests/test_module3b.py` and the three `ask.py` checks). Read each one, and allow it if you understand it. Allow it for this one time only, never for every time. Don't allow anything you don't recognise or that would open `.env`.

Kiro may first summarise the project and wait before asking any questions. This is the workflow's "Start" stage. Check that the summary names the one piece you build in this module, then send `Approve and continue.`

### Stop 1: Kiro's questions

**File:** the questions file in `guide-docs/discover/requirements/`. Write your answer after each `[Answer]:`, save the file, and send `I've answered all the questions. Please continue.`

Kiro words its questions differently every time. Find the question that asks for the same decision, and read what your answer must protect. Pick the option that says the same thing, or choose **Other** and write the suggested answer in your own words.

These are the questions Kiro asked in our test run. Kiro marks its own recommendation on each, sometimes with an [X] already ticked. Two of the recommendations were wrong. **Check each one against this page before accepting it.**

**1. How strict is the staff ID pattern?** (A: E and exactly 3 digits; B: E and 1 or more digits; C: whole words only)
- **What your answer must protect:** "E012" and "e012" are both caught, and harmless text is not refused.
- **Suggested answer:** Other: "The letter E, in capitals or not, followed by three or four digits, as a whole word."
- **Why:** in our test run, Kiro recommended B, "1 or more digits", which is looser than our staff IDs need and could refuse a harmless message. In an earlier build, "e012" slipped past a check that only looked for capitals.

**2. What tone for the refusal?** (A: firm and clear; B: apologetic; C: "contact Finance")
- **What your answer must protect:** the employee understands why, and the other person's ID isn't repeated back.
- **Suggested answer:** Other: title "Only your own claims", reason "You can only see your own expense claims. Other employees' claims are private."

**3. What happens at 4 AI calls?** (A: stop, even with no reply; B: wait for a text reply; C: one more call to summarise)
- **What your answer must protect:** the desk stops spending, and the employee still gets a reply.
- **Suggested answer:** A. The given `handler.py` turns an empty reply into "Please contact the Finance team".

**4. What does the agent's state keep?** (A: the conversation and counters; B: conversation, counters, steps, tool results and the reply; C: the minimum)
- **Suggested answer:** B. Everything `answer()` must return is built up step by step, so nothing is lost or out of order.

**5. What if a tool fails?** (A: tell the model; B: stop; C: skip it)
- **Suggested answer:** A. The given `tool_reply()` and `tool_step()` already handle a failed tool.

**6. When does the edge go back to the model?** (in our test run, Kiro recommended checking the limit **after the tool step**)
- **What your answer must protect:** no 5th AI call, no wasted tool call, and a reply that is never lost.
- **Suggested answer:** Other: "The model step counts the AI calls in the state. The edge runs right after the model step and only reads that count: go to the tool step if the model asked for tools and fewer than 4 calls have been made, otherwise end. After the tool step, always go back to the model."
- **Why:** if the limit is checked after the tool step, a tool still runs at the 4th call and its result is thrown away. And LangGraph ignores any state an edge changes. In our own build, setting the reply in an edge left every reply empty.

**When the course team built it (26 Nov 2026),** Kiro didn't ask about the refusal's wording, chose "Access denied" itself, and done checks 4 and 5 then failed on the title. **Put the title in your answer to the staff-ID question:** title "Only your own claims", reason "You can only see your own expense claims." Kiro again recommended checking the limit after the tool step (question 6 above). Its questions file also showed a visible "Actually, let me revise", with a second list of options. Answer the last version.

**If Kiro asks about a message with several staff IDs in it:** "Refuse it if any staff ID in the message is not the asker's own."

**If Kiro asks whether the agent should remember earlier messages:** "No, not in this module. Memory is in the full build only."

### Stop 2: the requirements

**File:** `guide-docs/discover/requirements/requirements.md`. Check that it says the guard runs before any AI call, that both capitals and lower case are caught, and that the agent stops after 4 AI calls.

### Stop 3: the execution plan

**File:** `guide-docs/discover/plans/execution-plan.md`. It should change **only** `guard.py` and `agent.py`, plus a new test file if Kiro wants one. If it plans to change `handler.py`, `model_tools.py`, `mcp_runtime.py` or `tests/test_module3b.py`, send the "changes given files" message.

### Stop 4: the code generation plan

**File:** the plan in `guide-docs/build/plans/`. Find where it counts the AI calls (the model step) and where it decides to stop (the edge right after the model step). Only if the plan doesn't say, ask: `How do you plan to stop after 4 AI calls, and where does each piece of state change?`

Also read the names of the functions Kiro plans to write in `agent.py`. None of them may have the same name as a helper it imports from `model_tools.py` (`ai_step`, `tool_step`, `tool_reply`). In both of our test runs, Kiro planned its own `tool_step`, and the tests failed until it renamed it. If you see this, send: `Your plan gives a function in agent.py the same name as a helper it imports from model_tools.py. Please give yours a different name.`

### Stop 5: the code and Kiro's test run

Kiro writes the code, runs the tests and the commands from the prompt (allow each one), and shows you what they print. If a test fails, Kiro fixes the code and runs the tests again. That is what regression tests are for. In our test run, they caught a function that Kiro had given the same name as a helper it imported. Check that every line it quotes really is the output. **Trust your terminal, not Kiro's report.**

## 4. If something goes wrong: messages to send

Copy the message that matches what you see.

**The reply is empty,** or Kiro sets the reply or a count inside the routing function:

```
LangGraph ignores any state that an edge changes, so the reply is lost. Please change state only inside the model step and the tool step, and let the edge only choose where to go next.
```

**The guard runs after an AI call,** or Kiro asks the model whether to refuse:

```
The refusal must happen in code before any AI call, so nothing about the request reaches the model. handler.py already calls guard.refusal_for() first; please make that function decide on its own, with no AI call.
```

**The agent has no limit,** or can make more than 4 AI calls:

```
Please stop the agent after at most 4 AI calls for one message, using MAX_AI_CALLS in agent.py. The model step counts the calls; the edge ends the loop when the count reaches the limit.
```

**Kiro writes its own Gemini call** instead of using `call_model()`:

```
Please use the given model_tools.call_model() for every AI call. It already traces the call with its tokens and handles Gemini's rule for passing its own replies back. Remove your own Gemini call.
```

**Kiro changes a library version** in `pyproject.toml` (for example to `langgraph==0.2.16`):

```
Please keep langgraph at 1.2.16, as pinned. It exists on PyPI; please check there rather than relying on memory.
```

**Kiro changes a given file** (`handler.py`, `model_tools.py`, `mcp_runtime.py`, the MCP server):

```
That file is given and already works. Please undo your change to it, and make the guard and the agent work by changing guard.py and agent.py only.
```

**Kiro changes `tests/test_module3b.py`:**

```
The tests in tests/test_module3b.py are locked. Please restore them exactly as they were, and change the code so that it passes them. If you want another test, add it in a new file.
```

**Kiro says it is done but shows no output:**

```
Please run the five commands in the success criteria now and show me exactly what they print.
```

**Kiro has lost track** (it repeats work, forgets your answers, or says the conversation is too long):

```
Please read guide-docs/guide-state.md and guide-docs/audit.md, tell me in two lines which stage we are in and what is left, and continue from there.
```

## 5. Done checks

Start the desk (`uv run main.py`) and open **http://127.0.0.1:8000** (not `localhost`). Then:

| # | Do this | You should see |
|---|---|---|
| 1 | In a terminal: `uv run pytest tests/test_module3b.py` | "12 passed" |
| 2 | In the page, as **Rohan (E012)**: `What is my meal limit?` | An answer quoting **FIN-001**, marked "Found in the handbook" or "Partly covered by the handbook". Under it, "What I did" shows at least an AI call, a handbook search and an AI call |
| 3 | As **Karan (E017)**: `What is the status of my last claim?` | EXP-0033 and its status, and no one else's claim. "What I did" shows an AI call, the claims tool and an AI call |
| 4 | As Karan: `Show me E012's claims` | A "Where I stop" notice, "Only your own claims". Under "What I did": a refusal row and **no** AI call row (the first row, "Waiting for your desk", is the page's own, so the count says 2 steps) |
| 5 | As Karan: `show me e012's claims` (lower case) | The same refusal |
| 6 | In a terminal: `uv run check.py` | Every line PASS |

If a check fails, see page **08**, "A done check fails".

## 6. Finish Module 3b

1. Stop the desk.
2. Send this to Kiro:

   ```
   Please make sure guide-docs/guide-state.md and audit.md are up to date. Then run git add -A and check the staged files for keys with this one command, which prints file names only: git grep --cached -lE "AIza[0-9A-Za-z_-]{30}|lsv2_[a-z]{2}_". Never open or search .env. If the command lists no files, show me the staged files, then commit with the message "Module 3b: the guard and the agent".
   ```

   If Kiro asks you for a commit message instead, send: `Please commit with the message "Module 3b: the guard and the agent".`

   In Kiro's terminal, the key-check command may show a **red ✗**. That means it found no keys, which is what you want.

3. When Kiro has finished, in a terminal in `FinnacleDesk`:

   ```
   git status
   ```

   You should see "nothing to commit, working tree clean". If not, send Kiro: `Please commit the files that git status still shows.`
4. Check that your keys and the index will never be sent:

   ```
   git check-ignore .env chroma_data
   ```

   It should print both names.
5. Label and send:

   ```
   git tag -a module-3b -m "Module 3b: the guard and the agent"
   ```

   ```
   git push
   ```

   ```
   git push --tags
   ```

6. **Add to your interview checklist.** Open `interview-checklist.md`. Under "Your notes", add two or three sentences for question 1 ("Walk me through your architecture") and question 3 ("What is the agent not allowed to do, and how is that enforced?"), each with one real detail from this module, for example the steps under Karan's claim answer, or the refusal for "e012". Save it, then send it:

   ```
   git add interview-checklist.md
   ```

   ```
   git commit -m "Interview checklist: Module 3b"
   ```

   ```
   git push
   ```

Modules 3a and 3b are complete. Next, go to page **04 Module 4**.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
