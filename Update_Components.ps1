[CmdletBinding()] param(
  [string]$ComposeDir = (Join-Path (Split-Path -Parent $PSCommandPath) "..\Sources\compose"),
  [string]$RepoMapPath = (Join-Path (Split-Path -Parent $PSCommandPath) "RepoMap.ps1")
)
$ErrorActionPreference = "Continue"
Write-Host "Pulling Docker images..." -ForegroundColor Cyan
$images=@(
  "ghcr.io/blakeblackshear/frigate:stable",
  "jakowenko/double-take:latest",
  "exadel/compreface:latest"
)
foreach($img in $images){ try{ docker pull $img | Out-Null } catch{ Write-Host "Docker pull failed for $img." -ForegroundColor Yellow } }
if (-not (Test-Path $ComposeDir)) { New-Item -ItemType Directory -Force -Path $ComposeDir | Out-Null }
if (Test-Path $RepoMapPath) {
  $map = & (Join-Path (Split-Path -Parent $PSCommandPath) "RepoMap.ps1")
  foreach($e in $map){
    $path = Join-Path (Split-Path -Parent $PSCommandPath) ("..\{0}" -f $e.Path)
    if (-not (Test-Path $path)) { try{ git clone $e.Url $path | Out-Null } catch{} } else { try{ pushd $path; git pull | Out-Null; popd } catch{} }
  }
}
Write-Host "Updates complete." -ForegroundColor Green
