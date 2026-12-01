# Reference

## Words you'll meet

| Word | Meaning |
|---|---|
| **Kiro** | The coding assistant that writes and tests the code for you. |
| **Credit** | Kiro's unit of use. A free account has 50 a month. Each module uses between 6 and 14 on Claude Sonnet 4.5, and the whole course about 60 to 70, so you need a spare account. |
| **Mode: Default** | Kiro's free-form chat mode, chosen at the bottom of the chat box. Older versions called it Vibe. |
| **Model: Claude Sonnet 4.5** | The AI model this course uses. Open the model menu at the bottom of the chat box and check that it is chosen. Change to **Auto**, which costs fewer credits, only if page 08 or your facilitator says so. |
| **Allow file changes** | The setting that lets Kiro edit files without asking. Kiro still asks before it runs a command. |
| **Files-changed bar** | After Kiro edits files, a bar above the chat box shows "N files changed · View changes · Revert changes". Leave it alone. **Never click Revert changes:** it undoes Kiro's work. |
| **G.U.I.D.E.** | The step-by-step method Kiro follows, stopping after each stage for your review. |
| **`guide-docs`** | The folder where Kiro keeps one module's questions, requirements, plan, design, test results and progress. |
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
| **Token (in Module 5)** | The signed text at the end of an Approve or Reject link. It holds the claim ID, the decision, the expiry time and the signature. It is not the same as an AI token. |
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
- **See where you are:** `pwd`. On Windows, `pwd` prints a small table. To print only the folder's path, use `(Get-Location).Path`.
- **Go up one folder:** `cd ..`
- **See every file, including hidden ones:** `ls -a` (Mac) or `Get-ChildItem -Force` (Windows). Files and folders whose names start with a dot, such as `.env` and `.kiro`, are hidden unless you ask for them.

## Starting your desk

Module 1, section 5, shows how. Every module starts it the same way: `uv run main.py` in a terminal in `FinnacleDesk`, then `http://127.0.0.1:8000` in your browser. To stop the desk, click in that terminal and press **Ctrl+C**.

## The two times under an answer

The "What I did" line under an answer shows a time. That time is the AI calls and the tool calls added together. Click "What I did" to open the list. Its last line, "Total", shows the whole time your desk took for the message, including the work between the steps. The Total is always the larger of the two.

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

Step 4 of every module page updates the course pack (`git -C ../FinnacleDesk-Student-Pack pull`), so you get every correction before you start a module. It prints the files that changed, or "Already up to date." It changes only the course pack, never your `FinnacleDesk` project. If it says you have local changes, you edited a pack file by mistake, so tell your facilitator.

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
