# FinnacleDesk workshop: gets a Windows laptop ready before Day 1.
# How to run it: see the setup email. In short, open PowerShell in your Downloads folder and run:
#   powershell -ExecutionPolicy Bypass -File .\finnacledesk-setup-windows.ps1
# It installs what is missing (Git, GitHub CLI, uv, Kiro), keeps what you already have,
# updates uv, sets Python 3.12 for the course, and installs the course's Python packages once
# to prove they work on this laptop. You can run it as often as you like.
# It never asks for a password or key, and it reads no personal files.

$script:todo = @()
$minUv = [version]"0.13.0"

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
aiohappyeyeballs==2.7.1
aiohttp==3.14.5
aiohttp-retry==2.9.1
aiosignal==1.4.0
annotated-doc==0.0.7
annotated-types==0.8.0
anyio==4.16.0
attrs==26.1.0
bcrypt==5.0.0
build==1.6.1
certifi==2026.10.23
cffi==2.1.1 ; platform_python_implementation != 'PyPy'
charset-normalizer==3.5.2
chromadb==1.5.9
click==8.5.1
colorama==0.4.6 ; os_name == 'nt' or sys_platform == 'win32'
coverage==7.17.5
cryptography==50.0.2
distro==1.9.0
durationpy==0.11
fastapi==0.165.0
filelock==4.3.1
flatbuffers==25.12.19
frozenlist==1.8.0
fsspec==2026.9.0
google-auth==2.62.2
google-genai==3.6.1
googleapis-common-protos==1.76.0
grpcio==1.85.3
h11==0.16.0
hf-xet==1.8.0 ; platform_machine == 'AMD64' or platform_machine == 'ARM64' or platform_machine == 'aarch64' or platform_machine == 'amd64' or platform_machine == 'arm64' or platform_machine == 'x86_64'
httpcore==1.0.9
httpcore2==2.16.2 ; sys_platform != 'emscripten'
httptools==0.9.0
httpx==0.28.1
httpx-sse==0.4.3
httpx2==2.16.2
httpx2-jsfetch==1.0 ; sys_platform == 'emscripten'
huggingface-hub==2.4.0
idna==3.20
importlib-resources==7.1.0
iniconfig==2.3.1
jsonpatch==1.48
jsonpointer==3.12
jsonschema==4.26.0
jsonschema-specifications==2025.9.1
kubernetes==37.0.3
langchain-core==1.8.4
langchain-protocol==0.0.22
langgraph==1.2.16
langgraph-checkpoint==4.3.2
langgraph-prebuilt==1.1.3
langgraph-sdk==0.4.14
langsmith==0.15.1
markdown-it-py==4.3.0
mcp==1.30.0
mdurl==0.1.2
mmh3==5.3.1
multidict==7.2.1
numpy==2.5.5
oauthlib==4.0.1
onnxruntime==1.32.0
opentelemetry-api==1.45.2
opentelemetry-exporter-otlp-common==0.66b2
opentelemetry-exporter-otlp-proto-common==1.45.2
opentelemetry-exporter-otlp-proto-grpc==1.45.2
opentelemetry-proto==1.45.2
opentelemetry-sdk==1.45.2
opentelemetry-semantic-conventions==0.66b2
orjson==3.13.0
ormsgpack==1.13.1
overrides==7.7.0
packaging==26.3
pluggy==1.7.0
propcache==0.5.4
protobuf==7.36.2
pyasn1==0.6.5
pyasn1-modules==0.4.2
pybase64==1.5.2
pycparser==3.12 ; implementation_name != 'PyPy' and platform_python_implementation != 'PyPy'
pydantic==2.14.4
pydantic-core==2.50.5
pydantic-settings==2.16.3
pygments==2.21.0
pyjwt==2.15.1
pypika==0.51.1
pyproject-hooks==1.3.3
pytest==9.2.0
pytest-cov==7.1.0
python-dateutil==4.0.0
python-dotenv==1.2.4
python-multipart==0.0.34
pywin32==312 ; sys_platform == 'win32'
pyyaml==6.0.3
referencing==0.37.0
requests==2.34.2
requests-oauthlib==2.0.0
requests-toolbelt==1.0.0
rich==15.0.0
rpds-py==2026.9.1
shellingham==1.5.4
sniffio==1.3.1
sse-starlette==3.7.1
starlette==1.10.0
tenacity==9.1.4
tokenizers==0.23.3
tqdm==4.70.1
truststore==0.10.5 ; sys_platform != 'emscripten'
typer==0.29.2
typing-extensions==4.16.0
typing-inspection==0.4.5
tzdata==2026.6
urllib3==2.8.0
uuid-utils==0.19.0
uvicorn==0.54.0
uvloop==0.23.0 ; platform_python_implementation != 'PyPy' and sys_platform != 'cygwin' and sys_platform != 'win32'
watchfiles==1.3.0
websocket-client==1.9.2
websockets==17.4
xxhash==4.1.0
yarl==1.25.1
zstandard==0.25.0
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
if ($ok) { Done "All 122 packages install and load with Python 3.12, including chromadb" }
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
