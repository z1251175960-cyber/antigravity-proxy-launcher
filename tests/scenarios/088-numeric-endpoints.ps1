# Restrict numeric host parsing to dotted decimal

Scenario 'Require four decimal components rather than a shortened pair' {
    Equal (Test-CanonicalHostNumber '192.2') $false
}

Scenario 'Reject three-component network shorthand' {
    Equal (Test-CanonicalHostNumber '192.0.2') $false
}
