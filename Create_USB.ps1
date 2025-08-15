[CmdletBinding()] param()
$ErrorActionPreference = "Stop"
$iso = Join-Path (Split-Path -Parent $PSCommandPath) "Current_ISO\FreeGateOS.iso"
if (-not (Test-Path $iso)) { throw "No ISO found at $iso. Build ISO first." }
$temp = "$env:TEMP\rufus.exe"
try {
  if (-not (Test-Path $temp)) {
    Invoke-WebRequest -UseBasicParsing -Uri "https://github.com/pbatard/rufus/releases/latest/download/rufus-4.6.exe" -OutFile $temp
  }
  Write-Host "Launching Rufus; select your USB and ISO ($iso)." -ForegroundColor Yellow
  Start-Process $temp
} catch { Write-Host "Could not download/launch Rufus automatically. Download manually from the official site." -ForegroundColor Red }
