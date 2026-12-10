$ErrorActionPreference = 'Stop'
try {
  $profiles = Get-CimInstance -ClassName Win32_UserProfile | Where-Object { -not $_.Special }
  foreach ($p in $profiles) {
    $account = 'UNRESOLVED'
    try {
      $sid = $p.SID
      $matches = @(Get-CimInstance -ClassName Win32_UserAccount -Filter "SID='$sid'" -ErrorAction Stop)
      if ($matches.Count -eq 1) { $account = '{0}\{1}' -f $matches[0].Domain, $matches[0].Name }
    } catch { $account = 'UNRESOLVED (lookup failed)' }
    Write-Output ('SID={0}; Account={1}; Path={2}; Loaded={3}; FolderExistence=UNKNOWN (not checked)' -f $p.SID, $account, $p.LocalPath, $p.Loaded)
  }
} catch { Write-Error $_; exit 1 }