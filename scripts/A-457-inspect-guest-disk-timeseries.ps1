$ErrorActionPreference = 'Stop'
try {
  Write-Output 'Guest disk counters: 12 samples, 10 seconds apart. Latency is seconds per operation.'
  $paths = @('\PhysicalDisk(*)\Disk Reads/sec','\PhysicalDisk(*)\Disk Writes/sec','\PhysicalDisk(*)\Avg. Disk sec/Read','\PhysicalDisk(*)\Avg. Disk sec/Write','\PhysicalDisk(*)\Avg. Disk Queue Length')
  $samples = Get-Counter -Counter $paths -SampleInterval 10 -MaxSamples 12
  $valid = 0
  foreach ($sample in $samples) {
    foreach ($counter in $sample.CounterSamples) {
      if ($counter.Status -eq 0) {
        '{0:o} | {1} | {2:N6} | status 0' -f $sample.Timestamp, $counter.Path, $counter.CookedValue
        $valid++
      } else {
        '{0:o} | {1} | INVALID status {2}' -f $sample.Timestamp, $counter.Path, $counter.Status
      }
    }
  }
  Write-Output 'Process IO rates, bytes/sec: two samples 10 seconds apart; final sample top 15 valid values.'
  $proc = Get-Counter '\Process(*)\IO Data Bytes/sec' -SampleInterval 10 -MaxSamples 2
  $last = $proc[-1].CounterSamples | Where-Object { $_.InstanceName -ne '_total' -and $_.InstanceName -ne 'idle' }
  $last | Where-Object { $_.Status -ne 0 } | ForEach-Object { '{0} | INVALID status {1}' -f $_.InstanceName, $_.Status }
  $good = @($last | Where-Object { $_.Status -eq 0 })
  $good | Sort-Object CookedValue -Descending | Select-Object -First 15 | ForEach-Object { '{0} | {1:N0} bytes/sec | status 0' -f $_.InstanceName, $_.CookedValue }
  if ($valid -eq 0 -or $good.Count -eq 0) { Write-Output 'No valid disk or process measurements available.'; exit 1 }
  exit 0
} catch {
  Write-Output ('Unable to complete measurements: ' + $_.Exception.Message)
  exit 1
}