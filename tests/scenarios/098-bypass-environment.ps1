# Fix unsafe control characters in inherited bypass entries

Scenario 'Do not turn a newline-terminated wildcard into an active bypass' {
    Equal @(ConvertFrom-NoProxyValue -Values "*`n,example.test") @('example.test')
}
