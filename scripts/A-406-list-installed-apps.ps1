$ErrorActionPreference = 'Stop'
$failed = $false
$subpath = 'Software\Microsoft\Windows\CurrentVersion\Uninstall'
function Read-UninstallKeys($root, $path, $scope, $view) {
    $key = $null
    try {
        $key = $root.OpenSubKey($path)
        if ($null -eq $key) { return }
        foreach ($name in $key.GetSubKeyNames()) {
            $app = $null
            try {
                $app = $key.OpenSubKey($name)
                if ($null -eq $app) { throw 'Cannot open entry' }
                $displayName = [string]$app.GetValue('DisplayName', '')
                if (-not [string]::IsNullOrWhiteSpace($displayName)) {
                    [pscustomobject]@{ Scope = $scope; View = $view; Name = $displayName; Version = [string]$app.GetValue('DisplayVersion', ''); Publisher = [string]$app.GetValue('Publisher', ''); UninstallString = [string]$app.GetValue('UninstallString', ''); QuietUninstallString = [string]$app.GetValue('QuietUninstallString', '') } | ConvertTo-Json -Compress
                }
            } catch {
                $script:failed = $true
                Write-Output "ERROR: Unable to read an application entry ($scope, $view)."
            } finally { if ($null -ne $app) { $app.Dispose() } }
        }
    } catch {
        $script:failed = $true
        Write-Output "ERROR: Unable to enumerate uninstall entries ($scope, $view)."
    } finally { if ($null -ne $key) { $key.Dispose() } }
}
foreach ($view in @([Microsoft.Win32.RegistryView]::Registry64, [Microsoft.Win32.RegistryView]::Registry32)) {
    $machine = $null
    $users = $null
    try {
        $machine = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::LocalMachine, $view)
        Read-UninstallKeys $machine $subpath 'Machine' $view.ToString()
        $users = [Microsoft.Win32.RegistryKey]::OpenBaseKey([Microsoft.Win32.RegistryHive]::Users, $view)
        foreach ($sid in $users.GetSubKeyNames()) {
            if ($sid -match '^S-1-5-21-(\d+-){3}\d+$') {
                Read-UninstallKeys $users "$sid\$subpath" 'Loaded user' $view.ToString()
            }
        }
    } catch {
        $failed = $true
        Write-Output "ERROR: Unable to access or enumerate a registry hive ($view)."
    } finally {
        if ($null -ne $machine) { $machine.Dispose() }
        if ($null -ne $users) { $users.Dispose() }
    }
}
if ($failed) { Write-Output 'Inventory incomplete due to registry access errors.'; exit 1 }
Write-Output 'Inventory complete for machine and currently loaded user profiles only; entries may appear in both views.'
exit 0