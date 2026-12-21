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
