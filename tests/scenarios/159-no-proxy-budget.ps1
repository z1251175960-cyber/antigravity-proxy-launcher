# Detect oversized merged NO_PROXY values without truncating bypass rules

function Oversized-WindowsRules { 'private-fixture.' + ('a'*32767) }

Scenario 'Measure a single environment value independently of the overall environment block' {
    $b = Get-LauncherNoProxyBudget @('localhost','::1')
    Equal $b.units 13
    Equal $b.limit 32766
    Equal $b.fits $true
}

Scenario 'Treat no tokens as zero units without a negative separator adjustment' {
    $b = Get-LauncherNoProxyBudget @()
    Equal $b.units 0
    Equal $b.fits $true
}

Scenario 'Include exactly one separator between successive entries at the policy boundary' {
    $b = Get-LauncherNoProxyBudget @(('a'*32764),'b')
    Equal $b.units 32766
    Equal $b.fits $true
    Equal (Get-LauncherNoProxyBudget @(('a'*32764),'bb')).fits $false
}

Scenario 'Count non-BMP characters as UTF-16 pairs in inherited names' {
    $emoji = [char]::ConvertFromUtf32(0x1f4ce)
    Equal (Get-LauncherNoProxyBudget @($emoji,'x')).units 4
}
