$ErrorActionPreference = 'Stop'
$pattern = 'Cytracom|ControlOne|Control One'
$count = 0
function Inspect-Uninstall($base, $path, $label) {
  $key = $base.OpenSubKey($path)
  if ($null -eq $key) { Write-Output "Absent uninstall key: $label"; return }
  try {
    foreach ($name in $key.GetSubKeyNames()) {
      $item = $key.OpenSubKey($name)
      if ($null -eq $item) { throw "Unable to open enumerated registry key: $label\$name" }
      try {
        $display = [string]$item.GetValue('DisplayName')
        $publisher = [string]$item.GetValue('Publisher')
        if ($display -match $pattern -or $publisher -match 'Cytracom') {
          $script:count++
          [pscustomobject]@{ Scope=$label; Key=$name; Name=$display; Version=$item.GetValue('DisplayVersion'); Publisher=$publisher; UninstallString=$item.GetValue('UninstallString'); QuietUninstallString=$item.GetValue('QuietUninstallString') } | ConvertTo-Json -Compress
        }
      } finally { $item.Dispose() }
    }
  } finally { $key.Dispose() }
}
try {
  $path = 'SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'
  foreach ($view in @([Microsoft.Win32.RegistryView]::Registry64, [Microsoft.Win32.RegistryView]::Registry32)) {
    $base = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, $view)
    try { Inspect-Uninstall $base $path "Machine $view" } finally { $base.Dispose() }
  }
  $users = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::Users, [Microsoft.Win32.RegistryView]::Default)
  try {
    foreach ($sid in $users.GetSubKeyNames()) {
      if ($sid -match '^S-1-5-21-(\d+-){3}\d+$') {
        Inspect-Uninstall $users "$sid\$path" "Loaded user $sid"
        Inspect-Uninstall $users "$sid\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall" "Loaded user 32-bit $sid"
      }
    }
  } finally { $users.Dispose() }
  if ($count -eq 0) { Write-Output 'No matching uninstall entries found.' }
  $services = @(Get-CimInstance Win32_Service | Where-Object { $_.Name -match $pattern -or $_.DisplayName -match $pattern -or $_.PathName -match $pattern })
  if ($services.Count -eq 0) { Write-Output 'No matching services found.' }
  else { $services | Select-Object Name,DisplayName,State,PathName | ConvertTo-Json -Compress }
  Write-Output 'Inspection complete; user registry entries include loaded profiles only.'
  exit 0
} catch { [Console]::Error.WriteLine("Inspection failed: $($_.Exception.Message)"); exit 1 }