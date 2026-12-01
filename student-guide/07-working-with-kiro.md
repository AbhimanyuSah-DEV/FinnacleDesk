# Working with Kiro

In every module you start from a **starter**: a working desk with one piece missing. Kiro builds that piece with you, following the classroom **G.U.I.D.E.** workflow (in your project's `.kiro/steering/core-workflow-cr.md`). Kiro stops after each stage and waits for you. Each module page lists what to check at each stop.

## The stops, in order

Before the first stop, Kiro may summarise the project and wait. Check that the summary names the part you build in this module, then send `Approve and continue.`

1. **Questions.** Kiro writes its questions in a file and waits for your answers.
2. **Requirements.** Kiro writes what it will build, the guardrails, and how each one is tested.
3. **Execution plan.** Kiro lists the files it will change, and what it will not do.
4. **Code generation plan.** Kiro lists its steps, each with a checkbox.
5. **Code and test run.** Kiro writes the code, runs the tests and shows you the real output.
6. **Finish.** Kiro checks for keys and commits, and you add the tag and push.

At every stop, Kiro's message should end with the module checklist's items, each marked PASS or FAIL with a quoted line that proves it. If it doesn't, send the message in step 2 of section 3 on the module page.

## When Kiro asks you questions

1. Open the questions file, `guide-docs/discover/requirements/requirement-verification-questions.md`.
2. For each question, find the one on the module page that asks for the same decision, and read its suggested answer and the points your answers must cover.
3. Kiro marks one option "Recommended". **Check it against the module page before you accept it.** Some of Kiro's recommendations were wrong when the course team built the course.
4. Write your answer after each `[Answer]:`, for example `[Answer]: A`, or `[Answer]: Other: …` in your own words.
5. Read all your answers together, and check that they make sense as one design.
6. Save the file (**Cmd+S** or **Ctrl+S**), then send:

   ```
   I've answered all the questions. Please continue.
   ```

## When Kiro gives you a document to review

1. Open the file Kiro names, and read it.
2. Check the points the module page lists for that stop, and spot-check two of Kiro's PASS items yourself.
3. If it is right, send `Approve and continue.`
4. If something is wrong, send the matching message from the module page, or `Request changes:` and what to change.

The best question at any stop is **"How do you plan to …?"**. It makes Kiro explain how it will do something, and that is where mistakes show up.

## Nobody changes the regression tests

Each starter has tests that fail until your piece is right. **Neither you nor Kiro changes them.** If you want another test, add it in a new file. If Kiro edits a regression test, send the message under "Kiro changes `tests/test_module….py`" in section 4 of the module page.

**Trust your terminal, not Kiro's report.** When Kiro says a test passed, run it yourself in the done checks.

## When Kiro asks to run a command

Kiro asks before it runs a command (tests, `ask.py`, `check.py`, Git). Read each one before you choose.

- Allow each command once if you understand it.
- Never allow a command for every time. Kiro would then run it again later without asking you.
- Don't allow a command that would show your `.env` file or part of a key, for example one with `cat .env` or `grep … .env`. Don't allow a command you don't recognise either. Kiro only needs to know whether a key is there, never to see it.

## Every message costs credits

Each message you send Kiro uses credits, even "ok" or "thanks". The whole course uses about 60 to 70 credits, and a free account has 50 a month, so you will change to your spare account during the course. Kiro shows your credit count at the bottom right of its window. The figure can be half an hour old, so click it to see the current one. Send only the messages the module page gives, and start each module in a new chat.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
