[CmdletBinding()] param()
$ErrorActionPreference = "Stop"
Write-Host "Starting Local Install..." -ForegroundColor Cyan
$base = Split-Path -Parent $PSCommandPath
$compose = Join-Path $base "..\Sources\compose\docker-compose.yml"
if (-not (Test-Path $compose)) { throw "Missing compose at $compose" }
$work = Join-Path $base "..\LocalRuntime"
New-Item -ItemType Directory -Force -Path $work | Out-Null
Copy-Item $compose (Join-Path $work "docker-compose.yml") -Force
pushd $work
docker compose up -d
popd
Write-Host "Local install complete. Open http://localhost:5000 after containers start." -ForegroundColor Green
