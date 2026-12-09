$ErrorActionPreference = 'Continue'
$failed = $false
Write-Output '=== IIS and ASP.NET Windows features ==='
try {
  $features = Get-WindowsFeature -ErrorAction Stop | Where-Object { $_.Name -match '^(Web-Server|Web-WebServer|Web-Asp-Net|NET-Framework)' }
  $features | Select-Object Name, InstallState | Format-Table -AutoSize | Out-String | Write-Output
} catch { Write-Output "Could not read Windows features: $_"; $failed = $true }
Write-Output '=== IIS services ==='
foreach ($service in @('W3SVC', 'WAS')) {
  try { Get-Service -Name $service -ErrorAction Stop | Select-Object Name, Status, StartType | Format-Table -AutoSize | Out-String | Write-Output }
  catch { Write-Output "Could not read service ${service}: $_"; $failed = $true }
}
Write-Output '=== IIS sites and applications ==='
Write-Output 'Classic ASP.NET security settings are not inspected by this script.'
try {
  if (Get-Module -ListAvailable -Name WebAdministration) {
    Import-Module WebAdministration -ErrorAction Stop
    Get-Website -ErrorAction Stop | Select-Object Name, State, PhysicalPath, Bindings | Format-List | Out-String | Write-Output
    Get-WebApplication -ErrorAction Stop | Select-Object Path, ApplicationPool, PhysicalPath | Format-Table -AutoSize | Out-String | Write-Output
    Get-ChildItem IIS:\AppPools -ErrorAction Stop | Select-Object Name, State, managedRuntimeVersion | Format-Table -AutoSize | Out-String | Write-Output
  } else { Write-Output 'WebAdministration module unavailable; site configuration not checked.' }
} catch { Write-Output "Could not inspect IIS configuration: $_"; $failed = $true }
Write-Output '=== .NET Framework release and file version ==='
try {
  Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\NET Framework Setup\NDP\v4\Full' -ErrorAction Stop | Select-Object Release, Version | Format-List | Out-String | Write-Output
  $file = Join-Path $env:WINDIR 'Microsoft.NET\Framework64\v4.0.30319\System.Web.dll'
  if (Test-Path $file) { (Get-Item $file).VersionInfo | Select-Object FileVersion, ProductVersion | Format-List | Out-String | Write-Output } else { Write-Output 'System.Web.dll not found at expected 64-bit path.' }
} catch { Write-Output "Could not inspect .NET Framework: $_"; $failed = $true }
Write-Output '=== Installed hotfixes: up to 25 most recent only ==='
try { Get-HotFix -ErrorAction Stop | Sort-Object InstalledOn -Descending | Select-Object -First 25 HotFixID, Description, InstalledOn | Format-Table -AutoSize | Out-String | Write-Output } catch { Write-Output "Could not read hotfixes: $_"; $failed = $true }
Write-Output 'Local configuration cannot establish internet exposure or prove absence of compromise.'
if ($failed) { exit 1 }
exit 0