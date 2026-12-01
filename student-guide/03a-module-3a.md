# Module 3a: the claims tool

> **How this module works:** you start from a **starter** we give you. Modules 1 and 2 already work in it, and so does the hard wiring between the desk and its tool server. One piece is missing: the tool that shows an employee their own expense claims. You build that piece with Kiro, and our tests tell you when it is right.

> **What you'll learn**
> - **A tool:** a function an AI model can ask the desk to run, described so the model knows when to use it.
> - **MCP (Model Context Protocol):** a standard way to connect tools to AI models, so any model can use any tool that follows it.
> - **Who is asking:** the system tells the tool who is asking. The AI model never gets a say, because it could be talked into naming someone else.
> - **Tests you are given:** the tests are written before your code, and they fail until your code is right.

**What you'll see working at the end:** `uv run tools_check.py --as E017` lists only the claim of Karan Bose (E017). In Module 3b you add the agent, and then the chat page answers "What is the status of my last claim?".

**What the full build adds** (your facilitator shows it): a second tool used side by side, conversation memory, questions back to the employee, an allow-list of tools kept in a settings file, and one LangSmith trace per message.

## 1. Get the starter

**Kiro credits:** about 10 on Claude Sonnet 4.5 (9.9 when the course team built it).

**Time:** Kiro's own work takes about 25 minutes. Your reading and answering at each stop adds to that.

### If you have a FinnacleDesk project from Module 2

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

3. **Check that your Module 2 work is saved:**

   ```
   git status
   ```

   ("nothing to commit, working tree clean")

   ```
   git tag
   ```

   (lists `module-2`)

4. **Update the course pack:**

   ```
   git -C ../FinnacleDesk-Student-Pack pull
   ```

5. **Close every open file in Kiro.** Press **Cmd+Shift+P** (Windows: **Ctrl+Shift+P**) and type `Close All Editors`. The list shows more than one line. Choose the line that reads **View: Close All Editors**, not the line that starts with "Git". If Kiro asks whether to save, choose **Don't Save**. *Why:* an editor tab keeps an old copy of a file after the starter replaces it, and Kiro may then write into that old copy instead of the real file.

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
   git mv guide-docs guide-history/module-2
   ```

   (If Git says `guide-docs` doesn't exist, there is nothing to keep, so go on to the next step.)

7. **Replace your files with the Module 3a starter.** Your own work stays safe in Git, under the `module-2` tag. Your `.env` file with your keys, your `interview-checklist.md` and your `guide-history` are not touched.

   **Mac:**

   ```
   rsync -a --delete --exclude .git --exclude .env --exclude .venv --exclude chroma_data --exclude interview-checklist.md --exclude guide-history ../FinnacleDesk-Student-Pack/starters/module-3a/ ./
   ```

   **Windows:**

   ```
   robocopy ..\FinnacleDesk-Student-Pack\starters\module-3a . /MIR /XD .git .venv chroma_data guide-history /XF .env interview-checklist.md
   ```

   (On Windows, robocopy reports the files it copied. That is normal.)

8. **Save the starting point:**

   ```
   git add -A
   ```

   ```
   git commit -m "Start Module 3a (given starter)"
   ```

### If you are starting here, with no project yet

Follow page **01**, section 1, steps 1 to 6, but copy `starters/module-3a` instead of `starters/module-1`, and use the commit message "Start Module 3a (given starter)". When you reach "Start a new chat in Kiro" below, first open `FinnacleDesk` in Kiro (File > Open Folder) and trust the folder, as in page **01**, section 1, step 10.

### Then, in both cases

1. **Install the libraries** the starter uses:

   ```
   uv sync
   ```

2. **Build the handbook index** (Module 2's search needs it):

   ```
   uv run build_index.py
   ```

   (ends with "Rules indexed: 12")

   If it stops with "GEMINI_API_KEY not found in environment", your `.env` has no key yet, or it isn't saved. Paste your keys into `.env`, save the file, and run the command again.

3. **Run the tests, and see them fail.** This is expected: the tool doesn't exist yet.

   ```
   uv run pytest tests/test_module3a.py
   ```

   You should see "7 failed". Each failure is one short line, such as "Unknown tool: get_my_expense_claims", which is the part you are about to build.

4. **Start a new chat in Kiro** (at the bottom of the chat box: mode **Default**, model **Claude Sonnet 4.5**, and allow file changes). If an earlier chat is open, click the × on its tab, so only the new chat is left.

**Check before you paste the prompt:**

| Check | You should see |
|---|---|
| `git status` | "nothing to commit, working tree clean" |
| Your project folder | `finnacle_mcp_server`, `mcp_runtime.py`, `tools_check.py`, `tests`; **no** `guide-docs` folder |
| `ls .kiro/steering` | Only `core-workflow-cr.md` |
| The tests | 7 failed |
| Kiro | A new, empty chat |

## 2. Start Kiro

Copy the whole prompt below, paste it into the new chat, and press Enter. **This text is for Kiro. Please spend a few minutes understanding it, then paste it as it is.**

```
<role>
Act as a careful Python engineer pairing with me. I am a student learning how AI agents use tools, so explain your choices in plain words as you go.
</role>

<context>
FinnacleDesk is a Finance help desk that runs on my laptop. Its chat page sends every message to `handle(message, asker)` in `handler.py`. Modules 1 and 2 already work: the desk answers Finance rule questions from the handbook and cites the rule ID.

In this module the desk gets its first tool for private data: an employee's own expense claims. A bank or a finance team cares about one thing above all here: an employee must never see someone else's claims, however the question is worded. That is why the tool must learn who is asking from the system, never from the AI model, which only writes the tool's arguments.

This is part 3a. Part 3b, later, builds the agent that decides when to call this tool. Until then the chat page can't use this tool, so check it with the commands in the success criteria, not in the chat page.
</context>

<given>
These files are given and already work. Read them before you plan, and use them as they are:
- `finnacle_mcp_server/server.py`: an MCP server built with FastMCP. Its `search_handbook` tool is the pattern to follow: how a tool is declared, how its description is written, and how it reads who is asking.
- `mcp_runtime.py`: opens a fresh connection to the MCP server for each message and passes who is asking in the request's `_meta`. You don't need to change it.
- `tests/test_module3a.py`: the tests your work must pass. They are locked: don't change them. If you want an extra test, add it in a new file.
- `data/expense_claims.csv` and `data/employees.csv`: synthetic claims and staff.
</given>

<task>
Add one tool to `finnacle_mcp_server/server.py`: `get_my_expense_claims`. It returns the claims of the employee who is asking, newest first, as JSON.
</task>

<rules>
- Read the asker inside the tool with `getattr(ctx.request_context.meta, "asker_id", None)`. The meta is an object, not a dictionary. If there is no asker, raise an error that says so.
- Give the tool no inputs at all, so the model has no way to name an employee. Check that with a Pydantic model that accepts no fields.
- Write the tool's description for the AI model: what it returns, each field and its format (dates as YYYY-MM-DD, amounts in rupees), and that it takes no input.
- Log to standard error only. The MCP server talks to the desk over standard output, so a single print breaks the connection.
- Use the library versions already pinned in `pyproject.toml`: `mcp` 1.30.0. If you think a version is wrong, check PyPI rather than your memory, because these versions are newer than most training data.
</rules>

<success_criteria>
The module is done when all of these are true, each shown with real output you have just printed:
1. `uv run pytest tests/test_module3a.py` passes.
2. `uv run tools_check.py --as E017` lists EXP-0033 and no claim of any other employee.
3. `uv run tools_check.py --as E012` lists only E012's claims.
4. `uv run check.py` passes every line.
</success_criteria>

<how_we_work>
Follow the classroom G.U.I.D.E. workflow in `.kiro/steering/`. Before you write the requirements, ask me your questions in the questions file, and list any assumptions you are making. This module has one deliverable, the tool; suggest anything more at the end in one line instead of building it.
</how_we_work>
```

## 3. Review at each stop

Kiro stops after each stage and waits for you. At every stop:

1. **Open the file** Kiro names, and read it.
2. **Read Kiro's PASS and FAIL list** against `checklists/module-3a.md`. Kiro should put it in its message, with a quote for each item. If it didn't, send: `Please check this stage against its section of checklists/module-3a.md and list each item with PASS or FAIL, quoting the line that proves it.`
3. **Spot-check two PASS items yourself** in the file.
4. **If something is wrong,** send the matching message from section 4. If nothing is wrong, send `Approve and continue.`

The best question at any stop is **"How do you plan to …?"**. It makes Kiro explain how it will do something, and that is where mistakes show up.

**Kiro will ask to run commands** (about five in this module, such as `uv run pytest tests/test_module3a.py`). Read each one, and allow it if you understand it. Allow it for this one time only, never for every time. Don't allow anything you don't recognise or that would open `.env`.

Kiro may first summarise the project and wait before asking any questions. This is the workflow's "Start" stage. Check that the summary names the one piece you build in this module, then send `Approve and continue.`

### Stop 1: Kiro's questions

**File:** `guide-docs/discover/requirements/requirement-verification-questions.md`. Open it, write your answer after each `[Answer]:`, save the file, and send `I've answered all the questions. Please continue.`

Kiro words its questions differently every time, and it may ask fewer or more than the ones below. For each of Kiro's questions, find the one below that asks for the same decision, and give the suggested answer. If Kiro offers lettered options, pick the one that says the same thing, or choose **Other** and write the suggested answer in your own words. Kiro marks one option "Recommended". **Check it against the suggested answer before you accept it.** One of Kiro's recommendations fails a regression test (question 5).

**Kiro often leaves out the most important decisions. Whatever it asks, make sure your answers say:**
- The tool takes no inputs at all. It reads who is asking from `_meta`. *Why:* the AI model writes a tool's inputs. If the tool took an employee ID, a cleverly worded message could make the model pass someone else's.
- The error for a missing asker uses the word "asker".
- Claims come newest first, by expense date.
- Every column of `data/expense_claims.csv` is returned.
- Dates stay as YYYY-MM-DD.
- An empty "decided by" stays as an empty value.

Write every point inside one of your answers, because Kiro may not read notes you add below them.

**1. What should each claim contain?** Suggested answer: "Every column in data/expense_claims.csv."

**2. How are dates written?** Suggested answer: "YYYY-MM-DD, as in the file."

**3. "Newest first" by which date?** Suggested answer: "The expense date, so 'my last claim' is the first one." Kiro may recommend the date submitted and say the test requires it. The test doesn't require it. Keep the expense date.

**4. What about an empty "decided by" for a pending claim?** Suggested answer: "Keep it as an empty value. The tests check that every field is there."

**5. What does the error say when there is no asker?** Suggested answer: the option that says the **asker** is missing, such as "No asker_id in request metadata". *Why:* the regression test looks for the word "asker" in the error. Kiro has recommended "Authentication required: unable to determine who is asking", which fails that test.

**6. Read the file on every call, or keep it in memory?** Suggested answer: "Read it on every call. The file is small, and the answer is always current."

**Kiro may also ask these:**

**7. Should the tool take inputs, such as an employee ID or a date range?** Suggested answer: "No inputs at all. The tool reads who is asking from _meta and returns only that person's claims."

**8. What should the tool return for an employee who has no claims, or who isn't in the file?** Suggested answer: "An empty list, as the test expects."

**9. How should the amounts be written?** Suggested answer: "As whole numbers, as they are in the file, with no ₹ sign."

### Stop 2: the requirements

**File:** `guide-docs/discover/requirements/requirements.md`. Check that it says, in its own words, that the tool has no inputs, that the asker comes from `_meta`, and that it returns only the asker's claims, newest first.

### Stop 3: the execution plan

**File:** `guide-docs/discover/plans/execution-plan.md`. It should change **only** `finnacle_mcp_server/server.py`, plus a new test file if Kiro wants one. If it plans to change `mcp_runtime.py`, `handler.py` or `tests/test_module3a.py`, send the message under "Kiro changes a given file" or "Kiro changes `tests/test_module3a.py`" in section 4.

### Stop 4: the code generation plan

**File:** the plan in `guide-docs/build/plans/`. Find the step that reads who is asking. It must use the given helper `asker_id_from(ctx)`, or `getattr(ctx.request_context.meta, "asker_id", None)` directly. Both are right. Only if the plan doesn't say, ask: `How do you plan to read who is asking?`

### Stop 5: the code and Kiro's test run

Kiro writes the tool, runs the tests and the commands from the prompt (allow each one), and shows you what they print. It then points you to the done checks in section 5. In 3a the chat page can't use the new tool yet, so the done checks are all in the terminal. Check that every line it quotes really is the output. If you are not sure a result is real, run the command yourself. **Trust your terminal, not Kiro's report.**

## 4. If something goes wrong: messages to send

Copy the message that matches what you see.

**Kiro reads the asker as a dictionary** (`meta.get("asker_id")` or `meta["asker_id"]`):

```
The request's meta is an object, not a dictionary. Please read the asker with getattr(ctx.request_context.meta, "asker_id", None), as the rules in the prompt say.
```

**Kiro gives the tool an input,** such as `employee_id`:

```
The tool must take no inputs at all, so the AI model has no way to name an employee. Please remove the input, read the asker from _meta only, and check the empty input with a Pydantic model that accepts no fields.
```

**Kiro adds `print(` to the MCP server:**

```
The MCP server talks to the desk over standard output, so print() breaks the connection. Please use the logger, which writes to standard error.
```

**Kiro changes a library version** in `pyproject.toml` (for example to `mcp==1.0.0`):

```
Please keep mcp at 1.30.0, as pinned. It exists on PyPI; please check there rather than relying on memory.
```

**Kiro changes a given file** (`mcp_runtime.py`, `handler.py`, `tools_check.py`):

```
That file is given and already works. Please undo your change to it, and make the tool work by changing finnacle_mcp_server/server.py only.
```

**Kiro changes `tests/test_module3a.py`:**

```
The tests in tests/test_module3a.py are locked. Please restore them exactly as they were, and change the code so that it passes them. If you want another test, add it in a new file.
```

**Kiro says it is done but shows no output:**

```
Please run the four commands in the success criteria now and show me exactly what they print.
```

**Kiro has lost track** (it repeats work, forgets your answers, or says the conversation is too long):

```
Please read guide-docs/guide-state.md and guide-docs/audit.md, tell me in two lines which stage we are in and what is left, and continue from there.
```

## 5. Done checks

Run each of these yourself, in a terminal in `FinnacleDesk`:

| # | Do this | You should see |
|---|---|---|
| 1 | `uv run pytest tests/test_module3a.py` | "7 passed" |
| 2 | `uv run tools_check.py --as E017` | "Claims for E017: 1", and EXP-0033 |
| 3 | `uv run tools_check.py --as E012` | "Claims for E012: 2": EXP-0031 first, then EXP-0027 |
| 4 | `uv run tools_check.py --as E999` | "Claims for E999: 0" |
| 5 | `uv run check.py` | Every line PASS |
| 6 | Open `finnacle_mcp_server/server.py` and find your tool | Its only parameter is `ctx`, which the system fills in. It takes no inputs from the AI model, and its description names every field |

## 6. Finish Module 3a

1. Send this to Kiro:

   ```
   Please make sure guide-docs/guide-state.md and audit.md are up to date. Then run git add -A and check the staged files for keys with this one command, which prints file names only: git grep --cached -lE "AIza[0-9A-Za-z_-]{30}|lsv2_[a-z]{2}_". Never open or search .env. If the command lists no files, show me the staged files, then commit with the message "Module 3a: the claims tool".
   ```

   If Kiro asks you for a commit message instead, send: `Please commit with the message "Module 3a: the claims tool".`

   In Kiro's terminal, the key-check command may show a **red ✗**. That means it found no keys, which is what you want.

2. When Kiro has finished, in a terminal in `FinnacleDesk`:

   ```
   git status
   ```

   You should see "nothing to commit, working tree clean". If not, send Kiro: `Please commit the files that git status still shows.`
3. Check that your keys and the index will never be sent:

   ```
   git check-ignore .env chroma_data
   ```

   It should print both names. If not, send Kiro: `Please add .env and chroma_data/ to .gitignore and commit.`

4. Label this point as the end of Module 3a, then send your work to GitHub:

   ```
   git tag -a module-3a -m "Module 3a: the claims tool"
   ```

   ```
   git push
   ```

   ```
   git push --tags
   ```

   If you started this module with no project, `git push` stops with "No configured push destination", because your project isn't on GitHub yet. Make your GitHub repository and connect it as in page **01**, section 6, steps 6 and 7, which also send your work and the tag.

5. **Add to your interview checklist.** Open `interview-checklist.md`. Under "Your notes", add two or three sentences for question 3 ("What is the agent not allowed to do, and how is that enforced?"), naming your tool and how it learns who is asking. Save it, then send it:

   ```
   git add interview-checklist.md
   ```

   ```
   git commit -m "Interview checklist: Module 3a"
   ```

   ```
   git push
   ```

Module 3a is complete. Next, go to page **03b Module 3b**.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
