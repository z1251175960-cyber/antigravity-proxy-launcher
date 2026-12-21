[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $PSScriptRoot 'TestSupport.ps1')
$scriptPath = Join-Path $root 'scripts\Test-Workflow.ps1'
$text = [IO.File]::ReadAllText((Join-Path $root '.github\workflows\windows-tests.yml'))
$result = & $scriptPath | ConvertFrom-Json
Assert ($result.valid -and $result.gateVerifiesTags -and $result.invalidJobs.Count -eq 0) 'workflow must check tagged pushes and both shells'

Assert ($result.checkoutAction -cmatch '^actions/checkout@[0-9a-f]{40}$') 'checkout must be pinned to a full commit'
$temp = New-LauncherTestDirectory
try {
    $copy = Join-Path $temp 'fixture.yml'
    $changes = @(
        @('shell: powershell', 'shell: pwsh'),
        @('pull_request:', "pull_request:`n  'pull_request_target':"),
        @('contents: read', "contents: read`n  actions: write # disallowed"),
        @('permissions:', "permissions: write-all`n# permissions:"),
        @('VerifyTag = $true', 'VerifyTag = $false'),
        @(' -RunBothPowerShell @tagOptions', ' -RunBothPowerShell'),
        @('needs: [powershell-51, powershell-7]', "needs: [powershell-7]`n    # needs: [powershell-51, powershell-7]"),
        @('cancel-in-progress: true', 'cancel-in-progress: false'),
        @('timeout-minutes: 15', 'timeout-minutes: 60'),
        @('fetch-depth: 0', 'fetch-depth: 1'),
        @($result.checkoutAction, 'actions/checkout@v4'),
        @('persist-credentials: false', 'persist-credentials: true'),
        @('persist-credentials: false', "persist-credentials: false`n          ref: main"),
        @('(git rev-parse HEAD) -cne $env:GITHUB_SHA', '$false')
    )
    # Only mutate the last job: two compliant jobs must not hide a broken gate.
    $offset = $text.LastIndexOf($result.checkoutAction, [StringComparison]::Ordinal)
    $changes += ,@($text.Substring($offset), $text.Substring($offset).Replace($result.checkoutAction, 'actions/checkout@v4'))
    foreach ($change in $changes) {
        $edit = $text.Replace($change[0], $change[1])
        Assert ($edit -cne $text) "workflow fixture input changed: $($change[0])"
        [IO.File]::WriteAllText($copy, $edit)
        $rejected = $false
        try { $null = & $scriptPath -WorkflowPath $copy }
        catch {
            $rejected = $_.Exception.Message -match '"valid"\s*:\s*false'
        }
        Assert $rejected "workflow check should reject: $($change[0])"
    }
} finally { Remove-LauncherTestDirectory $temp }
Write-Host 'Workflow policy and negative fixtures passed.'
