[CmdletBinding()] param([string]$Distro="Ubuntu")
$ErrorActionPreference = "Stop"
$Base = Split-Path -Parent $PSCommandPath
$Overlay = Join-Path $Base "overlay"
$Output = Join-Path (Split-Path $Base -Parent) "Current_ISO"
New-Item -ItemType Directory -Force -Path $Output | Out-Null
if (-not (Get-Command wsl -ErrorAction SilentlyContinue)) { wsl --install; Write-Host "WSL installed. Reboot and re-run." -ForegroundColor Yellow; exit 1 }
$distros = (& wsl -l -q) -split "`n" | Where-Object {$_}
if ($distros -notcontains $Distro) { wsl --install -d $Distro; Write-Host "Installing WSL distro. Re-run after first login." -ForegroundColor Yellow; exit 1 }
$stage = "C:\FreeGateOS\overlay"
New-Item -ItemType Directory -Force -Path $stage | Out-Null
Copy-Item -Recurse -Force -Path (Join-Path $Overlay "*") -Destination $stage 2>$null | Out-Null
$script = @'
set -e
sudo apt-get update
sudo apt-get -y install live-build git curl xz-utils ca-certificates
rm -rf ~/fgos-build && mkdir -p ~/fgos-build && cd ~/fgos-build
lb config --distribution bookworm --architectures amd64 --binary-images iso-hybrid --debian-installer live
mkdir -p config/includes.chroot
cp -a /mnt/c/FreeGateOS/overlay/. config/includes.chroot/ 2>/dev/null || true
sudo lb build
ISO=$(ls -1 *.iso | head -n1)
if [ -n "$ISO" ]; then
  cp -f "$ISO" /mnt/c/FreeGateOS/FreeGateOS.iso
else
  echo "Failed to create ISO" >&2; exit 2
fi
'@
$scriptPath = "$env:TEMP\fgos_build.sh"
$script | Out-File -FilePath $scriptPath -Encoding ASCII -Force
wsl -d $Distro bash -lc "cat > /tmp/fgos_build.sh <<'EOS'
$script
EOS
chmod +x /tmp/fgos_build.sh && bash /tmp/fgos_build.sh"
if (Test-Path "C:\FreeGateOS\FreeGateOS.iso") {
  Copy-Item -Force "C:\FreeGateOS\FreeGateOS.iso" (Join-Path $Output "FreeGateOS.iso")
  Write-Host "ISO available at $Output\FreeGateOS.iso" -ForegroundColor Green
} else { throw "ISO not found after build." }
