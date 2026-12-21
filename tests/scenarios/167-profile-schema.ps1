# Provide an editor schema and a complete copyable profile

$schemaPath = Join-Path $root 'launcher.schema.json'
$sampleFile = Join-Path $root 'launcher.example.json'
$schemaText = [IO.File]::ReadAllText($schemaPath)
$schemaDoc = $schemaText | ConvertFrom-Json
$keys = $schemaDoc.properties
$builtIn = Read-LauncherConfig -Path ''

Scenario 'Describe exactly the known configuration keys in runtime order' {
    Equal $schemaDoc.type 'object'
    Equal $schemaDoc.additionalProperties $false
    Equal @($keys.PSObject.Properties.Name) @($builtIn.PSObject.Properties.Name)
}

Scenario 'Keep the distributed example equivalent to all built-in defaults' {
    $r = Compare-LauncherConfigProfiles -ComparePath $sampleFile
    Equal $r.valid $true
    Equal $r.sameSettings $true
    Equal $r.onlySuppliedInComparison.Count ($keys.PSObject.Properties.Name.Count - 1)
    Equal (Get-LauncherConfigCheck $sampleFile).warningCodes @()
}

Scenario 'Match each documented default with the corresponding runtime type and value' {
    foreach ($k in $keys.PSObject.Properties.Name) {
        if ($k -eq 'ArgumentList') { continue }
        Equal $keys.$k.default $builtIn.$k
        Check (-not [string]::IsNullOrWhiteSpace($keys.$k.description))
    }
}

Scenario 'Record the mutually exclusive argument representations without requiring both' {
    Equal $keys.ArgumentList.type 'array'
    Equal $keys.ArgumentList.items.type 'string'
    Equal $schemaDoc.if.required @('ArgumentList')
    Equal $schemaDoc.then.properties.Arguments.const ''
    Check (-not $keys.ArgumentList.PSObject.Properties['default'])
}

Scenario 'Match timeout and discovery boundary documentation with the loader' {
    Equal $keys.StartupTimeoutSeconds.maximum 300
    Equal $keys.ProxyTimeoutMilliseconds.minimum 100
    Equal $keys.ProxyTimeoutMilliseconds.maximum 10000
    Equal $keys.DiscoveryMaxCandidates.maximum 1024
    Equal $keys.DiscoveryBudgetMilliseconds.anyOf[0].const 0
    Equal $keys.DiscoveryBudgetMilliseconds.anyOf[1].minimum 100
    Equal $keys.DiscoveryBudgetMilliseconds.anyOf[1].maximum 120000
}

Scenario 'Keep the two source enumerations separate and executable' {
    Equal $keys.NoProxySource.enum @('All','Process','Windows','None')
    Equal $keys.DiscoverySource.enum @('All','Environment','Windows','Clash','Listeners')
    foreach ($k in 'NoProxySource','DiscoverySource') {
        foreach ($v in $keys.$k.enum) {
            $p = Join-Path $temp 'choice.json'
            [IO.File]::WriteAllText($p,('{"'+$k+'":"'+$v+'"}'))
            Equal (Read-LauncherConfig $p).$k $v
        }
    }
}

Scenario 'Keep the routing and startup switches boolean rather than accepting quoted truthy values' {
    foreach ($k in 'SkipWindowCheck','AllowRemoteProxy','RequireOwnerPath','UseChromiumProxy') {
        Equal $keys.$k.type 'boolean'
        Check ($keys.$k.default -is [bool])
    }
    Equal $keys.SchemaVersion.const 1
}

Scenario 'Exercise a list-based profile through the actual loader and available schema validator' {
    $text = '{"ArgumentList":["","a b"],"NoProxySource":"None","DiscoveryBudgetMilliseconds":100}'
    $file = Join-Path $temp 'list.json'
    [IO.File]::WriteAllText($file,$text)
    $valid = (Get-LauncherConfigCheck $file).valid
    if ($PSVersionTable.PSVersion.Major -ge 7) { $valid = $valid -and (Test-Json -Json $text -Schema $schemaText) }
    Equal $valid $true
    Equal (Read-LauncherConfig $file).ArgumentList @('','a b')
}

Scenario 'Reject unknown fields, mixed arguments and invalid ranges in both available validators' {
    foreach ($text in '{"vendor":true}','{"Arguments":"x","ArgumentList":[]}','{"DiscoveryBudgetMilliseconds":42}','{"ProxyTimeoutMilliseconds":0}') {
        $file = Join-Path $temp 'bad-schema.json'
        [IO.File]::WriteAllText($file,$text)
        $rejected = -not (Get-LauncherConfigCheck $file).valid
        if ($PSVersionTable.PSVersion.Major -ge 7) { $rejected = $rejected -and -not (Test-Json -Json $text -Schema $schemaText -ErrorAction SilentlyContinue) }
        Equal $rejected $true
    }
}

Scenario 'Use case-sensitive canonical editor spelling without removing runtime compatibility' {
    $p = Join-Path $temp 'legacy.json'
    [IO.File]::WriteAllText($p,'{"proxy":"AUTO","discoverySource":"clash"}')
    Equal (Read-LauncherConfig $p).DiscoverySource 'Clash'
    Check (@($keys.PSObject.Properties.Name) -ccontains 'DiscoverySource')
    Check (@($keys.PSObject.Properties.Name) -cnotcontains 'discoverySource')
}
