$ErrorActionPreference = 'Stop'
try {
  $os = Get-CimInstance Win32_OperatingSystem
  $cpu = Get-CimInstance Win32_Processor | Measure-Object -Property NumberOfLogicalProcessors -Sum
  Write-Output ('LogicalProcessors: {0}' -f $cpu.Sum)
  Write-Output ('MemoryKB total={0} free={1}' -f $os.TotalVisibleMemorySize, $os.FreePhysicalMemory)
  Write-Output 'Process snapshot (CPU percent can exceed 100 on multicore systems):'
  $p = @(Get-CimInstance Win32_PerfFormattedData_PerfProc_Process | Where-Object { $_.Name -notin @('_Total','Idle') })
  Write-Output 'Top CPU:'
  $p | Sort-Object PercentProcessorTime -Descending | Select-Object -First 12 Name,IDProcess,PercentProcessorTime,WorkingSetPrivate,IOReadBytesPersec,IOWriteBytesPersec | Format-Table -AutoSize | Out-String -Width 240 | Write-Output
  Write-Output 'Top private memory:'
  $p | Sort-Object WorkingSetPrivate -Descending | Select-Object -First 12 Name,IDProcess,PercentProcessorTime,WorkingSetPrivate,IOReadBytesPersec,IOWriteBytesPersec | Format-Table -AutoSize | Out-String -Width 240 | Write-Output
  Write-Output 'Top process I/O bytes per second:'
  $p | Sort-Object IODataBytesPersec -Descending | Select-Object -First 12 Name,IDProcess,IODataBytesPersec,IOReadBytesPersec,IOWriteBytesPersec | Format-Table -AutoSize | Out-String -Width 240 | Write-Output
  try { Get-CimInstance Win32_PerfFormattedData_PerfDisk_LogicalDisk | Select-Object Name,PercentDiskTime,AvgDiskSecPerRead,AvgDiskSecPerWrite,CurrentDiskQueueLength | Format-Table -AutoSize | Out-String -Width 240 | Write-Output } catch { Write-Output ('Disk counters unavailable: {0}' -f $_.Exception.Message) }
  Write-Output 'Snapshot only; no historical or hypervisor usage measured.'
  exit 0
} catch { Write-Output ('ERROR: {0}' -f $_.Exception.Message); exit 1 }