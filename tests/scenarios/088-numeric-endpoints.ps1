# Restrict numeric host parsing to dotted decimal

Scenario 'Require four decimal components rather than a shortened pair' {
    Equal (Test-CanonicalHostNumber '192.2') $false
}

Scenario 'Reject three-component network shorthand' {
    Equal (Test-CanonicalHostNumber '192.0.2') $false
}

Scenario 'Reject ambiguous padding in an address component' {
    Equal (Test-CanonicalHostNumber '192.00.2.25') $false
}

Scenario 'Check octet bounds before constructing a URI' {
    Equal (Test-CanonicalHostNumber '192.0.2.256') $false
}

Scenario 'Reject empty octets rather than treating them as zero' {
    Equal (Test-CanonicalHostNumber '192..2.8') $false
}

Scenario 'Check the address component count before normalizing' {
    Equal (Test-CanonicalHostNumber '192.0.2.25.1') $false
}

Scenario 'Preserve addresses containing a boundary octet' {
    Equal (Test-CanonicalHostNumber '192.0.2.255') $true
}

Scenario 'Leave ordinary hostnames that start with numbers to the DNS checker' {
    Equal (Test-CanonicalHostNumber '12.edge.test') $true
}

Scenario 'Keep an explicit port with leading decimal zeroes on a valid address' {
    Equal (ConvertTo-ProxyEndpointDisplay (ConvertTo-ProxyUri '192.0.2.1:00080' -AllowRemote)) 'http://192.0.2.1:80'
}

Scenario 'Apply canonical spelling even for explicitly configured remote endpoints' {
    Reject { ConvertTo-ProxyUri 'http://192.0.2.001:8080' -AllowRemote } 'Proxy URL.*decimal'
}
