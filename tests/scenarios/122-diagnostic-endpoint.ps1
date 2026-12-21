# Fix ambiguous diagnostic endpoint authorities before URI normalization

Scenario 'Require an explicit port to contain digits rather than accepting an empty colon' {
    Reject { ConvertTo-DiagnosticEndpoint 'https://private-fixture.test:/' } 'HTTPS'
    Reject { ConvertTo-DiagnosticEndpoint 'https://[::1]:/' } 'HTTPS'
}

Scenario 'Disallow shortened numeric authorities before URI normalization' {
    Reject { ConvertTo-DiagnosticEndpoint 'https://127.1/' } 'HTTPS'
    Reject { ConvertTo-DiagnosticEndpoint 'https://127.00.0.1/path' } 'HTTPS'
}
