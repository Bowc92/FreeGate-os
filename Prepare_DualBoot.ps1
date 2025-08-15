[CmdletBinding()] param([int]$ShrinkMB=40960)
$ErrorActionPreference = "Stop"
Write-Host "Shrinking C: by $ShrinkMB MB..." -ForegroundColor Yellow
try {
  $part = Get-Partition -DriveLetter C
  $disk = Get-Disk -Number $part.DiskNumber
  $s = Get-PartitionSupportedSize -DiskNumber $disk.Number -PartitionNumber $part.PartitionNumber
  $target = $s.SizeMax - ($ShrinkMB*1MB)
  if ($target -lt $s.SizeMin) { throw "Not enough space to shrink by ${ShrinkMB}MB." }
  Resize-Partition -DiskNumber $disk.Number -PartitionNumber $part.PartitionNumber -Size $target -ErrorAction Stop
  Write-Host "Shrink complete. Proceed with Linux installer to create the new partition." -ForegroundColor Green
} catch { Write-Host "Shrink failed: $($_.Exception.Message)" -ForegroundColor Red }
