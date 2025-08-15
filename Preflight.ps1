[CmdletBinding()] param()
$ErrorActionPreference = "Stop"
function Test-Admin { $wi=[Security.Principal.WindowsIdentity]::GetCurrent(); $wp=New-Object Security.Principal.WindowsPrincipal($wi); $wp.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator) }
if (-not (Test-Admin)) { throw "Please run PowerShell as Administrator." }
Write-Host "Preflight checks..." -ForegroundColor Cyan
$tools=@("git","curl","wsl","docker")
foreach($t in $tools){ if(-not (Get-Command $t -ErrorAction SilentlyContinue)) { Write-Host "Note: $t not found." -ForegroundColor Yellow } }
try { $vt=(Get-CimInstance -ClassName Win32_Processor).VirtualizationFirmwareEnabled } catch{$vt=$null}
if($vt -ne $true){ Write-Host "Virtualization may be disabled; VM path could fail." -ForegroundColor Yellow }
Write-Host "Preflight complete." -ForegroundColor Green
