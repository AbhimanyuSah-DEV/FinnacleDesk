#!/bin/sh
# FinnacleDesk workshop: gets a Mac or Linux laptop ready before Day 1.
# How to run it: see the setup email. In short, open Terminal and run:
#   sh ~/Downloads/finnacledesk-setup-mac-linux.sh
# It installs what is missing (Git, GitHub CLI, uv, Kiro), keeps what you already have,
# updates uv, sets Python 3.12 for the course, and installs the course's Python packages once
# to prove they work on this laptop. You can run it as often as you like.
# It never asks for a password or key, and it reads no personal files.

os="$(uname -s)"
todos=0
min_uv="__MIN_UV__"

step() { printf '\n%s\n' "$1"; }
done_() { printf '  DONE  %s\n' "$1"; }
okay() { printf '  OK    %s\n' "$1"; }
info() { printf '        %s\n' "$1"; }
todo() { printf '  TODO  %s\n        %s\n' "$1" "$2"; todos=$((todos + 1)); }
has() { command -v "$1" >/dev/null 2>&1; }
has_git() { git --version >/dev/null 2>&1; }
has_kiro() { [ -d /Applications/Kiro.app ] || [ -d "$HOME/Applications/Kiro.app" ] || has kiro; }
uv_ver() { uv --version 2>/dev/null | awk '{print $2}'; }
# True when version $1 is at least version $2.
ver_ge() { [ "$(printf '%s\n%s\n' "$2" "$1" | sort -t. -k1,1n -k2,2n -k3,3n | head -n1)" = "$2" ]; }

echo "FinnacleDesk workshop: getting your laptop ready"
echo "This takes about 10 minutes on a good connection. Leave this window open until it finishes."
PATH="$HOME/.local/bin:$HOME/.cargo/bin:$PATH"
export PATH

# 1. Tools ---------------------------------------------------------------------
step "1. The tools"

if [ "$os" = "Darwin" ]; then
  if ! has brew; then
    todo "Homebrew is missing, so Git, GitHub CLI and Kiro can't be installed for you" "Install Homebrew from https://brew.sh, then run this script again."
  fi
  if has_git; then okay "Git is already installed ($(git --version | awk '{print $3}'))"
  elif has brew; then info "Installing Git..."; if brew install git; then done_ "Git installed"; else todo "Git isn't installed" "Run: brew install git   then run this script again."; fi
  fi
  if has gh; then okay "GitHub CLI (gh) is already installed ($(gh --version | head -n1 | awk '{print $3}'))"
  elif has brew; then info "Installing GitHub CLI (gh)..."; if brew install gh; then done_ "GitHub CLI (gh) installed"; else todo "GitHub CLI (gh) isn't installed" "Run: brew install gh   then run this script again."; fi
  fi
  if has_kiro; then okay "Kiro is already installed"
  elif has brew; then info "Installing Kiro..."; if brew install --cask kiro; then done_ "Kiro installed"; else todo "Kiro isn't installed" "Download and install it from https://kiro.dev, then run this script again."; fi
  else todo "Kiro isn't installed" "Download and install it from https://kiro.dev, then run this script again."
  fi
else
  # Linux: this script doesn't run sudo for you. It prints the command for your system.
  if has apt-get; then pkg="sudo apt-get install -y git gh"
  elif has dnf; then pkg="sudo dnf install -y git gh"
  elif has pacman; then pkg="sudo pacman -S git github-cli"
  else pkg="your system's package manager (see https://cli.github.com for gh)"; fi
  if has_git; then okay "Git is already installed"; else todo "Git isn't installed" "Run: $pkg   then run this script again."; fi
  if has gh; then okay "GitHub CLI (gh) is already installed"; else todo "GitHub CLI (gh) isn't installed" "Run: $pkg   (if gh isn't found, follow https://cli.github.com), then run this script again."; fi
  if has_kiro; then okay "Kiro is already installed"; else todo "Kiro isn't installed" "Download and install it from https://kiro.dev, then run this script again."; fi
fi

if has uv; then
  before="$(uv_ver)"
  info "uv $before is already installed; updating it to the current version..."
  uv self update >/dev/null 2>&1 || { has brew && brew upgrade uv >/dev/null 2>&1; } || true
  now="$(uv_ver)"
  if ver_ge "$now" "$min_uv"; then okay "uv $now"
  else todo "uv $now is too old for the course (it needs $min_uv or newer) and couldn't update itself" "Update uv (brew upgrade uv, or see https://docs.astral.sh/uv), then run this script again."; fi
else
  info "Installing uv with Astral's official installer..."
  if curl -LsSf https://astral.sh/uv/install.sh | sh && has uv; then done_ "uv installed ($(uv_ver))"
  else todo "uv isn't installed" "Check your internet connection and run this script again."; fi
fi

if ! has uv; then
  echo; echo "uv is missing, so the Python steps can't run. Fix the uv line above, then run this script again."
  exit 1
fi

# 2. Python 3.12 ----------------------------------------------------------------
step "2. Python 3.12 for the course (your own Python, if you have one, is left alone)"

if uv python install 3.12; then done_ "Python 3.12 is ready"
else todo "uv couldn't install Python 3.12" "Check your internet connection and run this script again."; fi

UV_PYTHON=3.12
export UV_PYTHON
line='export UV_PYTHON=3.12'
case "$(basename "${SHELL:-sh}")" in
  zsh)  rcs="$HOME/.zshrc" ;;
  bash)
    if [ "$os" = "Darwin" ]; then
      if [ -f "$HOME/.bash_profile" ] || [ ! -f "$HOME/.profile" ]; then rcs="$HOME/.bash_profile $HOME/.bashrc"; else rcs="$HOME/.profile $HOME/.bashrc"; fi
    else rcs="$HOME/.bashrc"; fi ;;
  *)    rcs="" ;;
esac
if [ -z "$rcs" ]; then
  todo "Your terminal is $(basename "${SHELL:-unknown}"), so this script can't save UV_PYTHON for you" "Set the variable UV_PYTHON to 3.12 in your shell's settings file."
else
  for rc in $rcs; do
    if [ -f "$rc" ] && grep -qx "$line" "$rc"; then okay "The course setting UV_PYTHON=3.12 is already saved in $rc"
    else printf '\n# FinnacleDesk course: use Python 3.12 for every module\n%s\n' "$line" >> "$rc"; done_ "Saved the course setting UV_PYTHON=3.12 in $rc"; fi
  done
fi

# 3. Course packages -------------------------------------------------------------
step "3. Installing the course's Python packages once (a few minutes)"

tmp="$(mktemp -d 2>/dev/null || mktemp -d -t finnacle)"
cat > "$tmp/requirements.txt" <<'REQUIREMENTS'
__REQUIREMENTS__
REQUIREMENTS
pkgs_ok=0
if uv venv "$tmp/.venv" --python 3.12 --quiet \
  && uv pip install --python "$tmp/.venv/bin/python" -r "$tmp/requirements.txt" \
  && "$tmp/.venv/bin/python" -c "import chromadb, fastapi, google.genai, langgraph, langsmith, sys; print('        Python', sys.version.split()[0], '/ chromadb', chromadb.__version__)"; then
  pkgs_ok=1
  done_ "All __COUNT__ packages install and load with Python 3.12, including chromadb"
else
  todo "The course packages didn't install" "Run this script again. If it fails again, send a screenshot of this window to your facilitator."
fi
rm -rf "$tmp"

# 4. Summary ----------------------------------------------------------------------
step "4. Summary"
if has_git; then okay "Git"; else todo "Git not found" "See step 1."; fi
if has gh; then okay "GitHub CLI (gh)"; else todo "GitHub CLI (gh) not found" "See step 1."; fi
if has uv; then okay "uv $(uv_ver)"; else todo "uv not found" "See step 1."; fi
if has_kiro; then okay "Kiro"; else todo "Kiro not found" "See step 1."; fi
if uv python find 3.12 >/dev/null 2>&1; then okay "Python 3.12 (through uv)"; else todo "Python 3.12 not found" "Run this script again."; fi
if [ "$pkgs_ok" -eq 1 ]; then okay "Course packages"; fi

echo
if [ "$todos" -eq 0 ]; then
  echo "READY: your laptop is set up for the workshop."
  echo "If Kiro or a terminal was open while this ran, quit Kiro completely (Cmd+Q on a Mac) and close every terminal now, then open them again."
  exit 0
else
  echo "NOT READY YET: $todos TODO line(s) above. Do what each one says, then run this script again."
  exit 1
fi
