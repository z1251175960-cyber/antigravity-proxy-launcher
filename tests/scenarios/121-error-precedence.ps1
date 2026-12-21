# Fix launcher issues being classified as unrelated proxy failures

Scenario 'Prioritize application lookup over timeout words in a path' {
    Equal (Get-LauncherErrorCode 'Antigravity.exe not found: C:\timeout\Antigravity.exe') 'app_not_found'
}
