$ErrorActionPreference = 'Stop'
try {
    $cfg = @(Get-NetIPConfiguration | Where-Object { $_.IPv4DefaultGateway -and $_.NetAdapter.Status -eq 'Up' })
    if ($cfg.Count -ne 1) { throw 'Expected one active default gateway interface.' }
    $addr = @($cfg[0].IPv4Address | Where-Object { $_.PrefixLength -eq 24 -and $_.IPAddress -match '^(10\.|192\.168\.|172\.(1[6-9]|2[0-9]|3[01])\.)' })
    if ($addr.Count -ne 1) { throw 'Expected one private IPv4 /24 on selected interface.' }
    $source = $addr[0].IPAddress
    $prefix = ($source -split '\.')[0..2] -join '.'
    $route = @(Get-NetRoute -InterfaceIndex $cfg[0].InterfaceIndex -AddressFamily IPv4 | Where-Object { $_.DestinationPrefix -eq "$prefix.0/24" -and $_.NextHop -eq '0.0.0.0' })
    if ($route.Count -ne 1) { throw 'A unique directly connected /24 route was not found.' }
    Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;
public static class NeighborProbe {
    [DllImport("iphlpapi.dll", ExactSpelling=true)]
    public static extern int SendARP(uint destination, uint source, byte[] mac, ref int length);
}
'@
    $src = [BitConverter]::ToUInt32(([System.Net.IPAddress]::Parse($source)).GetAddressBytes(), 0)
    Write-Output "Source: $source/24 on $($cfg[0].InterfaceAlias). Probing the local subnet only."
    $errors = 0
    for ($i = 1; $i -le 254; $i++) {
        $target = "$prefix.$i"
        if ($target -eq $source) { continue }
        try {
            $dst = [BitConverter]::ToUInt32(([System.Net.IPAddress]::Parse($target)).GetAddressBytes(), 0)
            $mac = New-Object byte[] 6
            $length = 6
            $code = [NeighborProbe]::SendARP($dst, $src, $mac, [ref]$length)
            if ($code -eq 0) { Write-Output ("ARP result (may be cached): {0} {1}" -f $target, (($mac | ForEach-Object { $_.ToString('X2') }) -join '-')) }
            elseif ($code -eq 67 -or $code -eq 1168) { Write-Output "No ARP result: $target (code $code)" }
            else { Write-Output "ARP error: $target (code $code)"; $errors++ }
        } catch { Write-Output "ARP exception: $target : $($_.Exception.Message)"; $errors++ }
        finally { Start-Sleep -Milliseconds 250 }
    }
    Write-Output 'No ARP result does not prove absence. MAC vendor alone does not establish identity.'
    if ($errors -gt 0) { Write-Output "Probe errors: $errors"; exit 1 }
    exit 0
} catch { Write-Output "Discovery stopped: $($_.Exception.Message)"; exit 1 }