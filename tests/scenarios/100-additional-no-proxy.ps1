# Add profile-specific bypass rules to the child environment

function Profile-With([string]$Text) {
    $path = Join-Path $temp 'addition.json'
    [IO.File]::WriteAllText($path,$Text)
    Read-LauncherConfig -Path $path -Required
}
function Get-WindowsProxyBypassValue { 'windows.example.test' }

Scenario 'Apply extra profile rules without replacing loopback or inherited Windows rules' {
    $c = Profile-With '{"AdditionalNoProxy":"docs.test,assets.test"}'
    $s = New-AntigravityStartInfo -AppPath 'C:\Fixture\Antigravity.exe' -ProxyUrl 'http://localhost:8888' -AdditionalNoProxy $c.AdditionalNoProxy
    $tokens = $s.EnvironmentVariables['NO_PROXY'] -split ','
    foreach ($token in 'docs.test','assets.test','localhost','127.0.0.1','::1','windows.example.test') { Check ($tokens -contains $token) }
    Equal $s.EnvironmentVariables['no_proxy'] $s.EnvironmentVariables['NO_PROXY']
}

Scenario 'Keep default and legacy files opt-in for additional bypass rules' {
    Equal (Read-LauncherConfig -Path '').AdditionalNoProxy ''
    Equal (Profile-With '{}').AdditionalNoProxy ''
    Equal (Profile-With '{"AdditionalNoProxy":""}').AdditionalNoProxy ''
}

Scenario 'Normalize duplicate profile domains and mixed separators deterministically' {
    $c = Profile-With '{"AdditionalNoProxy":" api.test; APP.test,api.TEST ,app.test"}'
    Equal $c.AdditionalNoProxy 'api.TEST,APP.test'
}

Scenario 'Accept network notation and explicit IPv6 ports without URI conversion' {
    $v = ConvertTo-AdditionalNoProxy '[::1]:943;192.0.2.0/24;*.test'
    Equal ($v -split ',') @('*.test','192.0.2.0/24','[::1]:943')
}

Scenario 'Reject null, numeric and boolean bypass fields instead of converting them to text' {
    foreach ($bad in 'null','false','8080') {
        Reject { Profile-With ('{"AdditionalNoProxy":'+$bad+'}') } 'AdditionalNoProxy must be a string'
    }
}

Scenario 'Reject credentials, full URLs and control characters before activation' {
    foreach ($value in 'private-fixture@localhost','https://private-fixture','private-fixture\path',"a`rb","app`ttest") {
        Reject { ConvertTo-AdditionalNoProxy $value } 'AdditionalNoProxy'
    }
}

Scenario 'Disallow whitespace inside a bypass rule or lists with no usable entries' {
    Reject { ConvertTo-AdditionalNoProxy 'private-fixture test' } 'without internal whitespace'
    Reject { ConvertTo-AdditionalNoProxy ' ;, ' } 'must contain'
    Equal (ConvertTo-AdditionalNoProxy ' a.test , b.test ') 'a.test,b.test'
}

Scenario 'Limit the profile contribution before parsing large lists' {
    Reject { ConvertTo-AdditionalNoProxy ('a,' * 4097) } '8192'
    Equal (ConvertTo-AdditionalNoProxy ('a,' * 4096)) 'a'
}

Scenario 'Keep environment bypass settings out of the Chromium argument list' {
    $old = [Environment]::GetEnvironmentVariable('NO_PROXY','Process')
    $s = New-AntigravityStartInfo -AppPath 'C:\Fixture\Antigravity.exe' -ProxyUrl 'http://localhost:8888' -UseChromiumProxy -AdditionalNoProxy 'private-fixture.test'
    Check ($s.Arguments -notmatch 'private-fixture')
    Check ($s.EnvironmentVariables['NO_PROXY'] -split ',' -contains 'private-fixture.test')
    Equal ([Environment]::GetEnvironmentVariable('NO_PROXY','Process')) $old
}

Scenario 'Report only the configured token count and a broad bypass warning offline' {
    $file = Join-Path $temp 'offline-extra.json'
    [IO.File]::WriteAllText($file,'{"AdditionalNoProxy":"*,private-fixture.test,*"}')
    $r = Get-LauncherConfigCheck -Path $file -Required
    Equal $r.additionalNoProxyCount 2
    Equal $r.warningCodes @('additional_bypass_all')
    Check (($r | ConvertTo-Json -Depth 5) -notmatch 'private-fixture')
}
