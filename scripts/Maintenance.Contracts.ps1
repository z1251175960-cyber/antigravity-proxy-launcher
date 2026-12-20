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
