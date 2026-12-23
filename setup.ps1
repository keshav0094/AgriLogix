$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RepoRoot

Write-Host "AgriLogix setup" -ForegroundColor Cyan

$PythonCommand = $null
$PythonVersion = $null
$PythonCandidates = @()

if (Get-Command python -ErrorAction SilentlyContinue) {
    $PythonCandidates += (Get-Command python).Source
}

$PythonCandidates += Get-ChildItem `
    "$env:LOCALAPPDATA\Programs\Python\Python*\python.exe",
    "C:\Program Files\Python*\python.exe",
    "C:\Program Files (x86)\Microsoft Visual Studio\Shared\Python*_64\python.exe" `
    -File -ErrorAction SilentlyContinue |
    Select-Object -ExpandProperty FullName

foreach ($Candidate in ($PythonCandidates | Select-Object -Unique)) {
    if (-not $Candidate -or -not (Test-Path $Candidate)) {
        continue
    }
    $VersionOutput = & $Candidate --version 2>&1
    if ($VersionOutput -match "Python 3\.(9|10|11|12)\.") {
        $PythonCommand = $Candidate
        $PythonVersion = $Matches[1]
        break
    }
}

if (-not $PythonCommand) {
    throw "Python 3.9-3.12 is required. Install Python 3.11, then rerun setup.ps1."
}

if (-not (Test-Path ".\ai-engine\venv\Scripts\python.exe")) {
    & $PythonCommand -m venv ".\ai-engine\venv"
    if ($LASTEXITCODE -ne 0) {
        throw "Failed to create the Python virtual environment."
    }
}

$PythonExe = (Resolve-Path ".\ai-engine\venv\Scripts\python.exe").Path
& $PythonExe -m pip install --upgrade pip setuptools wheel
& $PythonExe -m pip install -r ".\ai-engine\requirements.txt"
if ($LASTEXITCODE -ne 0) {
    throw "Failed to install AI engine dependencies."
}

if (-not (Get-Command node -ErrorAction SilentlyContinue)) {
    throw "Node.js 20.19 or newer is required."
}
if (-not (Get-Command npm -ErrorAction SilentlyContinue)) {
    throw "npm 10 or newer is required."
}

Set-Location ".\frontend"
npm ci
if ($LASTEXITCODE -ne 0) {
    throw "Failed to install frontend dependencies."
}

Set-Location $RepoRoot
Set-Location ".\java-backend\demo"
if (-not $env:JAVA_HOME) {
    $AdoptiumJdk = Get-ChildItem "C:\Program Files\Eclipse Adoptium" -Directory -Filter "jdk-17*" -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($AdoptiumJdk) {
        $env:JAVA_HOME = $AdoptiumJdk.FullName
        $env:PATH = "$($AdoptiumJdk.FullName)\bin;$env:PATH"
    }
}
if (-not (Get-Command java -ErrorAction SilentlyContinue)) {
    throw "JDK 17 is required."
}
.\mvnw.cmd -q dependency:go-offline
if ($LASTEXITCODE -ne 0) {
    throw "Failed to resolve Java dependencies."
}

Set-Location $RepoRoot
if (-not (Test-Path ".\.env")) {
    Copy-Item ".\.env.example" ".\.env"
    Write-Host ""
    Write-Host "Created .env. Replace the placeholder database values before starting." -ForegroundColor Yellow
}

if (Get-Command mysql -ErrorAction SilentlyContinue) {
    $CreateDatabase = Read-Host "Create agrilogix_db with MySQL now? (y/N)"
    if ($CreateDatabase -match "^[yY]") {
        mysql -u root -e "CREATE DATABASE IF NOT EXISTS agrilogix_db;"
        if ($LASTEXITCODE -ne 0) {
            Write-Warning "Database creation failed. Use MySQL Workbench or mysql.exe with your configured credentials."
        }
    }
} else {
    Write-Warning "mysql.exe was not found. Create agrilogix_db manually with MySQL 8."
}

Write-Host ""
Write-Host "Setup complete." -ForegroundColor Green
Write-Host "Next, review .env and run .\start.ps1"
