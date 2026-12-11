$ErrorActionPreference = 'Stop'
try {
  Write-Output 'Guest disk counters: 12 samples, 10 seconds apart. Latency is seconds per operation.'
  $paths = @('\PhysicalDisk(*)\Disk Reads/sec','\PhysicalDisk(*)\Disk Writes/sec','\PhysicalDisk(*)\Avg. Disk sec/Read','\PhysicalDisk(*)\Avg. Disk sec/Write','\PhysicalDisk(*)\Avg. Disk Queue Length')
  $samples = Get-Counter -Counter $paths -SampleInterval 10 -MaxSamples 12
  foreach ($sample in $samples) {
    foreach ($counter in $sample.CounterSamples) {
      if ($counter.Status -eq 0) {
        '{0:o} | {1} | status={2} | value={3:N6}' -f $sample.Timestamp, $counter.Path, $counter.Status, $counter.CookedValue
      } else {
        '{0:o} | {1} | status={2} | INVALID - no value' -f $sample.Timestamp, $counter.Path, $counter.Status
      }
    }
  }
  Write-Output 'Process IO: two samples 10 seconds apart. Status for every sample follows.'
  $proc = Get-Counter '\Process(*)\IO Data Bytes/sec' -SampleInterval 10 -MaxSamples 2
  foreach ($sample in $proc) {
    foreach ($counter in $sample.CounterSamples) {
      '{0:o} | {1} | status={2}' -f $sample.Timestamp, $counter.Path, $counter.Status
    }
  }
  Write-Output 'Final sample: top 15 valid process IO rates, bytes/sec.'
  $proc[-1].CounterSamples | Where-Object { $_.Status -eq 0 -and $_.InstanceName -ne '_total' -and $_.InstanceName -ne 'idle' } | Sort-Object CookedValue -Descending | Select-Object -First 15 | ForEach-Object { '{0} | {1:N0} bytes/sec' -f $_.InstanceName, $_.CookedValue }
  exit 0
} catch {
  Write-Output ('Unable to complete measurements: ' + $_.Exception.Message)
  exit 1
}