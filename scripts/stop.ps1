$ErrorActionPreference = "Stop"
Set-Location (Split-Path -Parent $PSScriptRoot)
docker compose down
Write-Host "n8n stopped." -ForegroundColor Green
Read-Host "Press Enter to close"
