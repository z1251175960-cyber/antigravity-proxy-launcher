# Detect oversized merged NO_PROXY values without truncating bypass rules

function Oversized-WindowsRules { 'private-fixture.' + ('a'*32767) }

Scenario 'Measure a single environment value independently of the overall environment block' {
    $b = Get-LauncherNoProxyBudget @('localhost','::1')
    Equal $b.units 13
    Equal $b.limit 32766
    Equal $b.fits $true
}

Scenario 'Treat no tokens as zero units without a negative separator adjustment' {
    $b = Get-LauncherNoProxyBudget @()
    Equal $b.units 0
    Equal $b.fits $true
}

Scenario 'Include exactly one separator between successive entries at the policy boundary' {
    $b = Get-LauncherNoProxyBudget @(('a'*32764),'b')
    Equal $b.units 32766
    Equal $b.fits $true
    Equal (Get-LauncherNoProxyBudget @(('a'*32764),'bb')).fits $false
}

Scenario 'Count non-BMP characters as UTF-16 pairs in inherited names' {
    $emoji = [char]::ConvertFromUtf32(0x1f4ce)
    Equal (Get-LauncherNoProxyBudget @($emoji,'x')).units 4
}

Scenario 'Report the length of the actual normalized process value including inherited settings' {
    function Get-WindowsProxyBypassValue { 'office.test','office.test' }
    $value = Get-ProcessNoProxyValue -AdditionalNoProxy 'other.test,office.test'
    $summary = Get-ProcessNoProxyValue -AsSummary -AdditionalNoProxy 'other.test,office.test'
    Equal $summary.valueUnits $value.Length
    Equal $summary.withinLimit $true
    Equal $summary.windowsCount 1
}

Scenario 'Avoid charging the merged budget twice for the same host rule' {
    function Get-WindowsProxyBypassValue { 'LOCALHOST','localhost','::1' }
    $a = Get-ProcessNoProxyValue -AsSummary
    $b = Get-ProcessNoProxyValue -AsSummary -AdditionalNoProxy 'localhost,::1,127.0.0.1'
    Equal $a.valueUnits $b.valueUnits
    Equal $a.count $b.count
}

Scenario 'Return counts rather than oversized private contents on the diagnostic path' {
    function Get-WindowsProxyBypassValue { Oversized-WindowsRules }
    $s = Get-ProcessNoProxyValue -AsSummary
    Equal $s.withinLimit $false
    Equal $s.valueLimit 32766
    Check ($s.valueUnits -gt $s.valueLimit)
    Check (($s | ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Require a complete value or fail with a stable environment error code' {
    function Get-WindowsProxyBypassValue { Oversized-WindowsRules }
    Reject { Get-ProcessNoProxyValue } '^Merged NO_PROXY'
    $message = $null
    try { $null = Get-ProcessNoProxyValue } catch { $message = $_.Exception.Message }
    Equal (Get-LauncherErrorCode $message) 'no_proxy_too_long'
}

Scenario 'Stop process preparation without editing the parent when the merged rules are over budget' {
    function Get-WindowsProxyBypassValue { Oversized-WindowsRules }
    $before = [Environment]::GetEnvironmentVariable('NO_PROXY','Process')
    Reject { New-AntigravityStartInfo -AppPath 'D:\Antigravity.exe' -ProxyUrl 'http://localhost:8080' } '^Merged NO_PROXY'
    Equal ([Environment]::GetEnvironmentVariable('NO_PROXY','Process')) $before
}

Scenario 'Apply the cap after deduplication rather than to the sum of registry fragments' {
    function Get-WindowsProxyBypassValue { @('repeated.test') * 2600 }
    $r = Get-ProcessNoProxyValue -AsSummary
    Equal $r.windowsCount 1
    Equal $r.withinLimit $true
    Equal $r.valueUnits (Get-ProcessNoProxyValue).Length
}
