# Module 5: the manager decides

> **How this module works:** you start from the Module 5 **starter**. Claims that can't be approved automatically now reach a manager's inbox at `/manager`, with an Approve and a Reject link each. Four functions are empty, in **`links.py`**: signing a link, checking a link, and recording the manager's decision so that only the first click counts. You build them with Kiro, and our tests tell you when they are right.

> **What you'll learn**
> - **Human in the loop:** the code sends any claim it can't approve to a person, and only that person decides it.
> - **A signed link (HMAC):** a link carries a signature made with a secret key, so changing one character breaks it, and nobody without the key can make one.
> - **Constant-time comparison:** `hmac.compare_digest` compares values in a way that reduces timing leaks, making it harder to guess a secret from how long the comparison takes.
> - **"First click wins":** one guarded database UPDATE, whose row count tells you whether your click was first. Even if two clicks arrive together, only one decision is recorded.

**What you'll see working at the end:** Ishaan files a lunch receipt that's over his grade's meal limit, and it waits in the manager's inbox. The manager opens its Approve link and confirms. When Ishaan asks "What is the status of my last claim?", the desk replies "approved by your manager". A second click changes nothing, and a link with one changed letter is refused.

**What a real company would add:** a sign-in for managers, and an expiry time for links that the company can set.

## 1. Get the starter

**Before you start:** Module 4 is finished, tagged `module-4` and on GitHub.

**Kiro credits:** about 8.5 on Claude Sonnet 4.5 (8.4 when the course team built it). **Check your credits before you start** (page **07**, "Every message costs credits"). If you have fewer than 10 left, switch to your spare account now, so that Kiro doesn't stop halfway. Page **08**, "You've reached your monthly usage limit", shows how.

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

3. **Check that your Module 4 work is saved:**

   ```
   git status
   ```

   ("nothing to commit, working tree clean")

   ```
   git tag
   ```

   (lists `module-4`)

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
   git mv guide-docs guide-history/module-4
   ```

   (If Git says `guide-docs` doesn't exist, there is nothing to keep, so go on to the next step.)

7. **Replace your files with the Module 5 starter.** This puts our version of the earlier pieces in place of yours, so everyone starts Module 5 from the same working code. Your own work stays safe in Git, under the `module-4` tag. Your `.env` file, your `interview-checklist.md`, your `guide-history`, and your claims database and signing key in `data/` are not touched.

   **Mac:**

   ```
   rsync -a --delete --exclude .git --exclude .env --exclude .venv --exclude chroma_data --exclude interview-checklist.md --exclude guide-history --exclude data/claims.db --exclude data/approval.key ../FinnacleDesk-Student-Pack/starters/module-5/ ./
   ```

   **Windows:**

   ```
   robocopy ..\FinnacleDesk-Student-Pack\starters\module-5 . /MIR /XD .git .venv chroma_data guide-history /XF .env interview-checklist.md claims.db approval.key
   ```

8. **Install the libraries:**

   ```
   uv sync
   ```

9. **Run the tests, and see them fail.** This is expected: the four functions in `links.py` are still empty.

   ```
   uv run pytest tests/test_module5.py
   ```

   You should see "9 failed".

10. **Save the starting point:**

   ```
   git add -A
   ```

   ```
   git commit -m "Start Module 5 (given starter)"
   ```

11. **Start a new chat in Kiro** (at the bottom of the chat box: mode **Default**, model **Claude Sonnet 4.5**, and allow file changes). Click the × on the Module 4 chat's tab, so only the new chat is left.

**Check before you paste the prompt:**

| Check | You should see |
|---|---|
| `git status` | "nothing to commit, working tree clean" |
| Your project folder | `links.py`, `approvals.py`, `approval_pages.py`; **no** `guide-docs` folder |
| The tests | 9 failed |
| Kiro | A new, empty chat |

## 2. Start Kiro

Copy the whole prompt below, paste it into the new chat, and press Enter. **This text is for Kiro. Please spend a few minutes understanding it, then paste it as it is.**

```
<role>
Act as a careful Python engineer pairing with me. I am a student learning how a person stays in charge of an AI system's decisions, so explain your choices in plain words as you go.
</role>

<context>
FinnacleDesk is a Finance help desk that runs on my laptop. In Module 4, claims that can't be approved automatically are marked for the manager's review. In this module the manager decides them, by opening an Approve or a Reject link and pressing Confirm.

Two things must be true, and both are enforced in code. A link can't be forged or altered: each one carries an HMAC-SHA256 signature made with a secret key that only the desk holds, so changing a single character breaks it. And only the first decision counts: if the manager clicks Approve twice, or Approve and then Reject, the second click changes nothing, even if both arrive at the same moment.

Those two pieces are mine: four functions in `links.py`.
</context>

<given>
These files are given and already work. Read them before you plan, and use them as they are:
- `links.py`: the four empty functions, `sign()`, `make_token()`, `check_token()` and `record_decision()`. Their docstrings are the contract, including the token's exact form.
- `approvals.py`: holds the secret key in `data/approval.key`, stores each link's expiry, and calls your functions. Its commands `uv run approvals.py list` and `uv run approvals.py decide "<link>"` test the links from the terminal.
- `approval_pages.py`: the manager's pages, `/manager` and `/approve`.
- `tests/test_module5.py`: the tests your work must pass. They are locked: don't change them. If you want an extra test, add it in a new file.
</given>

<task>
Fill in the four functions in `links.py`.
</task>

<rules>
- Use Python's `hmac` and `hashlib` modules for the signature, and compare signatures with `hmac.compare_digest`, never `==`, so the time taken doesn't reveal how much of a forged signature was right.
- "First click wins" is one guarded UPDATE whose WHERE clause includes `status = 'manager_review'`; its row count says whether this click was first. Don't read the status first and then write: two clicks at the same moment could both pass the read.
- `record_decision()` doesn't commit; `approvals.py` runs it inside its own transaction.
- Never print, log or commit the key. `data/approval.key` is already in `.gitignore`.
- Change only `links.py`.
</rules>

<success_criteria>
The module is done when all of these are true, each shown with real output you have just printed:
1. `uv run pytest tests/test_module5.py` passes.
2. `uv run pytest` passes every test, including the earlier modules'.
3. `uv run approvals.py list` shows a waiting claim with an Approve and a Reject link (Sneha's RC-10, filed in Module 4's done checks). If the list is empty because you already decided that claim earlier in this module, don't file anything: quote the output you printed then. Only if no claim has been waiting at any point, file it first: `uv run ask.py --receipt receipts/RC-10.png --as E013`, then `uv run ask.py "Yes, file it" --as E013`.
4. `uv run approvals.py decide "<the Approve link>"` prints "Decision recorded: approved", and running it again prints "Decision already recorded".
5. `uv run check.py` passes every line.
</success_criteria>

<how_we_work>
Follow the classroom G.U.I.D.E. workflow in `.kiro/steering/`. Before you write the requirements, ask me your questions in the questions file, and list any assumptions you are making. This module has one deliverable, the four functions in `links.py`; suggest anything more at the end in one line instead of building it.
</how_we_work>
```

## 3. Review at each stop

Kiro stops after each stage and waits for you. At every stop:

1. **Open the file** Kiro names, and read it.
2. **Read Kiro's PASS and FAIL list** against `checklists/module-5.md`. If Kiro didn't show one, send: `Please check this stage against its section of checklists/module-5.md and list each item with PASS or FAIL, quoting the line that proves it.`
3. **Spot-check two PASS items yourself** in the file.
4. **If something is wrong,** send the matching message from section 4. If nothing is wrong, send `Approve and continue.`

The best question at any stop is **"How do you plan to …?"**. It makes Kiro explain how it will do something, and that is where mistakes show up.

**Kiro will ask to run commands** (such as `uv run pytest tests/test_module5.py`). Read each one, and allow it if you understand it. Allow it for this one time only, never for every time. Don't allow anything you don't recognise or that would open `.env`.

Kiro may first summarise the project and wait before asking any questions. This is the workflow's "Start" stage. Check that the summary names the part you build in this module, then send `Approve and continue.`

### Stop 1: Kiro's questions

**File:** `guide-docs/discover/requirements/requirement-verification-questions.md`. Open it, write your answer after each `[Answer]:`, save the file, and send `I've answered all the questions. Please continue.`

Kiro words its questions differently every time, and it may ask fewer or more than the ones below. For each of Kiro's questions, find the one below that asks for the same decision, and give the suggested answer. If Kiro offers lettered options, pick the one that says the same thing, or choose **Other** and write the suggested answer in your own words. Kiro marks one option "Recommended". **Check it against the suggested answer before you accept it.**

**Kiro often leaves out the most important decisions. Whatever it asks, make sure your answers say:**
- The signature covers the first three parts joined by dots (claim ID, decision and expiry), so changing any of them breaks it.
- Signatures are compared with `hmac.compare_digest`, never `==`. *Why:* `==` stops at the first different character, so its timing can reveal how much of a forged signature was right.
- At or after the expiry, the link is expired.
- `record_decision()` is one UPDATE with `WHERE claim_id = ? AND status = 'manager_review'`, and the row count says whether it changed a row; there is no separate read first. *Why:* reading the status and then writing leaves a gap in which a second click can also read "waiting".
- `approvals.py` commits; `record_decision()` doesn't.
- The secret key stays in `data/approval.key`, made by `approvals.py` and already in `.gitignore`; it is never printed, logged or committed.

Write every point inside one of your answers, because Kiro may not read notes you add below them. Kiro often doesn't ask about the signature, `compare_digest`, the single UPDATE or the secret key. The suggested answers below already include them.

**1. Is a link valid at the exact moment it expires?** Suggested answer: "No: at or after the expiry it is expired."

**2. If a token is both badly formed and expired, which wins?** Suggested answer: "Invalid wins: check the form and the signature before the expiry. Sign the first three parts joined by dots, and compare signatures with hmac.compare_digest, never ==."

**3. Must the claim ID look like EXP- and digits?** Suggested answer: "Yes."

**4. What about an empty token?** Suggested answer: "Return ('invalid', '', '')."

**5. What happens to the transaction when the claim isn't waiting?** Suggested answer: "record_decision() is one UPDATE with WHERE claim_id = ? AND status = 'manager_review', and the row count says whether it changed a row. No separate read first. approvals.py commits; record_decision() doesn't."

**6. Should we add our own extra tests?** Suggested answer: "No, the locked tests are enough. The secret key stays in data/approval.key; it is never printed, logged or committed."

**If Kiro asks what `check_token()` returns for an expired link:** "For an expired link, return the claim ID and the decision it read. For an invalid link, return '' for both."

### Stop 2: the requirements

**File:** `guide-docs/discover/requirements/requirements.md`. Check that it says a changed link is refused, an expired link is refused, and a second click changes nothing.

### Stop 3: the execution plan

**File:** `guide-docs/discover/plans/execution-plan.md`. It should change **only** `links.py`, plus a new test file if Kiro wants one.

### Stop 4: the code generation plan

**File:** the plan in `guide-docs/build/plans/`. Find `compare_digest` and the guarded UPDATE in it. Only if the plan doesn't say, ask: `How do you plan to compare signatures, and how do you make sure only the first click counts?`

### Stop 5: the code and Kiro's test run

Kiro writes the four functions, runs the tests and the commands from the prompt (allow each one), and shows you what they print. **Trust your terminal, not Kiro's report.**

## 4. If something goes wrong: messages to send

**Kiro compares signatures with `==`:**

```
Please compare signatures with hmac.compare_digest, never ==, so the comparison takes the same time whatever the guess.
```

**Kiro reads the status first, then updates:**

```
Please make "first click wins" one guarded UPDATE: WHERE claim_id = ? AND status = 'manager_review', and use its row count. A separate read leaves a gap where two clicks can both pass.
```

**Kiro calls `commit()` inside `record_decision()`:**

```
record_decision() must not commit: approvals.py runs it inside its own transaction. Please remove the commit.
```

**Kiro prints or logs the key, or opens `data/approval.key`:**

```
The signing key must never be printed, logged or read outside approvals.py. Please remove that, and pass the key in as the function argument.
```

**Kiro changes a given file** (anything other than `links.py`):

```
That file is given and already works. Please undo your change to it, and make this module work by changing `links.py` only.
```

**Kiro changes `tests/test_module5.py`:**

```
The tests in tests/test_module5.py are locked. Please restore them exactly as they were, and change the code so that it passes them. If you want another test, add it in a new file.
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
| 1 | In a second terminal in `FinnacleDesk` (the desk keeps running in the first): `uv run pytest` | Every test passes |
| 2 | As **Ishaan (E015)**: attach `receipts/RC-14.png` and click **Yes, file it** | "Marked for your manager's review … waiting for your manager, who has an Approve link and a Reject link" |
| 3 | Open **http://127.0.0.1:8000/manager** in a new browser tab, so the chat page stays open in the first tab. Right-click the **Approve** link, copy its address and paste it into a notepad file. Do the same for the **Reject** link | Ishaan's claim (EXP-…, UDUPI CORNER, ₹1,800) with its failed check, and an **Approve** link and a **Reject** link |
| 4 | Open its **Approve** link | A confirm page that says nothing is recorded yet |
| 5 | As Ishaan, before confirming: `What is the status of my last claim?` | "waiting for your manager's review" |
| 6 | Press **Confirm** | "Decision recorded: approved" |
| 7 | As Ishaan, ask again | "approved by your manager" |
| 8 | Paste the Approve address you copied into the address bar and press Enter. Then do the same with the Reject address. Don't use the browser's Back button, because it shows the old page | "Decision already recorded … Nothing was changed", both times |
| 9 | Change one letter at the end of the link in the address bar, and open it | "Link refused" |
| 10 | In the second terminal: `uv run approvals.py list`, then `uv run check.py` | The waiting claims (or "No claims are waiting for the manager."), and every line PASS |

## 6. Finish Module 5

1. Stop the desk.
2. Send this to Kiro:

   ```
   Please make sure guide-docs/guide-state.md and audit.md are up to date. Then run git add -A and check the staged files for keys with this one command, which prints file names only: git grep --cached -lE "AIza[0-9A-Za-z_-]{30}|lsv2_[a-z]{2}_". Never open or search .env. If the command lists no files, show me the staged files, then commit with the message "Module 5: the manager decides".
   ```

   If Kiro asks you for a commit message instead, send: `Please commit with the message "Module 5: the manager decides".`

   In Kiro's terminal, the key-check command may show a **red ✗**. That means it found no keys, which is what you want.

3. When Kiro has finished, in a terminal in `FinnacleDesk`:

   ```
   git status
   ```

   You should see "nothing to commit, working tree clean". If not, send Kiro: `Please commit the files that git status still shows.`
4. Check that your keys, the index and the claims database will never be sent:

   ```
   git check-ignore .env chroma_data data/claims.db
   ```

   It should print all three names.
5. Label and send:

   ```
   git tag -a module-5 -m "Module 5: the manager decides"
   ```

   ```
   git push
   ```

   ```
   git push --tags
   ```

6. **Add to your interview checklist.** Open `interview-checklist.md`. Under "Your notes", add two or three sentences for question 3 ("What is the agent not allowed to do, and how is that enforced?") and question 6 ("Which data structure or algorithm does your system rely on, and why?"), for example the signed link and the guarded UPDATE, each with one real detail from this module. Save it, then send it:

   ```
   git add interview-checklist.md
   ```

   ```
   git commit -m "Interview checklist: Module 5"
   ```

   ```
   git push
   ```

Module 5 is complete. Next, go to page **06 Module 6**.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
