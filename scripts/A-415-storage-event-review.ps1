$ErrorActionPreference = 'Stop'
try {
    $end = Get-Date
    $start = $end.AddDays(-7)
    Write-Output ('Review window, server local time: {0} to {1}' -f $start.ToString('s'), $end.ToString('s'))
    Write-Output ('Server time zone: ' + [System.TimeZoneInfo]::Local.Id)
    $oldest = Get-WinEvent -LogName System -Oldest -MaxEvents 1 -ErrorAction Stop
    Write-Output ('Oldest retained System event: ' + $oldest.TimeCreated.ToString('s'))
    Write-Output 'Selected System providers or IDs only; other logs and events are not reviewed. Raw event data, not rendered messages.'
    $query = '*[System[TimeCreated[timediff(@SystemTime) <= 604800000]]]'
    $raw = & wevtutil.exe qe System /q:$query /f:xml /rd:true 2>&1
    if ($LASTEXITCODE -ne 0) { throw ('Event query failed: ' + ($raw -join ' ')) }
    $doc = New-Object System.Xml.XmlDocument
    $doc.LoadXml('<Events>' + ($raw -join "`n") + '</Events>')
    $count = 0
    foreach ($event in $doc.DocumentElement.ChildNodes) {
        if ($event.LocalName -ne 'Event') { continue }
        $system = $event.SelectSingleNode("*[local-name()='System']")
        $provider = $system.SelectSingleNode("*[local-name()='Provider']").GetAttribute('Name')
        $id = [int]$system.SelectSingleNode("*[local-name()='EventID']").InnerText
        if ($provider -match 'disk|storport|stornvme|storahci|percsas|ntfs|volmgr|bugcheck|kernel-power|whea|dell|server administrator' -or $id -in @(41,55,1001,1074,129,153,161,6005,6006,6008)) {
            $count++
            $time = $system.SelectSingleNode("*[local-name()='TimeCreated']").GetAttribute('SystemTime')
            $data = $event.SelectSingleNode("*[local-name()='EventData' or local-name()='UserData']")
            $text = if ($null -ne $data) { ($data.InnerText -replace '[\r\n]+', ' ') } else { '(no event data)' }
            Write-Output ('{0} UTC | {1} | ID {2} | {3}' -f $time, $provider, $id, $text)
        }
    }
    Write-Output ('Matching events: ' + $count)
    Write-Output 'Review completed. No matches do not rule out all errors.'
    exit 0
} catch {
    Write-Output ('Unable to complete event review: ' + $_.Exception.Message)
    exit 1
}