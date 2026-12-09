$ErrorActionPreference = 'Continue'
$failed = $false
Write-Output '=== TCP listeners and associated processes ==='
try {
  $listeners = @(Get-NetTCPConnection -State Listen -ErrorAction Stop)
  foreach ($entry in $listeners) {
    try {
      $proc = Get-CimInstance Win32_Process -Filter "ProcessId = $($entry.OwningProcess)" -ErrorAction Stop
      if (-not $proc) { throw 'Process not found; it may have exited.' }
      [PSCustomObject]@{ LocalAddress = $entry.LocalAddress; LocalPort = $entry.LocalPort; ProcessId = $entry.OwningProcess; ProcessName = $proc.Name; ExecutablePath = $proc.ExecutablePath }
    } catch { Write-Output "Process lookup failed for listener PID $($entry.OwningProcess), port $($entry.LocalPort): $($_.Exception.Message)"; $failed = $true }
  }
} catch { Write-Output "Listener inspection failed: $_"; $failed = $true }
Write-Output '=== Processes with System.Web loaded ==='
Write-Output 'Native module enumeration can miss managed System.Web assemblies; no match does not establish absence.'
try {
  foreach ($p in Get-Process -ErrorAction Stop) {
    try {
      $modules = @($p.Modules | Where-Object { $_.ModuleName -ieq 'System.Web.dll' })
      foreach ($m in $modules) { [PSCustomObject]@{ ProcessName = $p.ProcessName; ProcessId = $p.Id; ModulePath = $m.FileName; ModuleVersion = $m.FileVersionInfo.FileVersion } }
    } catch { Write-Output "Could not inspect modules for PID $($p.Id): $($_.Exception.Message)"; $failed = $true }
  }
} catch { Write-Output "Process enumeration failed: $_"; $failed = $true }
Write-Output '=== Installed software inventory ==='
Write-Output 'Machine-wide uninstall registry only; per-user installs are excluded.'
$paths = @('HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*')
foreach ($path in $paths) {
  try { Get-ItemProperty $path -ErrorAction Stop | Where-Object { $_.DisplayName } | Select-Object DisplayName, DisplayVersion, Publisher } catch { Write-Output "Software registry inspection failed: $_"; $failed = $true }
}
Write-Output 'Scope limits: point-in-time listeners and loaded modules do not exclude dormant applications, access-denied processes, other hosting, network exposure or compromise. This does not prove patch status.'
if ($failed) { exit 1 }
exit 0