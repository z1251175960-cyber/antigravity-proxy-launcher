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
