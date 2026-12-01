# Get your laptop ready for FinnacleDesk

Do this once, before Day 1. You need four tools: **Git**, the GitHub command-line tool (**gh**), **uv** (which installs Python for you) and **Kiro**. You also need Python 3.12 set for the course.

There are two ways to do it. Use route 1. Use route 2 only if the script doesn't work on your laptop.

You don't need the course pack for either route. The pack comes later, on page **00 Start here**.

**On a laptop with 4 GB of memory:** close other apps and browser tabs while Kiro runs. In a test on a 4 GB Windows machine, Kiro alone used about 2.2 GB, and less than half a gigabyte was left free with the desk and one browser running.

## Route 1: the setup script

The script installs whatever is missing out of Git, gh, uv and Kiro. If you already have Git, gh or uv, it keeps them as they are and only updates uv to the current version. It then installs Python 3.12 for the course, saves the setting `UV_PYTHON=3.12` so that every new terminal and Kiro use it, and installs the course's Python packages once, to prove they work on your laptop. It never asks for a password or a key, and it reads no personal files. You can run it as often as you like.

It takes about 10 minutes on a good connection.

### Windows

1. **Download the script.** Open the link in your setup email and download `finnacledesk-setup-windows.ps1`.

   - Google Drive says it can't scan this file for viruses. That is expected for a script. Click **Download anyway**.
   - Edge may then say the file could harm your device. Choose **Keep**.

2. **Open PowerShell.** Press the Windows key, type `PowerShell`, and open it.

3. **Go to your Downloads folder:**

   ```
   cd $HOME\Downloads
   ```

4. **Run the script:**

   ```
   powershell -ExecutionPolicy Bypass -File .\finnacledesk-setup-windows.ps1
   ```

   If Windows asks for permission to install a tool, choose **Yes**. Kiro is a large download, and installing it can take 3 to 5 minutes with nothing moving on the screen. It hasn't frozen, so leave the window open.

   Kiro's installer may open Kiro by itself before the script has finished. Leave Kiro alone until the script ends.

### Mac or Linux

1. **Download the script.** Open the link in your setup email and download `finnacledesk-setup-mac-linux.sh`. If Google Drive says it can't scan the file for viruses, click **Download anyway**.

2. **Open Terminal**, and run the script:

   ```
   sh ~/Downloads/finnacledesk-setup-mac-linux.sh
   ```

   On a Mac, the script installs Git, gh and Kiro with Homebrew. If you don't have Homebrew, the script tells you to install it from https://brew.sh first. On Linux, the script doesn't install Git and gh for you, because that needs `sudo`: it prints the command to run for your system.

### When the script finishes

Each line says **OK** (you already had it), **DONE** (the script did it) or **TODO** (you need to do something). Each TODO line says what to do. Do it, then run the script again.

The last line says **READY** when everything is in place.

Then **quit Kiro completely and open it again**, and close every terminal and open a new one. Kiro and terminals keep the settings they had when they started, so until you restart them, they can't find `uv` or the Python setting. Closing one Kiro window is not enough. On a Mac, press **Cmd+Q** while Kiro is in front. On Windows, close every Kiro window.

## Route 2: one command at a time

Use this only if the script doesn't work. Run each command on its own, and wait for it to finish before you run the next.

### Windows

Open PowerShell (press the Windows key, type `PowerShell`, and open it). The `--source winget` part matters: without it, winget can fail on some laptops with "The server certificate did not match".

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

The Kiro install can take 3 to 5 minutes with nothing moving on the screen. If winget can't install Kiro, download and install it from https://kiro.dev instead.

Now close PowerShell and open a new one, so that the new commands are found. Then install Python 3.12 for the course:

```
uv python install 3.12
```

Then tell `uv` to use Python 3.12 in every new terminal and in Kiro:

```
[Environment]::SetEnvironmentVariable('UV_PYTHON','3.12','User')
```

### Mac

If `brew --version` says "command not found", install Homebrew first, from https://brew.sh. Then:

```
brew install uv git gh
```

```
brew install --cask kiro
```

Then install Python 3.12 for the course:

```
uv python install 3.12
```

Then tell `uv` to use Python 3.12 in every new terminal and in Kiro. This line is for the zsh terminal, the default on recent Macs:

```
echo 'export UV_PYTHON=3.12' >> ~/.zshrc
```

### Linux

1. Install Git and gh with your system's package manager. For example, on Ubuntu or Debian:

   ```
   sudo apt-get install -y git gh
   ```

   If your system can't find `gh`, follow https://cli.github.com.

2. Install uv with Astral's official installer:

   ```
   curl -LsSf https://astral.sh/uv/install.sh | sh
   ```

3. Download and install Kiro from https://kiro.dev.

4. Close the terminal and open a new one. Then install Python 3.12 for the course:

   ```
   uv python install 3.12
   ```

5. Tell `uv` to use Python 3.12 in every new terminal and in Kiro. This line is for the bash terminal. If you use another shell, add the same setting to its settings file.

   ```
   echo 'export UV_PYTHON=3.12' >> ~/.bashrc
   ```

### When you have finished

**Quit Kiro completely and open it again**, and open a new terminal, as described at the end of route 1.

You don't install Python yourself: `uv` does it. The course was tested with Python 3.12 only, and some of its packages can fail to install on newer versions of Python. That is why both routes set `UV_PYTHON=3.12`.

## For the course team

The two scripts are built from templates that are kept in the facilitator kit, in `course-team/setup-scripts/`. Its `build.py` takes the package list from `starters/module-6/uv.lock` and writes both scripts into this folder. After changing a template or that lock file, build the scripts again, commit them, and upload both to the Drive folder again.
