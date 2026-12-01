# Reference

## Words you'll meet

| Word | Meaning |
|---|---|
| **Kiro** | The coding assistant that writes and tests the code for you. |
| **Credit** | Kiro's unit of use. A free account has 50 a month; each module uses about 7 to 14 on Claude Sonnet 4.5 (the whole course about 70 when the course team built it). |
| **Default, Claude Sonnet 4.5 and allow file changes** | Kiro's chat mode, model and file-change setting, all at the bottom of the chat box. Use mode **Default** (Kiro's free-form chat; older versions called it Vibe), model **Claude Sonnet 4.5** (open the model menu and check it is chosen; switch to **Auto**, which costs fewer credits, only if page 08 or your facilitator says so), and set it to allow file changes (Kiro edits files without asking but asks before running a command; older versions had an Autopilot switch for this). |
| **Files-changed bar** | After Kiro edits files, a bar above the chat box shows "N files changed · View changes · Revert changes". Leave it alone. **Never click Revert changes:** it undoes Kiro's work. |
| **G.U.I.D.E.** | The step-by-step method Kiro follows, stopping after each stage for your review. |
| **`guide-docs`** | The folder where Kiro keeps one module's questions, requirements, plan, design, test results and progress. |
| **Trusted commands, denylist** | Kiro settings: commands it may run without asking you, and words that make it always ask. |
| **Prompt** | The message you paste into Kiro at the start of a module. |
| **Terminal** | The window where you type commands: Terminal on a Mac, PowerShell on Windows. |
| **Desk, server** | The program on your laptop that answers the chat page's messages. You start it with `uv run main.py`. |
| **Chat page** | The page you open in your browser at `http://127.0.0.1:8000` to talk to your desk. It is given to you in `ui/`. |
| **`127.0.0.1`, port** | `127.0.0.1` means "this computer". `localhost` means the same thing. Use the number because another program can hold `localhost:8000`. The port (8000) is the door the desk listens at. Nobody outside your laptop can reach it. |
| **Request, response, JSON** | The chat page sends the desk a request and gets a response back. Both are written as JSON, a simple text format of names and values. |
| **History** | The earlier turns of a conversation. The chat page keeps them and sends them with every message, so the desk itself keeps no conversations. |
| **Steps** | The list under each reply that shows what the desk did: AI calls, searches, tool calls and checks. |
| **`.env` file** | A private file in your project folder that holds your keys and settings. Git never saves it. Never share it. |
| **API key** | A password that lets your program use a service, such as Gemini or LangSmith. |
| **Token (in LangSmith)** | The unit an AI model counts and charges for. One token is often roughly three-quarters of an English word. |
| **Handbook index** | The searchable copy of the handbook that Module 2 builds. |
| **CSV file** | A simple table stored as text, with commas between the values. |
| **Git, commit** | Git keeps the history of your work. A commit is one saved version. |
| **"Working tree clean"** | Git's way of saying every change is saved in a commit. |
| **Tag** | A permanent label on one commit, such as `module-3a`, with a one-line description. |
| **GitHub, repository** | GitHub keeps a copy of your project online. A repository is that copy. |
| **Remote, `origin`** | Your GitHub copy, as Git names it in your project. |
| **Branch, `main`** | A line of history. You use only one, called `main`. |
| **Push** | Sending your new commits and tags to GitHub. |
| **GitHub Actions, workflow** | GitHub's service that runs your checks on every push. A workflow is the file that tells it what to run. |
| **Eval** | An automatic check that the desk made the right decision for one case. |
| **Recording, replay** | Saving the AI's answers once, then reusing them, so the checks are free and give the same result every time. |
| **LangSmith, trace** | A website that records every step your desk takes. A trace is the record of one message. |

## The terminal

- **Open a terminal in a folder.**
  - On a Mac: open Terminal, type `cd ` (with a space), drag the folder onto the window, and press Enter.
  - On Windows: open the folder in File Explorer, click the address bar, type `powershell`, and press Enter.
- **See where you are:** `pwd` (on Windows, `(Get-Location).Path` prints the address alone)
- **Go up one folder:** `cd ..`
- **See every file, including hidden ones:** `ls -a` (Mac) or `Get-ChildItem -Force` (Windows). Files and folders whose names start with a dot, such as `.env` and `.kiro`, are hidden unless you ask for them.

## Starting your desk

Module 1, section 5, shows how. Every module starts it the same way: `uv run main.py` in a terminal in `FinnacleDesk`, then `http://127.0.0.1:8000` in your browser.

**The two times under an answer.** The "What I did" label adds up the steps it lists, which are the AI calls and the tool calls. Open it, and the "Total" line shows the whole time your desk took for that message, including the work between the steps. The total is always the larger one.

## Reading LangSmith

1. Open smith.langchain.com, and sign in.
2. Open **Projects**, then your project. Its name is the `LANGSMITH_PROJECT` line in your `.env`.
3. Each message is one row, a **trace**, with the newest first. Click a trace to open it; its steps are listed on the left.
4. Tokens and cost are shown on each AI step. Both must be above zero.

## Git

The module pages give every Git command at the moment you need it. This is how your history looks after a few modules:

```
Module 3b: the guard and the agent    ← tag module-3b
Start Module 3b (given starter)       ← 3a's notes moved to guide-history/module-3a
Module 3a: the claims tool            ← tag module-3a
Start Module 3a (given starter)
Module 2: …                           ← tag module-2
```

Each starter replaces the earlier modules' code with the course team's version, so everyone starts each module from working code. Your own earlier pieces stay in Git under their tags, and Kiro's notes for every module stay in your project, in `guide-history`.

## Getting corrections to the course pack

When your facilitator says the course pack has been corrected, get the corrections before you start the next module, never in the middle of one:

**Mac:**

```
cd ~/Workspaces/FinnacleDesk-Student-Pack
```

**Windows:**

```
cd $HOME\Workspaces\FinnacleDesk-Student-Pack
```

Then, on both:

```
git pull
```

It prints the files that changed, or "Already up to date." You don't copy anything into your project here: each module's starter brings its own checklist. This changes only the course pack, never your `FinnacleDesk` project. If it says you have local changes, you edited a pack file by mistake: tell your facilitator.

## Reading an earlier module

Kiro's notes for each finished module are in your project, in `guide-history/<module>/` (for example `guide-history/module-3a/`). The current module's notes are in `guide-docs/`. On GitHub they are in the same folders, so a reviewer can read how you built every module.

| To see… | Look in that module's folder |
|---|---|
| The prompt, and everything said between you and Kiro, with times | `audit.md` |
| The questions Kiro asked, and your answers | `discover/requirements/`, the file with `question` in its name |
| What Kiro agreed to build | `discover/requirements/requirements.md` |
| Kiro's plans | `discover/plans/` and `build/plans/` |
| How it was tested | `build/test-report.md` (Kiro may name it differently) |
| Which stages were done | `guide-state.md` |

Each tag also keeps the whole project exactly as it was when that module was finished, including your own piece of code. To print one file from a tag without changing anything:

```
git show module-3a:finnacle_mcp_server/server.py
```

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
