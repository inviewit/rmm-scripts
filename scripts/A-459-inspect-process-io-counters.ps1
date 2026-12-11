$ErrorActionPreference = 'Continue'
$errs = @()
$samples = @(Get-Counter '\Process(*)\IO Data Bytes/sec' -SampleInterval 10 -MaxSamples 2 -ErrorAction Continue -ErrorVariable +errs)
foreach ($e in $errs) { Write-Output ('Counter warning: ' + $e.Exception.Message) }
if ($samples.Count -lt 2) { Write-Output 'Insufficient process counter samples.'; exit 1 }
$last = $samples[-1]
Write-Output ('Final sample: ' + $last.Timestamp.ToString('o'))
foreach ($c in $last.CounterSamples) {
  if ($c.Status -ne 0) { Write-Output ('Invalid: ' + $c.Path + ' status=' + $c.Status) }
}
$valid = @($last.CounterSamples | Where-Object { $_.Status -eq 0 -and $_.InstanceName -notin @('_total','idle') })
if ($valid.Count -eq 0) { Write-Output 'No valid process counters.'; exit 1 }
$valid | Sort-Object CookedValue -Descending | Select-Object -First 15 | ForEach-Object { '{0} | {1:N0} bytes/sec' -f $_.InstanceName, $_.CookedValue }
exit 0