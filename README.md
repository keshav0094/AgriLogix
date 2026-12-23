# AgriLogix

AgriLogix is a full-stack agricultural logistics optimization platform.

## Stack

- AI engine: Python, FastAPI, Prophet, OR-Tools
- Backend: Java 17, Spring Boot, Spring Data JPA, MySQL
- Frontend: React, Vite, Tailwind CSS, Leaflet

## Windows prerequisites

Install these before setup:

- Python 3.9–3.12 (Python 3.11 recommended)
- Node.js 20.19+ and npm 10+
- JDK 17
- MySQL 8 running on port 3306
- Git

MySQL, JDK, Python, and Node.js directories must not contain spaces in the commands used to launch them.

## One-time setup

Open PowerShell in the repository root:

```powershell
Set-ExecutionPolicy -Scope Process Bypass
.\setup.ps1
```

The setup script creates the Python virtual environment, installs dependencies, installs frontend packages, downloads Maven dependencies, and asks for the local MySQL database settings.

## Start the application

```powershell
.\start.ps1
```

This opens the AI engine, Java backend, and frontend in separate PowerShell windows.

Local URLs:

- Frontend: http://localhost:5173
- Java API: http://localhost:8080
- AI API: http://localhost:8000
- AI documentation: http://localhost:8000/docs

Stop the application with:

```powershell
.\stop.ps1
```

## Production hosting and performance

GitHub Actions builds and deploys the frontend to GitHub Pages when changes reach `main`. The Java API and AI service are separate Render services configured in `render.yaml`; they are not deployed by the Pages workflow. Free Render services may spin down after inactivity, so the first request after a quiet period can still be slower than later requests. The code reduces AI startup work, reuses database connections, and combines the farmer portal's initial crop/region lookups, but eliminating host spin-down requires an always-on service plan or hosting provider.

## Manual setup

See [Initiation.md](Initiation.md) for manual commands and troubleshooting.

## Repository layout

```text
ai-engine/       FastAPI forecasting and routing service
database/        Database schema and seed definitions
frontend/        React and Vite web application
java-backend/    Spring Boot API
.github/         GitHub Pages deployment workflow
render.yaml      Render service configuration
setup.ps1        Windows setup script
start.ps1        Windows application launcher
stop.ps1         Windows application stopper
```
