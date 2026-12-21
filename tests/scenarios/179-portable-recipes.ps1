# Test documented workflows from a clean portable extraction

$zipPath = Join-Path $temp 'portable.zip'
$bundle = Join-Path $temp 'portable [test]'
$null = & (Join-Path $root 'scripts\New-LauncherPackage.ps1') -OutputPath $zipPath
Add-Type -AssemblyName System.IO.Compression.FileSystem
[IO.Compression.ZipFile]::ExtractToDirectory($zipPath,$bundle)
$checkTool = Join-Path $bundle 'scripts\Get-AntigravityProxyStatus.ps1'
$planTool = Join-Path $bundle 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$example = Join-Path $bundle 'launcher.example.json'
$guideText = [IO.File]::ReadAllText((Join-Path $bundle 'README.md'))

Scenario 'Check the bundled example using the offline status entry point' {
    $r = & $checkTool -ConfigOnly -ConfigPath $example -AsJson | ConvertFrom-Json
    Equal $r.valid $true
    Equal $r.warningDetails @()
    Equal $r.version (Get-LauncherVersion $root)
}

Scenario 'Read and validate the copyable JSON example directly from the guide' {
    $match = [regex]::Match($guideText,'(?s)```json\s+(\{.+?\})\s+```')
    Check $match.Success
    $copy = Join-Path $temp 'guide-example.json'
    [IO.File]::WriteAllText($copy,$match.Groups[1].Value)
    $r = & $checkTool -ConfigOnly -ConfigPath $copy -AsJson | ConvertFrom-Json
    Equal $r.valid $true
    Equal $r.discoveryMaxCandidates 12
    Equal $r.additionalNoProxyCount 1
}

Scenario 'Run the portable plan without any local file or installed application' {
    $r = & $planTool -PlanOnly -AsJson | ConvertFrom-Json
    Equal $r.networkChecked $false
    Equal $r.configSource 'defaults'
    Equal $r.appChecked $false
}

Scenario 'Verify the example and built-in defaults do not drift after packaging' {
    $r = & $checkTool -ConfigOnly -NoConfig -CompareConfigPath $example -FailOn Change -AsJson
    Equal $LASTEXITCODE 0
    Equal ($r | ConvertFrom-Json).sameSettings $true
}

Scenario 'Run the documented structured argument form including a final empty argument' {
    $r = & $planTool -ConfigPath $example -PlanOnly -ArgumentsJson '["two words",""]' -AsJson | ConvertFrom-Json
    Equal $r.arguments.count 2
    Equal $r.arguments.mode 'list'
    Equal $r.argumentSource 'command_line'
}

Scenario 'Exercise an isolated bypass policy in a portable support report' {
    $r = & $checkTool -Proxy invalid -SkipAppCheck -NoProxySource None -Shareable | ConvertFrom-Json
    Equal $r.noProxySource 'None'
    Equal $r.healthScope 'proxy_only'
    Equal $r.appCheckSkipped $true
}

Scenario 'Preview the named profile shortcut without writing to the desktop' {
    $install = Join-Path $bundle 'scripts\install-auto.ps1'
    $r = & $install -ShortcutDirectory $temp -ConfigPath $example -ShortcutName Team.lnk -WhatIf -AsJson | ConvertFrom-Json
    Equal $r.configPathPinned $true
    Equal $r.action 'would_create'
    Check (-not [IO.File]::Exists($r.shortcutPath))
}

Scenario 'Use the packaged backup inspector on a folder with no existing link' {
    $inspect = Join-Path $bundle 'scripts\Get-ShortcutMetadata.ps1'
    $r = & $inspect -ShortcutDirectory $temp -ShortcutName Team.lnk -IncludeBackupDetails -AsJson | ConvertFrom-Json
    Equal $r.exists $false
    Equal $r.backupDetails @()
}

Scenario 'Stop packaged diagnostics on an invalid selected profile before any network request' {
    $diagnostics = Join-Path $bundle 'scripts\diagnose.ps1'
    $r = & $diagnostics -ConfigPath (Join-Path $temp 'missing.json') -EndpointUrl 'https://127.0.0.1:1/' -Shareable | ConvertFrom-Json
    Equal $r.errorContext 'missing_configuration'
    Equal $r.operation 'diagnose'
}

Scenario 'Resolve every PowerShell script path in the portable guide against its ZIP contents' {
    $matchesInDoc = [regex]::Matches($guideText,'\.\\scripts\\([A-Za-z0-9.-]+\.ps1)')
    Check ($matchesInDoc.Count -ge 10)
    foreach ($link in $matchesInDoc) {
        Check ([IO.File]::Exists((Join-Path $bundle $link.Value)))
    }
    Equal ([IO.Directory]::GetFiles($bundle,'*','AllDirectories')).Count 12
}
