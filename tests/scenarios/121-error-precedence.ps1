# Fix launcher issues being classified as unrelated proxy failures

Scenario 'Prioritize application lookup over timeout words in a path' {
    Equal (Get-LauncherErrorCode 'Antigravity.exe not found: C:\timeout\Antigravity.exe') 'app_not_found'
}

Scenario 'Distinguish an invalid executable path from an absent installation' {
    Equal (Get-LauncherErrorCode 'AppPath must point to Antigravity.exe.') 'app_path_invalid'
}

Scenario 'Identify a running application without suggesting that the proxy failed' {
    Equal (Get-LauncherErrorCode 'Antigravity is already running. Close it completely and retry.') 'app_already_running'
}
