# Fix invisible control characters in Chromium bypass settings

Scenario 'Reject a tab instead of accepting an invisible token boundary' {
    Reject { ConvertTo-ChromiumBypassList "first`tsecond" } 'ChromiumBypassList'
}

Scenario 'Reject an embedded terminal escape and the delete control' {
    foreach ($c in 27,127) { Reject { ConvertTo-ChromiumBypassList ('private-fixture' + [char]$c) } 'ChromiumBypassList' }
}
