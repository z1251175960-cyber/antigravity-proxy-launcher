# Fix ambiguous diagnostic endpoint authorities before URI normalization

Scenario 'Require an explicit port to contain digits rather than accepting an empty colon' {
    Reject { ConvertTo-DiagnosticEndpoint 'https://private-fixture.test:/' } 'HTTPS'
    Reject { ConvertTo-DiagnosticEndpoint 'https://[::1]:/' } 'HTTPS'
}
