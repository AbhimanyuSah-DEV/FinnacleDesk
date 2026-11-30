# FinnacleDesk course pack: checks that this Windows laptop is ready for the course.
# Run from your Workspaces folder:  powershell -ExecutionPolicy Bypass -File FinnacleDesk-Student-Pack\setup\check.ps1
# It only reads; it changes nothing and never reads or prints a key.

$script:fail = $false
function Pass($m) { Write-Host "  PASS  $m" }
function Fail($m, $fix) { Write-Host "  FAIL  $m"; Write-Host "        $fix"; $script:fail = $true }
function Note($m, $txt) { Write-Host "  CHECK $m"; Write-Host "        $txt" }
function Has($c) { [bool](Get-Command $c -ErrorAction SilentlyContinue) }

Write-Host "FinnacleDesk: checking your laptop"
Write-Host ""

if (Has git) { Pass ("Git " + ((git --version) -split ' ')[2]) } else { Fail "Git is missing" "Run: winget install --id Git.Git -e --source winget   then open a new terminal" }
if (Has gh)  { Pass ("GitHub CLI " + (((gh --version) | Select-Object -First 1) -split ' ')[2]) } else { Fail "GitHub CLI (gh) is missing" "Run: winget install --id GitHub.cli -e --source winget   then open a new terminal" }
if (Has uv)  { Pass ("uv " + ((uv --version) -split ' ')[1]) } else { Fail "uv is missing" "Run: winget install --id astral-sh.uv -e --source winget   then open a new terminal" }

if (Has uv) {
  uv python find 3.12 *> $null
  if ($LASTEXITCODE -eq 0) { Pass "Python 3.12 is available through uv" }
  else { Note "Python 3.12 is not installed yet" "Run: uv python install 3.12   (or run the setup script: powershell -ExecutionPolicy Bypass -File FinnacleDesk-Student-Pack\setup\setup.ps1)" }
}
if ($env:UV_PYTHON -eq "3.12") { Pass "UV_PYTHON is set to 3.12" }
elseif ([Environment]::GetEnvironmentVariable("UV_PYTHON", "User") -eq "3.12") { Note "UV_PYTHON is set, but this terminal started before it was" "Open a new terminal, and quit Kiro completely and open it again." }
else { Note "UV_PYTHON is not set to 3.12, so uv may pick a newer Python the course wasn't tested with" "Run the setup script, or run: [Environment]::SetEnvironmentVariable('UV_PYTHON','3.12','User')   then open a new terminal." }

$kiro = (Has kiro) -or (Test-Path "$env:LOCALAPPDATA\Programs\Kiro\Kiro.exe") -or (Test-Path "$env:ProgramFiles\Kiro\Kiro.exe")
if ($kiro) { Pass "Kiro is installed" } else { Fail "Kiro was not found" "Download and install it from https://kiro.dev (if it is installed, ignore this line)" }

if (Has git) {
  if (git config --global user.email) { Pass "Git knows your email" } else { Fail "Git doesn't know who you are" "Start here, step 2: run both git config commands" }
}
if (Has gh) {
  gh auth status *> $null
  if ($LASTEXITCODE -eq 0) { Pass "Signed in to GitHub" } else { Fail "Not signed in to GitHub" "Start here, step 3: run gh auth login" }
}

if (Test-Path "$HOME\Workspaces\FinnacleDesk-Student-Pack\starters\module-1\.kiro\steering\core-workflow-cr.md") { Pass "The course pack is in Workspaces, with its starters" }
else { Fail "The course pack is not at $HOME\Workspaces\FinnacleDesk-Student-Pack, or its starters are missing" "Start here, step 4: clone it into Workspaces" }

Write-Host ""
Note "Accounts (checked by you, not this script)" "A GitHub account; a Gemini API key; a LangSmith API key. Keep the keys private until Module 1 asks for them."
Write-Host ""
if ($script:fail) { Write-Host "Not ready yet: fix each FAIL above, then run this check again."; exit 1 } else { Write-Host "Ready: every check passed." }
