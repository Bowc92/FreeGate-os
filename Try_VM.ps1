[CmdletBinding()] param()
$ErrorActionPreference = "Stop"
function Has-HyperV { try { (Get-WindowsOptionalFeature -Online -FeatureName Microsoft-Hyper-V-All).State -eq "Enabled" } catch { $false } }
function Has-VBox { Get-Command VBoxManage.exe -ErrorAction SilentlyContinue }
$iso = Join-Path (Split-Path -Parent $PSCommandPath) "Current_ISO\FreeGateOS.iso"
if (-not (Test-Path $iso)) { Write-Host "Build ISO first." -ForegroundColor Yellow; exit 1 }
if (Has-HyperV) {
  $vm="FreeGateOS-VM"
  if (Get-VM -Name $vm -ErrorAction SilentlyContinue) { Stop-VM -Name $vm -Force -TurnOff; Remove-VM -Name $vm -Force }
  New-VM -Name $vm -MemoryStartupBytes 4GB -Generation 2 -SwitchName "Default Switch" | Out-Null
  Set-VMProcessor -VMName $vm -Count 2
  $vhd="$env:PUBLIC\Documents\Hyper-V\$vm.vhdx"
  New-VHD -Path $vhd -Dynamic -SizeBytes 40GB | Out-Null
  Add-VMHardDiskDrive -VMName $vm -Path $vhd
  Add-VMDvdDrive -VMName $vm -Path $iso | Out-Null
  Set-VMFirmware -VMName $vm -FirstBootDevice (Get-VMDvdDrive -VMName $vm)
  Start-VM -Name $vm | Out-Null
  Write-Host "Hyper-V VM started." -ForegroundColor Green
} elseif (Has-VBox) {
  $vm="FreeGateOS-VM"
  & VBoxManage.exe createvm --name $vm --register
  & VBoxManage.exe modifyvm $vm --memory 4096 --cpus 2 --vram 48 --graphicscontroller vmsvga
  & VBoxManage.exe createhd --filename "$env:USERPROFILE\VirtualBox VMs\$vm\$vm.vdi" --size 40960
  & VBoxManage.exe storagectl $vm --name "SATA" --add sata --controller IntelAhci
  & VBoxManage.exe storageattach $vm --storagectl "SATA" --port 0 --device 0 --type hdd --medium "$env:USERPROFILE\VirtualBox VMs\$vm\$vm.vdi"
  & VBoxManage.exe storagectl $vm --name "IDE" --add ide
  & VBoxManage.exe storageattach $vm --storagectl "IDE" --port 0 --device 0 --type dvddrive --medium $iso
  & VBoxManage.exe startvm $vm
  Write-Host "VirtualBox VM started." -ForegroundColor Green
} else { Write-Host "Neither Hyper-V nor VirtualBox found." -ForegroundColor Red }
