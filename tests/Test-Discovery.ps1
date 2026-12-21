[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts\ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'TestSupport.ps1')

foreach ($line in '', '  ', 'TCP 127.0.0.1:124 0.0.0.0:0 LISTENING 9999999999',
    'TCP 127.0.0.1:124 0.0.0.0:0 LISTENING 0','TCP [::1]:65536 [::]:0 LISTENING 5',
    'TCP not-an-ip:80 0.0.0.0:0 LISTENING 45', 'TCP [::1:80 [::]:0 LISTENING 32') {
    Assert ($null -eq (ConvertFrom-NetstatListenerLine -Line $line)) 'ignore empty, invalid and overflowing netstat rows'
}
Assert ((ConvertTo-LocalListenerAddress '::ffff:127.0.0.1') -eq '127.0.0.1') 'mapped IPv4 normalization'
Assert ($null -eq (ConvertTo-LocalListenerAddress '192.0.2.1')) 'non-loopback addresses do not become local candidates'
Assert ($null -eq (ConvertFrom-WindowsProxyServerEntry 'ftp=127.0.0.1:80')) 'unknown Windows proxy keys are ignored'
Assert ($null -eq (ConvertFrom-WindowsProxyServerEntry "127.0.0.1:80`n")) 'reject control characters before trimming'

# Check the actual owner PID on an OS-assigned local port. The alternate
# path is exercised even when Get-NetTCPConnection is installed and working.
& {
    $listener = [Net.Sockets.TcpListener]::new([Net.IPAddress]::Loopback, 0)
    try {
        $listener.Start()
        $port = $listener.LocalEndpoint.Port
        $rows = @(Get-LocalTcpListeners -LocalPort $port)
        Assert (@($rows | Where-Object { $_.OwningProcess -eq $PID -and $_.LocalAddress -eq '127.0.0.1' }).Count -eq 1) 'listener API identifies the fixture owner'
        function Get-NetTCPConnection { throw 'Exercise netstat fallback.' }
        $rows = @(Get-LocalTcpListeners -LocalPort $port)
        Assert (@($rows | Where-Object { $_.OwningProcess -eq $PID -and $_.LocalAddress -eq '127.0.0.1' }).Count -eq 1) 'netstat fallback identifies the same fixture owner'
    } finally { $listener.Stop() }
}

function New-Row([string]$Address, [int]$Owner, [int]$Port = 18081) {
    [pscustomobject]@{ LocalAddress = $Address; LocalPort = $Port; OwningProcess = $Owner }
}
& {
    function Get-LocalTcpListeners([int]$LocalPort) { $rows | Where-Object { $_.LocalPort -eq $LocalPort } }
    function Get-Process {
        [CmdletBinding()] param([int]$Id)
        switch ($Id) {
            10 { [pscustomobject]@{ ProcessName = 'mihomo'; Path = 'C:\test\mihomo.exe' } }
            11 { [pscustomobject]@{ ProcessName = 'mihomo'; Path = $null } }
            12 { [pscustomobject]@{ ProcessName = 'mihomo'; Path = 'C:\test\other.exe' } }
            default { [pscustomobject]@{ ProcessName = 'other'; Path = 'C:\test\other.exe' } }
        }
    }
    $probes = [Collections.Generic.List[string]]::new()
    function Test-ProxyProtocol($Candidate, $TimeoutMilliseconds, $ConnectTarget) {
        $probes.Add($Candidate.Uri.Host)
        [pscustomobject]@{ Ok = $true; Code = 'ok'; Protocol = 'http'; StatusCode = 200; TransportScheme = 'http'; Detail = 'test' }
    }
    $v4 = New-ProxyCandidate 'localhost:18081' 'test'
    $v6 = New-ProxyCandidate '[::1]:18081' 'test'
    $other = New-ProxyCandidate '127.0.0.2:18081' 'test'
    $rows = @((New-Row '::1' 10), (New-Row '0.0.0.0' 10), (New-Row '127.0.0.1' 99))
    Assert ((Get-ProxyListenerValidation $v4).Reason -eq 'unrecognized_owner') 'an IPv6 or wildcard owner cannot override the exact IPv4 listener'
    $rows = @((New-Row '127.0.0.1' 10))
    Assert ((Get-ProxyListenerValidation $v6).Reason -eq 'no_listener') 'IPv4 does not prove IPv6'
    Assert ((Get-ProxyListenerValidation $other).Reason -eq 'no_listener') 'different IPv4 loopback address is not a match'
    $rows = @((New-Row '::' 10))
    Assert ((Get-ProxyListenerValidation $v4).Reason -eq 'no_listener') 'do not infer dual-stack support from an IPv6 wildcard'
    $rows = @((New-Row '::1' 10), (New-Row '::1' 11))
    Assert ((Get-ProxyListenerValidation $v6).Reason -eq 'ambiguous_owner') 'ambiguous exact owners are not trustworthy'
    $rows = @((New-Row '::1' 12))
    Assert ((Get-ProxyListenerValidation $v6).Reason -eq 'unrecognized_owner') 'readable mismatched paths fail'
    Assert ($probes.Count -eq 0) 'no handshake before ownership validation'
    $rows = @((New-Row '::' 11), (New-Row '127.0.0.1' 10))
    $accepted6 = Get-ProxyListenerValidation $v6
    Assert ($accepted6.Ok -and -not $accepted6.OwnerPathVerified -and $accepted6.OwnerReason -eq 'name_allowed_path_unavailable' -and $accepted6.ListenerCount -eq 1) 'unavailable path must not be marked verified'
    $accepted4 = Get-ProxyListenerValidation $v4
    Assert ($accepted4.Ok -and $accepted4.OwnerPathVerified -and $accepted4.ListenerCount -eq 1) 'IPv4 exact matching evidence'
    $rows = @((New-Row '::ffff:127.0.0.1' 10), (New-Row '127.0.0.1' 10))
    Assert ((Get-ProxyListenerValidation $v4).Ok -and $probes.Count -eq 3) 'duplicate records for one owner must produce a single handshake'
}

& {
    function Get-ItemProperty {
        [CmdletBinding()] param([string]$LiteralPath)
        return $registry
    }
    function Get-ProxyOwnerEvidence([int]$ProcessId) { [pscustomobject]@{ Recognized = $true; ProcessName = 'mihomo' } }
    function Get-LocalTcpListeners {
        New-Row '::1' 10 18101
        New-Row '::' 10 18102
        New-Row '0.0.0.0' 10 18103
        New-Row '127.0.0.2' 10 18104
    }
    $temp = New-LauncherTestDirectory
    $saved = @{}
    try {
        foreach ($name in 'APPDATA','HTTP_PROXY','HTTPS_PROXY','ALL_PROXY') {
            $saved[$name] = [Environment]::GetEnvironmentVariable($name, 'Process')
            [Environment]::SetEnvironmentVariable($name, $null, 'Process')
        }
        $registry = [pscustomobject]@{ ProxyEnable = 1 }
        $discovered = @(Get-ProxyCandidates)
        Assert ($discovered.Count -eq 8) 'registry missing ProxyServer and absent APPDATA are valid'
        $urls = @($discovered | ForEach-Object { Get-ProxyCandidateIdentity $_ })
        Assert ($urls -contains 'http://[::1]:18101' -and $urls -contains 'socks5://[::1]:18102') 'IPv6 listeners stay on IPv6'
        Assert ($urls -contains 'http://127.0.0.1:18103' -and $urls -contains 'http://127.0.0.2:18104') 'IPv4 listeners retain their bind addresses'
        $env:APPDATA = $temp
        $env:HTTP_PROXY = '127.0.0.1:18100'
        $registry = [pscustomobject]@{ ProxyServer = 'https=127.0.0.1:18106;http=127.0.0.1:18100' }
        $folder = Join-Path $temp 'io.github.clash-verge-rev.clash-verge-rev'
        $null = [IO.Directory]::CreateDirectory($folder)
        [IO.File]::WriteAllText((Join-Path $folder 'config.yaml'),"mixed-port: 18100 # root`r`nsocks-port: '18109'`r`nproxies:`r`n  - name: fixture`r`n    port: 18108`r`n")
        $discovered = @(Get-ProxyCandidates)
        Assert ($discovered[0].Port -eq 18100 -and $discovered[0].Sources -contains 'Windows proxy (http)' -and $discovered[0].Sources -contains 'Clash runtime: config.yaml/mixed-port') 'merge sources in discovery order'
        Assert ($discovered[1].Uri.Scheme -eq 'https' -and $discovered[1].Port -eq 18106) 'Windows entry follows environment'
        Assert ($discovered[2].Uri.Scheme -eq 'socks5' -and $discovered[2].Port -eq 18109) 'Clash root SOCKS entry'
        Assert ($discovered.Port -notcontains 18108) 'Clash nested server port is not a local listener'
    } finally {
        foreach ($name in $saved.Keys) { [Environment]::SetEnvironmentVariable($name, $saved[$name], 'Process') }
        Remove-LauncherTestDirectory $temp
    }
}
Write-Host 'Listener matching, process evidence and discovery checks passed.'
