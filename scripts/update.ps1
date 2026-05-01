$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)
Write-Host "Pulling latest n8n image..." -ForegroundColor Cyan
docker compose pull
Write-Host "Restarting n8n..." -ForegroundColor Cyan
docker compose up -d
Write-Host "n8n updated." -ForegroundColor Green
Read-Host "Press Enter to close"
