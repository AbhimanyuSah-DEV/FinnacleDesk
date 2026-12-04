# Module 1: the Gemini call

> **How this module works:** you start from a **starter** we give you. The chat page, the server and the desk already work in it. One piece is missing: the code that asks Gemini a question and reports what the answer cost. You build that piece with Kiro, and our tests tell you when it is right.

> **What you'll learn**
> - **An LLM API call:** your program sends text to a model over the internet and gets text back, with a count of the tokens it used.
> - **Tokens and cost:** Each call costs money based on the tokens it uses. Gemini returns the actual usage with every answer.
> - **Retries with backoff:** a busy service is tried again after a short wait that grows each time.
> - **Secrets:** keys live in one private file, `.env`, and nowhere else.
> - **Tests you are given:** the tests are written before your code, and they fail until your code is right.

**What you'll see working at the end:** in the chat page, a question gets Gemini's answer, with the tokens and seconds it took shown under it.

**What the full build adds** (your facilitator shows it): the same call seen in LangSmith as a trace with its cost.

## 1. Get the starter

**Before you start,** finish page **00 Start here**. The tools are installed, the course pack is in your `Workspaces` folder, and you have your Gemini and LangSmith keys.

**Kiro credits:** about 12 on Claude Sonnet 4.5 (11.7 when the course team built it).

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

3. **Copy the starter into a new project folder.** If a folder named `FinnacleDesk` already exists in `Workspaces`, don't copy into it. Use another name, such as `FinnacleDesk-1`, everywhere this page says `FinnacleDesk`.

   **Mac:**

   ```
   cp -R FinnacleDesk-Student-Pack/starters/module-1 FinnacleDesk
   ```

   ```
   cp FinnacleDesk-Student-Pack/interview-checklist.md FinnacleDesk/
   ```

   **Windows:**

   ```
   Copy-Item -Recurse FinnacleDesk-Student-Pack\starters\module-1 FinnacleDesk
   ```

   ```
   Copy-Item FinnacleDesk-Student-Pack\interview-checklist.md FinnacleDesk\
   ```

4. **Go into `FinnacleDesk`,** and make it a Git project with your name on the commits:

   ```
   cd FinnacleDesk
   ```

   ```
   git init -b main
   ```

   `-b main` names your branch `main`. Without it, Git on some laptops names the branch `master`, and the push at the end of this module fails. The two `git config` lines below put your name on this project's commits, even if the name you set on page 00 is missing.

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

   Paste your Gemini key straight after `GEMINI_API_KEY=`, and your LangSmith key straight after `LANGSMITH_API_KEY=`. Don't add spaces or quotes, and leave the other lines as they are. **Save the file** and close the editor. Never paste a key into Kiro's chat.

6. **Save the starting point:**

   ```
   git add -A
   ```

   ```
   git commit -m "Start Module 1 (given starter)"
   ```

7. **Install the libraries** the starter uses:

   ```
   uv sync
   ```

8. **Run the tests, and see them fail.** This is expected: `call_gemini()` is empty.

   ```
   uv run pytest tests/test_module1.py
   ```

   You should see "6 failed, 1 skipped". Each failure is one short line, "fill in call_gemini()", which is the piece you are about to build. The skipped test calls the real Gemini; it runs only when you ask for it.

9. **See the starter break.** Start the desk:

   ```
   uv run main.py
   ```

   Open **http://127.0.0.1:8000** in your browser (not `localhost`), and ask `What is FinnacleDesk?`. The desk replies "I encountered an unexpected issue. Please try again." That is expected: the desk can't ask Gemini anything until you build `call_gemini()`. Go back to the terminal and press **Ctrl+C** to stop the desk.

10. **Open `FinnacleDesk` in Kiro** (File > Open Folder). If Kiro asks whether you trust the folder, or shows **Restricted Mode**, choose to trust the folder. Kiro can't work on your project until you do.

11. **Start a new chat in Kiro.** At the bottom of the chat box, set the mode to **Default** and the model to **Claude Sonnet 4.5**, and allow file changes.

**Check before you paste the prompt:**

| Check | You should see |
|---|---|
| `git status` | "nothing to commit, working tree clean" |
| Your project folder | `main.py`, `handler.py`, `gemini_client.py`, `tests`, `ui`; **no** `guide-docs` folder |
| `ls .kiro/steering` | Only `core-workflow-cr.md` |
| The tests | 6 failed, 1 skipped |
| Kiro | A new, empty chat |

## 2. Start Kiro

Copy the whole prompt below, paste it into the new chat, and press Enter. **This text is for Kiro. Please spend a few minutes understanding it, then paste it as it is.**

```
<role>
Act as a careful Python engineer pairing with me. I am a student learning how an application talks to an AI model, so explain your choices in plain words as you go.
</role>

<context>
FinnacleDesk is a Finance help desk that runs on my laptop. Its chat page sends every message to `handle(message, asker)` in `handler.py`, which asks Gemini through `call_gemini()` in `gemini_client.py` and shows the reply with its token counts.

Everything works except the one piece that talks to Gemini: `call_gemini()` is empty. A real service desk must answer reliably and know what each answer costs, so the call has to retry when Gemini is busy and report the real token counts that Gemini charges for.
</context>

<given>
These files are given and already work. Read them before you plan, and use them as they are:
- `gemini_client.py`: the imports, `MODEL_NAME`, `GeminiAPIError`, and the `@traceable` line above `call_gemini()`, which sends each call to LangSmith with its tokens and cost. Only the body of `call_gemini()` is yours.
- `handler.py`, `main.py`, `ask.py`, `check.py` and `ui/`: the desk, the chat page's server, the terminal command and the setup check. `handler.py` turns a `GeminiAPIError` into a friendly reply.
- `tests/test_module1.py`: the tests your work must pass. They use a fake Gemini, so they need no key. They are locked: don't change them. If you want an extra test, add it in a new file.
</given>

<task>
Fill the body of `call_gemini(message_text, system_instruction)` in `gemini_client.py`, as its docstring describes.
</task>

<rules>
- Call Gemini with `genai.Client(api_key=os.getenv("GEMINI_API_KEY"))` and `client.models.generate_content(model=MODEL_NAME, contents=message_text, config=types.GenerateContentConfig(system_instruction=system_instruction))`.
- Read the token counts from the response's `usage_metadata` (`prompt_token_count`, `candidates_token_count`, `total_token_count`). Never estimate or invent them: LangSmith's cost comes from these numbers.
- Try at most 3 times in all, waiting a little longer each time (tenacity's `stop_after_attempt(3)` and `wait_exponential(multiplier=1, min=1, max=4)`), then raise `GeminiAPIError` with a short message.
- The key stays in `.env`. Never print it, log it, or write it into any file.
- Keep the `@traceable` line and the library versions in `pyproject.toml` as they are. If you think a version is wrong, check PyPI rather than your memory.
</rules>

<success_criteria>
The module is done when all of these are true, each shown with real output you have just printed:
1. `uv run pytest tests/test_module1.py` passes (the live test is skipped).
2. `uv run ask.py "What is FinnacleDesk?" --as E012` prints a reply, and its usage shows real token counts above zero.
3. `uv run check.py` passes every line.
</success_criteria>

<how_we_work>
Follow the classroom G.U.I.D.E. workflow in `.kiro/steering/`. Before you write the requirements, ask me your questions in the questions file, and list any assumptions you are making. This module has one deliverable, `call_gemini()`; suggest anything more at the end in one line instead of building it.
</how_we_work>
```

## 3. Review at each stop

Kiro stops after each stage and waits for you. At every stop:

1. **Open the file** Kiro names, and read it.
2. **Read Kiro's PASS and FAIL list** against `checklists/module-1.md`. Kiro should put it in its message, with a quote for each item. If it didn't, send: `Please check this stage against its section of checklists/module-1.md and list each item with PASS or FAIL, quoting the line that proves it.`
3. **Spot-check two PASS items yourself** in the file.
4. **If something is wrong,** send the matching message from section 4. If nothing is wrong, send `Approve and continue.`

The best question at any stop is **"How do you plan to …?"**. It makes Kiro explain how it will do something, and that is where mistakes show up.

**Kiro will ask to run commands** (about four in this module, such as `uv run pytest tests/test_module1.py`). Read each one, and allow it if you understand it. Allow it for this one time only, never for every time. Don't allow anything you don't recognise or that would open `.env`.

Kiro may first summarise the project and wait before asking any questions. This is the workflow's "Start" stage. Check that the summary names the one piece you build in this module, then send `Approve and continue.`

### Stop 1: Kiro's questions

**File:** `guide-docs/discover/requirements/requirement-verification-questions.md`. Open it, write your answer after each `[Answer]:`, save the file, and send `I've answered all the questions. Please continue.`

Kiro words its questions differently every time, and it may ask fewer or more than the ones below. For each of Kiro's questions, find the one below that asks for the same decision, and give the suggested answer. If Kiro offers lettered options, pick the one that says the same thing, or choose **Other** and write the suggested answer in your own words. Kiro marks one option "Recommended". **Check it against the suggested answer before you accept it.**

**Kiro often leaves out the most important decisions. Whatever it asks, make sure your answers say:**
- The token counts come from Gemini's response (`usage_metadata`), never estimated. *Why:* counting by hand gives different numbers from the ones Gemini charges for, and LangSmith should show the real cost.
- At most 3 attempts in all, waiting 1, then 2 seconds (exponential backoff). *Why:* each wait doubles, so a busy Gemini gets time to recover while the employee still hears back within seconds.
- After the last failed attempt, raise `GeminiAPIError` with a short message; the given `handler.py` turns it into a friendly reply.
- Nothing logs the key or the settings.

Write every point inside one of your answers, because Kiro may not read notes you add below them.

**1. Which errors should be retried?** Suggested answer: "Any error from the call. Make at most 3 attempts in all, waiting 1 second and then 2 seconds between them."

**2. What if Gemini returns no text?** Suggested answer: "Return the empty string as it is."

**3. Does `duration` include the retries?** Suggested answer: "Yes: the total time, including the retries and waits, as the docstring says."

**4. What does the error say after the last attempt?** Suggested answer: "A short message such as 'Failed to reach Gemini after 3 attempts'; handler.py turns it into the friendly reply. Nothing logs the key or the settings."

**5. Which names do the token counts use?** Suggested answer: "Map them: prompt_token_count to input_tokens, candidates_token_count to output_tokens, total_token_count to total_tokens, read from usage_metadata."

**Kiro may also ask these:**

**6. What if `usage_metadata` is missing from the response?** Suggested answer: "Don't handle it specially. Read the token counts from usage_metadata, mapped as in the answer about token names."

**7. Should each retry be logged?** Suggested answer: "No extra logging. The @traceable line already traces each call, and nothing logs the key or the settings."

### Stop 2: the requirements

**File:** `guide-docs/discover/requirements/requirements.md`. Check that it says, in its own words, that the token counts come from Gemini's response, that there are at most 3 attempts with a growing wait, and that the key stays in `.env`.

### Stop 3: the execution plan

**File:** `guide-docs/discover/plans/execution-plan.md`. It should change **only** `gemini_client.py`, plus a new test file if Kiro wants one. If it plans to change `handler.py`, `main.py`, `ask.py` or `tests/test_module1.py`, send the message under "Kiro changes a given file" or "Kiro changes `tests/test_module1.py`" in section 4.

### Stop 4: the code generation plan

**File:** the plan in `guide-docs/build/plans/`. Check three things in the file itself, not only in Kiro's PASS list:

- It reads the token counts from the response's `usage_metadata`. Only if the plan doesn't say, ask: `How do you plan to get the token counts, and how many attempts will you make?`
- The timer starts **before** the first attempt, so `duration` includes the retries and the waits. If the timer starts inside the function that is retried, it starts again at every attempt, which goes against your answer about `duration`.
- After the third failed attempt, the error raised is `GeminiAPIError`. On its own, tenacity raises its own `RetryError` after the last attempt, so the plan must turn that into `GeminiAPIError`.

If the plan is unclear on either of the last two, ask: `How do you plan to time the call across retries, and what is raised after the third failure?`

### Stop 5: the code and Kiro's test run

Kiro writes `call_gemini()`, runs the tests and the commands from the prompt (allow each one), and shows you what they print. It then points you to the done checks in section 5. Check that every line it quotes really is the output. If you are not sure a result is real, run the command yourself. **Trust your terminal, not Kiro's report.**

Kiro may also test the chat route itself, with a short Python command that sends "Hello" to `/api/chat`. That is expected, and you can allow it.

## 4. If something goes wrong: messages to send

Copy the message that matches what you see.

**Kiro estimates the tokens** (for example by counting words or characters):

```
Please read the token counts from the response's usage_metadata (prompt_token_count, candidates_token_count, total_token_count). Never estimate them: LangSmith's cost comes from these numbers.
```

**Kiro retries forever, or not at all:**

```
Please make at most 3 attempts in all, with a growing wait (tenacity's stop_after_attempt(3) and wait_exponential(multiplier=1, min=1, max=4)), then raise GeminiAPIError.
```

**Kiro removes or changes the `@traceable` line:**

```
The @traceable line above call_gemini() is given: it sends each call to LangSmith with its tokens and cost. Please put it back exactly as it was.
```

**Kiro wants to print, open or search `.env`:** don't allow it, then send:

```
Please never open, print or search .env. Refer to the key by its name, GEMINI_API_KEY, only.
```

**Kiro changes a given file** (`handler.py`, `main.py`, `ask.py`, `check.py`, `ui/`):

```
That file is given and already works. Please undo your change to it, and make this module work by changing gemini_client.py only.
```

**Kiro changes `tests/test_module1.py`:**

```
The tests in tests/test_module1.py are locked. Please restore them exactly as they were, and change the code so that it passes them. If you want another test, add it in a new file.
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

Start the desk and open the chat page:

```
uv run main.py
```

Then open **http://127.0.0.1:8000** in your browser (not `localhost`). Leave the desk running in this terminal. For the terminal checks, open a second terminal in your `FinnacleDesk` folder (Mac: `cd ~/Workspaces/FinnacleDesk`; Windows: `cd $HOME\Workspaces\FinnacleDesk`).

| # | Do this | You should see |
|---|---|---|
| 1 | In the second terminal: `uv run pytest tests/test_module1.py` | "6 passed, 1 skipped" |
| 2 | In the page: `What is FinnacleDesk?` | A short answer. Under it, "What I did" shows one AI call with its tokens and seconds |
| 3 | In the page: `Say hello in three languages.` | An answer, with a different token count from check 2 |
| 4 | In the second terminal: `uv run ask.py "What is FinnacleDesk?" --as E012` | A reply, and usage with tokens above zero |
| 5 | In the second terminal: `uv run check.py` | Every line PASS |
| 6 | Turn off Wi-Fi, ask one more question in the page, then turn Wi-Fi back on | After a few seconds, a friendly "having trouble connecting" reply, not an error page |

If a check fails, see page **08**, "A done check fails".

## 6. Finish Module 1

1. Stop the desk if it is running.
2. Send this to Kiro:

   ```
   Please make sure guide-docs/guide-state.md and audit.md are up to date. Then run git add -A and check the staged files for keys with this one command, which prints file names only: git grep --cached -lE "AIza[0-9A-Za-z_-]{30}|lsv2_[a-z]{2}_". Never open or search .env. If the command lists no files, show me the staged files, then commit with the message "Module 1: the Gemini call".
   ```

   If Kiro asks you for a commit message instead, send: `Please commit with the message "Module 1: the Gemini call".`

   In Kiro's terminal, the key-check command may show a **red ✗**. That means it found no keys, which is what you want.

3. When Kiro has finished, in a terminal in `FinnacleDesk`:

   ```
   git status
   ```

   You should see "nothing to commit, working tree clean". If not, send Kiro: `Please commit the files that git status still shows.`
4. Check that your keys will never be sent:

   ```
   git check-ignore .env
   ```

   It should print `.env`. If not, send Kiro: `Please add .env to .gitignore and commit.`
5. Label this point as the end of Module 1:

   ```
   git tag -a module-1 -m "Module 1: the Gemini call"
   ```

6. **Make your GitHub repository (once).** A repository is your project's copy on GitHub.
   1. On github.com, click **+** (top right), then **New repository**.
   2. Name it `finnacledesk`. Choose **Public**, so your facilitators can see the tag you push at the end of each module (it is how your attendance is checked). Leave "Add a README", ".gitignore" and "license" **off**: the repository must be empty. A public repository is visible to anyone, which is why your keys stay in `.env`: Git never sends that file.
   3. Click **Create repository**. Copy the web address it shows that starts with `https://` and ends in `.git`.
7. Connect your project to it (`origin` is the name Git gives your GitHub copy), and send your work:

   ```
   git remote add origin <the address you copied>
   ```

   ```
   git push -u origin main
   ```

   ```
   git push --tags
   ```

   Refresh the repository page on GitHub: you should see your files, and the **Tags** tab lists `module-1`.

8. **Add to your interview checklist.** Open `interview-checklist.md`. Under "Your notes", add two or three sentences for questions 4 ("What happens when the model API fails?") and 7 ("What does one answer cost?"), each with one real number from your own build, such as the tokens and seconds of your first answer. Save it, then send it:

   ```
   git add interview-checklist.md
   ```

   ```
   git commit -m "Interview checklist: Module 1"
   ```

   ```
   git push
   ```

Module 1 is complete. Next, go to page **02 Module 2**.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
