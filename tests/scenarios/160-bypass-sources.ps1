# Select which existing NO_PROXY rules to inherit

function Get-InheritedNoProxyValue { 'inherited.test,shared.test,*' }
function Get-WindowsProxyBypassValue { 'windows.test','shared.test' }

Scenario 'Preserve existing behavior when the source is not specified' {
    Equal (Get-ProcessNoProxyValue) (Get-ProcessNoProxyValue -NoProxySource All)
    $s = Get-ProcessNoProxyValue -AsSummary
    Equal $s.source 'All'
    Equal $s.inheritedCount 3
    Equal $s.windowsCount 2
    Equal $s.count 7
}

Scenario 'Read only the parent process when Windows settings are disabled' {
    function Get-WindowsProxyBypassValue { throw 'unexpected registry access' }
    $s = Get-ProcessNoProxyValue -AsSummary -NoProxySource Process
    Equal $s.windowsCount 0
    Equal $s.inheritedCount 3
    Equal $s.hasWildcard $true
}

Scenario 'Ignore an inherited wildcard when only Windows rules are selected' {
    function Get-InheritedNoProxyValue { throw 'unexpected environment access' }
    $s = Get-ProcessNoProxyValue -AsSummary -NoProxySource Windows
    Equal $s.hasWildcard $false
    Equal $s.inheritedCount 0
    Equal $s.windowsCount 2
}

Scenario 'Read neither source when an isolated child environment is requested' {
    function Get-WindowsProxyBypassValue { throw 'unexpected registry access' }
    function Get-InheritedNoProxyValue { throw 'unexpected parent read' }
    $s = Get-ProcessNoProxyValue -AsSummary -NoProxySource None
    Equal $s.count 3
    Check ($s.hasLocalhost -and $s.hasLoopbackIpv4 -and $s.hasLoopbackIpv6)
}

Scenario 'Retain user additions in isolation and canonicalize duplicate loopback entries' {
    $s = Get-ProcessNoProxyValue -AsSummary -NoProxySource None -AdditionalNoProxy 'localhost,extra.test'
    Equal $s.count 4
    Equal $s.additionalCount 2
    Equal $s.hasWildcard $false
}

Scenario 'Do not confuse an explicit wildcard with one inherited from the environment' {
    $s = Get-ProcessNoProxyValue -AsSummary -NoProxySource None -AdditionalNoProxy '*'
    Equal $s.hasWildcard $true
    Equal $s.inheritedCount 0
    Equal $s.windowsCount 0
    Equal $s.count 4
}

Scenario 'Avoid emitting source labels or default policy names as bypass tokens' {
    $value = Get-ProcessNoProxyValue -NoProxySource Windows
    Check ($value -notmatch 'inherited\.test')
    Check ($value -match 'windows\.test')
    Check (($value -split ',') -notcontains 'Windows')
}

Scenario 'Allow a narrow scope to skip an oversized unused source completely' {
    function Get-InheritedNoProxyValue { 'x'*32767 }
    Equal (Get-ProcessNoProxyValue -NoProxySource All -AsSummary).withinLimit $false
    Equal (Get-ProcessNoProxyValue -NoProxySource Windows -AsSummary).withinLimit $true
}

Scenario 'Keep invalid explicit rules invalid even with all inheritance disabled' {
    Reject { Get-ProcessNoProxyValue -NoProxySource None -AdditionalNoProxy 'private-fixture value' } 'AdditionalNoProxy'
}

Scenario 'Do not cache or transfer a previous selection to subsequent calls' {
    $first = Get-ProcessNoProxyValue
    $isolated = Get-ProcessNoProxyValue -NoProxySource None
    Check ($first -ne $isolated)
    Equal (Get-ProcessNoProxyValue) $first
    Equal (Get-ProcessNoProxyValue -NoProxySource None) $isolated
}
