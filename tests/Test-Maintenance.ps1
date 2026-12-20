[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'
$root = Split-Path $PSScriptRoot -Parent
. (Join-Path $root 'scripts\Maintenance.Contracts.ps1')

function Assert-Maintenance([bool]$Condition, [string]$Message) {
    if (-not $Condition) { throw "MAINTENANCE ASSERT FAILED: $Message" }
}

$trimmed = ConvertTo-TrimmedOptionalText -Value '  launcher  '
Assert-Maintenance ($trimmed -eq 'launcher') 'trimmed optional text'
Assert-Maintenance ($null -eq (ConvertTo-TrimmedOptionalText -Value '   ')) 'blank optional text'
Assert-Maintenance ($null -eq (ConvertTo-TrimmedOptionalText -Value $null)) 'null optional text'

Write-Host 'All maintenance contract tests passed.' -ForegroundColor Green
