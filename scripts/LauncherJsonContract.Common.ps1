function Test-OfflineContractValue {
    param($Document, [string]$ExpectedType, [string]$Version)
    Set-StrictMode -Version Latest
    try {
        if ($Document -isnot [pscustomobject] -or $Document.resultType -cne $ExpectedType -or
            $Document.version -isnot [string] -or $Document.version -cne $Version -or
            ($Document.resultSchemaVersion -isnot [int] -and $Document.resultSchemaVersion -isnot [long]) -or
            $Document.resultSchemaVersion -ne 1) { return $false }
        switch -CaseSensitive ($ExpectedType) {
            'configuration' {
                return ($Document.valid -is [bool] -and $Document.valid -and $Document.source -ceq 'defaults' -and
                    $Document.suppliedFields -is [array] -and $Document.suppliedFields.Count -eq 0 -and
                    $Document.warningCodes -is [array] -and $Document.warningCodes.Count -eq 0 -and
                    $Document.warningDetails -is [array] -and $Document.warningDetails.Count -eq 0 -and
                    $Document.proxySelection -ceq 'auto' -and $null -eq $Document.errorCode)
            }
            'configuration_comparison' {
                return ($Document.valid -is [bool] -and $Document.valid -and
                    $Document.sameSettings -is [bool] -and $Document.sameSettings -and
                    $Document.changedFields -is [array] -and $Document.changedFields.Count -eq 0 -and
                    $Document.onlySuppliedInComparison -is [array] -and $Document.onlySuppliedInComparison -ccontains 'Proxy' -and
                    $null -eq $Document.errorSide)
            }
            'launch_plan' {
                return ($Document.planOnly -is [bool] -and $Document.planOnly -and
                    $Document.networkChecked -is [bool] -and -not $Document.networkChecked -and
                    $Document.appChecked -is [bool] -and -not $Document.appChecked -and
                    $Document.configSource -ceq 'disabled' -and $null -eq $Document.commandUnits -and
                    $Document.warningCodes -is [array] -and $Document.warningCodes.Count -eq 1 -and
                    $Document.warningCodes[0] -ceq 'additional_bypass_all' -and
                    $Document.warningDetails -is [array] -and $Document.warningDetails.Count -eq 1 -and
                    $Document.warningDetails[0].code -ceq $Document.warningCodes[0] -and
                    $Document.arguments.injectServer -is [bool] -and $Document.arguments.injectServer)
            }
            default { return $false }
        }
    } catch { return $false }
}
