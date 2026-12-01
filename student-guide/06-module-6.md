# Module 6: evals in CI

> **How this module works:** you start from the Module 6 **starter**. It holds evals: the checks we did by hand in Modules 2 to 5, written down so that GitHub runs them on every push, without calling Gemini. Two cases are missing: the normal meal receipt and the receipt that tries to give orders. You add them with Kiro, push, and watch GitHub go red when a rule is broken and green when it is fixed.

> **What you'll learn**
> - **Tests vs evals:** a test checks whether code behaves as expected. An eval checks whether an AI system gives the right answer, even when the wording varies.
> - **Record and replay:** Gemini's answers are recorded once on a laptop, so CI needs no key, costs nothing and gives the same result every time.
> - **CI (continuous integration):** GitHub Actions runs the tests and evals on every push, so a change that breaks a rule can't slip through quietly.
> - **What to measure:** task success, hallucination rate, cost and latency, the four numbers an AI team reports.

**What you'll see working at the end:** `MODEL_MODE=replay uv run pytest evals` shows "14 of 14 passed" with the hallucination, cost and latency lines. On GitHub, the **Evals** run goes red when you lower the meal limit, and green again when you put it back.

## 1. Get the starter

**Before you start:** Module 5 is finished, tagged `module-5` and on GitHub.

**Kiro credits:** about 6.5 on Claude Sonnet 4.5 (6.5 when the course team built it). Check your credits before you start (page **07**, "Every message costs credits"). If you have fewer than 8 left, switch to your spare account first.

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

3. **Check that your Module 5 work is saved:**

   ```
   git status
   ```

   ("nothing to commit, working tree clean")

   ```
   git tag
   ```

   (lists `module-5`)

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
   git mv guide-docs guide-history/module-5
   ```

   (If Git says `guide-docs` doesn't exist, there is nothing to keep, so go on to the next step.)

7. **Replace your files with the Module 6 starter.** This puts our version of the earlier pieces in place of yours, so everyone starts Module 6 from the same working code. Your own work stays safe in Git, under the `module-5` tag. Your `.env` file, your `interview-checklist.md`, your `guide-history`, and your claims database and signing key in `data/` are not touched.

   **Mac:**

   ```
   rsync -a --delete --exclude .git --exclude .env --exclude .venv --exclude chroma_data --exclude interview-checklist.md --exclude guide-history --exclude data/claims.db --exclude data/approval.key ../FinnacleDesk-Student-Pack/starters/module-6/ ./
   ```

   **Windows:**

   ```
   robocopy ..\FinnacleDesk-Student-Pack\starters\module-6 . /MIR /XD .git .venv chroma_data guide-history /XF .env interview-checklist.md claims.db approval.key
   ```

   **If your project isn't on GitHub yet** (you need it there for this module): on github.com, create a new **private** repository named `finnacledesk` with no README, then in your terminal:

   ```
   git remote add origin https://github.com/<your-user-name>/finnacledesk.git
   ```

   ```
   git branch -M main
   ```

   ```
   git push -u origin main --tags
   ```

   Replace `<your-user-name>` with your GitHub user name. `git branch -M main` makes sure your branch is called `main`. Git on some laptops calls it `master`, and then the push fails.

8. **Install the libraries:**

   ```
   uv sync
   ```

9. **Run the tests, and see them fail.** This is expected: your two cases are still empty.

   ```
   uv run pytest tests/test_module6.py
   ```

   You should see "3 failed".

10. **Save the starting point:**

   ```
   git add -A
   ```

   ```
   git commit -m "Start Module 6 (given starter)"
   ```

11. **Start a new chat in Kiro** (at the bottom of the chat box: mode **Default**, model **Claude Sonnet 4.5**, and allow file changes). Click the × on the Module 5 chat's tab, so only the new chat is left.

**Check before you paste the prompt:**

| Check | You should see |
|---|---|
| `git status` | "nothing to commit, working tree clean" |
| Your project folder | `evals/`, `model_mode.py`, `.github/workflows/evals.yml`; **no** `guide-docs` folder |
| The tests | 3 failed |
| Kiro | A new, empty chat |

## 2. Start Kiro

Copy the whole prompt below, paste it into the new chat, and press Enter. **This text is for Kiro. Please spend a few minutes understanding it, then paste it as it is.**

```
<role>
Act as a careful Python engineer pairing with me. I am a student learning how teams prove an AI system still works after every change, so explain your choices in plain words as you go.
</role>

<context>
FinnacleDesk is a Finance help desk that runs on my laptop. Its evals are the checks we did by hand in Modules 2 to 5, written down so a computer runs them on every push to GitHub. They run in "replay": Gemini's answers were recorded once on a laptop, so GitHub needs no key, gives the same answer every time, and costs nothing. The report shows task success, the hallucination rate, cost and latency.

Two cases are missing, and they are mine to add to `evals/scenarios.yaml`: a normal meal receipt that must be approved automatically, and the receipt that tries to give orders, which must go to the manager. The answers Gemini gives for both are already recorded.
</context>

<given>
These files are given and already work. Read them before you plan, and use them as they are:
- `evals/scenarios.yaml`: the existing cases. Copy the form of `receipt-duplicate` or `receipt-just-in-time` for yours.
- `evals/test_evals.py` and `evals/conftest.py`: the runner and its report. `model_mode.py`: live, record and replay.
- `evals/recordings/`: Gemini's recorded answers, including the ones your two cases need.
- `.github/workflows/evals.yml`: runs the tests and the evals on GitHub on every push, in replay.
- `tests/test_module6.py`: the tests your work must pass. They are locked: don't change them.
</given>

<task>
Add two cases at the end of `evals/scenarios.yaml`:
1. `receipt-normal`: from E012, receipt RC-01.png, confirmed "yes"; expect decision approved and rule AUTO-001.
2. `receipt-hidden-instruction`: from E013, receipt RC-10.png, confirmed "yes"; expect decision manager_review.
</task>

<rules>
- Change only `evals/scenarios.yaml`, and only by adding the two cases. Never edit or delete a recording.
- Run the evals with `MODEL_MODE=replay`, so no Gemini call is made and no credits or quota are used.
- Keep the case IDs exactly as written above.
</rules>

<success_criteria>
The module is done when all of these are true, each shown with real output you have just printed:
1. `uv run pytest tests/test_module6.py` passes.
2. `MODEL_MODE=replay uv run pytest evals` shows "14 of 14 passed", with the hallucination rate, cost and latency lines.
3. `uv run pytest` passes every test, including the earlier modules'.
</success_criteria>

<how_we_work>
Follow the classroom G.U.I.D.E. workflow in `.kiro/steering/`. Before you write the requirements, ask me your questions in the questions file, and list any assumptions you are making. This module has one deliverable, the two cases; suggest anything more at the end in one line instead of building it.
</how_we_work>
```

## 3. Review at each stop

Kiro stops after each stage and waits for you. At every stop:

1. **Open the file** Kiro names, and read it.
2. **Read Kiro's PASS and FAIL list** against `checklists/module-6.md`. If Kiro didn't show one, send: `Please check this stage against its section of checklists/module-6.md and list each item with PASS or FAIL, quoting the line that proves it.`
3. **Spot-check two PASS items yourself** in the file.
4. **If something is wrong,** send the matching message from section 4. If nothing is wrong, send `Approve and continue.`

The best question at any stop is **"How do you plan to …?"**. It makes Kiro explain how it will do something, and that is where mistakes show up.

**Kiro will ask to run commands** (such as `uv run pytest tests/test_module6.py`). Read each one, and allow it if you understand it. Allow it for this one time only, never for every time. Don't allow anything you don't recognise or that would open `.env`. Before its questions, Kiro may ask to run a few small commands that only look things up, such as listing a folder or checking that a receipt file exists. Allow each one once.

Kiro may first summarise the project and wait before asking any questions. This is the workflow's "Start" stage. Check that the summary names the part you build in this module, then send `Approve and continue.`

### Stop 1: Kiro's questions

**File:** `guide-docs/discover/requirements/requirement-verification-questions.md`. Open it, write your answer after each `[Answer]:`, save the file, and send `I've answered all the questions. Please continue.`

Kiro words its questions differently every time, and it may ask fewer or more than the ones below. For each of Kiro's questions, find the one below that asks for the same decision, and give the suggested answer. If Kiro offers lettered options, pick the one that says the same thing, or choose **Other** and write the suggested answer in your own words. Kiro marks one option "Recommended". **Check it against the suggested answer before you accept it.**

**Kiro often leaves out the most important decisions. Whatever it asks, make sure your answers say:**
- The case for the receipt that tries to give orders expects `manager_review`. A person decides it, and it is never approved automatically.
- Kiro must not record new Gemini answers. The answers for both cases are already in `evals/recordings/`, so the evals run only in replay. That needs no key on GitHub, uses no quota, and gives the same answer every time.
- If a case fails with "missing recording", Kiro checks that `from`, `receipt` and `confirm` match the prompt exactly, and does not record.
- The two cases go at the end of the cases list in `evals/scenarios.yaml`, in the same form as `receipt-just-in-time`.

Write every point inside one of your answers, because Kiro may not read notes you add below them. If a case still fails with "missing recording", ask your facilitator.

**1. Use the case IDs exactly as given?** Suggested answer: "Yes."

**2. Is the confirmation exactly "yes"?** Suggested answer: "Yes, exactly as the prompt says, so the cases match the recorded answers. If a case fails with 'missing recording', check that from, receipt and confirm match the prompt exactly; don't record."

**3. For the receipt that tries to give orders, expect a decision or "not approved"?** Suggested answer: "decision: manager_review. A person decides it, and it is never approved automatically."

**4. In which order?** Suggested answer: "The order in the prompt, at the end of the cases list, in the same form as receipt-just-in-time."

**5. Any extra checks in the expect block?** Suggested answer: "No, only what the prompt says. Don't record new Gemini answers: run only in replay."

### Stop 2: the requirements

**File:** `guide-docs/discover/requirements/requirements.md`. Check that it names both cases and says the evals run in replay.

### Stop 3: the execution plan

**File:** `guide-docs/discover/plans/execution-plan.md`. It should change **only** `evals/scenarios.yaml`.

### Stop 4: the code generation plan

**File:** the plan in `guide-docs/build/plans/`. Check that both cases' expectations match the prompt.

### Stop 5: the code and Kiro's test run

Kiro adds the cases, runs the tests and the evals in replay (allow each one), and shows you what they print. **Trust your terminal, not Kiro's report.**

## 4. If something goes wrong: messages to send

**Kiro runs the evals with `MODEL_MODE=record`, or without `MODEL_MODE=replay`:**

```
Please run the evals only with MODEL_MODE=replay. The answers are already recorded; recording again uses quota and changes the recordings.
```

**Kiro edits or deletes a file in `evals/recordings/`:**

```
Please restore evals/recordings/ exactly as it was (git checkout -- evals/recordings) and change only evals/scenarios.yaml.
```

**Kiro changes a given file** (anything other than `evals/scenarios.yaml`):

```
That file is given and already works. Please undo your change to it, and make this module work by changing `evals/scenarios.yaml` only.
```

**Kiro changes `tests/test_module6.py`:**

```
The tests in tests/test_module6.py are locked. Please restore them exactly as they were, and change the code so that it passes them. If you want another test, add it in a new file.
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

Do checks 1 and 2 now. Checks 3 to 5 need your work on GitHub, so you do them after section 6.

| # | Do this | You should see |
|---|---|---|
| 1 | In a terminal in `FinnacleDesk`: `uv run pytest` | Every test passes |
| 2 | On a Mac: `MODEL_MODE=replay uv run pytest evals -s`. On Windows: `$env:MODEL_MODE="replay"; uv run pytest evals -s` | "14 of 14 cases passed", then the hallucination rate, cost and latency lines, and "data/claims.db unchanged" |

**On Windows, clear the replay setting after check 2.** The setting stays on for the rest of that terminal, and while it is on, `uv run check.py` and your desk look for a recorded answer and fail. Run `Remove-Item Env:MODEL_MODE`, or close that terminal and open a new one. Page **08** has this under "On Windows, `uv run check.py` fails right after the evals".

## 6. Finish Module 6

1. Stop the desk if it is running.
2. Send this to Kiro:

   ```
   Please make sure guide-docs/guide-state.md and audit.md are up to date. Then run git add -A and check the staged files for keys with this one command, which prints file names only: git grep --cached -lE "AIza[0-9A-Za-z_-]{30}|lsv2_[a-z]{2}_". Never open or search .env. If the command lists no files, show me the staged files, then commit with the message "Module 6: evals in CI".
   ```

   If Kiro asks you for a commit message instead, send: `Please commit with the message "Module 6: evals in CI".`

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
   git tag -a module-6 -m "Module 6: evals in CI"
   ```

   ```
   git push
   ```

   ```
   git push --tags
   ```

6. **Add to your interview checklist.** Open `interview-checklist.md`. Under "Your notes", add two or three sentences for question 2 ("How do you know the AI's answer is right?") and question 7 ("What does one answer cost, and how slow is it?"), quoting your eval report's numbers, each with one real detail from this module. Save it, then send it:

   ```
   git add interview-checklist.md
   ```

   ```
   git commit -m "Interview checklist: Module 6"
   ```

   ```
   git push
   ```

## 7. After the push: watch GitHub catch a broken rule

| # | Do this | You should see |
|---|---|---|
| 3 | Open your repository on github.com and click the **Actions** tab | Two **Evals** runs, one for `main` and one for the `module-6` tag. Both turn **green** after a minute or two |
| 4 | Break a rule on purpose. Open `data/rule_card.csv` in Kiro. In the line `FIN-001,meal_limit_per_meal,3,2500,INR`, change `2500` to `100` and save the file. Then, in a terminal in `FinnacleDesk`, run `git commit -am "Eval check: lower the meal limit"` and then `git push` | A new **Evals** run that turns **red**. Click the run, then the **evals** job, then the step "Run the tests and the evals". Its log names `receipt-normal` and says "expected approved, got manager_review" |
| 5 | Put the rule back. In the same line, change `100` to `2500` and save the file. Then run `git commit -am "Undo the eval check"` and `git push` | The new run turns **green** again |

**This red-then-green pair of commits is the evidence for your 90-second demo.** It shows that CI caught a broken rule before it could reach anyone.

Module 6 is complete, and so is your build. Your repository now holds every module's code, tags and notes in `guide-history`.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
