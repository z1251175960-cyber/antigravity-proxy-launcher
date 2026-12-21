# Fix invisible control characters in Chromium bypass settings

Scenario 'Reject a tab instead of accepting an invisible token boundary' {
    Reject { ConvertTo-ChromiumBypassList "first`tsecond" } 'ChromiumBypassList'
}
