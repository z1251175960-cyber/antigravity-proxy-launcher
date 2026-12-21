# Validate proxy DNS labels before constructing a URI

Scenario 'Require a label before the root dot' {
    Equal (Test-LauncherHostLabels '.test') $false
}

Scenario 'Reject consecutive dots between labels' {
    Equal (Test-LauncherHostLabels 'a..test') $false
}

Scenario 'Disallow edge hyphens on the first or a later label' {
    Equal (Test-LauncherHostLabels 'bad-.test') $false
    Equal (Test-LauncherHostLabels 'name.-test') $false
}

Scenario 'Enforce the 63-character per-label boundary' {
    Equal (Test-LauncherHostLabels (('x' * 63) + '.test')) $true
    Equal (Test-LauncherHostLabels (('x' * 64) + '.test')) $false
}

Scenario 'Account for the full DNS name including separators' {
    $prefix = (('a' * 63) + '.') * 3
    Equal (Test-LauncherHostLabels ($prefix + ('b' * 61))) $true
    Equal (Test-LauncherHostLabels ($prefix + ('b' * 62))) $false
}

Scenario 'Reject service-record underscores in a destination host' {
    Reject { ConvertTo-ProxyUri 'http://_service.test:80' -AllowRemote } 'valid ASCII hostname'
}

Scenario 'Retain a final dot on an absolute DNS name' {
    Equal (ConvertTo-ProxyEndpointDisplay (ConvertTo-ProxyUri 'HTTP://EDGE.TEST.:81' -AllowRemote)) 'http://edge.test.:81'
}

Scenario 'Accept an internationalized name in ASCII form' {
    Equal (Test-LauncherHostLabels 'xn--bcher-kva.test') $true
    Equal (Test-LauncherHostLabels ('b' + [char]0xfc + 'cher.test')) $false
}

Scenario 'Allow a single enterprise DNS label with an internal hyphen' {
    Equal (Test-LauncherHostLabels 'gateway-02') $true
}

Scenario 'Keep bracketed IPv6 outside the DNS label validator' {
    Equal (ConvertTo-ProxyEndpointDisplay (ConvertTo-ProxyUri '[::1]:1080')) 'http://[::1]:1080'
}
