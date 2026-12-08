$ErrorActionPreference = 'Stop'
try {
    $root = Join-Path $env:ProgramW6432 'ControlOne Agent'
    if (-not (Test-Path -LiteralPath $root)) { Write-Output 'Installation directory absent.'; exit 0 }
    $item = Get-Item -LiteralPath $root -Force
    if ($item.Attributes -band [IO.FileAttributes]::ReparsePoint) { Write-Output 'Directory is a reparse point; not traversing.'; exit 1 }
    Write-Output 'Remaining directory contents:'
    $items = Get-ChildItem -LiteralPath $root -Force
    foreach ($entry in $items) {
        Write-Output ('{0} | directory={1} | reparse={2} | bytes={3}' -f $entry.Name, $entry.PSIsContainer, [bool]($entry.Attributes -band [IO.FileAttributes]::ReparsePoint), $entry.Length)
    }
    if (@($items).Count -eq 0) { Write-Output 'Directory is empty.' }
    Write-Output 'Only immediate contents inspected; no files changed.'
    exit 0
} catch { Write-Output ('Inspection failed: ' + $_.Exception.Message); exit 1 }