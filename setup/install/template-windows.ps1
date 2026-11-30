# FinnacleDesk workshop: gets a Windows laptop ready before Day 1.
# How to run it: see the setup email. In short, open PowerShell in your Downloads folder and run:
#   powershell -ExecutionPolicy Bypass -File .\finnacledesk-setup-windows.ps1
# It installs what is missing (Git, GitHub CLI, uv, Kiro), keeps what you already have,
# updates uv, sets Python 3.12 for the course, and installs the course's Python packages once
# to prove they work on this laptop. You can run it as often as you like.
# It never asks for a password or key, and it reads no personal files.

$script:todo = @()
$minUv = [version]"__MIN_UV__"

function Step($m) { Write-Host ""; Write-Host $m }
function Done($m) { Write-Host "  DONE  $m" }
function Okay($m) { Write-Host "  OK    $m" }
function Info($m) { Write-Host "        $m" }
function Todo($m, $fix) { Write-Host "  TODO  $m"; Write-Host "        $fix"; $script:todo += $m }
function Has($c) { [bool](Get-Command $c -ErrorAction SilentlyContinue) }

# Installers change PATH only for new terminals. This reloads it for the rest of this script.
function Refresh-Path {
  $machine = [Environment]::GetEnvironmentVariable("Path", "Machine")
  $user = [Environment]::GetEnvironmentVariable("Path", "User")
  $env:Path = "$env:USERPROFILE\.local\bin;$machine;$user"
}

function Kiro-Path {
  foreach ($p in @("$env:LOCALAPPDATA\Programs\Kiro\Kiro.exe", "$env:ProgramFiles\Kiro\Kiro.exe")) {
    if (Test-Path $p) { return $p }
  }
  if (Has kiro) { return (Get-Command kiro).Source }
  return $null
}

function Uv-Version {
  try { return [version](((uv --version) -split ' ')[1] -replace '[^0-9.].*$', '') } catch { return $null }
}

# --source winget avoids the Microsoft Store source, which fails on some laptops
# with "The server certificate did not match".
function Winget-Install($id, $name) {
  if (-not (Has winget)) { return $false }
  Info "Installing $name (a Windows prompt may ask for permission: choose Yes)..."
  winget install --id $id -e --source winget --accept-package-agreements --accept-source-agreements --disable-interactivity
  Refresh-Path
  return $true
}

Write-Host "FinnacleDesk workshop: getting your laptop ready"
Write-Host "This takes about 10 minutes on a good connection. Leave this window open until it finishes."
Refresh-Path
if (-not (Has winget)) {
  Info "Note: winget (the Windows package installer) isn't on this laptop, so Git, GitHub CLI and Kiro"
  Info "may need to be installed by hand. Each TODO line below gives the link."
}

# 1. Tools ---------------------------------------------------------------------
Step "1. The tools"

if (Has git) { Okay ("Git is already installed (" + ((git --version) -replace 'git version ', '') + ")") }
else {
  [void](Winget-Install "Git.Git" "Git")
  if (Has git) { Done "Git installed" } else { Todo "Git isn't installed" "Install it from https://git-scm.com/download/win, then run this script again." }
}

if (Has gh) { Okay ("GitHub CLI (gh) is already installed (" + (((gh --version) | Select-Object -First 1) -replace 'gh version ', '' -replace ' .*', '') + ")") }
else {
  [void](Winget-Install "GitHub.cli" "GitHub CLI (gh)")
  if (Has gh) { Done "GitHub CLI (gh) installed" } else { Todo "GitHub CLI (gh) isn't installed" "Install it from https://cli.github.com, then run this script again." }
}

if (Has uv) {
  $before = Uv-Version
  Info "uv $before is already installed; updating it to the current version..."
  uv self update 2>$null | Out-Null
  if ($LASTEXITCODE -ne 0 -and (Has winget)) {
    winget upgrade --id astral-sh.uv -e --source winget --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Null
  }
  Refresh-Path
  $now = Uv-Version
  if ($now -and $now -ge $minUv) { Okay "uv $now" }
  else { Todo "uv $now is too old for the course (it needs $minUv or newer) and couldn't update itself" "Run: winget upgrade --id astral-sh.uv -e --source winget   or reinstall uv from https://docs.astral.sh/uv, then run this script again." }
}
else {
  Info "Installing uv with Astral's official installer..."
  powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
  Refresh-Path
  if (Has uv) { Done ("uv installed (" + (Uv-Version) + ")") }
  else { Todo "uv isn't installed" "Check your internet connection and run this script again." }
}

if (Kiro-Path) { Okay "Kiro is already installed" }
else {
  Info "Kiro is a large download (about 350 MB). Installing it can take 3 to 5 minutes, and nothing"
  Info "moves on the screen while it downloads. It hasn't frozen: leave this window open."
  [void](Winget-Install "Amazon.Kiro" "Kiro")
  if (Kiro-Path) { Done "Kiro installed" } else { Todo "Kiro isn't installed" "Download and install it from https://kiro.dev, then run this script again." }
}

if (-not (Has uv)) {
  Write-Host ""
  Write-Host "uv is missing, so the Python steps can't run. Fix the uv line above, then run this script again."
  exit 1
}

# 2. Python 3.12 ----------------------------------------------------------------
Step "2. Python 3.12 for the course (your own Python, if you have one, is left alone)"

uv python install 3.12
if ($LASTEXITCODE -eq 0) { Done "Python 3.12 is ready" }
else { Todo "uv couldn't install Python 3.12" "Check your internet connection and run this script again." }

$env:UV_PYTHON = "3.12"
if ([Environment]::GetEnvironmentVariable("UV_PYTHON", "User") -eq "3.12") { Okay "The course setting UV_PYTHON=3.12 is already saved" }
else {
  [Environment]::SetEnvironmentVariable("UV_PYTHON", "3.12", "User")
  Done "Saved the course setting UV_PYTHON=3.12 for your account"
}

# 3. Course packages -------------------------------------------------------------
Step "3. Installing the course's Python packages once (a few minutes)"

$tmp = Join-Path ([IO.Path]::GetTempPath()) ("finnacle-setup-" + [guid]::NewGuid().ToString("N"))
New-Item -ItemType Directory -Path $tmp | Out-Null
$req = Join-Path $tmp "requirements.txt"
@'
__REQUIREMENTS__
'@ | Set-Content -Path $req -Encoding ascii

$ok = $false
uv venv (Join-Path $tmp ".venv") --python 3.12 --quiet
if ($LASTEXITCODE -eq 0) {
  $py = Join-Path $tmp ".venv\Scripts\python.exe"
  uv pip install --python $py -r $req
  if ($LASTEXITCODE -eq 0) {
    & $py -c "import chromadb, fastapi, google.genai, langgraph, langsmith, sys; print('        Python', sys.version.split()[0], '/ chromadb', chromadb.__version__)"
    $ok = ($LASTEXITCODE -eq 0)
  }
}
Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
if ($ok) { Done "All __COUNT__ packages install and load with Python 3.12, including chromadb" }
else { Todo "The course packages didn't install" "Run this script again. If it fails again, send a screenshot of this window to your facilitator." }

# 4. Summary ----------------------------------------------------------------------
Step "4. Summary"
if (Has git) { Okay "Git" } else { Todo "Git not found" "See step 1." }
if (Has gh)  { Okay "GitHub CLI (gh)" } else { Todo "GitHub CLI (gh) not found" "See step 1." }
if (Has uv)  { Okay ("uv " + (Uv-Version)) } else { Todo "uv not found" "See step 1." }
if (Kiro-Path) { Okay "Kiro" } else { Todo "Kiro not found" "See step 1." }
uv python find 3.12 *> $null
if ($LASTEXITCODE -eq 0) { Okay "Python 3.12 (through uv)" } else { Todo "Python 3.12 not found" "Run this script again." }
if ($ok) { Okay "Course packages" }

Write-Host ""
if ($script:todo.Count -eq 0) {
  Write-Host "READY: your laptop is set up for the workshop."
  Write-Host "If Kiro or a terminal was open while this ran, close every Kiro window and every terminal now, then open them again."
  exit 0
}
else {
  Write-Host ("NOT READY YET: " + $script:todo.Count + " TODO line(s) above. Do what each one says, then run this script again.")
  exit 1
}
