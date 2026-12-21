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

Scenario 'Classify an early child exit independently from startup timing' {
    Equal (Get-LauncherErrorCode 'Antigravity exited during startup (PID 10, code 1).') 'app_exited'
}

Scenario 'Distinguish the startup window timeout from the protocol deadline' {
    Equal (Get-LauncherErrorCode 'Antigravity did not create a visible window within 20 seconds (PID 2).') 'app_window_timeout'
}

Scenario 'Interpret known protocol codes before free-text failure detail' {
    Equal (Get-LauncherErrorCode 'Proxy protocol validation failed [tcp_connect_failed]: timeout') 'proxy_tcp_connect_failed'
    Equal (Get-LauncherErrorCode 'Remote proxy protocol validation failed [probe_timeout]: TLS handshake') 'proxy_timeout'
    Equal (Get-LauncherErrorCode 'Proxy protocol validation failed [tls_handshake_failed]: requires credentials') 'proxy_tls_failed'
}

Scenario 'Do not classify an unrelated substring as an SSL or timeout event' {
    Equal (Get-LauncherErrorCode 'A classless value is unsupported.') 'launcher_error'
    Equal (Get-LauncherErrorCode 'A path named timeout-cache was missing.') 'launcher_error'
    Equal (Get-LauncherErrorCode 'TLS handshake failed.') 'proxy_tls_failed'
    Equal (Get-LauncherErrorCode 'Proxy probe timed out.') 'proxy_timeout'
}

Scenario 'Prevent server-provided text from changing the failure class of an unknown status' {
    Equal (Get-LauncherErrorCode 'Remote proxy protocol validation failed [http_connect_rejected]: TLS handshake failed') 'proxy_protocol_invalid'
    Equal (Get-LauncherErrorCode 'Proxy protocol validation failed [other]: requires credentials') 'proxy_protocol_invalid'
    Equal (Get-LauncherErrorCode 'Proxy protocol validation failed [http_auth_required]: invalid') 'proxy_auth_required'
}

Scenario 'Handle the raw argument conflict consistently with the CLI conflict' {
    Equal (Get-LauncherErrorCode 'Pass either Arguments or ArgumentList, not both.') 'arguments_invalid'
    Equal (Get-LauncherErrorCode 'Pass either -Arguments or -ArgumentsJson, not both.') 'arguments_invalid'
}

Scenario 'Return application error codes in status without conflating skipped checks' {
    $cmd = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
    $r = & $cmd -NoConfig -AppPath 'relative.exe' -Proxy invalid -AsJson | ConvertFrom-Json
    Equal $r.appErrorCode 'app_path_invalid'
    Equal $r.proxyErrorCode 'proxy_url_invalid'
    $skip = & $cmd -NoConfig -SkipAppCheck -AppPath 'relative.exe' -Proxy invalid -AsJson | ConvertFrom-Json
    Equal $skip.appErrorCode $null
    Equal $skip.appCheckSkipped $true
}
