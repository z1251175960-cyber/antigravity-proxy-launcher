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
