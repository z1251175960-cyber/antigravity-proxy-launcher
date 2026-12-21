# Apply hostname validation to CONNECT probe destinations

Scenario 'Reject incomplete dotted decimal CONNECT targets' {
    Reject { ConvertTo-ProxyProbeTarget '192.0.2:443' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget '192.2:443' } '^ProxyProbeTarget'
}

Scenario 'Disallow padded octets for the configured target' {
    Reject { ConvertTo-ProxyProbeTarget '192.000.2.5:8000' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget '192.0.2.07:80' } '^ProxyProbeTarget'
}

Scenario 'Check the numeric range of the last component' {
    Reject { ConvertTo-ProxyProbeTarget '192.0.2.256:999' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget '192.0.2.1000:999' } '^ProxyProbeTarget'
}

Scenario 'Require ordinary DNS label edges for the target' {
    Reject { ConvertTo-ProxyProbeTarget '-a.example:443' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget 'test-.example:443' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget 'name.-edge:443' } '^ProxyProbeTarget'
}

Scenario 'Check target lengths before building a request' {
    Reject { ConvertTo-ProxyProbeTarget 'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa.test:443' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget 'bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb.bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb.bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb.bbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbbb:443' } '^ProxyProbeTarget'
}

Scenario 'Only allow explicit ports in range' {
    Reject { ConvertTo-ProxyProbeTarget 'one.test:0' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget 'one.test:65536' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget 'one.test' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget 'one.test:' } '^ProxyProbeTarget'
}

Scenario 'Require complete bracketed IPv6 destinations' {
    Reject { ConvertTo-ProxyProbeTarget '::1:443' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget '[2001:db8:::]:80' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget '[fe80::1%4]:80' } '^ProxyProbeTarget'
}

Scenario 'Reject path and query components in a host and port pair' {
    Reject { ConvertTo-ProxyProbeTarget 'a.test:80/path' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget 'a.test:80#fragment' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget 'a.test:80?key' } '^ProxyProbeTarget'
}

Scenario 'Normalize DNS case and decimal target ports without changing rooted names' {
    Equal (ConvertTo-ProxyProbeTarget ' EXAMPLE.TEST.:00443 ') 'example.test.:443'
    Equal (ConvertTo-ProxyProbeTarget '192.0.2.1:00001') '192.0.2.1:1'
}

Scenario 'Render compressed IPv6 targets with their brackets and explicit port' {
    Equal (ConvertTo-ProxyProbeTarget '[2001:DB8:0:0:0:0:0:9]:65535') '[2001:db8::9]:65535'
    Equal (ConvertTo-ProxyProbeTarget '[::1]:00080') '[::1]:80'
}
