# Fix unsafe control characters in inherited bypass entries

Scenario 'Do not turn a newline-terminated wildcard into an active bypass' {
    Equal @(ConvertFrom-NoProxyValue -Values "*`n,example.test") @('example.test')
}

Scenario 'Skip an embedded NUL without dropping adjacent usable tokens' {
    Equal @(ConvertFrom-NoProxyValue -Values ('a;broken'+[char]0+'word;b')) @('a', 'b')
}

Scenario 'Allow tab padding while excluding tabs inside a hostname' {
    Equal @(ConvertFrom-NoProxyValue -Values "`tapp.test`t;no`ttest") @('app.test')
}

Scenario 'Filter Unicode line separators before Trim can discard them' {
    Equal @(ConvertFrom-NoProxyValue -Values ('safe.test;'+[char]0x2028+'line;other'+[char]0x2029)) @('safe.test')
}

Scenario 'Ignore an empty input set and strings with separators only' {
    Equal @(ConvertFrom-NoProxyValue -Values @($null,'',' ;, ;')) @()
}

Scenario 'Preserve scoped hosts, network masks and IPv6 without parsing them as URLs' {
    Equal @(ConvertFrom-NoProxyValue -Values @('a.test:8080','192.0.2.0/24;[::1]:443;::1')) @('a.test:8080', '192.0.2.0/24', '[::1]:443', '::1')
}

Scenario 'Retain the original order and case before the deterministic merge' {
    Equal @(ConvertFrom-NoProxyValue -Values @('one;TWO','ONE,two')) @('one', 'TWO', 'ONE', 'two')
}

Scenario 'Translate the Windows local marker only for registry data' {
    Equal @(ConvertFrom-WindowsProxyOverride '<LoCaL>,*.example.test') @('localhost','*.example.test')
    Equal @(ConvertFrom-NoProxyValue @('<local>')) @('<local>')
}

Scenario 'Keep inherited settings usable if the Windows registry cannot be read' {
    function Get-ItemProperty { throw 'private-fixture access denied' }
    Equal @(Get-WindowsProxyBypassValue) @()
    Check ((Get-ProcessNoProxyValue) -split ',' -contains '127.0.0.1')
}

Scenario 'Reject a non-string registry override rather than joining arbitrary values' {
    function Get-ItemProperty { [pscustomobject]@{ ProxyOverride = @('private-fixture','*') } }
    Equal @(Get-WindowsProxyBypassValue) @()
}
