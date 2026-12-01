# FinnacleDesk: the student guide

In this course you build **FinnacleDesk**, a chat help desk for the Finance team of a made-up company, FinWorks. It runs on your own laptop, and you talk to it in a chat page in your browser. An employee can ask it about Finance rules, about their own expense claims, and later send it a receipt photo to claim.

You build it in seven short parts: Modules 1, 2, 3a, 3b, 4, 5 and 6. In each one, a coding assistant called **Kiro** writes the code with you, and you guide it, check its work and test the result.

## How each module works

1. **You start from a starter.** It is a working desk with everything from the earlier modules, plus the tricky wiring this module needs, already done. **One piece is missing.**
2. **Tests come with it, and they fail.** They are **regression tests**. The course team wrote them before your code. They show what "right" means, and they check that nothing that worked before breaks. Nobody changes them, not you and not Kiro. You watch them fail first.
3. **Kiro builds the missing piece with you,** stage by stage: it asks you questions, writes the requirements and a plan, then the code. It stops after each stage, and you review it using the module page.
4. **You check the result yourself:** the tests pass in your terminal, and the desk answers correctly in the chat page.
5. **You save it:** Kiro commits, and you tag the module and push it to GitHub. Kiro's notes for the module are kept in your project, so your repository shows how you built every part.

Your facilitator also **shows the full FinnacleDesk** in class. It does more than the version you build. Seeing it tells you where each piece leads, and gives you more to talk about in interviews.

## How to use this guide

| Page | Use it… |
|---|---|
| **00 Start here** | Once, before Module 1. |
| **01, 02, 03a, 03b, 04, 05, 06** | One module at a time, top to bottom. |
| **07 Working with Kiro** | At every stop Kiro makes. |
| **08 When you're stuck** | Whenever Kiro or your desk does something unexpected. |
| **09 Reference** | To look up a word, a terminal command or Git. |

Each module page has the same sections: **1. Get the starter**, **2. Start Kiro** (the prompt to paste), **3. Review at each stop**, **4. If something goes wrong** (messages to send), **5. Done checks** and **6. Finish**.

# Start here

## The three golden rules

1. **Don't build or fix code yourself.** When something goes wrong, tell Kiro what happened, using the module page's messages, and let Kiro fix it.
2. **Never change the regression tests,** and don't let Kiro change them either.
3. **Type into Kiro only when it waits for you.** A message you send while it works cancels that work.

## What you need

- **Your laptop, with the tools installed** (below): Kiro, `uv` (which installs Python for you), Git and the GitHub command-line tool (`gh`).
- **Accounts:**
  - a **GitHub account**, where your project is saved at the end of every module: https://github.com/signup;
  - a **Gemini API key**. Open https://aistudio.google.com/apikey, sign in with a Google account, and click **Create API key**. The free tier is enough;
  - a **LangSmith API key**. Open https://smith.langchain.com and sign up for free. Then go to **Settings**, then **API Keys**, and click **Create API Key**.

  Keep each key somewhere private, such as a password manager. **Never paste a key into Kiro's chat.** Module 1 tells you where keys go.
- **Kiro credits:** a free Kiro account has 50 credits a month, and this course needs about 60 to 70 on Claude Sonnet 4.5, the model the course uses. One free account is not enough, so have a **spare free Kiro account** ready, or ask your facilitator.
- **Kiro's version:** Kiro updates itself, often when you restart it, and its screens change between versions. This guide was checked with Kiro 1.5.49. If your screen looks different from what a page describes, ask your facilitator.
- **The course pack,** a folder called `FinnacleDesk-Student-Pack`, which you copy from GitHub in "Set up your workspace", step 5. Your facilitator gives you access.

## Install the tools (once, before Day 1)

> **Already done?** If you ran the setup script from your setup email and its last line said **READY**, skip this section and go to **Set up your workspace (once)** below. If you haven't run it, or it ended with **NOT READY YET**, follow the steps in this section.

You install the tools first, with the script from your setup email, because copying the course pack to your laptop needs Git and a GitHub sign-in.

**Use the setup script from your setup email.** You don't need anything else installed before you run it. It installs `uv`, Git, the GitHub command-line tool (`gh`) and Kiro, and keeps any you already have (it only updates `uv`). It also sets Python 3.12 for the course and installs the course's Python packages once, so you know they work on your laptop. You can run it before Day 1 or on Day 1, and as often as you like.

The steps are below. Once you have the course pack, you can also read them, with more detail, in `setup/install/README.md`.

1. Open the link in your setup email and download the script for your system.
   - Google Drive says it can't scan the file for viruses. That is expected for a script: click **Download anyway**.
   - On Windows, Edge may say the file could harm your device. Choose **Keep**.
2. Open a terminal. On a Mac, press **Cmd+Space**, type `Terminal` and press Enter. On Windows, press the Windows key, type `PowerShell` and open it. Then run the script from your Downloads folder.

   **Mac or Linux:**

   ```
   sh ~/Downloads/finnacledesk-setup-mac-linux.sh
   ```

   **Windows:** first go to your Downloads folder,

   ```
   cd $HOME\Downloads
   ```

   then run the script:

   ```
   powershell -ExecutionPolicy Bypass -File .\finnacledesk-setup-windows.ps1
   ```

On Linux, the script doesn't install Git, `gh` or Kiro for you: it prints the command or the link to use, as a TODO line.

Each line says OK, DONE or TODO, and each TODO says what to do. Installing the packages can take a few minutes. On Windows, installing Kiro takes 3 to 5 minutes with nothing moving on the screen. It hasn't frozen. If a line says TODO, do what it says and run the script again. The last line says READY when everything is in place.

When it finishes, **quit Kiro completely and open it again**, and open a new terminal. Kiro keeps the settings it had when it started, so until you restart it, it can't find `uv` or the Python setting. Closing one window is not enough. On a Mac, press **Cmd+Q** while Kiro is in front. On Windows, close every Kiro window.

**If your laptop has 4 GB of memory,** close other apps and browser tabs while Kiro runs. Kiro, the desk and one browser together leave very little memory free.

**If the script doesn't work, run these one at a time.**

**Mac.** Run `brew --version`. If it says "command not found", install Homebrew first, from https://brew.sh. Then:

```
brew install uv git gh
```

```
brew install --cask kiro
```

Then set Python 3.12 for the course. The first command installs it. The second tells `uv` to use it in every new terminal and in Kiro.

```
uv python install 3.12
```

```
echo 'export UV_PYTHON=3.12' >> ~/.zshrc
```

**Windows.** Run each line, then close the terminal and open a new one, so the new commands are found. Keep the `--source winget` part: without it, winget can fail on some laptops with "The server certificate did not match".

```
winget install --id astral-sh.uv -e --source winget
```

```
winget install --id Git.Git -e --source winget
```

```
winget install --id GitHub.cli -e --source winget
```

```
winget install --id Amazon.Kiro -e --source winget
```

Then set Python 3.12 for the course. The first command installs it. The second tells `uv` to use it in every new terminal and in Kiro.

```
uv python install 3.12
```

```
[Environment]::SetEnvironmentVariable('UV_PYTHON','3.12','User')
```

If winget can't install Kiro, download and install it from https://kiro.dev instead.

**Linux.** Install Git and `gh` with your system's package manager, for example `sudo apt-get install -y git gh`. Install `uv` with `curl -LsSf https://astral.sh/uv/install.sh | sh`, and install Kiro from https://kiro.dev. Then open a new terminal and run the same two Python commands as on the Mac, but write the setting to `~/.bashrc` instead of `~/.zshrc`.

On every system, when you have finished, **quit Kiro completely and open it again**, and open a new terminal, as above.

You don't install Python yourself: `uv` does it for you. The course was tested with Python 3.12 only, and some of its packages can fail to install on newer versions, which is why the two Python commands set 3.12.

## Set up your workspace (once)

1. Open a terminal and make your workspace folder. On a Mac or Linux it goes in your home folder. On Windows it goes in `C:\Users\<your name>`, not in OneDrive. From here on, on Linux, follow the commands marked **Mac**.

   **Mac:**

   ```
   mkdir -p ~/Workspaces
   ```

   **Windows:**

   ```
   mkdir $HOME\Workspaces
   ```

2. Tell Git who you are. Use your own name and email:

   ```
   git config --global user.name "Your Name"
   ```

   ```
   git config --global user.email "you@example.com"
   ```

3. Sign in to GitHub from the terminal, so Git can copy the course pack and send your work there:

   ```
   gh auth login
   ```

   Answer its four questions like this:
   - Where do you use GitHub? **GitHub.com**
   - Preferred protocol? **HTTPS**
   - Sign in Git with your GitHub credentials? **Yes**
   - How to sign in? **Login with a web browser**

   It shows a code. Press Enter, paste the code in the browser page that opens, and allow access.

4. Give GitHub one more permission, which Module 6 needs for its automatic checks:

   ```
   gh auth refresh -s workflow
   ```

   It shows a code again. Press Enter, paste it in the browser page, and allow access.

5. Copy the course pack into your workspace folder:

   **Mac:**

   ```
   cd ~/Workspaces
   ```

   **Windows:**

   ```
   cd $HOME\Workspaces
   ```

   Then, on both:

   ```
   git clone https://github.com/deployproai/finnacledesk-student-pack.git FinnacleDesk-Student-Pack
   ```

   The pack holds `student-guide`, `starters`, `setup` and `interview-checklist.md`. If `git clone` says the repository is not found, your facilitator hasn't given your GitHub account access yet: tell them your GitHub username.

   *Why GitHub:* when the course team corrects the pack, you get the correction with one command, `git pull`, inside `FinnacleDesk-Student-Pack` (page **09 Reference**). Never change the pack's files yourself.

6. Check that your laptop is ready. Stay in your `Workspaces` folder for this. Each line says PASS or FAIL, and each FAIL says what to do. Fix each FAIL, and run the check again until the last line says "Ready: every check passed."

   **Mac:**

   ```
   sh FinnacleDesk-Student-Pack/setup/check.sh
   ```

   **Windows:**

   ```
   powershell -ExecutionPolicy Bypass -File FinnacleDesk-Student-Pack\setup\check.ps1
   ```

   The check only looks at your setup. It never reads or prints a key.

You do this once. Next, go to page **01 Module 1**. There, you'll build your `FinnacleDesk` project using the first starter.

---

*FinnacleDesk student guide. Pages: 00 Start here · 01, 02, 03a, 03b, 04, 05, 06 Modules · 07 Working with Kiro · 08 When you're stuck · 09 Reference.*
