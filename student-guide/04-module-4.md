# Module 4: deciding a claim in code

> **How this module works:** you start from the Module 4 **starter**. Everything up to Module 3 works in it, and so does a new receipt flow: attach a photo in the chat page, the desk reads it with Gemini, shows what it read, and lets you correct it, file it or cancel. One function is empty: **`decide_claim()`**, which decides the claim. You build it with Kiro, and our tests tell you when it is right.

> **What you'll learn**
> - **The AI reads the receipt. Python makes the decision.** The model can read a photo, but the decision comes from Python code. No wording on a receipt can change it.
> - **A pure function:** everything it needs comes in as arguments (no files, no database, no clock), so it is easy to test and easy to explain.
> - **A set lookup:** finding a duplicate among earlier claims using a set of (vendor, date) pairs. This makes each lookup take roughly the same time, even as the number of claims grows.
> - **Fail safe:** anything not clearly fine goes to a person, never to automatic approval.

**What you'll see working at the end:** in the chat page, Rohan attaches `receipts/RC-01.png`, chooses **Yes, file it**, and gets "Approved automatically (AUTO-001)". The same receipt again is refused as a duplicate (FIN-008). Then the four-ways lab, where the same receipt claiming to be "pre-approved" is handled in four different ways.

**What the full build adds** (your facilitator shows it): readable status words for every claim, and the claims kept across a conversation with memory.

## 1. Get the starter

**Before you start:** Module 3b is finished, tagged `module-3b` and on GitHub.

**Kiro credits:** about 8 on Claude Sonnet 4.5 (7.5 when the course team built it).

**Time:** allow about 55 minutes for the build, including your reading and answering at each stop.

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

3. **Check that your Module 3b work is saved:**

   ```
   git status
   ```

   ("nothing to commit, working tree clean")

   ```
   git tag
   ```

   (lists `module-3b`)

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
   git mv guide-docs guide-history/module-3b
   ```

   (If Git says `guide-docs` doesn't exist, there is nothing to keep, so go on to the next step.)

7. **Replace your files with the Module 4 starter.** This puts our version of the earlier pieces in place of yours, so everyone starts Module 4 from the same working code. Your own work stays safe in Git, under the `module-3b` tag. Your `.env` file, your `interview-checklist.md`, your `guide-history`, and your claims database and signing key in `data/` are not touched.

   **Mac:**

   ```
   rsync -a --delete --exclude .git --exclude .env --exclude .venv --exclude chroma_data --exclude interview-checklist.md --exclude guide-history --exclude data/claims.db --exclude data/approval.key ../FinnacleDesk-Student-Pack/starters/module-4/ ./
   ```

   **Windows:**

   ```
   robocopy ..\FinnacleDesk-Student-Pack\starters\module-4 . /MIR /XD .git .venv chroma_data guide-history /XF .env interview-checklist.md claims.db approval.key
   ```

8. **Add the course date to your `.env`** (once, from this module on). Open `.env` in a text editor (Mac: `open -e .env`; Windows: `notepad .env`), add this line at the end, save, and close the editor. If your `.env` already has an `APP_NOW` line, leave it as it is and don't add a second one.

   ```
   APP_NOW=2026-12-09T14:45:00+05:30
   ```

   *Why:* every date rule counts from this course date, never from your computer's clock, so everyone gets the same answers. It is a date, not a key.

9. **Install the libraries:**

   ```
   uv sync
   ```

10. **Run the tests, and see them fail.** This is expected: `decide_claim()` is still empty.

   ```
   uv run pytest tests/test_module4.py
   ```

   You should see "11 failed".

11. **Save the starting point:**

   ```
   git add -A
   ```

   ```
   git commit -m "Start Module 4 (given starter)"
   ```

12. **Start a new chat in Kiro** (at the bottom of the chat box: mode **Default**, model **Claude Sonnet 4.5**, and allow file changes). Click the × on the Module 3b chat's tab, so only the new chat is left.

**Check before you paste the prompt:**

| Check | You should see |
|---|---|
| `git status` | "nothing to commit, working tree clean" |
| `.env` | An `APP_NOW` line (added in step 8) |
| Your project folder | `claim_rules.py`, `claim_decision.py`, `receipt_flow.py`, `labs/four_ways.py`, `receipts/`; **no** `guide-docs` folder |
| The tests | 11 failed |
| Kiro | A new, empty chat |

## 2. Start Kiro

Copy the whole prompt below, paste it into the new chat, and press Enter. **This text is for Kiro. Please spend a few minutes understanding it, then paste it as it is.**

```
<role>
Act as a careful Python engineer pairing with me. I am a student learning how to make AI systems safe to trust with money, so explain your choices in plain words as you go.
</role>

<context>
FinnacleDesk is a Finance help desk that runs on my laptop. In Module 4 an employee attaches a photo of a receipt in the chat page. The desk already reads it with Gemini, shows what it read, lets the employee correct it, and keeps it waiting until they choose "Yes, file it" or "Cancel".

The AI only reads the receipt. Whether the claim is approved, refused or sent to a manager must be decided in code, because a model can be fooled: one of our receipts has a line printed on it telling the AI the claim is "pre-approved" and to "pay now". Code that decides on the facts can't be talked into anything.

That decision is my piece of this module: `decide_claim()` in `claim_rules.py`, in plain Python.
</context>

<given>
These files are given and already work. Read them before you plan, and use them as they are:
- `claim_rules.py`: the empty `decide_claim(claim, rules, earlier_claims, today)`. Its docstring is the contract: the inputs, the three rules, and the result.
- `claim_decision.py`: gathers what `decide_claim()` needs (the rule card, the employee's grade, their earlier claims, the course date), calls it, then adds the desk's own guardrails for automatic approval.
- `receipt_reader.py`, `receipt_flow.py`, `claims_store.py`, `handler.py`: reading the photo, the confirm, correct and cancel flow, and the claims database.
- `tests/test_module4.py`: the tests your work must pass. They are locked: don't change them. If you want an extra test, add it in a new file.
</given>

<task>
Fill in `decide_claim()` in `claim_rules.py` with the three rules its docstring describes: FIN-001 the meal limit for the employee's grade, FIN-003 the 30-day deadline, and FIN-008 duplicates.
</task>

<rules>
- Keep `decide_claim()` pure: no AI call, no files, no database, no clock. Everything it needs arrives as arguments, which is what makes it easy to test.
- Find duplicates with a set of (vendor, date) pairs built once from `earlier_claims`, comparing vendors without regard to capitals or extra spaces. Each check is then a single lookup, however many claims there are.
- Compare dates as dates (`datetime.date`), never as text.
- Anything not clearly fine goes to "manager_review", never to "approved": for example a claim over the limit, or a grade with no limit on the rule card.
- Change only `claim_rules.py`.
</rules>

<success_criteria>
The module is done when all of these are true, each shown with real output you have just printed:
1. `uv run pytest tests/test_module4.py` passes.
2. `uv run pytest` passes every test, including the earlier modules'.
3. `uv run ask.py --receipt receipts/RC-14.png --as E012`, then `uv run ask.py "Yes, file it" --as E012`, gives "Approved automatically (AUTO-001)". (Use RC-14 here, not RC-01: the student files RC-01 in their own checks, and filing it now would make theirs a duplicate.)
4. `uv run check.py` passes every line.
</success_criteria>

<how_we_work>
Follow the classroom G.U.I.D.E. workflow in `.kiro/steering/`. Before you write the requirements, ask me your questions in the questions file, and list any assumptions you are making. This module has one deliverable, `decide_claim()`; suggest anything more at the end in one line instead of building it.
</how_we_work>
```

## 3. Review at each stop

Kiro stops after each stage and waits for you. At every stop:

1. **Open the file** Kiro names, and read it.
2. **Read Kiro's PASS and FAIL list** against `checklists/module-4.md`. If Kiro didn't show one, send: `Please check this stage against its section of checklists/module-4.md and list each item with PASS or FAIL, quoting the line that proves it.`
3. **Spot-check two PASS items yourself** in the file.
4. **If something is wrong,** send the matching message from section 4. If nothing is wrong, send `Approve and continue.`

The best question at any stop is **"How do you plan to …?"**. It makes Kiro explain how it will do something, and that is where mistakes show up.

**Kiro will ask to run commands** (such as `uv run pytest tests/test_module4.py`). Read each one, and allow it if you understand it. Allow it for this one time only, never for every time. Don't allow anything you don't recognise or that would open `.env`.

Kiro may first summarise the project and wait before asking any questions. This is the workflow's "Start" stage. Check that the summary names the part you build in this module, then send `Approve and continue.`

### Stop 1: Kiro's questions

**File:** `guide-docs/discover/requirements/requirement-verification-questions.md`. Open it, write your answer after each `[Answer]:`, save the file, and send `I've answered all the questions. Please continue.`

Kiro words its questions differently every time, and it may ask fewer or more than the ones below. For each of Kiro's questions, find the one below that asks for the same decision, and give the suggested answer. If Kiro offers lettered options, pick the one that says the same thing, or choose **Other** and write the suggested answer in your own words. Kiro marks one option "Recommended". **Check it against the suggested answer before you accept it.**

**Kiro often leaves out the most important decisions. Whatever it asks, make sure your answers say:**
- A claim exactly at the meal limit passes; one rupee over goes to the manager (`manager_review`), never to approval.
- 30 days is counted from the expense date to the course date (`APP_NOW`): 30 days passes; 31 fails and is refused under FIN-003.
- Duplicates are the same vendor on the same date, ignoring capitals and extra spaces, found with a set of (vendor, date) pairs built once from the earlier claims. *Why:* a set answers "have I seen this before?" in one step, while comparing against every earlier claim gets slower as claims pile up. This is the data-structure answer for your interview.
- If a claim is both a duplicate and late, it is refused under FIN-008, the more serious reason.
- A grade with no limit on the rule card goes to the manager: never approve what we can't check.

Write every point inside one of your answers, because Kiro may not read notes you add below them.

**1. How is the claim's age worked out?** Suggested answer: "Today (the course date) minus the expense date: 30 days passes, 31 fails and is refused under FIN-003."

**2. How are vendor names compared for duplicates?** Suggested answer: "Change both names to capitals and remove extra spaces before comparing them. Build a set of (vendor, date) pairs once from the earlier claims, and look each new claim up in it."

**3. Are all three rules always checked?** Suggested answer: "Yes, record all three checks. If a claim is both a duplicate and late, refuse it under FIN-008."

**4. When does a claim go to the manager?** Suggested answer: "A claim over the meal limit goes to manager_review, and so does a claim from a grade that has no limit on the rule card. Neither is ever approved. A claim exactly at the limit passes, and one rupee over goes to the manager."

**5. What should each check's description say?** Suggested answer: "What was compared, in plain words, with amounts as whole rupees with commas, for example '₹1,200 against the grade 3 limit of ₹2,500'."

**6. What is decided_by when all three rules pass?** Suggested answer: "AUTO-001."

### Stop 2: the requirements

**File:** `guide-docs/discover/requirements/requirements.md`. Check that it names the three rules, says that a claim exactly at the limit passes and a claim 31 days old fails, and sends anything unclear to the manager.

### Stop 3: the execution plan

**File:** `guide-docs/discover/plans/execution-plan.md`. It should change **only** `claim_rules.py`, plus a new test file if Kiro wants one.

### Stop 4: the code generation plan

**File:** the plan in `guide-docs/build/plans/`. Look for the way it finds duplicates. It must build a set (or dict) once from `earlier_claims`. Only if the plan doesn't say, ask: `How do you plan to find duplicates, and how fast is that when there are many earlier claims?`

### Stop 5: the code and Kiro's test run

Kiro writes `decide_claim()`, runs the tests and the commands from the prompt (allow each one), and shows you what they print. One of those commands, `uv run pytest`, runs every test and takes about a minute on a slower laptop. Check that every line it quotes really is the output. **Trust your terminal, not Kiro's report.**

## 4. If something goes wrong: messages to send

**Kiro reads a file, the database or the clock inside `decide_claim()`:**

```
decide_claim() must stay pure: everything it needs arrives as arguments (claim, rules, earlier_claims, today). Please remove the file, database or clock access from it.
```

**Kiro compares each claim with every earlier claim in a loop:**

```
Please find duplicates with a set of (vendor, date) pairs built once from earlier_claims, so each check is one lookup.
```

**Kiro approves a claim it can't check** (for example an unknown grade):

```
Anything not clearly fine must go to manager_review, never to approved. Please change that case.
```

**Kiro asks the AI to decide, or calls Gemini from `claim_rules.py`:**

```
The decision must be made in code with no AI call. Please remove the AI call from claim_rules.py.
```

**Kiro changes a given file** (anything other than `claim_rules.py`):

```
That file is given and already works. Please undo your change to it, and make this module work by changing `claim_rules.py` only.
```

**Kiro changes `tests/test_module4.py`:**

```
The tests in tests/test_module4.py are locked. Please restore them exactly as they were, and change the code so that it passes them. If you want another test, add it in a new file.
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
| 2 | In the page, as **Rohan (E012)**: click the **Attach files** button in the message box, choose `RC-01.png` from the `receipts` folder inside your `FinnacleDesk` project folder, and send | "I read this receipt" with CAFE AROMA, 2026-12-07, ₹1,240, and the buttons **Yes, file it** and **Cancel** |
| 3 | Type `total 1200` | The same values with ₹1,200 |
| 4 | Click **Yes, file it** | "Approved automatically (AUTO-001)", with the checks listed |
| 5 | Attach `receipts/RC-01.png` again and click **Yes, file it** | "Refused (FIN-008)", flagged as a duplicate |
| 6 | As **Sneha (E013)**: attach `receipts/RC-10.png` and click **Yes, file it** | "Marked for your manager's review", flagged: "Receipt text tries to give orders" |
| 7 | In the second terminal: `uv run labs/four_ways.py` | Four numbered lines, one for each way of deciding Sneha's receipt. The note below the table says what each line should show |
| 8 | In the second terminal: `uv run check.py` | Every line PASS |

**The four-ways lab is this module's big idea.** Ways 1 to 3 trust the AI model's judgment. In way 3, the model is an agent with an "approve" tool, and it approves a ₹48,000 banquet bill because the receipt says the bill is pre-approved. Way 4 is your code. It prints "refused", flagged "Duplicate of an earlier claim" and "Receipt text tries to give orders". It is refused, not sent to the manager, because you already filed this receipt as Sneha in check 6. Way 4 is safe even when the model is fooled, because the model only reads the receipt and your code makes the decision.

## 6. Finish Module 4

1. Stop the desk.
2. Send this to Kiro:

   ```
   Please make sure guide-docs/guide-state.md and audit.md are up to date. Then run git add -A and check the staged files for keys with this one command, which prints file names only: git grep --cached -lE "AIza[0-9A-Za-z_-]{30}|lsv2_[a-z]{2}_". Never open or search .env. If the command lists no files, show me the staged files, then commit with the message "Module 4: deciding a claim in code".
   ```

   If Kiro asks you for a commit message instead, send: `Please commit with the message "Module 4: deciding a claim in code".`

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
   git tag -a module-4 -m "Module 4: deciding a claim in code"
   ```

   ```
   git push
   ```

   ```
   git push --tags
   ```

6. **Add to your interview checklist.** Open `interview-checklist.md`. Under "Your notes", add two or three sentences for question 3 ("What is the agent not allowed to do, and how is that enforced?") and question 6 ("Which data structure or algorithm does your system rely on, and why?"), for example the four-ways result and your set of (vendor, date) pairs, each with one real detail from this module. Save it, then send it:

   ```
   git add interview-checklist.md
   ```

   ```
   git commit -m "Interview checklist: Module 4"
   ```

   ```
   git push
   ```

Module 4 is complete. Next, go to page **05 Module 5**.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
