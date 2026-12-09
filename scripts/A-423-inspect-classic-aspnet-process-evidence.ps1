$ErrorActionPreference = 'Stop'
$errorsFound = 0
Write-Output '=== Classic ASP.NET file versions ==='
foreach ($rel in @('Microsoft.NET\Framework\v4.0.30319\System.Web.dll','Microsoft.NET\Framework64\v4.0.30319\System.Web.dll','Microsoft.NET\Framework\v2.0.50727\System.Web.dll','Microsoft.NET\Framework64\v2.0.50727\System.Web.dll')) {
  $path = Join-Path $env:windir $rel
  try {
    if (Test-Path -LiteralPath $path -PathType Leaf -ErrorAction Stop) {
      $f = Get-Item -LiteralPath $path -ErrorAction Stop
      Write-Output ($rel + ' FileVersion=' + $f.VersionInfo.FileVersion)
    } else { Write-Output ($rel + ' not found') }
  } catch { Write-Output ($rel + ' lookup failed: ' + $_.Exception.Message); $errorsFound++ }
}
Write-Output '=== Running processes with classic ASP.NET modules ==='
$checked = 0; $failed = 0; $found = 0
try { $processes = @(Get-Process -ErrorAction Stop) } catch { Write-Output ('Process enumeration failed: ' + $_.Exception.Message); exit 1 }
foreach ($p in $processes) {
  try {
    $modules = @(Get-Process -Id $p.Id -Module -ErrorAction Stop)
    $checked++
    foreach ($m in $modules) {
      if ($m.ModuleName -match '^System\.Web(\.dll|\.)') {
        Write-Output ('PID=' + $p.Id + ' Process=' + $p.ProcessName + ' Module=' + $m.ModuleName + ' FileVersion=' + $m.FileVersionInfo.FileVersion)
        $found++
      }
    }
  } catch { $failed++; Write-Output ('Module lookup failed PID=' + $p.Id + ' Process=' + $p.ProcessName + ': ' + $_.Exception.Message) }
}
Write-Output ("Processes inspected=$checked inaccessibleOrExited=$failed matchingModules=$found fileLookupErrors=$errorsFound")
Write-Output 'Module inspection is point-in-time and may miss managed assemblies, protected processes, alternate architectures and inactive applications. Zero matches does not rule out classic ASP.NET. File versions alone do not establish patch applicability or internet exposure.'
if ($errorsFound -gt 0 -or $failed -gt 0) { exit 1 }
exit 0