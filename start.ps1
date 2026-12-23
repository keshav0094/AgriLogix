$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $RepoRoot

function Import-DotEnv {
    param([string]$Path)
    if (-not (Test-Path $Path)) {
        return
    }
    foreach ($Line in Get-Content $Path) {
        $Trimmed = $Line.Trim()
        if (-not $Trimmed -or $Trimmed.StartsWith("#")) {
            continue
        }
        $Parts = $Trimmed.Split("=", 2)
        if ($Parts.Count -eq 2) {
            [Environment]::SetEnvironmentVariable($Parts[0].Trim(), $Parts[1].Trim(), "Process")
        }
    }
}

Import-DotEnv (Join-Path $RepoRoot ".env")

$AiPython = Join-Path $RepoRoot "ai-engine\venv\Scripts\python.exe"
if (-not (Test-Path $AiPython)) {
    throw "Python virtual environment is missing. Run .\setup.ps1 first."
}

$JavaEnvCommand = ""
if (-not $env:JAVA_HOME) {
    $AdoptiumJdk = Get-ChildItem "C:\Program Files\Eclipse Adoptium" -Directory -Filter "jdk-17*" -ErrorAction SilentlyContinue |
        Select-Object -First 1
    if ($AdoptiumJdk) {
        $JavaEnvCommand = "`$env:JAVA_HOME='$($AdoptiumJdk.FullName)'; `$env:PATH=`"$($AdoptiumJdk.FullName)\bin;`$env:PATH`"; "
    }
}

$AiCommand = "Set-Location '$RepoRoot\ai-engine'; & '$AiPython' -m uvicorn main:app --reload --host 127.0.0.1 --port 8000"
$JavaCommand = "${JavaEnvCommand}Set-Location '$RepoRoot\java-backend\demo'; .\mvnw.cmd spring-boot:run"
$FrontendCommand = "Set-Location '$RepoRoot\frontend'; npm run dev -- --host 127.0.0.1"

Start-Process powershell -ArgumentList "-NoExit", "-Command", "& { $AiCommand }"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "& { $JavaCommand }"
Start-Process powershell -ArgumentList "-NoExit", "-Command", "& { $FrontendCommand }"

Write-Host "Started:"
Write-Host "  AI:       http://127.0.0.1:8000"
Write-Host "  Java:     http://127.0.0.1:8080"
Write-Host "  Frontend: http://127.0.0.1:5173"
