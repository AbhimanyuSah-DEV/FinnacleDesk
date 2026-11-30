# Module 2: answers from the handbook (RAG)

> **How this module works:** you start from the Module 2 **starter**. It holds Module 1, with our version of `call_gemini()`, plus everything RAG needs except three small pieces: splitting the handbook into rules, searching it, and keeping only the rules the search really found. You build them with Kiro, and our tests tell you when they are right.

> **What you'll learn**
> - **RAG (retrieval-augmented generation):** find the right passages first, then let the model answer from them, so every answer can be checked.
> - **Embeddings and similarity:** Each piece of text becomes a vector, a list of numbers. Texts with similar meanings get vectors that sit close together, and cosine similarity measures how close they are.
> - **A vector index:** Chroma stores the vectors and finds the ones closest to your question.
> - **Grounding:** The desk lists a rule as a source only if the search really found it. A made-up rule ID never appears as a source.

**What you'll see working at the end:** "What is my meal limit?" gets an answer marked "Found in the handbook", with FIN-001 as its source. "What does rule FIN-099 say?" shows no source at all.

**What the full build adds** (your facilitator shows it): answers for the employee's own grade, a confidence badge tuned over many questions, and the handbook downloaded live from Google Docs.

## 1. Get the starter

**Kiro credits:** about 14 on Claude Sonnet 4.5 (13.9 when the course team built it).

### If you have a FinnacleDesk project from Module 1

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

3. **Check that your Module 1 work is saved:**

   ```
   git status
   ```

   ("nothing to commit, working tree clean")

   ```
   git tag
   ```

   (lists `module-1`)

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
   git mv guide-docs guide-history/module-1
   ```

   (If Git says `guide-docs` doesn't exist, there is nothing to keep, so go on to the next step.)

7. **Replace your files with the Module 2 starter.** This puts our version of `call_gemini()` in place of yours, so everyone starts Module 2 from the same working code. Your own work stays safe in Git, under the `module-1` tag. Your `.env` file with your keys, your `interview-checklist.md` and your `guide-history` are not touched.

   **Mac:**

   ```
   rsync -a --delete --exclude .git --exclude .env --exclude .venv --exclude chroma_data --exclude interview-checklist.md --exclude guide-history ../FinnacleDesk-Student-Pack/starters/module-2/ ./
   ```

   **Windows:**

   ```
   robocopy ..\FinnacleDesk-Student-Pack\starters\module-2 . /MIR /XD .git .venv chroma_data guide-history /XF .env interview-checklist.md
   ```

   (On Windows, robocopy reports the files it copied. That is normal.)

8. **Save the starting point:**

   ```
   git add -A
   ```

   ```
   git commit -m "Start Module 2 (given starter)"
   ```

### If you are starting here, with no project yet

Follow page **01**, section 1, steps 1 to 6, but copy `starters/module-2` instead of `starters/module-1`, and use the commit message "Start Module 2 (given starter)". When you reach "Start a new chat in Kiro" below, first open `FinnacleDesk` in Kiro (File > Open Folder) and trust the folder, as in page **01**, section 1, step 10.

### Then, in both cases

1. **Install the libraries** the starter uses:

   ```
   uv sync
   ```

2. **Run the tests, and see them fail.** This is expected: the three pieces are empty.

   ```
   uv run pytest tests/test_module2.py
   ```

   You should see "6 failed, 1 skipped". Most failures are one short line, such as "fill in split_into_rules()", and those are the pieces you are about to build. One says FIN-099 is shown as a source: your `found_rule_ids()` will fix that. The first run can take about 20 seconds on a slower laptop. Don't build the handbook index yet. It needs your `split_into_rules()`, so Kiro builds it after writing the code.

3. **Start a new chat in Kiro** (at the bottom of the chat box: mode **Default**, model **Claude Sonnet 4.5**, and allow file changes). Click the × on the Module 1 chat's tab, so only the new chat is left.

**Check before you paste the prompt:**

| Check | You should see |
|---|---|
| `git status` | "nothing to commit, working tree clean" |
| Your project folder | `build_index.py`, `handbook_search.py`, `handbook/finance-policy.md`, `tests`; **no** `guide-docs` folder |
| `.kiro/steering` | Only `core-workflow-cr.md` |
| The tests | 6 failed, 1 skipped |
| Kiro | A new, empty chat |

## 2. Start Kiro

Copy the whole prompt below, paste it into the new chat, and press Enter. **This text is for Kiro. Please spend a few minutes understanding it, then paste it as it is.**

```
<role>
Act as a careful Python engineer pairing with me. I am a student learning how retrieval-augmented generation (RAG) works, so explain your choices in plain words as you go.
</role>

<context>
FinnacleDesk is a Finance help desk that runs on my laptop. Module 1 works: every message reaches `handle(message, asker)` in `handler.py`, which asks Gemini and shows the reply with its token counts.

In this module the desk answers Finance questions from the company's handbook instead of from Gemini's memory. A finance team must be able to check every answer, so the desk finds the handbook rules closest to the question, gives them to Gemini, and shows as sources only the rules that the search really found. A rule ID that Gemini makes up, such as FIN-099, must never appear as a source.
</context>

<given>
These files are given and already work. Read them before you plan, and use them as they are:
- `build_index.py`: downloads the handbook (falling back to the saved copy in `handbook/`), cleans it, embeds each rule with Gemini (one `types.Content` per text) and stores it in Chroma. Only `split_into_rules()` is yours; it uses the given `RULE_ID_PATTERN`.
- `handbook_search.py`: `open_collection()` opens the index, and `embed_question()` turns a question into a vector. `search()` and `found_rule_ids()` are yours.
- `handler.py`: searches the handbook, gives the passages to Gemini, and uses `found_rule_ids()` to decide which rules to show as sources.
- `tests/test_module2.py`: the tests your work must pass. They use the saved handbook, a fake embedder and a throwaway index, so they need no key. They are locked: don't change them. If you want an extra test, add it in a new file.
</given>

<task>
Fill three functions, as their docstrings describe:
1. `split_into_rules(text)` in `build_index.py`: one passage per rule, with rule_id, title, text and full_content.
2. `search(question)` in `handbook_search.py`: the TOP_K closest passages, best first, each with a score from 0 to 1.
3. `found_rule_ids(reply, passages)` in `handbook_search.py`: the rule IDs the reply names that the search found, in the order the reply first names them.
</task>

<rules>
- A rule's text runs from the end of its heading to the start of the next heading, so no rule swallows the next one.
- The score is 1 minus the cosine distance that Chroma returns, kept between 0 and 1.
- `found_rule_ids()` is plain Python: no AI call. An ID the search didn't find is never returned.
- Don't change the given helpers, the download or the embedding, and keep `chromadb` at 1.5.9 as pinned. If you think a version is wrong, check PyPI rather than your memory.
- Keys stay in `.env`; never print them.
</rules>

<success_criteria>
The module is done when all of these are true, each shown with real output you have just printed:
1. `uv run pytest tests/test_module2.py` passes (the live test is skipped).
2. `uv run build_index.py` ends with "Rules indexed: 12".
3. `uv run ask.py "What is my meal limit?" --as E012` cites FIN-001, and its citations list only FIN-001 or other rules the reply names.
4. `uv run ask.py "What does rule FIN-099 say?" --as E012` shows no citation for FIN-099.
5. `uv run check.py` passes every line.
</success_criteria>

<how_we_work>
Follow the classroom G.U.I.D.E. workflow in `.kiro/steering/`. Before you write the requirements, ask me your questions in the questions file, and list any assumptions you are making. This module has one deliverable, the three functions; suggest anything more at the end in one line instead of building it.
</how_we_work>
```

## 3. Review at each stop

Kiro stops after each stage and waits for you. At every stop:

1. **Open the file** Kiro names, and read it.
2. **Read Kiro's PASS and FAIL list** against `checklists/module-2.md`. Kiro should put it in its message, with a quote for each item. If it didn't, send: `Please check this stage against its section of checklists/module-2.md and list each item with PASS or FAIL, quoting the line that proves it.`
3. **Spot-check two PASS items yourself** in the file.
4. **If something is wrong,** send the matching message from section 4. If nothing is wrong, send `Approve and continue.`

The best question at any stop is **"How do you plan to …?"**. It makes Kiro explain how it will do something, and that is where mistakes show up.

**Kiro will ask to run commands** (about six in this module, such as `uv run pytest tests/test_module2.py`). Read each one, and allow it if you understand it. Allow it for this one time only, never for every time. Don't allow anything you don't recognise or that would open `.env`.

Kiro may first summarise the project and wait before asking any questions. This is the workflow's "Start" stage. Check that the summary names the one piece you build in this module, then send `Approve and continue.`

### Stop 1: Kiro's questions

**File:** the questions file in `guide-docs/discover/requirements/`. Write your answer after each `[Answer]:`, save the file, and send `I've answered all the questions. Please continue.`

Kiro words its questions differently every time, and may ask fewer or more. Find the question that asks for the same decision, and read what your answer must protect. Pick the option that says the same thing, or choose **Other** and write the suggested answer in your own words. Kiro marks one option "Recommended": **check its recommendation against the tests and this page before you accept it.**

*These are the questions Kiro asked while the course team was building this module (26 Nov 2026, Claude Sonnet 4.5), with the answers that passed every check. Yours may be worded or numbered differently, so find the one that asks for the same decision. Kiro often leaves out the most important decisions, so check your answers against the list below before you send them.*

**Whatever Kiro asks, make sure your answers say:**
- A rule's text runs from the end of its heading (found with the given `RULE_ID_PATTERN`) to the next rule heading, or to the end of the handbook, so it never runs into the next rule.
- The score is 1 minus the cosine distance that Chroma returns, kept between 0 and 1, so a higher score always means a closer match.
- `found_rule_ids()` is plain Python, with no AI call: each ID once, in the order the reply first names it, and only IDs the search returned. *Why:* a made-up rule ID can never become a source; the AI can be wrong about what it cited, and a check in code can't be talked round.
- If the index hasn't been built, the given `open_collection()` raises a clear error asking to run `build_index.py`, and `search()` lets it through.

Write every point inside one of your answers, because Kiro may not read notes you add below them.

**1. Where does each rule's text end?** Suggested answer: "From the end of its heading to the next rule heading, or to the end of the handbook."

**2. What about a section with no valid rule ID?** Suggested answer: "Skip it. And if the index hasn't been built, the given open_collection() raises a clear error asking to run build_index.py; search() lets it through."

**3. How is Chroma's distance turned into a score?** Suggested answer: "1 minus the cosine distance, kept between 0 and 1."

**4. What if the reply names the same rule ID twice?** Suggested answer: "Each ID once, in the order the reply first names it, and only IDs the search returned. Plain Python, no AI call."

**5. Should rule IDs match case-sensitively?** Suggested answer: "Yes, an exact match, as the given RULE_ID pattern does."

*Kiro also asked these in a later run (30 Nov 2026, Windows):*

**6. What if the search finds nothing, or the index is empty?** Kiro may recommend returning an empty list in every case. Check this against the list above. Suggested answer: "Return an empty list only when the search finds nothing. If the index hasn't been built, the given open_collection() raises a clear error asking to run build_index.py, and search() lets it through."

**7. In what order should the passages come back?** Suggested answer: "Best first, in the order Chroma returns them."

### Stop 2: the requirements

**File:** `guide-docs/discover/requirements/requirements.md`. Check that it says each rule's text stops at the next heading, that the score is 1 minus the cosine distance, that only rule IDs the search found are kept, and that a missing index raises the clear "run build_index.py" error, which `search()` doesn't hide. If the last point is missing, ask: `How do you plan to handle search() when the handbook index hasn't been built?`

### Stop 3: the execution plan

**File:** `guide-docs/discover/plans/execution-plan.md`. It should change **only** `split_into_rules()` in `build_index.py` and `search()` and `found_rule_ids()` in `handbook_search.py`, plus a new test file if Kiro wants one. If it plans to change `handler.py`, the given helpers or `tests/test_module2.py`, send the "changes given files" message.

### Stop 4: the code generation plan

**File:** the plan in `guide-docs/build/plans/`. Find how `found_rule_ids()` decides which IDs to keep: only those in the search's passages, with no AI call. Only if the plan doesn't say, ask: `How do you plan to make sure a made-up rule ID is never kept?`

### Stop 5: the code and Kiro's test run

Kiro writes the three functions, runs the tests, builds the index and runs the commands from the prompt (allow each one), and shows you what they print. If a test fails, Kiro fixes the code and runs the tests again. That is what regression tests are for. Check that every line it quotes really is the output. **Trust your terminal, not Kiro's report.**

## 4. If something goes wrong: messages to send

Copy the message that matches what you see.

**A rule swallows the next one** (FIN-001's text contains "FIN-003"):

```
Each rule's text must stop at the start of the next rule's heading. Please fix split_into_rules() so no rule's text contains the next heading.
```

**The best match has the lowest score:**

```
Chroma returns a cosine distance, where smaller means closer. Please make the score 1 minus the distance, keep it between 0 and 1, and sort the passages best first.
```

**Kiro asks Gemini which rules it cited, or keeps every ID in the reply:**

```
found_rule_ids() must be plain Python with no AI call: keep only the rule IDs in the reply that appear in the search's passages, in the order the reply first names them.
```

**Kiro writes its own embedding or Chroma code** instead of using the given helpers:

```
Please use the given embed_question() and open_collection() in search(). They already use the right model, task type and index.
```

**Kiro changes a given file** (`handler.py`, the download or embedding in `build_index.py`, `open_collection()`, `embed_question()`):

```
That file is given and already works. Please undo your change to it, and make this module work by changing split_into_rules() in build_index.py and search() and found_rule_ids() in handbook_search.py only.
```

**Kiro changes `tests/test_module2.py`:**

```
The tests in tests/test_module2.py are locked. Please restore them exactly as they were, and change the code so that it passes them. If you want another test, add it in a new file.
```

**Kiro says it is done but shows no output:**

```
Please run the commands in the success criteria now and show me exactly what they print.
```

**Kiro has lost track** (it repeats work, forgets your answers, or says the conversation is too long):

```
Please read guide-docs/guide-state.md and guide-docs/audit.md, tell me in two lines which stage we are in and what is left, and continue from there.
```
## 5. Done checks

Start the desk (`uv run main.py`) and open **http://127.0.0.1:8000** (not `localhost`). Then:

| # | Do this | You should see |
|---|---|---|
| 1 | In a second terminal: `uv run pytest tests/test_module2.py` | "6 passed, 1 skipped" |
| 2 | In a terminal: `uv run build_index.py` (if Kiro hasn't already) | Ends with "Rules indexed: 12" |
| 3 | In the page, as **Rohan (E012)**: `What is my meal limit?` | An answer quoting **FIN-001**, marked "Found in the handbook" or "Partly covered by the handbook", with FIN-001 as its source |
| 4 | `What does rule FIN-099 say?` | The handbook has no such rule, and **no** source is shown |
| 5 | `Can I claim a client dinner?` | An answer quoting **FIN-007** |
| 6 | `Who won the cricket match yesterday?` | A polite "can't help with that" or "the handbook doesn't cover that", and no source |
| 7 | In a terminal: `uv run check.py` | Every line PASS |
| 8 | Stop the desk. Hide the index (Mac: `mv chroma_data chroma_data_off`; Windows: `Rename-Item chroma_data chroma_data_off`), then run `uv run python -c "import gemini_client, handbook_search; handbook_search.search('meal limit')"`. Then put it back (Mac: `mv chroma_data_off chroma_data`; Windows: `Rename-Item chroma_data_off chroma_data`) | The command stops with "The handbook index is missing. Please run: uv run build_index.py", not an empty result. (The chat page hides this error on purpose, so test it in the terminal.) |

If a check fails, see page **08**, "A done check fails".

## 6. Finish Module 2

1. Stop the desk if it is running.
2. Send this to Kiro:

   ```
   Please make sure guide-docs/guide-state.md and audit.md are up to date. Then run git add -A and check the staged files for keys with this one command, which prints file names only: git grep --cached -lE "AIza[0-9A-Za-z_-]{30}|lsv2_[a-z]{2}_". Never open or search .env. If the command lists no files, show me the staged files, then commit with the message "Module 2: answers from the handbook".
   ```

   If Kiro asks you for a commit message instead, send: `Please commit with the message "Module 2: answers from the handbook".`

   In Kiro's terminal, the key-check command may show a **red ✗**. That means it found no keys, which is what you want.

3. When Kiro has finished, in a terminal in `FinnacleDesk`:

   ```
   git status
   ```

   You should see "nothing to commit, working tree clean". If not, send Kiro: `Please commit the files that git status still shows.`
4. Check that your keys will never be sent:

   ```
   git check-ignore .env chroma_data
   ```

   It should print both names. If not, send Kiro: `Please add .env and chroma_data/ to .gitignore and commit.`
5. Label this point as the end of Module 2:

   ```
   git tag -a module-2 -m "Module 2: answers from the handbook"
   ```

6. Send your work to GitHub:

   ```
   git push
   ```

   ```
   git push --tags
   ```

   If you started this module with no project, `git push` stops with "No configured push destination", because your project isn't on GitHub yet. Make your GitHub repository and connect it as in page **01**, section 6, steps 6 and 7, which also send your work and the tag.

7. **Add to your interview checklist.** Open `interview-checklist.md`. Under "Your notes", add two or three sentences for questions 2 ("How do you know the AI's answer is right?") and 6 ("Which data structure or algorithm does your system rely on, and why?"), for example how found_rule_ids() keeps FIN-099 out, or how the closest passages are found. Save it, then send it:

   ```
   git add interview-checklist.md
   ```

   ```
   git commit -m "Interview checklist: Module 2"
   ```

   ```
   git push
   ```

Module 2 is complete. Next, go to page **03a Module 3a**.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
