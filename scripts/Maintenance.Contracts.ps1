[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

function ConvertTo-TrimmedOptionalText {
    [CmdletBinding()]
    param([AllowNull()] [object]$Value)

    if ($null -eq $Value) { return $null }
    $text = [string]$Value
    if ([string]::IsNullOrWhiteSpace($text)) { return $null }
    return $text.Trim()
}

function Test-IsSemanticVersion {
    param([AllowNull()] [string]$Value)
    return [bool]($Value -and $Value -match '^\d+\.\d+\.\d+$')
}

function Get-LauncherConfigFieldNames {
    param([Parameter(Mandatory)]$Config)
    return @($Config.PSObject.Properties.Name | Sort-Object)
}
