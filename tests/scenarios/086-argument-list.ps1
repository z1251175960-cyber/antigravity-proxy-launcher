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
