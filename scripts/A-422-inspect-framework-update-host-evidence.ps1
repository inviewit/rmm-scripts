$ErrorActionPreference = 'Continue'
$failed = $false
Write-Output '=== OS version ==='
try { Get-CimInstance Win32_OperatingSystem -ErrorAction Stop | Select-Object Caption, Version, BuildNumber | Format-List | Out-String | Write-Output } catch { Write-Output "OS lookup failed: $_"; $failed = $true }
Write-Output '=== Framework System.Web file versions ==='
foreach ($sub in @('Microsoft.NET\Framework\v4.0.30319\System.Web.dll','Microsoft.NET\Framework64\v4.0.30319\System.Web.dll')) {
  $path = Join-Path $env:windir $sub
  try { if (Test-Path -LiteralPath $path -ErrorAction Stop) { $f = Get-Item -LiteralPath $path -ErrorAction Stop; [PSCustomObject]@{Path=$f.FullName; FileVersion=$f.VersionInfo.FileVersion; ProductVersion=$f.VersionInfo.ProductVersion; Modified=$f.LastWriteTime} | Format-List | Out-String | Write-Output } else { Write-Output "File absent: $path" } } catch { Write-Output "File check failed: $path : $_"; $failed = $true }
}
Write-Output '=== Installed servicing packages mentioning framework or relevant updates ==='
Write-Output 'Package names and state are evidence only; absence of a match is not proof an update is missing.'
try { $base='HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\Packages'; $packages = @(Get-ChildItem -LiteralPath $base -ErrorAction Stop | Where-Object { $_.PSChildName -match 'NetFx|DotNet|KB513' }); foreach ($p in $packages) { try { $v=Get-ItemProperty -LiteralPath $p.PSPath -ErrorAction Stop; [PSCustomObject]@{Package=$p.PSChildName; CurrentState=$v.CurrentState} } catch { Write-Output "Package read failed: $($p.PSChildName): $_"; $failed=$true } }; if (-not $packages.Count) { Write-Output 'No matching package names found.' } } catch { Write-Output "Servicing package enumeration failed: $_"; $failed=$true }
Write-Output '=== Listener process and service details ==='
try { $ls=@(Get-NetTCPConnection -State Listen -ErrorAction Stop); foreach ($id in @($ls.OwningProcess | Sort-Object -Unique)) { try { $p=Get-CimInstance Win32_Process -Filter "ProcessId = $id" -ErrorAction Stop; if (-not $p) { Write-Output "PID $id exited before inspection"; continue }; [PSCustomObject]@{PID=$id; Name=$p.Name; Path=$p.ExecutablePath; ParentPID=$p.ParentProcessId; Ports=(($ls | Where-Object OwningProcess -eq $id | Select-Object -ExpandProperty LocalPort -Unique) -join ',')} | Format-List | Out-String | Write-Output; Get-CimInstance Win32_Service -Filter "ProcessId = $id" -ErrorAction Stop | Select-Object Name, DisplayName, State, PathName | Format-List | Out-String | Write-Output } catch { Write-Output "Listener PID $id inspection failed: $_"; $failed=$true } } } catch { Write-Output "Listener enumeration failed: $_"; $failed=$true }
Write-Output 'Point-in-time inventory does not prove which managed assemblies are loaded, internet exposure, patch applicability or absence of compromise.'
if ($failed) { exit 1 }; exit 0