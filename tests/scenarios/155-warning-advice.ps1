# Pair offline warning codes with concrete remediation hints

function Advice([string]$Text) {
    $path = Join-Path $temp 'private-fixture-profile.json'
    [IO.File]::WriteAllText($path,$Text)
    $result = Get-LauncherConfigCheck -Path $path -Required
    Check (($result | ConvertTo-Json -Depth 6) -notmatch 'private-fixture')
    $result
}

Scenario 'Explain how to remove competing server assignments' {
    $r = Advice '{"ArgumentList":["--proxy-server=private-fixture","--proxy-server=a"]}'
    Equal $r.warningDetails.Count 1
    Equal $r.warningDetails[0].code 'multiple_server_switches'
    Check ($r.warningDetails[0].hint.Contains('--proxy-server'))
}

Scenario 'Recommend consolidating repeated Chromium bypass options' {
    $r = Advice '{"Arguments":"--proxy-bypass-list=one --proxy-bypass-list=two"}'
    Equal $r.warningDetails.Count 1
    Equal $r.warningDetails[0].code 'multiple_bypass_switches'
    Check ($r.warningDetails[0].hint.Contains('Combine'))
}

Scenario 'Explain why a direct switch can disagree with proxy health' {
    $r = Advice '{"Arguments":"--no-proxy-server"}'
    Equal $r.warningDetails.Count 1
    Equal $r.warningDetails[0].code 'direct_mode_switch'
    Check ($r.warningDetails[0].hint.Contains('--no-proxy-server'))
}

Scenario 'Explain the PAC conflict without returning the PAC URL' {
    $r = Advice '{"ArgumentList":["--proxy-pac-url=private-fixture"]}'
    Equal $r.warningDetails.Count 1
    Equal $r.warningDetails[0].code 'pac_switch'
    Check ($r.warningDetails[0].hint.Contains('--proxy-pac-url'))
}

Scenario 'Clarify the conflict between automatic detection and explicit options' {
    $r = Advice '{"ArgumentList":["--proxy-auto-detect"]}'
    Equal $r.warningDetails.Count 1
    Equal $r.warningDetails[0].code 'auto_detect_switch'
    Check ($r.warningDetails[0].hint.Contains('automatic detection'))
}

Scenario 'Recommend the more restrictive local validation mode' {
    $r = Advice '{"AllowRemoteProxy":true}'
    Equal $r.warningDetails.Count 1
    Equal $r.warningDetails[0].code 'remote_permission_unused'
    Check ($r.warningDetails[0].hint.Contains('AllowRemoteProxy'))
}

Scenario 'Explain how to reactivate a bypass list in the file' {
    $r = Advice '{"UseChromiumProxy":false,"ChromiumBypassList":"private-fixture"}'
    Equal $r.warningDetails.Count 1
    Equal $r.warningDetails[0].code 'inactive_bypass_list'
    Check ($r.warningDetails[0].hint.Contains('UseChromiumProxy'))
}

Scenario 'Explain the precedence of an explicit bypass argument' {
    $r = Advice '{"Arguments":"--proxy-bypass-list=private-fixture","ChromiumBypassList":"other"}'
    Equal $r.warningDetails.Count 1
    Equal $r.warningDetails[0].code 'file_bypass_overridden'
    Check ($r.warningDetails[0].hint.Contains('ChromiumBypassList'))
}

Scenario 'Identify the child environment setting behind a wildcard bypass' {
    $r = Advice '{"AdditionalNoProxy":"private-fixture,*"}'
    Equal $r.warningDetails.Count 1
    Equal $r.warningDetails[0].code 'additional_bypass_all'
    Check ($r.warningDetails[0].hint.Contains('AdditionalNoProxy'))
}

Scenario 'Return aligned hints for combined warnings and an empty list on invalid input' {
    $r = Advice '{"Arguments":"--no-proxy-server --proxy-auto-detect","AdditionalNoProxy":"*"}'
    Equal @($r.warningDetails | ForEach-Object { $_.code }) $r.warningCodes
    Equal $r.warningDetails.Count 3
    Equal (Advice '{}').warningDetails @()
    Equal (Advice '{"private-fixture":true}').warningDetails @()
    Check ((Get-LauncherWarningAdvice 'private-fixture') -notmatch 'private-fixture')
}
