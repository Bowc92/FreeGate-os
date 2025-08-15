[CmdletBinding()] param()
$ErrorActionPreference = "Stop"
function Require-Admin {
  $wi=[Security.Principal.WindowsIdentity]::GetCurrent()
  $wp=New-Object Security.Principal.WindowsPrincipal($wi)
  if (-not $wp.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
    Write-Host "Please run PowerShell as Administrator." -ForegroundColor Yellow
    throw "Admin required"
  }
}
Require-Admin
try { Add-Type -AssemblyName PresentationFramework } catch {}
$base = Split-Path -Parent $PSCommandPath
$pre   = Join-Path $base "Preflight.ps1"
$upd   = Join-Path $base "Update_Components.ps1"
$local = Join-Path $base "LocalInstall.ps1"
$iso   = Join-Path $base "..\Installers\Build_ISO.ps1"
$vm    = Join-Path $base "..\Installers\Try_VM.ps1"
$usb   = Join-Path $base "..\Installers\Create_USB.ps1"
$dual  = Join-Path $base "..\Installers\Prepare_DualBoot.ps1"
Write-Host "FreeGateOS – One-Click Wizard" -ForegroundColor Cyan
Write-Host "1) Local Install (default)"
Write-Host "2) VM Install (Hyper-V/VirtualBox)"
Write-Host "3) Build ISO"
Write-Host "4) Create Bootable USB"
Write-Host "5) Prepare Dual-Boot"
Write-Host "6) Update Components"
$sel = Read-Host "Choose 1-6"
& $pre
switch ($sel) {
  '1' { & $upd; & $local }
  '2' { & $upd; & $vm }
  '3' { & $iso }
  '4' { & $usb }
  '5' { & $dual }
  '6' { & $upd }
  default { Write-Host "Cancelled." }
}
