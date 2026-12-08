$ErrorActionPreference = 'Stop'
$roots = @('Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*', 'Registry::HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*')
$users = Get-ChildItem Registry::HKEY_USERS | Where-Object { $_.PSChildName -match '^S-1-5-21-\d+-\d+-\d+-\d+$' }
foreach ($user in $users) {
    $roots += "Registry::$($user.Name)\Software\Microsoft\Windows\CurrentVersion\Uninstall\*"
}
$found = @(foreach ($root in $roots) {
    Get-ItemProperty -Path $root -ErrorAction SilentlyContinue | Where-Object { $_.DisplayName -match 'Cytracom' } | Select-Object DisplayName, DisplayVersion, Publisher, UninstallString, QuietUninstallString, PSPath
})
if ($found.Count -eq 0) { Write-Output 'No matching uninstall entries in machine or loaded user profiles.' } else { $found | Format-List | Out-String | Write-Output }
Write-Output 'Read-only inspection complete.'
exit 0