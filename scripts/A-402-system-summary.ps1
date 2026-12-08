# Read-only: prints Windows version, uptime and free disk space. Changes nothing.
$ErrorActionPreference = 'Stop'
$os = Get-CimInstance Win32_OperatingSystem
$up = (Get-Date) - $os.LastBootUpTime
Write-Output "Windows:    $($os.Caption) $($os.Version)"
Write-Output ("Uptime:     {0} days {1} hours" -f $up.Days, $up.Hours)
Get-CimInstance Win32_LogicalDisk -Filter 'DriveType=3' | ForEach-Object {
    Write-Output ("Disk {0}    {1:N1} GB free of {2:N1} GB" -f $_.DeviceID, ($_.FreeSpace / 1GB), ($_.Size / 1GB))
}
Write-Output "PowerShell: $($PSVersionTable.PSVersion), 64-bit: $([Environment]::Is64BitProcess)"
exit 0
