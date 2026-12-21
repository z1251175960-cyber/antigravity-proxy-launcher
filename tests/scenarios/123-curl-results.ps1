# Explain curl failures without publishing stderr or response bodies

function Check-Curl([Nullable[int]]$ExitStatus,[string]$Expected) {
    $r = New-DiagnosticEndpointResult proxy '200' $ExitStatus
    Equal $r.ok $false
    Equal $r.code $Expected
    Equal $r.httpStatus '200'
    Equal $r.curlExitCode $ExitStatus
}

Scenario 'Differentiate a successful transfer from absent or malformed HTTP evidence' {
    foreach ($code in '200','302','404','500') {
        $r = New-DiagnosticEndpointResult direct $code 0
        Equal $r.code 'http_response'
        Equal $r.ok $true
    }
    foreach ($code in '000','600','private-fixture','200 403') {
        Equal (New-DiagnosticEndpointResult direct $code 0).code 'no_http_status'
    }
}

Scenario 'Explain unsupported protocol, curl initialization and URL format errors' {
    Check-Curl 1 'unsupported_protocol'
    Check-Curl 2 'client_initialization'
    Check-Curl 3 'invalid_url'
}

Scenario 'Distinguish a failed proxy lookup from destination DNS resolution' {
    Check-Curl 5 'proxy_dns_failed'
    Check-Curl 6 'endpoint_dns_failed'
}

Scenario 'Separate a connection failure from an empty HTTP reply' {
    Check-Curl 7 'connect_failed'
    Check-Curl 52 'empty_reply'
}

Scenario 'Use transport completion rather than a partial HTTP response as success' {
    Check-Curl 18 'partial_transfer'
    Check-Curl 23 'client_write_error'
    Check-Curl 26 'client_read_error'
}

Scenario 'Differentiate curl timing out from the parent process watchdog' {
    Check-Curl 28 'request_timeout'
    Check-Curl $null 'client_timeout'
}

Scenario 'Separate TLS negotiation failures from certificate verification failures' {
    Check-Curl 35 'tls_handshake_failed'
    Check-Curl 60 'certificate_verification_failed'
    Check-Curl 77 'ca_file_error'
}

Scenario 'Report failed send and receive operations separately' {
    Check-Curl 55 'send_failed'
    Check-Curl 56 'receive_failed'
}

Scenario 'Explain proxy negotiation failures without including curl stderr' {
    Check-Curl 97 'proxy_handshake_failed'
}

Scenario 'Keep an unknown curl exit code numeric while retaining a stable category' {
    $r = New-DiagnosticEndpointResult direct 'private-fixture' 987
    Equal $r.code 'curl_failure'
    Equal $r.curlExitCode 987
    Equal $r.httpStatus ''
    Check (($r | ConvertTo-Json) -notmatch 'private-fixture')
}
