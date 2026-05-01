# n8n Easy Setup - Windows installer
# Verifies Docker Desktop, starts n8n, opens browser.
$ErrorActionPreference = "Stop"
trap {
    Write-Host ""
    Write-Host "[ERROR] Installer error: $($_.Exception.Message)" -ForegroundColor Red
    Write-Host $_.ScriptStackTrace -ForegroundColor DarkGray
    Write-Host ""
    Read-Host "Press Enter to close"
    exit 1
}

$Root = Split-Path -Parent $PSScriptRoot
Set-Location $Root

function Write-Step($msg) { Write-Host "==> $msg" -ForegroundColor Cyan }
function Write-Ok($msg)   { Write-Host "[OK] $msg" -ForegroundColor Green }
function Write-Warn($msg) { Write-Host "[!]  $msg" -ForegroundColor Yellow }
function Write-Err($msg)  { Write-Host "[X]  $msg" -ForegroundColor Red }

Write-Host ""
Write-Host "  n8n Easy Setup - Windows" -ForegroundColor Magenta
Write-Host "  ========================" -ForegroundColor Magenta
Write-Host ""

# 1. Docker check
Write-Step "Checking for Docker Desktop..."
$docker = Get-Command docker -ErrorAction SilentlyContinue
if (-not $docker) {
    Write-Err "Docker Desktop is not installed."
    Write-Host ""
    Write-Host "  Please install Docker Desktop, then re-run this installer:" -ForegroundColor Yellow
    Write-Host "    https://www.docker.com/products/docker-desktop/" -ForegroundColor White
    Write-Host ""
    Read-Host "Press Enter to open the download page"
    Start-Process "https://www.docker.com/products/docker-desktop/"
    exit 1
}
Write-Ok "Docker CLI found."

# 2. Docker engine running?
Write-Step "Checking that Docker is running..."
docker info *>$null
if ($LASTEXITCODE -ne 0) {
    Write-Warn "Docker is installed but not running. Attempting to start Docker Desktop..."
    $dd = "$env:ProgramFiles\Docker\Docker\Docker Desktop.exe"
    if (Test-Path $dd) {
        Start-Process $dd
        Write-Host "  Waiting up to 90s for Docker to come online..."
        $deadline = (Get-Date).AddSeconds(90)
        while ((Get-Date) -lt $deadline) {
            Start-Sleep -Seconds 3
            docker info *>$null
            if ($LASTEXITCODE -eq 0) { break }
        }
        docker info *>$null
        if ($LASTEXITCODE -ne 0) {
            Write-Err "Docker did not start in time. Please start Docker Desktop manually and re-run."
            exit 1
        }
        Write-Ok "Docker engine is running."
    } else {
        Write-Err "Could not locate Docker Desktop executable. Please start it manually and re-run."
        exit 1
    }
} else {
    Write-Ok "Docker engine is running."
}

# 3. Pull latest image
Write-Step "Pulling latest n8n image (this may take a few minutes the first time)..."
docker pull docker.n8n.io/n8nio/n8n:latest
if ($LASTEXITCODE -ne 0) { Write-Err "Failed to pull n8n image."; exit 1 }
Write-Ok "Image ready."

# 4. .env / files folder
if (-not (Test-Path "$Root\files")) { New-Item -ItemType Directory -Path "$Root\files" | Out-Null }
if (-not (Test-Path "$Root\.env")) {
    $tz = (Get-TimeZone).Id
    "GENERIC_TIMEZONE=$tz" | Out-File -FilePath "$Root\.env" -Encoding utf8
    Write-Ok "Created .env (timezone: $tz)."
}

# 5. Start n8n
Write-Step "Starting n8n..."
docker compose up -d
if ($LASTEXITCODE -ne 0) { Write-Err "docker compose up failed."; exit 1 }

# 6. Wait for n8n to respond
Write-Step "Waiting for n8n to be ready..."
$ready = $false
$deadline = (Get-Date).AddSeconds(60)
while ((Get-Date) -lt $deadline) {
    try {
        $r = Invoke-WebRequest -Uri "http://localhost:5678" -UseBasicParsing -TimeoutSec 2 -ErrorAction Stop
        if ($r.StatusCode -ge 200 -and $r.StatusCode -lt 500) { $ready = $true; break }
    } catch { Start-Sleep -Seconds 2 }
}

Write-Host ""
if ($ready) {
    Write-Ok "n8n is running at http://localhost:5678"
    Start-Process "http://localhost:5678"
} else {
    Write-Warn "n8n container started but did not respond on port 5678 within 60s."
    Write-Host "  Check status:  docker compose logs -f" -ForegroundColor White
}

Write-Host ""
Write-Host "  Useful commands (run from this folder):" -ForegroundColor Cyan
Write-Host "    Stop:    docker compose down"
Write-Host "    Start:   docker compose up -d"
Write-Host "    Update:  docker compose pull; docker compose up -d"
Write-Host "    Logs:    docker compose logs -f"
Write-Host ""
Read-Host "Press Enter to close"
