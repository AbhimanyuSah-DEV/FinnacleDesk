#!/bin/sh
# FinnacleDesk course pack: checks that this Mac is ready for the course.
# Run from your Workspaces folder:  sh FinnacleDesk-Student-Pack/setup/check.sh
# It only reads; it changes nothing and never reads or prints a key.

fail=0
ok()   { printf '  PASS  %s\n' "$1"; }
bad()  { printf '  FAIL  %s\n        %s\n' "$1" "$2"; fail=1; }
warn() { printf '  CHECK %s\n        %s\n' "$1" "$2"; }

echo "FinnacleDesk: checking your laptop"
echo

if command -v git >/dev/null 2>&1; then ok "Git $(git --version | awk '{print $3}')"; else bad "Git is missing" "Run: brew install git"; fi
if command -v gh  >/dev/null 2>&1; then ok "GitHub CLI $(gh --version | head -1 | awk '{print $3}')"; else bad "GitHub CLI (gh) is missing" "Run: brew install gh"; fi
if command -v uv  >/dev/null 2>&1; then ok "uv $(uv --version | awk '{print $2}')"; else bad "uv is missing" "Run: brew install uv"; fi

if command -v uv >/dev/null 2>&1; then
  if uv python find 3.12 >/dev/null 2>&1; then ok "Python 3.12 is available through uv"
  else warn "Python 3.12 is not installed yet" "Run: uv python install 3.12   (or run the setup script: sh FinnacleDesk-Student-Pack/setup/setup.sh)"; fi
fi
if [ "${UV_PYTHON:-}" = "3.12" ]; then ok "UV_PYTHON is set to 3.12"
elif grep -qsx 'export UV_PYTHON=3.12' "$HOME/.zshrc" "$HOME/.bashrc" "$HOME/.bash_profile" "$HOME/.profile"; then
  warn "UV_PYTHON is set, but this terminal started before it was" "Open a new terminal, and quit Kiro completely and open it again."
else warn "UV_PYTHON is not set to 3.12, so uv may pick a newer Python the course wasn't tested with" "Run the setup script (sh FinnacleDesk-Student-Pack/setup/setup.sh), or add the line export UV_PYTHON=3.12 to ~/.zshrc; then open a new terminal."; fi

if [ -d /Applications/Kiro.app ] || [ -d "$HOME/Applications/Kiro.app" ]; then ok "Kiro is installed"
else bad "Kiro is missing" "Run: brew install --cask kiro   (or download it from https://kiro.dev)"; fi

if [ -n "$(git config --global user.email 2>/dev/null)" ]; then ok "Git knows your email"
else bad "Git doesn't know who you are" "Start here, step 2: run both git config commands"; fi

if gh auth status >/dev/null 2>&1; then ok "Signed in to GitHub"
else bad "Not signed in to GitHub" "Start here, step 3: run gh auth login"; fi

if [ -f "$HOME/Workspaces/FinnacleDesk-Student-Pack/starters/module-1/.kiro/steering/core-workflow-cr.md" ]; then ok "The course pack is in ~/Workspaces, with its starters"
else bad "The course pack is not at ~/Workspaces/FinnacleDesk-Student-Pack, or its starters are missing" "Start here, step 4: clone it into ~/Workspaces"; fi

echo
warn "Accounts (checked by you, not this script)" "A GitHub account; a Gemini API key; a LangSmith API key. Keep the keys private until Module 1 asks for them."
echo
if [ "$fail" -eq 0 ]; then echo "Ready: every check passed."; else echo "Not ready yet: fix each FAIL above, then run this check again."; fi
exit $fail
