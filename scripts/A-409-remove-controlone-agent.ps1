$ErrorActionPreference = 'Stop'
try {
    $base = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall'
    $items = @(Get-ChildItem -LiteralPath $base | ForEach-Object { Get-ItemProperty -LiteralPath $_.PSPath } | Where-Object { $_.DisplayName -eq 'ControlOne Agent' -and $_.Publisher -eq 'cytracom' })
    if ($items.Count -ne 1) { throw "Expected one matching agent, found $($items.Count). No removal attempted." }
    $item = $items[0]
    $id = $item.PSChildName
    if ($id -notmatch '^\{[0-9A-Fa-f]{8}(-[0-9A-Fa-f]{4}){3}-[0-9A-Fa-f]{12}\}$' -or $item.WindowsInstaller -ne 1 -or $item.UninstallString -notmatch ('(?i)^MsiExec\.exe\s+/X' + [regex]::Escape($id) + '$')) { throw 'Uninstall registration is not the expected MSI form. No removal attempted.' }
    Write-Output "Removing $($item.DisplayName) version $($item.DisplayVersion) using its registered MSI product code; reboot suppressed."
    $p = Start-Process -FilePath "$env:SystemRoot\System32\msiexec.exe" -ArgumentList @('/x', $id, '/qn', '/norestart') -PassThru
    if (-not $p.WaitForExit(600000)) {
        Write-Output 'Installer wait timed out. Removal state is uncertain; installer may still be running. No termination or retry attempted. Independently inspect before taking further action.'
        exit 1
    }
    $p.Refresh()
    Write-Output "Windows Installer exit code: $($p.ExitCode)"
    if ($p.ExitCode -eq 3010) { Write-Output 'Removal reports reboot required; no reboot was started. Independently verify.'; exit 1 }
    if ($p.ExitCode -ne 0) { throw "Windows Installer removal failed with exit code $($p.ExitCode). Independently inspect before any retry." }
    Write-Output 'Installer reported success; independent verification is required.'
    exit 0
} catch {
    Write-Output "Error: $($_.Exception.Message)"
    exit 1
}