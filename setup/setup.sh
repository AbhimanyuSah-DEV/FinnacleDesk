#!/bin/sh
# FinnacleDesk course pack: installs and sets up the course tools on a Mac or a Linux laptop.
# Run from your Workspaces folder:  sh FinnacleDesk-Student-Pack/setup/setup.sh
# It skips anything already installed, so you can run it again at any time.
# It never reads or prints a key, and it never opens a .env file.
# For course-team testing only: SETUP_DRY_RUN=1 skips the tool installs (uv, Git, gh, Kiro)
# and runs everything else.

pack="$(cd "$(dirname "$0")/.." && pwd)"
os="$(uname -s)"
problems=0

step() { printf '\n%s\n' "$1"; }
ok()   { printf '  DONE  %s\n' "$1"; }
skip() { printf '  OK    %s\n' "$1"; }
todo() { printf '  TODO  %s\n        %s\n' "$1" "$2"; problems=1; }
info() { printf '        %s\n' "$1"; }
dry()  { [ "${SETUP_DRY_RUN:-}" = "1" ]; }

echo "FinnacleDesk: setting up your laptop"
echo "Course pack: $pack"
if dry; then echo "(Test run: SETUP_DRY_RUN=1, so no tools are installed.)"; fi

# uv's installer puts uv here; add it for the rest of this script.
PATH="$HOME/.local/bin:$PATH"
export PATH

# 1. The tools ----------------------------------------------------------------
step "1. Installing the tools"

if command -v uv >/dev/null 2>&1; then
  skip "uv is already installed ($(uv --version | awk '{print $2}'))"
elif dry; then
  info "Test run: would install uv with: curl -LsSf https://astral.sh/uv/install.sh | sh"
else
  echo "        Installing uv with Astral's official installer..."
  if curl -LsSf https://astral.sh/uv/install.sh | sh; then
    if command -v uv >/dev/null 2>&1; then ok "uv installed ($(uv --version | awk '{print $2}'))"
    else todo "uv was installed but can't be found" "Open a new terminal and run this script again."; fi
  else
    todo "uv didn't install" "Check your internet connection and run this script again."
  fi
fi

has_git() { git --version >/dev/null 2>&1; }
has_gh()  { command -v gh >/dev/null 2>&1; }
has_kiro() {
  [ -d /Applications/Kiro.app ] || [ -d "$HOME/Applications/Kiro.app" ] || command -v kiro >/dev/null 2>&1
}

if [ "$os" = "Darwin" ]; then
  need=""
  if has_git; then skip "Git is already installed"; else need="$need git"; fi
  if has_gh;  then skip "GitHub CLI (gh) is already installed"; else need="$need gh"; fi
  if [ -n "$need" ]; then
    if dry; then info "Test run: would run: brew install$need"
    elif command -v brew >/dev/null 2>&1; then
      echo "        Installing$need with Homebrew..."
      # shellcheck disable=SC2086
      if brew install $need; then ok "Installed$need"; else todo "Homebrew couldn't install$need" "Run: brew install$need"; fi
    else
      todo "Homebrew is missing, so$need can't be installed" "Install Homebrew from https://brew.sh, then run this script again."
    fi
  fi
  if has_kiro; then skip "Kiro is already installed"
  elif dry; then info "Test run: would run: brew install --cask kiro"
  elif command -v brew >/dev/null 2>&1; then
    echo "        Installing Kiro with Homebrew..."
    if brew install --cask kiro; then ok "Kiro installed"; else todo "Homebrew couldn't install Kiro" "Download and install it from https://kiro.dev"; fi
  else
    todo "Kiro is missing" "Download and install it from https://kiro.dev"
  fi
else
  # Linux: this script doesn't run sudo for you. It prints the command for your system.
  if command -v apt-get >/dev/null 2>&1; then pkg="sudo apt-get install -y git gh"
  elif command -v dnf >/dev/null 2>&1; then pkg="sudo dnf install -y git gh"
  elif command -v pacman >/dev/null 2>&1; then pkg="sudo pacman -S git github-cli"
  else pkg="your system's package manager (see https://cli.github.com for gh)"; fi
  if has_git; then skip "Git is already installed"; else todo "Git is missing" "Run: $pkg   then run this script again."; fi
  if has_gh;  then skip "GitHub CLI (gh) is already installed"; else todo "GitHub CLI (gh) is missing" "Run: $pkg   (if gh isn't found, follow https://cli.github.com), then run this script again."; fi
  if has_kiro; then skip "Kiro is already installed"; else todo "Kiro is missing" "Download and install it from https://kiro.dev"; fi
fi

if ! command -v uv >/dev/null 2>&1; then
  if dry; then
    echo; echo "Test run: uv is not installed, so the Python steps can't run."; exit 1
  fi
  echo; echo "uv is missing, so the Python steps can't run. Fix the uv line above, then run this script again."
  exit 1
fi

# 2. Python 3.12 for every module ----------------------------------------------
step "2. Setting Python 3.12 for the course"

if uv python install 3.12; then ok "Python 3.12 is ready ($(uv python find 3.12))"
else todo "uv couldn't install Python 3.12" "Check your internet connection and run this script again."; fi

UV_PYTHON=3.12
export UV_PYTHON
line='export UV_PYTHON=3.12'
case "$(basename "${SHELL:-sh}")" in
  zsh)  rcs="$HOME/.zshrc" ;;
  bash)
    if [ "$os" = "Darwin" ]; then
      # A Mac terminal starts bash as a login shell. Don't create .bash_profile if bash reads .profile instead.
      if [ -f "$HOME/.bash_profile" ] || [ ! -f "$HOME/.profile" ]; then login="$HOME/.bash_profile"; else login="$HOME/.profile"; fi
      rcs="$login $HOME/.bashrc"
    else rcs="$HOME/.bashrc"; fi ;;
  *)    rcs="" ;;
esac
if [ -z "$rcs" ]; then
  todo "Your terminal is $(basename "${SHELL:-unknown}"), so this script can't set UV_PYTHON for you" "Set the variable UV_PYTHON to 3.12 in your shell's settings file."
else
  for rc in $rcs; do
    if [ -f "$rc" ] && grep -qx "$line" "$rc"; then
      skip "UV_PYTHON=3.12 is already set in $rc"
    else
      printf '\n# FinnacleDesk course: use Python 3.12 for every module\n%s\n' "$line" >> "$rc"
      ok "Added UV_PYTHON=3.12 to $rc"
    fi
  done
fi

# 3. Warm-up: install the last module's packages once ---------------------------
step "3. Installing the course's Python packages once (this can take a few minutes)"

src="$pack/starters/module-6"
if [ ! -f "$src/pyproject.toml" ]; then
  todo "The Module 6 starter is missing from the course pack" "Run git pull inside FinnacleDesk-Student-Pack, then run this script again."
else
  tmp="$(mktemp -d 2>/dev/null || mktemp -d -t finnacle)"
  # Copy the starter without any .env or .venv, so no key is ever read.
  if tar -C "$src" --exclude=.env --exclude=.venv -cf - . | tar -C "$tmp" -xf -; then
    if (cd "$tmp" && uv sync) && (cd "$tmp" && uv run --quiet python -c "import chromadb, sys; print('        Python', sys.version.split()[0], '/ chromadb', chromadb.__version__)"); then
      ok "Every package installs and loads with Python 3.12, including chromadb"
    else
      todo "The packages didn't install" "Run this script again. If it fails again, show this output to your facilitator (it has no keys in it)."
    fi
  else
    todo "Couldn't copy the Module 6 starter to a temporary folder" "Run this script again."
  fi
  rm -rf "$tmp"
fi

# 4. Final checks --------------------------------------------------------------
step "4. Checking what's installed"

if command -v uv >/dev/null 2>&1; then skip "uv found ($(uv --version | awk '{print $2}'))"; else todo "uv not found" "Run this script again."; fi
if has_git; then skip "Git found"; else todo "Git not found" "See the Git line in step 1 above."; fi
if has_gh;  then skip "GitHub CLI (gh) found"; else todo "GitHub CLI (gh) not found" "See the gh line in step 1 above."; fi
if uv python find 3.12 >/dev/null 2>&1; then skip "Python 3.12 found ($(uv python find 3.12))"; else todo "Python 3.12 not found" "Run: uv python install 3.12"; fi

echo
if [ "$problems" -eq 0 ]; then echo "Setup finished: everything above is done."
else echo "Setup finished with TODO lines: do what each one says, then run this script again."; fi
echo
echo "IMPORTANT: quit Kiro completely now (not just its window) and open it again,"
echo "and open a new terminal, so both see the new tools and UV_PYTHON."

# 5. The course check ------------------------------------------------------------
step "5. Running the course check (setup/check.sh)"
echo "  On a new laptop, the lines about your Git email, GitHub sign-in and the course pack folder"
echo "  can still say FAIL: those are steps 2 to 4 of \"Set up your workspace\" on page 00."
echo
sh "$pack/setup/check.sh"

exit $problems
