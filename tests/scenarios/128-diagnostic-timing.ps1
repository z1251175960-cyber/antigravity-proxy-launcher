# Retain other route results when the diagnostic client fails

$target = [uri]'https://example.invalid/'
function Unavailable-Route([string]$ProxyUrl='') {
    function Invoke-DiagnosticEndpoint { throw 'private-fixture' }
    Measure-DiagnosticRoute -Endpoint $target -ProxyUrl $ProxyUrl
}

Scenario 'Isolate an unavailable HTTP client from endpoint reachability verdicts' {
    $r = Unavailable-Route
    Equal $r.state 'unavailable'
    Equal $r.attempted $false
    Equal $r.code 'client_error'
    Equal $r.ok $false
}
