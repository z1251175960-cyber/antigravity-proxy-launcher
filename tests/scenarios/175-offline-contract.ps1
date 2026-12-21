# Check offline JSON shapes and values across PowerShell engines

. (Join-Path $root 'scripts\LauncherJsonContract.Common.ps1')
$v = Get-LauncherVersion -Root $root
$statusScript = Join-Path $root 'scripts\Get-AntigravityProxyStatus.ps1'
$startScript = Join-Path $root 'scripts\Start-AntigravityWithCurrentProxy.ps1'
function Offline-Config { & $statusScript -NoConfig -ConfigOnly -AsJson | ConvertFrom-Json }
function Offline-Compare { & $statusScript -NoConfig -ConfigOnly -CompareConfigPath (Join-Path $root 'launcher.example.json') -AsJson | ConvertFrom-Json }
function Offline-Plan { & $startScript -NoConfig -PlanOnly -AdditionalNoProxy '*' -AsJson | ConvertFrom-Json }

Scenario 'Validate all three real offline documents against their distinct expected types' {
    Equal (Test-OfflineContractValue (Offline-Config) 'configuration' $v) $true
    Equal (Test-OfflineContractValue (Offline-Compare) 'configuration_comparison' $v) $true
    Equal (Test-OfflineContractValue (Offline-Plan) 'launch_plan' $v) $true
}

Scenario 'Reject missing or coerced schema metadata even when other fields agree' {
    $r = Offline-Config
    $r.resultSchemaVersion = '1'
    Equal (Test-OfflineContractValue $r 'configuration' $v) $false
    $r.PSObject.Properties.Remove('resultSchemaVersion')
    Equal (Test-OfflineContractValue $r 'configuration' $v) $false
}

Scenario 'Reject a wrong program version or mismatched result kind' {
    $r = Offline-Config
    Equal (Test-OfflineContractValue $r 'configuration' '0.0.0') $false
    Equal (Test-OfflineContractValue $r 'launch_plan' $v) $false
}

Scenario 'Detect a flattened empty list in configuration output' {
    $r = Offline-Config
    $r.warningCodes = $null
    Equal (Test-OfflineContractValue $r 'configuration' $v) $false
}

Scenario 'Refuse a string where a JSON boolean was expected' {
    $r = Offline-Compare
    $r.sameSettings = 'true'
    Equal (Test-OfflineContractValue $r 'configuration_comparison' $v) $false
}

Scenario 'Require concrete evidence that the right example file was compared' {
    $r = Offline-Compare
    $r.onlySuppliedInComparison = @()
    Equal (Test-OfflineContractValue $r 'configuration_comparison' $v) $false
}

Scenario 'Reject contradictory comparison results with a nonempty change list' {
    $r = Offline-Compare
    $r.changedFields = @('Proxy')
    Equal (Test-OfflineContractValue $r 'configuration_comparison' $v) $false
}

Scenario 'Catch a single warning serialized as a scalar instead of a JSON array' {
    $r = Offline-Plan
    $r.warningCodes = $r.warningCodes[0]
    Equal (Test-OfflineContractValue $r 'launch_plan' $v) $false
}

Scenario 'Reject a plan warning whose detail belongs to another warning' {
    $r = Offline-Plan
    $r.warningDetails[0].code = 'other'
    Equal (Test-OfflineContractValue $r 'launch_plan' $v) $false
}

Scenario 'Do not certify previews that report runtime checks or an invented exact size' {
    $r = Offline-Plan
    $r.networkChecked = $true
    Equal (Test-OfflineContractValue $r 'launch_plan' $v) $false
    $r.networkChecked = $false
    $r.commandUnits = 0
    Equal (Test-OfflineContractValue $r 'launch_plan' $v) $false
}
