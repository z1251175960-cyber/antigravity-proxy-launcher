# Report broad NO_PROXY settings without listing private domains

function With-Bypass([string]$Value, [string]$Windows = '', [switch]$Text) {
    $old = [Environment]::GetEnvironmentVariable('NO_PROXY','Process')
    function Get-WindowsProxyBypassValue { ConvertFrom-WindowsProxyOverride $Windows }
    try {
        $env:NO_PROXY = $Value
        Get-ProcessNoProxyValue -AsSummary:(-not $Text)
    } finally { [Environment]::SetEnvironmentVariable('NO_PROXY',$old,'Process') }
}

Scenario 'Count loopback defaults separately from the two optional sources' {
    $r = With-Bypass ''
    Equal $r.count 3
    Equal $r.inheritedCount 0
    Equal $r.windowsCount 0
    Check ($r.hasLocalhost -and $r.hasLoopbackIpv4 -and $r.hasLoopbackIpv6)
}

Scenario 'Detect a literal inherited wildcard as a broad bypass indication' {
    $r = With-Bypass 'example.test,*,*'
    Equal $r.hasWildcard $true
    Equal $r.inheritedCount 2
    Equal $r.count 5
}

Scenario 'Avoid confusing wildcard subdomains with a universal bypass' {
    $r = With-Bypass '' '*.example.test;*.*'
    Equal $r.hasWildcard $false
    Equal $r.windowsCount 2
}

Scenario 'Deduplicate Windows and environment tokens only after reporting their own totals' {
    $r = With-Bypass 'A.test,b.test' 'B.test;C.test;<local>'
    Equal $r.count 6
    Equal $r.inheritedCount 2
    Equal $r.windowsCount 3
}

Scenario 'Keep private addresses out of the summary serialization' {
    $r = With-Bypass 'private-fixture.test' 'internal.private-fixture'
    Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
    Equal $r.count 5
}

Scenario 'Keep the merged text independent of source order and spelling' {
    $a = With-Bypass 'c.test,b.test;A.test' 'C.test;B.test' -Text
    $b = With-Bypass 'B.test;C.test' 'A.test;b.test;c.test' -Text
    Equal $a $b
    Equal ($a -split ',').Count 6
}

Scenario 'Read the registry once per summary even when values are repeated' {
    $calls = [Collections.Generic.List[int]]::new()
    function Get-WindowsProxyBypassValue { $calls.Add(1); 'example.test'; 'EXAMPLE.test' }
    $r = Get-ProcessNoProxyValue -AsSummary
    Equal $calls.Count 1
    Equal $r.windowsCount 1
}

Scenario 'Count only valid inherited entries after filtering control characters' {
    $r = With-Bypass "*,`nfoo,valid.test; ;bar`r"
    Equal $r.inheritedCount 2
    Equal $r.hasWildcard $true
}

Scenario 'Check the existing status fields against the new source summary' {
    function Get-ItemProperty { [pscustomobject]@{ProxyOverride='private-fixture.test;*'} }
    $statusPath = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
    $json = & $statusPath -SkipAppCheck -ConfigPath (Join-Path $temp 'missing.json') -AsJson
    $r = $json | ConvertFrom-Json
    Equal $r.noProxyTokenCount $r.noProxySummary.count
    Equal $r.noProxyHasLoopbackIpv6 $r.noProxySummary.hasLoopbackIpv6
    Equal $r.noProxySummary.hasWildcard $true
    Check ("$json" -notmatch 'private-fixture')
}

Scenario 'Preserve the parent environment across the summary and text paths' {
    $prior = [Environment]::GetEnvironmentVariable('NO_PROXY','Process')
    $null = Get-ProcessNoProxyValue -AsSummary
    $null = Get-ProcessNoProxyValue
    Equal ([Environment]::GetEnvironmentVariable('NO_PROXY','Process')) $prior
}
