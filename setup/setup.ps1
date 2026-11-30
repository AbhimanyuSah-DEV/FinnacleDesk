# FinnacleDesk course pack: installs and sets up the course tools on a Windows laptop.
# Run from your Workspaces folder:  powershell -ExecutionPolicy Bypass -File FinnacleDesk-Student-Pack\setup\setup.ps1
# It skips anything already installed, so you can run it again at any time.
# It never reads or prints a key, and it never opens a .env file.
# For course-team testing only: $env:SETUP_DRY_RUN = "1" skips the tool installs (uv, Git, gh, Kiro)
# and runs everything else.

$pack = Split-Path -Parent $PSScriptRoot
$script:problems = $false
$dry = ($env:SETUP_DRY_RUN -eq "1")

function Step($m) { Write-Host ""; Write-Host $m }
function Done($m) { Write-Host "  DONE  $m" }
function Okay($m) { Write-Host "  OK    $m" }
function Todo($m, $fix) { Write-Host "  TODO  $m"; Write-Host "        $fix"; $script:problems = $true }
function Info($m) { Write-Host "        $m" }
function Has($c) { [bool](Get-Command $c -ErrorAction SilentlyContinue) }

# winget and the uv installer change PATH only for new terminals.
# This reloads PATH for the rest of this script, and adds uv's folder.
function Refresh-Path {
  $machine = [Environment]::GetEnvironmentVariable("Path", "Machine")
  $user = [Environment]::GetEnvironmentVariable("Path", "User")
  $env:Path = "$env:USERPROFILE\.local\bin;$machine;$user"
}

function Has-Kiro {
  (Has kiro) -or (Test-Path "$env:LOCALAPPDATA\Programs\Kiro\Kiro.exe") -or (Test-Path "$env:ProgramFiles\Kiro\Kiro.exe")
}

function Winget-Install($id, $name, $cmd) {
  if ($dry) { Info "Test run: would run: winget install --id $id -e --source winget"; return }
  if (-not (Has winget)) {
    Todo "$name is missing, and winget isn't available to install it" "Install App Installer from the Microsoft Store, then run this script again."
    return
  }
  Write-Host "        Installing $name with winget..."
  winget install --id $id -e --source winget --accept-package-agreements --accept-source-agreements
  Refresh-Path
  if ($cmd -and (Has $cmd)) { Done "$name installed" }
  elseif ($cmd) { Todo "$name didn't install" "Run: winget install --id $id -e --source winget   then run this script again." }
}

Write-Host "FinnacleDesk: setting up your laptop"
Write-Host "Course pack: $pack"
if ($dry) { Write-Host "(Test run: SETUP_DRY_RUN=1, so no tools are installed.)" }
Refresh-Path

# 1. The tools ----------------------------------------------------------------
Step "1. Installing the tools"

if (Has uv) { Okay ("uv is already installed (" + ((uv --version) -split ' ')[1] + ")") }
elseif ($dry) { Info "Test run: would install uv with Astral's official installer (astral.sh/uv/install.ps1)" }
else {
  Write-Host "        Installing uv with Astral's official installer..."
  powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
  Refresh-Path
  if (Has uv) { Done ("uv installed (" + ((uv --version) -split ' ')[1] + ")") }
  else { Todo "uv didn't install" "Check your internet connection and run this script again." }
}

if (Has git) { Okay "Git is already installed" } else { Winget-Install "Git.Git" "Git" "git" }
if (Has gh)  { Okay "GitHub CLI (gh) is already installed" } else { Winget-Install "GitHub.cli" "GitHub CLI (gh)" "gh" }

if (Has-Kiro) { Okay "Kiro is already installed" }
elseif ($dry) { Info "Test run: would run: winget install --id Amazon.Kiro -e --source winget" }
else {
  if (Has winget) {
    Write-Host "        Installing Kiro with winget..."
    winget install --id Amazon.Kiro -e --source winget --accept-package-agreements --accept-source-agreements
    Refresh-Path
  }
  if (Has-Kiro) { Done "Kiro installed" }
  else { Todo "Kiro is not installed yet" "Download and install it from https://kiro.dev (if it is installed, ignore this line)." }
}

if (-not (Has uv)) {
  Write-Host ""
  Write-Host "uv is missing, so the Python steps can't run. Fix the uv line above, then run this script again."
  exit 1
}

# 2. Python 3.12 for every module ----------------------------------------------
Step "2. Setting Python 3.12 for the course"

uv python install 3.12
if ($LASTEXITCODE -eq 0) { Done ("Python 3.12 is ready (" + (uv python find 3.12) + ")") }
else { Todo "uv couldn't install Python 3.12" "Check your internet connection and run this script again." }

$env:UV_PYTHON = "3.12"
if ([Environment]::GetEnvironmentVariable("UV_PYTHON", "User") -eq "3.12") { Okay "UV_PYTHON=3.12 is already set for your account" }
else {
  [Environment]::SetEnvironmentVariable("UV_PYTHON", "3.12", "User")
  Done "Set UV_PYTHON=3.12 for your account"
}

# 3. Warm-up: install the last module's packages once ---------------------------
Step "3. Installing the course's Python packages once (this can take a few minutes)"

$src = Join-Path $pack "starters\module-6"
if (-not (Test-Path (Join-Path $src "pyproject.toml"))) {
  Todo "The Module 6 starter is missing from the course pack" "Run git pull inside FinnacleDesk-Student-Pack, then run this script again."
}
else {
  $tmp = Join-Path ([IO.Path]::GetTempPath()) ("finnacle-setup-" + [guid]::NewGuid().ToString("N"))
  New-Item -ItemType Directory -Path $tmp | Out-Null
  # Copy the starter without any .env or .venv, so no key is ever read.
  Get-ChildItem -LiteralPath $src -Force | Where-Object { $_.Name -ne ".env" -and $_.Name -ne ".venv" } | Copy-Item -Destination $tmp -Recurse -Force
  Push-Location $tmp
  uv sync
  $synced = ($LASTEXITCODE -eq 0)
  if ($synced) {
    uv run --quiet python -c "import chromadb, sys; print('        Python', sys.version.split()[0], '/ chromadb', chromadb.__version__)"
    $synced = ($LASTEXITCODE -eq 0)
  }
  Pop-Location
  if ($synced) { Done "Every package installs and loads with Python 3.12, including chromadb" }
  else { Todo "The packages didn't install" "Run this script again. If it fails again, show this output to your facilitator (it has no keys in it)." }
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
}

# 4. Final checks --------------------------------------------------------------
Step "4. Checking what's installed"

if (Has uv)  { Okay ("uv found (" + ((uv --version) -split ' ')[1] + ")") } else { Todo "uv not found" "Run this script again." }
if (Has git) { Okay "Git found" } else { Todo "Git not found" "See the Git line in step 1 above." }
if (Has gh)  { Okay "GitHub CLI (gh) found" } else { Todo "GitHub CLI (gh) not found" "See the gh line in step 1 above." }
$py = uv python find 3.12 2>$null
if ($LASTEXITCODE -eq 0) { Okay "Python 3.12 found ($py)" } else { Todo "Python 3.12 not found" "Run: uv python install 3.12" }

Write-Host ""
if (-not $script:problems) { Write-Host "Setup finished: everything above is done." }
else { Write-Host "Setup finished with TODO lines: do what each one says, then run this script again." }
Write-Host ""
Write-Host "IMPORTANT: quit Kiro completely now (close every Kiro window) and open it again,"
Write-Host "and open a new terminal, so both see the new tools and UV_PYTHON."

# 5. The course check ------------------------------------------------------------
Step "5. Running the course check (setup\check.ps1)"
Write-Host "  On a new laptop, the lines about your Git email, GitHub sign-in and the course pack folder"
Write-Host "  can still say FAIL: those are steps 2 to 4 of ""Set up your workspace"" on page 00."
Write-Host ""
& (Get-Process -Id $PID).Path -NoProfile -ExecutionPolicy Bypass -File (Join-Path $PSScriptRoot "check.ps1")

if ($script:problems) { exit 1 } else { exit 0 }
