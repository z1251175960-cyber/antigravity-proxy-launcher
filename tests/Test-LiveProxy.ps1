[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts\ProxyLauncher.Common.ps1')
. (Join-Path $PSScriptRoot 'TestSupport.ps1')

# Opt-in only. No local proxy is an explicit skip, not an excuse to swallow
# a broken discovery command, a failed assertion or malformed JSON.
$selection = Resolve-LocalProxy -AsResult
if (-not $selection.Candidate) {
    if ((Get-LauncherErrorCode $selection.Error) -ne 'proxy_not_found') { throw $selection.Error }
    Write-Warning 'Live check skipped: no supported local proxy passed validation.'
    return
}
$candidate = $selection.Candidate
$identity = Get-ProxyCandidateIdentity $candidate
Assert ($selection.Validation.Ok -and $selection.Validation.ProtocolCode -eq 'ok') 'live protocol handshake'
Assert (@($candidate.Sources).Count -gt 0) 'live discovery sources'
$start = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
$status = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
$launch = & $start -Proxy $identity -NoConfig -ValidateOnly -AsJson | ConvertFrom-Json
Assert ($launch.resultType -eq 'launcher' -and $launch.validateOnly -and $launch.proxyIdentity -eq $identity -and $launch.proxyValidation.Ok) 'live validate-only'
$row = & $status -Proxy $identity -NoConfig -SkipAppCheck -AsJson | ConvertFrom-Json
Assert ($row.healthy -and $row.proxyIdentity -eq $identity -and $row.proxyValidationMode -eq 'listener_and_protocol' -and $row.proxyValidationReason -eq 'validated') 'live status validation'
Assert ($row.proxyListenerCount -ge 1 -and $row.proxyOwnerProcessId -gt 0 -and $row.proxyProtocolOk) 'live owner and listener details'
Write-Host "Live local $($candidate.Uri.Scheme) proxy: validation and status passed (no application launched)."
