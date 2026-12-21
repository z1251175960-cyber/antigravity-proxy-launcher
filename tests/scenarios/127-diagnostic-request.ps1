# Offer HEAD diagnostics alongside synthetic POST and verify curl request construction

function Curl-Tokens([string]$Method='Post',[string]$ProxyUrl='') {
    $list = @(New-DiagnosticCurlArguments -Method $Method -ProxyUrl $ProxyUrl -TimeoutSeconds 7)
    $text = Join-WindowsCommandLineArguments $list
    $roundTrip = @(Split-WindowsArgumentText $text)
    Check ($roundTrip.Count -eq $list.Count)
    $roundTrip
}

Scenario 'Use the dedicated curl HEAD switch with no synthetic request body' {
    $t = @(Curl-Tokens Head)
    Check ($t -ccontains '--head' -and $t -notcontains '--data' -and $t -notcontains '--request')
    Equal $t[0] '-q'
}

Scenario 'Keep the synthetic POST payload stable and free of user data' {
    $t = @(Curl-Tokens)
    Equal $t[([array]::IndexOf($t,'--request')+1)] 'POST'
    Equal $t[([array]::IndexOf($t,'--data')+1)] 'x=1'
    Check ($t -notcontains '--head')
}

Scenario 'Pass an actual empty proxy argument for a direct request' {
    $t = @(Curl-Tokens)
    Equal $t[([array]::IndexOf($t,'--proxy')+1)] ''
    Equal $t[([array]::IndexOf($t,'--noproxy')+1)] '*'
}

Scenario 'Clear inherited bypass rules for an explicit IPv6 proxy' {
    $t = @(Curl-Tokens Head 'http://[::1]:8080')
    Equal $t[([array]::IndexOf($t,'--noproxy')+1)] ''
    Equal $t[([array]::IndexOf($t,'--proxy')+1)] 'http://[::1]:8080'
}

Scenario 'Limit both methods to HTTPS without implicit redirects or a curl config file' {
    foreach ($m in 'Head','Post') {
        $t = @(Curl-Tokens $m)
        Equal $t[([array]::IndexOf($t,'--proto')+1)] '=https'
        Equal $t[([array]::IndexOf($t,'--max-time')+1)] '7'
        Equal $t[-2..-1] @('--config','-')
        Check ($t -notcontains '--location' -and $t -notcontains '--insecure')
    }
}

Scenario 'Omit fragments while preserving query encoding in the private stdin payload' {
    $b = ConvertTo-CurlRequestBytes ([uri]'https://example.test/path?text=a%20b#private-fixture')
    Check ($b -is [byte[]])
    Equal $b[0] ([byte]117)
    Equal ([Text.Encoding]::UTF8.GetString($b)) ('url = "https://example.test/path?text=a%20b"'+[char]10)
}

Scenario 'Recheck callers that supply a Uri object directly to the request builder' {
    Reject { ConvertTo-CurlRequestBytes ([uri]'http://example.test/private-fixture') } 'HTTPS'
    Reject { ConvertTo-CurlRequestBytes ([uri]'https://private-fixture@example.test') } 'HTTPS'
    Reject { New-DiagnosticCurlArguments -ProxyUrl 'http://private-fixture@localhost:80' } 'credentials'
}

Scenario 'Keep a percent-encoded line break inside a single curl configuration directive' {
    $b = ConvertTo-CurlRequestBytes ([uri]'https://localhost/a%0Ab?q=%22')
    $s = [Text.Encoding]::UTF8.GetString($b)
    Equal ($s -split "`n").Count 2
    Check ($s -match '%0A' -and $s -match '%22')
}

Scenario 'Validate request methods before invoking curl or discovering a proxy' {
    $cmd = Join-Path $root 'scripts\diagnose.ps1'
    Reject { & $cmd -Method Unexpected -Route Proxy -Proxy invalid } 'Method'
    $r = & $cmd -Method Head -Route Proxy -Proxy invalid -SkipProcessCheck -AsJson | ConvertFrom-Json
    Equal $r.requestMethod 'HEAD'
}

Scenario 'Exercise HEAD through the real Windows client without sending external traffic' {
    $t = Start-LoopbackFixture -Scheme https
    try {
        $r = Invoke-DiagnosticEndpoint -Endpoint $t.Candidate.Uri -Method Head -TimeoutSeconds 3
        Equal $r.attempted $true
        Equal $r.ok $false
        Equal $t.Requests.Count 1
    } finally { Stop-LoopbackFixture $t }
}
