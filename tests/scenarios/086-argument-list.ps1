# Load structured startup arguments from launcher settings

$path = Join-Path $temp 'args.json'
function Load-ArgFile([string]$Text) {
    [IO.File]::WriteAllText($path,$Text)
    Read-LauncherConfig -Path $path -Required
}

Scenario 'Read settings arguments without flattening their boundaries' {
    $settings = Load-ArgFile '{"ArgumentList":["--name","a b","", "c\\d\"e"]}'
    Equal $settings.ArgumentList @('--name','a b','','c\d"e')
    Equal $settings.Arguments ''
}

Scenario 'Distinguish an omitted list from an explicitly empty one' {
    Equal (Load-ArgFile '{}').ArgumentList $null
    Equal (Load-ArgFile '{"ArgumentList":[]}').ArgumentList @()
    Equal (Load-ArgFile '{"ArgumentList":[""]}').ArgumentList @('')
}

Scenario 'Reject raw and structured values in the same settings document' {
    Reject { Load-ArgFile '{"Arguments":"private-fixture","ArgumentList":[]}' } 'either Arguments or ArgumentList'
    Equal (Load-ArgFile '{"Arguments":"","ArgumentList":["z"]}').ArgumentList @('z')
}

Scenario 'Reject an explicit null, a scalar or an object in place of the array' {
    foreach ($bad in 'null','42','true','"abc"','{}') {
        Reject { Load-ArgFile ('{"ArgumentList":'+$bad+'}') } 'malformed JSON'
    }
}

Scenario 'Reject non-string and nested list entries rather than stringifying them' {
    foreach ($bad in '[null]','["a",false]','[[]]','["a",]','[{"private-fixture":"v"}]') {
        Reject { Load-ArgFile ('{"ArgumentList":'+$bad+'}') } 'malformed JSON'
    }
}

Scenario 'Reject embedded NULs before Windows receives a truncated value' {
    Reject { Load-ArgFile '{"ArgumentList":["private-fixture\u0000tail"]}' } 'ArgumentList.*NUL'
    Equal (Load-ArgFile '{"ArgumentList":["\\u0000"]}').ArgumentList @('\u0000')
}

Scenario 'Decode Unicode and quoted commas without swallowing a following setting' {
    $settings = Load-ArgFile '{"ArgumentList":["a,b","\"","\u4e2d"],"StartupTimeoutSeconds":44}'
    Equal $settings.ArgumentList @('a,b','"',[string][char]0x4e2d)
    Equal $settings.StartupTimeoutSeconds 44
}

Scenario 'Report the configured argument mode and token count without the values' {
    $null = Load-ArgFile '{"ArgumentList":["private-fixture",""]}'
    $meta = Get-LauncherConfigMetadata $path
    Equal $meta.argumentMode 'list'
    Equal $meta.argumentCount 2
    Check (($meta | ConvertTo-Json) -notmatch 'private-fixture')
}

Scenario 'Count actual Windows arguments rather than splitting quoted raw text on spaces' {
    $null = Load-ArgFile '{"Arguments":"--example \"two words\""}'
    $m = Get-LauncherConfigMetadata $path
    Equal $m.argumentMode 'raw'
    Equal $m.argumentCount 2
    $null = Load-ArgFile '{}'
    Equal (Get-LauncherConfigMetadata $path).argumentMode 'none'
}

Scenario 'Verify configured array arguments through the real Windows child process' {
    $cfg = Load-ArgFile '{"ArgumentList":["--example","a b",""]}'
    function Get-ProcessNoProxyValue { 'localhost,127.0.0.1,::1' }
    $s = New-AntigravityStartInfo -AppPath 'C:\Fixture\Antigravity.exe' -ProxyUrl 'http://localhost:8000' -ArgumentList $cfg.ArgumentList
    Equal $s.Arguments '--example "a b" ""'
}
