# Return structured input errors from the JSON diagnostic command

$cmd = Join-Path $root 'scripts\diagnose.ps1'
function Check-InputError($Raw,[int]$ExitStatus,[string]$Code) {
    $r = $Raw | ConvertFrom-Json
    Equal $ExitStatus 1
    Equal $r.resultType 'error'
    Equal $r.operation 'diagnose'
    Equal $r.errorCode $Code
    Check ("$Raw" -notmatch 'private-fixture|StackTrace|\.ps1:')
}

Scenario 'Return parseable endpoint errors instead of a stack trace on JSON requests' {
    $raw = & $cmd -AsJson -Route Proxy -Proxy invalid -EndpointUrl 'http://private-fixture.test/'
    Check-InputError $raw $LASTEXITCODE 'endpoint_invalid'
}

Scenario 'Keep user information and query text out of input diagnostics' {
    $raw = & $cmd -AsJson -Route Proxy -Proxy invalid -EndpointUrl 'https://private-fixture@localhost/?key=private-fixture'
    Check-InputError $raw $LASTEXITCODE 'endpoint_invalid'
}

Scenario 'Report a zero request timeout as a settings problem rather than endpoint latency' {
    $raw = & $cmd -AsJson -Route Proxy -Proxy invalid -RequestTimeoutSeconds 0
    Check-InputError $raw $LASTEXITCODE 'request_timeout_invalid'
}

Scenario 'Enforce the upper request time limit before opening a connection' {
    $raw = & $cmd -AsJson -Route Proxy -Proxy invalid -RequestTimeoutSeconds 61
    Check-InputError $raw $LASTEXITCODE 'request_timeout_invalid'
}

Scenario 'Classify an under-budget preflight as a proxy timeout input error' {
    $raw = & $cmd -AsJson -Route Proxy -Proxy invalid -ProxyTimeoutMilliseconds 99
    Check-InputError $raw $LASTEXITCODE 'timeout_invalid'
}

Scenario 'Classify an excessive probe timeout without calling discovery' {
    $raw = & $cmd -AsJson -Route Proxy -Proxy invalid -ProxyTimeoutMilliseconds 10001
    Check-InputError $raw $LASTEXITCODE 'timeout_invalid'
}

Scenario 'Preserve non-JSON terminating errors for interactive callers' {
    Reject { & $cmd -Route Proxy -Proxy invalid -EndpointUrl 'invalid-private-fixture' } 'HTTPS'
    Reject { & $cmd -Route Proxy -Proxy invalid -RequestTimeoutSeconds -1 } 'RequestTimeoutSeconds'
}

Scenario 'Use the same sanitized envelope for shareable error reports' {
    $raw = & $cmd -Shareable -EndpointUrl 'https://private-fixture.test:99999/a'
    Check-InputError $raw $LASTEXITCODE endpoint_invalid
}

Scenario 'Accept timeout boundary values while retaining route skip information' {
    foreach ($s in 1,60) {
        $r = & $cmd -Route Proxy -Proxy invalid -SkipProcessCheck -RequestTimeoutSeconds $s -ProxyTimeoutMilliseconds 100 -AsJson | ConvertFrom-Json
        Equal $r.requestTimeoutSeconds $s
        Equal $r.resultType 'diagnose'
        Equal $r.routeVerdict 'no_route_attempted'
    }
}

Scenario 'Preserve a valid endpoint error contract when invoked through a separate Windows shell' {
    $exe = (Get-Process -Id $PID).Path
    $raw = & $exe -NoProfile -NonInteractive -ExecutionPolicy Bypass -File $cmd -EndpointUrl 'http://private-fixture.test/' -AsJson
    Check-InputError $raw $LASTEXITCODE endpoint_invalid
}
