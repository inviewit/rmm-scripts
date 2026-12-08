$ErrorActionPreference = 'Stop'
try {
    $end = Get-Date
    $start = $end.AddDays(-7)
    Write-Output ('Review window, server local time: {0} to {1}' -f $start.ToString('s'), $end.ToString('s'))
    Write-Output ('Server time zone: ' + [System.TimeZoneInfo]::Local.Id)
    $oldest = Get-WinEvent -LogName System -Oldest -MaxEvents 1 -ErrorAction Stop
    Write-Output ('Oldest retained System event, server local time: ' + $oldest.TimeCreated.ToString('s'))
    Write-Output 'Selected storage, filesystem, hardware and restart/crash providers or event IDs at all levels including informational. Other logs and unselected providers/IDs are not reviewed.'
    try {
        $all = @(Get-WinEvent -FilterHashtable @{LogName='System'; StartTime=$start; EndTime=$end} -ErrorAction Stop)
    } catch {
        if ($_.FullyQualifiedErrorId -match 'NoMatchingEventsFound') { $all = @() } else { throw }
    }
    $events = @($all | Where-Object { $_.ProviderName -match 'disk|storport|stornvme|storahci|percsas|ntfs|volmgr|bugcheck|kernel-power|whea|dell|server administrator' -or $_.Id -in @(41,55,1001,1074,129,153,161,6005,6006,6008) })
    Write-Output ('Matching events: ' + $events.Count)
    foreach ($event in $events) {
        $message = ($event.Message -replace '[\r\n]+', ' ')
        Write-Output ('{0} | {1} | ID {2} | {3} | {4}' -f $event.TimeCreated.ToString('s'), $event.ProviderName, $event.Id, $event.LevelDisplayName, $message)
    }
    Write-Output 'Read-only selected System event review completed. No matches do not rule out all errors.'
    exit 0
} catch {
    Write-Output ('Unable to complete event review: ' + $_.Exception.Message)
    exit 1
}