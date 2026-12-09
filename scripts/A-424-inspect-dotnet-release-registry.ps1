$ErrorActionPreference = 'Stop'
try {
  $key = 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full'
  if (Test-Path $key) {
    $v = Get-ItemProperty -Path $key
    Write-Output ("Framework Release={0} Version={1} Install={2}" -f $v.Release, $v.Version, $v.Install)
  } else { Write-Output 'Framework Full registry key not found' }
  $path = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\Packages'
  $packages = Get-ChildItem -Path $path | Where-Object { $_.PSChildName -match 'DotNetRollup|KB5137284|KB5137287' }
  foreach ($p in $packages) {
    try { $v = Get-ItemProperty -LiteralPath $p.PSPath; Write-Output ("Package={0} CurrentState={1}" -f $p.PSChildName, $v.CurrentState) }
    catch { Write-Output ("Package read failed: {0}" -f $p.PSChildName); throw }
  }
  Write-Output ("Matching packages={0}. Registry evidence alone does not establish exposure or patch applicability." -f @($packages).Count)
} catch { Write-Output ("Inspection failed: {0}" -f $_.Exception.Message); exit 1 }
exit 0