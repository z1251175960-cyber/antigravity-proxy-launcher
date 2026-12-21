# Show which Chromium settings would be injected without printing argv

function Preview([string]$Json) {
    $file = Join-Path $temp 'preview.json'
    [IO.File]::WriteAllText($file,$Json)
    $r = Get-LauncherConfigCheck -Path $file -Required
    Check ($r.valid -and ($r | ConvertTo-Json -Depth 5) -notmatch 'private-fixture')
    $r.arguments
}

Scenario 'Share an argument plan between offline checks and real process construction' {
    $p = Preview '{}'
    Equal $p.mode 'none'
    Equal $p.count 0
    Equal $p.injectServer $true
    Equal $p.injectBypass $true
}

Scenario 'Expose an explicit empty list without reclassifying it as raw text' {
    $p = Preview '{"ArgumentList":[]}'
    Equal $p.mode 'list'
    Equal $p.count 0
    Equal $p.hasTerminator $false
}

Scenario 'Count empty argv items separately from embedded spaces in raw text' {
    $p = Preview '{"Arguments":"--title=\"private-fixture text\" \"\""}'
    Equal $p.mode 'raw'
    Equal $p.count 2
    Equal $p.serverSwitches 0
}

Scenario 'Count duplicate server options without exposing either endpoint' {
    $p = Preview '{"ArgumentList":["--proxy-server=a","--PROXY-SERVER=private-fixture"]}'
    Equal $p.serverSwitches 2
    Equal $p.injectServer $false
    Equal $p.injectBypass $true
}

Scenario 'Leave an explicit bypass alone while proposing the missing server switch' {
    $p = Preview '{"Arguments":"--proxy-bypass-list=\"private-fixture site\""}'
    Equal $p.bypassSwitches 1
    Equal $p.injectBypass $false
    Equal $p.injectServer $true
}

Scenario 'Stop switch detection at a quoted terminator but retain the full argv count' {
    $p = Preview '{"Arguments":"--proxy-server=a \"--\" --proxy-bypass-list=x"}'
    Equal $p.hasTerminator $true
    Equal $p.count 3
    Equal $p.injectBypass $true
    Equal $p.injectServer $false
}

Scenario 'Explain disabled automatic injection even when the caller supplies options' {
    $p = Preview '{"UseChromiumProxy":false,"ArgumentList":["--proxy-server=private-fixture"]}'
    Equal $p.injectBypass $false
    Equal $p.injectServer $false
    Equal $p.serverSwitches 1
}

Scenario 'Require the exact end of a switch name rather than matching before a final newline' {
    $p = Preview '{"ArgumentList":["--proxy-server\n","--proxy-bypass-list-extended"]}'
    Equal $p.serverSwitches 0
    Equal $p.bypassSwitches 0
}

Scenario 'Preserve mixed-case raw options and show the matching injection decision' {
    function Get-ProcessNoProxyValue { 'localhost' }
    $raw = '--Proxy-Server=a --Proxy-Bypass-List=b'
    $p = Get-LauncherArgumentPlan -Arguments $raw
    $s = New-AntigravityStartInfo -AppPath 'C:\Fixture\Antigravity.exe' -ProxyUrl 'http://localhost:8080' -UseChromiumProxy -Arguments $raw
    Equal $s.Arguments $raw
    Check (-not ($p.injectServer -or $p.injectBypass))
}

Scenario 'Block ambiguous previews and withhold partial plans for invalid files' {
    Reject { Get-LauncherArgumentPlan -Arguments 'private-fixture' -ArgumentList @('x') } 'Pass either'
    $path = Join-Path $temp 'bad.json'
    [IO.File]::WriteAllText($path,'{"ArgumentList":42}')
    Equal (Get-LauncherConfigCheck -Path $path).arguments $null
}
