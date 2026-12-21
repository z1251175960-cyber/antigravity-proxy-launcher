# Apply hostname validation to CONNECT probe destinations

Scenario 'Reject incomplete dotted decimal CONNECT targets' {
    Reject { ConvertTo-ProxyProbeTarget '192.0.2:443' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget '192.2:443' } '^ProxyProbeTarget'
}

Scenario 'Disallow padded octets for the configured target' {
    Reject { ConvertTo-ProxyProbeTarget '192.000.2.5:8000' } '^ProxyProbeTarget'
    Reject { ConvertTo-ProxyProbeTarget '192.0.2.07:80' } '^ProxyProbeTarget'
}
