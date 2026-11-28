# Working with Kiro

In every module you start from a **starter**: a working desk with one piece missing. Kiro builds that piece with you, following the classroom **G.U.I.D.E.** workflow (in your project's `.kiro/steering/core-workflow-cr.md`). Kiro stops after each stage and waits for you. Each module page lists what to check at each stop.

## The stops, in order

1. **Questions.** Kiro writes its questions in a file and waits for your answers.
2. **Requirements.** What will be built, the guardrails, and how each is tested.
3. **Execution plan.** Which files change, and what will not be done.
4. **Code generation plan.** The steps, each with a checkbox.
5. **Code and test run.** Kiro writes the code, runs the tests and shows you the real output.
6. **Finish.** The key check, the commit, and your tag.

At every stop, Kiro's message should end with the module checklist's items, each marked PASS or FAIL with a quoted line that proves it. If it doesn't, send:

```
Please check this stage against its section of the module's checklist and list each item with PASS or FAIL, quoting the line that proves it.
```

## When Kiro asks you questions

1. Open the questions file Kiro names (in `guide-docs/discover/requirements/`).
2. For each question, find the matching one on the module page and read **what your answer must protect**.
3. Kiro marks one option "Recommended". **Check it against the module page and the tests before you accept it.** In our test run of Module 3, three of Kiro's recommendations were wrong.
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

Each starter has tests that fail until your piece is right. **Neither you nor Kiro changes them.** If you want another test, add it in a new file. If Kiro edits a regression test, send the module page's "Kiro changes the tests" message.

**Trust your terminal, not Kiro's report.** When Kiro says a test passed, run it yourself in the done checks.

## When Kiro asks to run a command

Kiro asks before it runs a command (tests, `ask.py`, `check.py`, Git). Read each one before you choose.

- Allow each command once if you understand it.
- Never allow a command for always. Kiro would then run it again later without asking you.
- Don't allow any command that would show your `.env` file or part of a key, for example one with `cat .env` or `grep … .env`, and any command you don't recognise. Kiro only needs to know whether a key is there, never to see it.

## Every message costs credits

Each message you send Kiro uses credits, even "ok" or "thanks". When the course team built the course, Module 3a used about 10 credits and Module 3b used about 13. A free account gets 50 credits a month. Send only the messages the module page gives, and start each module in a new chat.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
