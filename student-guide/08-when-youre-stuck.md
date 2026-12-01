# When you're stuck

Copy each message exactly. Send it **once**, then wait for Kiro's reply before you send anything else.

## Kiro says "Too many requests" or "throttled"

Kiro's service is busy. Your work is saved in the project folder. Wait one minute, then send:

```
Resume the G.U.I.D.E. workflow. First check guide-docs/guide-state.md against the files that actually exist and correct it, then continue with the next stage. Run any build or test commands yourself.
```

If it is throttled again at once, wait 5 minutes, then send it again.

**Why this wording:** Kiro can lose its place after a pause. The message makes it read its own progress file and carry on from the right stage.

## Kiro says "The model is experiencing high traffic"

Change the model to **Auto** (at the bottom of the chat box), and send the resume message above.

## Kiro asks "Would you like to start a dedicated spec session?"

Choose **No**.

## Kiro asked you no questions, and went straight to a plan

Send:

```
Before we continue, please ask me your requirement questions, as my first message asked. Put them in a questions file and wait for my answers.
```

**Why:** the questions are where you make the design decisions. Without them, Kiro guesses. **Check:** a new file appears in `guide-docs/discover/requirements/`, with `[Answer]:` tags.

## A command Kiro ran failed, and Kiro has stopped

Send:

```
The last step failed. Please read the error, fix it, and continue.
```

**Why:** Kiro can read the error message. You only need to show it where the error appears. **Check:** the terminal output shown in Kiro's chat.

## Kiro says `uv` isn't found

Kiro shows "uv: command not found" or "'uv' is not recognized". `uv` is installed, but Kiro still has the settings it had when it started, from before you installed it. Don't ask Kiro to install `uv`. Instead:

1. Quit Kiro completely and open it again. On a Mac, press **Cmd+Q** while Kiro is in front. On Windows, close every Kiro window. Then open the **same folder**.
2. In Kiro's terminal, run `uv --version`. If it prints a version number, send the resume message (the first entry on this page).
3. If `uv` is still not found, run the setup script from your setup email again (page **00 Start here**, "Install the tools"). Then quit Kiro completely and open it again, as in step 1.

**On Windows:** when a tool is installed, Windows adds its folder to the list of places it looks for commands (the PATH), but only programs started afterwards see the new list. A terminal or a Kiro window that was already open keeps the old list until you close it and open it again. If `uv` is still not found after that, tell your facilitator.

## Kiro wants to run a command that shows your keys

Don't allow it. Then send:

```
Please don't display any value from .env. Check only whether each setting is present, and continue.
```

## A command stops with "GEMINI_API_KEY not found in environment"

Your `.env` file has no Gemini key yet, or the key was pasted but the file isn't saved. In a terminal in your project folder, open `.env` in a text editor with `open -e .env` (Mac) or `notepad .env` (Windows). Paste your key after `GEMINI_API_KEY=` (no spaces or quotes), check the LangSmith lines too, **save the file**, and run the command again. Never paste a key into Kiro's chat.

## Kiro shows "Restricted Mode", or asks whether you trust the folder

Kiro opens a new folder in Restricted Mode until you say you trust it, and its agent can't work on your project until then. Choose to trust the folder. If Kiro shows a Restricted Mode bar instead of asking, open the bar's link (in our test it was **Manage**) and choose to trust the folder.

## Kiro says it wrote a file, but the file is empty

Usually an editor tab still holds an older copy of that file (for example after you copied a new starter). If Kiro shows "Failed to save … The content of the file is newer", see the next entry. Otherwise send:

```
The file you just wrote is empty when I open it. Please write it again, then tell me its size.
```

## Kiro shows "Failed to save '…': The content of the file is newer"

An editor tab holds an older copy of the file than the one on disk. Look at the tab. If it shows what Kiro has just written (for example the new questions), click **Overwrite** to save it to disk. If you are not sure, click the × on the message, close the tab, choose **Don't Save**, and ask Kiro to write the file again. If Kiro then wants to delete the file with `rm`, click **Deny**. To avoid this, close all editor tabs before you copy a starter (**Cmd+Shift+P**, Windows **Ctrl+Shift+P**, then `Close All Editors`).

## The chat page shows "Not Found", a blank page or someone else's page

Check, in this order:
1. **The address:** it must be `http://127.0.0.1:8000`, not `localhost`. Another program can hold `localhost:8000` (in a rehearsal, an old Chroma server did).
2. **The desk is running:** its terminal shows `Uvicorn running on http://127.0.0.1:8000`. If it says the address is already in use, another program holds port 8000, so tell your facilitator.
3. **The desk serves the page:** run `uv run check.py`. Its line "GET / returns the chat page" must say PASS.

## The chat page says "Good morning, Employee." with no name

Reload the page. In a test on a slow 4 GB Windows machine, the first load of the page after the build showed this, and a reload fixed it. If it still shows no name, work through "The chat page shows 'Not Found', a blank page or someone else's page", above.

## A done check fails

Replace the two parts in square brackets, then send:

```
Done check failed: [what you did] → [what happened instead]. Please find the cause, fix it, and tell me what you changed.
```

For example: `Done check failed: I sent RC-07 and replied yes → it was approved instead of refused as a duplicate. Please find the cause, fix it, and tell me what you changed.`

**Why this wording:** describe what you saw, and leave the fix to Kiro. Kiro finds the cause in its own code. **Check first:** `uv run check.py` (which link is broken), the steps under the reply in the chat page, the desk's terminal (errors), and LangSmith (what each step did).

**Never paste a key to Kiro.** Before you paste a command, a log or a screenshot into Kiro's chat, check that it shows no key. `uv run check.py` never prints one, so its output is always safe to paste.

## After Module 6, an eval fails with "missing recording"

Don't record during Module 6. If one of your two new cases fails with "missing recording", check the case against the prompt on page 06, and ask your facilitator. The message below is only for after Module 6, when you have changed a prompt or the handbook.

A change to a prompt or to the handbook changes what is sent to the AI, so the old recordings no longer match. Send:

```
The evals fail with a missing recording after my last change. Please record the answers again with MODEL_MODE=record, check that all cases pass, and commit the new recordings.
```

## On Windows, `uv run check.py` fails right after the evals

The check stops at "POST /api/chat response missing 'usage'", or your desk says a recording is missing. The replay setting from `$env:MODEL_MODE="replay"` is still on in that terminal, so the desk looks for a recorded answer instead of calling Gemini. Clear it, or open a new terminal:

```
Remove-Item Env:MODEL_MODE
```

Then run the check again. If this happens in Kiro's own terminal, send: `MODEL_MODE is still set to replay in your terminal. Please clear it, then run the command again.`

## Kiro says "You've reached your monthly usage limit"

Your Kiro credits are used up. Tell your facilitator. Then:
1. In Kiro, sign out (click your account icon, at the bottom left, and choose **Sign out**).
2. Sign in with another Kiro account.
3. Open the **same folder**, start a **new chat** (at the bottom of the chat box: mode **Default**, model **Claude Sonnet 4.5**, and allow file changes), and send the resume message.


## Kiro shows "Working…" for several minutes, and nothing new appears

The most likely cause is Kiro's hourly limit on how fast an account can use credits. Kiro shows no message about it. It just waits. When the course team built the course, this happened after about 22 credits in 75 minutes, and Kiro carried on by itself about 10 minutes later.

1. **Wait 10 minutes.** Don't type anything while Kiro is working. A new message cancels the work in progress.
2. If nothing has moved after 15 minutes, click **Cancel** (on the right of **Working…**, just above the chat box), wait one minute, and send the resume message.
3. If it still doesn't move, quit Kiro and open it again (it may update itself first), open the **same folder**, start a **new chat**, and send the resume message.

Tell your facilitator if it happens more than once. Pacing the class helps avoid it, and your facilitator may switch the class to the cheaper **Auto** model.

## Kiro summarised the project and is waiting, before asking any questions

This is the workflow's first stage, "Start". Check that the summary names the one piece you build in this module, then send:

```
Approve and continue.
```

## A done check says "Refused (FIN-008)", a duplicate, when you expected another result

The same employee has already filed that receipt, either in an earlier check or in a test Kiro ran. The desk is right to refuse it. Don't ask Kiro to delete claims: tell your facilitator, who will give you another receipt and employee to use for the check.

## You clicked "Revert changes" by mistake

That bar above the chat box undoes the files Kiro changed in its last turns. Send:

```
I clicked Revert changes by mistake. Please check guide-docs/guide-state.md against the files that actually exist, redo whatever was undone, and tell me what you rewrote.
```

## You typed into the wrong Kiro window

Click **Cancel** in that window at once, and tell your facilitator before you do anything else.

## `git tag` doesn't list the last module, or `git status` isn't clean

Don't move `guide-docs` into `guide-history` yet. Go back to that module's "Finish" section and do it again: ask Kiro to commit, then tag and push. Only then start the next module.

## `git push` is refused, or asks for a password

Run `gh auth login` again (page **00 Start here**, "Set up your workspace", step 3). In Module 6, if the refusal mentions a workflow file (`.github/workflows/evals.yml`), run `gh auth refresh -s workflow` from the same step, because `gh auth login` alone doesn't give Git permission to push that file. If it still fails, check the address with `git remote -v`: it must be your own repository's address. Then ask your facilitator.

## `git push` says "src refspec main does not match any"

Your branch is called `master`, not `main`. Git on some laptops (Windows, in our test) names the first branch `master`. In a terminal in your project folder, rename the branch:

```
git branch -M main
```

Then run the push command again.

## The key check says "xargs" or "grep" is not recognised

This comes from an older version of the Finish message, which used commands that Windows PowerShell doesn't have. Update the course pack with `git -C ../FinnacleDesk-Student-Pack pull` in your project folder, then send the Finish message from the module page again. It now uses `git grep`, which works on Windows, Mac and Linux.

## Your module isn't working, and time is running out

Commit what you have (`git add -A`, then `git commit -m "Module N: work in progress"`), so nothing is lost, and tell your facilitator. You don't need your piece to work to go on. The next module's starter brings the course team's working version of everything before it, so you start the next module from working code like everyone else. Ask your facilitator to go through your piece with you later, using the module's regression tests.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
