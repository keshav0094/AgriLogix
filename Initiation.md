# AgriLogix Windows Initiation Guide

Run every command from the repository root.

## 1. Prerequisites

Install:

- Python 3.9–3.12 (Python 3.11 recommended)
- Node.js 20.19+ and npm 10+
- JDK 17
- MySQL 8
- Git

Verify the tools:

```powershell
python --version
node --version
npm --version
java -version
mysql --version
```

## 2. Recommended setup

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\setup.ps1
.\start.ps1
```

Use `.\stop.ps1` to stop all three servers.

## 3. Manual setup

### MySQL

Start MySQL and create the database:

```sql
CREATE DATABASE IF NOT EXISTS agrilogix_db;
```

Copy `.env.example` to `.env` and replace the placeholder values.

The Java backend reads database settings from `SPRING_DATASOURCE_USERNAME` and `SPRING_DATASOURCE_PASSWORD`.

### AI engine

Choose Python 3.11 where possible:

```powershell
py -3.11 -m venv ai-engine\venv
& ".\ai-engine\venv\Scripts\python.exe" -m pip install --upgrade pip
& ".\ai-engine\venv\Scripts\python.exe" -m pip install -r ai-engine\requirements.txt
Set-Location ai-engine
& ".\venv\Scripts\python.exe" -m uvicorn main:app --reload --host 127.0.0.1 --port 8000
```

If `py -3.11` is unavailable, use an installed supported Python version explicitly:

```powershell
py -3.10 -m venv ai-engine\venv
```

Do not use Python 3.14 for this project.

### Java backend

```powershell
$jdkPath = Get-ChildItem "C:\Program Files\Eclipse Adoptium" -Directory -Filter "jdk-17*" |
  Select-Object -First 1 -ExpandProperty FullName
$env:JAVA_HOME = $jdkPath
$env:PATH = "$jdkPath\bin;$env:PATH"
Set-Location java-backend\demo
.\mvnw.cmd spring-boot:run
```

### Frontend

```powershell
Set-Location frontend
npm ci
npm run dev
```

Open http://localhost:5173.

## Verification

- Frontend: http://localhost:5173
- Java backend: http://localhost:8080/api/v1/marketplace/listings
- AI health: http://localhost:8000
- AI docs: http://localhost:8000/docs

## Troubleshooting

### Virtual environment activation is blocked

Use direct Python execution or allow scripts for the current terminal:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\ai-engine\venv\Scripts\Activate.ps1
```

### `JAVA_HOME` or `javac` is wrong

Set `JAVA_HOME` to a JDK 17 directory and place its `bin` directory first in `PATH`, as shown in the Java section.

### Port already in use

```powershell
.\stop.ps1
```

Or use `npx kill-port 8000`, `npx kill-port 8080`, and `npx kill-port 5173`.