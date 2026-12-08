$ErrorActionPreference = 'Stop'
try {
  $target = 0
  $candidates = 0
  $views = @([Microsoft.Win32.RegistryView]::Registry32)
  if ([Environment]::Is64BitOperatingSystem) { $views += [Microsoft.Win32.RegistryView]::Registry64 }
  foreach ($view in $views) {
    foreach ($hive in @([Microsoft.Win32.RegistryHive]::LocalMachine, [Microsoft.Win32.RegistryHive]::Users)) {
      $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey($hive, $view)
      try {
        $paths = @()
        if ($hive -eq [Microsoft.Win32.RegistryHive]::LocalMachine) { $paths += 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall' }
        else {
          foreach ($sid in $base.GetSubKeyNames()) {
            if ($sid -match '^S-1-5-21-\d+-\d+-\d+-\d+$') { $paths += ($sid + '\Software\Microsoft\Windows\CurrentVersion\Uninstall') }
          }
        }
        foreach ($path in $paths) {
          $root = $base.OpenSubKey($path)
          if ($null -eq $root) { continue }
          try {
            foreach ($name in $root.GetSubKeyNames()) {
              $key = $root.OpenSubKey($name)
              if ($null -eq $key) { throw 'Could not open uninstall entry.' }
              try {
                $display = [string]$key.GetValue('DisplayName', '')
                $publisher = [string]$key.GetValue('Publisher', '')
                if ($display -match 'Control\s*One') {
                  $target++; Write-Output ("Target entry [$hive $view]: $display; publisher: $publisher")
                } elseif ($display -match 'Cytracom' -or $publisher -match 'Cytracom') {
                  $candidates++; Write-Output ("Vendor candidate, not proof of agent [$hive $view]: $display; publisher: $publisher")
                }
              } finally { $key.Dispose() }
            }
          } finally { $root.Dispose() }
        }
      } finally { $base.Dispose() }
    }
  }
  foreach ($svc in @(Get-CimInstance Win32_Service)) {
    $text = "$($svc.Name) $($svc.DisplayName) $($svc.PathName)"
    if ($text -match 'Control\s*One') { $target++; Write-Output ("Target service: $($svc.Name) $($svc.DisplayName) $($svc.State)") }
    elseif ($text -match 'Cytracom') { $candidates++; Write-Output ("Vendor service candidate, not proof of agent: $($svc.Name) $($svc.DisplayName)") }
  }
  if ([Environment]::Is64BitOperatingSystem) { $programFiles = $env:ProgramW6432 } else { $programFiles = $env:ProgramFiles }
  if ([string]::IsNullOrWhiteSpace($programFiles)) { throw 'Native Program Files path is unavailable.' }
  $dir = Join-Path $programFiles 'ControlOne Agent'
  Write-Output ("Checking known native installation directory: $dir")
  if (Test-Path -LiteralPath $dir -ErrorAction Stop) { $candidates++; Write-Output 'Known installation directory remains; inspect its contents before deciding whether it is a residual component.' }
  Write-Output "Target matches: $target; vendor or directory candidates: $candidates"
  Write-Output 'Registry coverage: machine views and currently loaded user profiles only. Directory coverage: known native Program Files location only. Unloaded profiles and other file locations were not checked.'
  if ($target -gt 0 -or $candidates -gt 0) { exit 1 }
  exit 0
} catch {
  Write-Output ('Verification failed: ' + $_.Exception.Message)
  exit 1
}