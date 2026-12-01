# Module 3a: the claims tool

> **How this module works:** you start from a **starter** we give you. Modules 1 and 2 already work in it, and so does the hard wiring between the desk and its tool server. One piece is missing: the tool that shows an employee their own expense claims. You build that piece with Kiro, and our tests tell you when it is right.

> **What you'll learn**
> - **A tool:** a function an AI model can ask the desk to run, described so the model knows when to use it.
> - **MCP (Model Context Protocol):** a standard way to connect tools to AI models, so any model can use any tool that follows it.
> - **Who is asking:** the system tells the tool who is asking. The AI model never gets a say, because it could be talked into naming someone else.
> - **Tests you are given:** the tests are written before your code, and they fail until your code is right.

**What you'll see working at the end:** `uv run tools_check.py --as E017` lists only Karan's claim. In Module 3b you add the agent, and then the chat page answers "What is the status of my last claim?".

**What the full build adds** (your facilitator shows it): a second tool used side by side, conversation memory, questions back to the employee, an allow-list of tools kept in a settings file, and one LangSmith trace per message.

## 1. Get the starter

**Kiro credits:** about 10 on Claude Sonnet 4.5 (9.9 when the course team built it), and Kiro's own work took about 25 minutes; reading and answering at each stop adds your time.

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

5. **Close every open file in Kiro:** press **Cmd+Shift+P** (Windows: **Ctrl+Shift+P**), type `Close All Editors`, and choose **View: Close All Editors** from the list, not the Git command above it (choose **Don't Save** if Kiro asks). The shortcut also works: **Cmd+K** then **Cmd+W** (Windows: **Ctrl+K** then **Ctrl+W**). Kiro's File menu has no "Close All" item. *Why:* an editor tab keeps an old copy of a file after the starter replaces it, and Kiro may then write into that old copy instead of the real file.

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

1. **Open a terminal in your `Workspaces` folder:**

   **Mac:**

   ```
   cd ~/Workspaces
   ```

   **Windows:**

   ```
   cd $HOME\Workspaces
   ```

2. **Update the course pack:**

   ```
   git -C FinnacleDesk-Student-Pack pull
   ```

3. **Copy the starter into a new project folder.** If a folder named `FinnacleDesk` already exists in `Workspaces`, don't copy into it. Use another name, such as `FinnacleDesk-3`, everywhere this page says `FinnacleDesk`.

   **Mac:**

   ```
   cp -R FinnacleDesk-Student-Pack/starters/module-3a FinnacleDesk
   ```

   **Windows:**

   ```
   Copy-Item -Recurse FinnacleDesk-Student-Pack\starters\module-3a FinnacleDesk
   ```

   Then copy your interview checklist into it. **Mac:** `cp FinnacleDesk-Student-Pack/interview-checklist.md FinnacleDesk/` **Windows:** `Copy-Item FinnacleDesk-Student-Pack\interview-checklist.md FinnacleDesk\`

4. **Go into `FinnacleDesk`,** and make it a Git project with your name on the commits:

   ```
   cd FinnacleDesk
   ```

   ```
   git init -b main
   ```

   `-b main` names your branch `main`, the name GitHub uses. Without it, Git on some laptops (Windows, in our test) names the branch `master`, and a later `git push -u origin main` fails.

   ```
   git config --local user.name "Your Name"
   ```

   ```
   git config --local user.email "you@example.com"
   ```

5. **Make your `.env` file.** Copy `.env.example` to `.env`, and open it in a text editor:

   **Mac:**

   ```
   cp .env.example .env
   ```

   ```
   open -e .env
   ```

   **Windows:**

   ```
   Copy-Item .env.example .env
   ```

   ```
   notepad .env
   ```

   Paste your own Gemini and LangSmith keys after the `=` signs (no spaces or quotes). **Save the file** and close the editor. Never paste a key into Kiro's chat.
6. **Save the starting point:**

   ```
   git add -A
   ```

   ```
   git commit -m "Start Module 3a (given starter)"
   ```

7. **Open `FinnacleDesk` in Kiro** (File > Open Folder). If Kiro asks whether you trust the folder, or shows **Restricted Mode**, choose to trust the folder: Kiro can't work on your project until you do.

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

   You should see "7 failed". Each failure is one short line, such as "Unknown tool: get_my_expense_claims", which is the piece you are about to build.

4. **Start a new chat in Kiro** (at the bottom of the chat box: mode **Default**, model **Claude Sonnet 4.5**, and allow file changes). If an earlier chat is open, click the × on its tab, so only the new chat is left.

**Check before you paste the prompt:**

| Check | You should see |
|---|---|
| `git status` | "nothing to commit, working tree clean" |
| Your project folder | `finnacle_mcp_server`, `mcp_runtime.py`, `tools_check.py`, `tests`; **no** `guide-docs` folder |
| `.kiro/steering` | Only `core-workflow-cr.md` |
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
2. **Read Kiro's PASS and FAIL list** against `checklists/module-3a.md`. If Kiro didn't show one, send: `Please check this stage against its section of checklists/module-3a.md and list each item with PASS or FAIL, quoting the line that proves it.`
3. **Spot-check two PASS items yourself** in the file.
4. **If something is wrong,** send the matching message from section 4. If nothing is wrong, send `Approve and continue.`

The best question at any stop is **"How do you plan to …?"**. It makes Kiro explain how it will do something, and that is where mistakes show up.

**Kiro will ask to run commands** (about five in this module, such as `uv run pytest tests/test_module3a.py`). Read each one, and allow it if you understand it. Allow it for this one time only, never for every time. Don't allow anything you don't recognise or that would open `.env`.

Kiro may first summarise the project and wait before asking any questions. This is the workflow's "Start" stage. Check that the summary names the one piece you build in this module, then send `Approve and continue.`

### Stop 1: Kiro's questions

**File:** the questions file in `guide-docs/discover/requirements/`. Write your answer after each `[Answer]:`, save the file, and send `I've answered all the questions. Please continue.`

Kiro words its questions differently every time, and may ask fewer or more. Find the question that asks for the same decision, and read what your answer must protect. Kiro's letters change from run to run, so pick the option that says the same thing, or choose **Other** and write the suggested answer in your own words.

These are the questions Kiro asked in our test run, with its letters. Kiro marks one option "Recommended" each time. **Check its recommendation against the tests and this page before accepting it.** In our test run, one recommendation would have failed a regression test.

**1. What should each claim contain?** (A: all the columns; B: only the essential ones; C: nested groups)
- **What your answer must protect:** the model can answer common questions without guessing.
- **Suggested answer:** A, every column in `data/expense_claims.csv`.

**2. How are dates written?** (A: YYYY-MM-DD as in the file; B: with a time; C: a number)
- **Suggested answer:** A. The prompt asks for YYYY-MM-DD.

**3. "Newest first" by which date?** (A: the expense date; B: the date submitted; C: the claim ID)
- **Suggested answer:** A, the expense date, so "my last claim" is the first one.

**4. What about an empty "decided by" for a pending claim?** (A: keep it as an empty text; B: null; C: leave the field out)
- **Suggested answer:** A. The tests check that every field is there.

**5. What does the error say when there is no asker?**
- **What your answer must protect:** the tool never returns claims without knowing who is asking, and the error says so.
- **Suggested answer:** the option that says the **asker** is missing (in our test run, A: "No asker_id in request metadata").
- **Why:** in our test run, Kiro recommended "Authentication required: unable to determine who is asking", which never says "asker", so the regression test would fail. Kiro had even noted that the test looks for that word.

**6. Read the file on every call, or keep it in memory?** (A: every call; B: once at start; C: a database)
- **Suggested answer:** A. The file is small, and the answer is always current.

**When the course team built it (26 Nov 2026),** Kiro asked six similar questions. It recommended sorting by the date **submitted** and claimed the test requires it, which is not true (both dates give the same order for E012's claims). Keep the expense date. Its plan read the asker through the given helper `asker_id_from(ctx)`, which is correct, because that helper already uses `getattr`.

**If Kiro asks whether the tool should take inputs** (such as an employee ID or a date range): "No inputs at all. The tool reads who is asking from `_meta` and returns only that person's claims." *Why:* the AI model writes a tool's inputs. If the tool took an employee ID, a cleverly worded message could make the model pass someone else's.

**If Kiro asks what to return for an employee who has no claims, or who isn't in the file:** "An empty list, as the test expects."

**If Kiro asks how to write the amounts:** "As whole numbers, as they are in the file, with no ₹ sign."

**Whatever Kiro asks, make sure your answers say:** every column of `data/expense_claims.csv` is returned; dates stay as YYYY-MM-DD; an empty "decided by" stays as an empty text; the tool takes no inputs. Write every point inside one of your answers, because Kiro may not read notes you add below them. In our Windows test (30 Nov 2026), Kiro asked only four questions, and left out the date format, the empty "decided by" and the inputs.

### Stop 2: the requirements

**File:** `guide-docs/discover/requirements/requirements.md`. Check that it says, in its own words, that the tool has no inputs, that the asker comes from `_meta`, and that it returns only the asker's claims, newest first.

### Stop 3: the execution plan

**File:** `guide-docs/discover/plans/execution-plan.md`. It should change **only** `finnacle_mcp_server/server.py`, plus a new test file if Kiro wants one. If it plans to change `mcp_runtime.py`, `handler.py` or `tests/test_module3a.py`, send the "changes given files" message.

### Stop 4: the code generation plan

**File:** the plan in `guide-docs/build/plans/`. Find the step that reads who is asking. It must use the given helper `asker_id_from(ctx)`, or `getattr(ctx.request_context.meta, "asker_id", None)` directly. Both are right. Only if the plan doesn't say, ask: `How do you plan to read who is asking?`

### Stop 5: the code and Kiro's test run

Kiro writes the tool, runs the tests and the commands from the prompt (allow each one), and shows you what they print. It then points you to the done checks in section 5. In 3a the chat page can't use the new tool yet, so the done checks are all in the terminal. Check that every line it quotes really is the output. If a result looks too neat, run the command yourself. **Trust your terminal, not Kiro's report.**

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
| 6 | Open `finnacle_mcp_server/server.py` and find your tool | It has no inputs except `ctx`, and its description names every field |

## 6. Finish Module 3a

1. Stop the desk if it is running.
2. Send this to Kiro:

   ```
   Please make sure guide-docs/guide-state.md and audit.md are up to date. Then run git add -A and check the staged files for keys with this one command, which prints file names only: git grep --cached -lE "AIza[0-9A-Za-z_-]{30}|lsv2_[a-z]{2}_". Never open or search .env. If the command lists no files, show me the staged files, then commit with the message "Module 3a: the claims tool".
   ```

   If Kiro asks you for a commit message instead, send: `Please commit with the message "Module 3a: the claims tool".`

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
   git tag -a module-3a -m "Module 3a: the claims tool"
   ```

   ```
   git push
   ```

   ```
   git push --tags
   ```

   If you started this module with no project, `git push` stops with "No configured push destination", because your project isn't on GitHub yet. Make your GitHub repository and connect it as in page **01**, section 6, steps 6 and 7, which also send your work and the tag.

6. **Add to your interview checklist.** Open `interview-checklist.md`. Under "Your notes", add two or three sentences for question 3 ("What is the agent not allowed to do, and how is that enforced?"), naming your tool and how it learns who is asking. Save it, then send it:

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
