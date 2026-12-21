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
