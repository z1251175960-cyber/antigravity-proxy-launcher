# Stage and verify a portable build before revealing its final name

$builder = Join-Path $root 'scripts\New-LauncherPackage.ps1'
function Build-Here([string]$Leaf) { & $builder -OutputPath (Join-Path $temp $Leaf) }
function With-BuildCopy([scriptblock]$Inspect) {
    $copy = Join-Path $temp ([guid]::NewGuid().ToString('N'))
    . (Join-Path $root 'scripts\LauncherPackage.Common.ps1')
    foreach ($f in (@((Get-LauncherPackageMap).Values) + @('scripts/New-LauncherPackage.ps1','scripts/Test-LauncherPackage.ps1','scripts/LauncherPackage.Common.ps1'))) {
        $path = Join-Path $copy $f
        $null = [IO.Directory]::CreateDirectory([IO.Path]::GetDirectoryName($path))
        [IO.File]::Copy((Join-Path $root $f),$path)
    }
    & $Inspect $copy (Join-Path $copy 'scripts\New-LauncherPackage.ps1') (Join-Path $copy 'dist\result.zip')
}

Scenario 'Publish a package with a positive verification flag and accurate file metadata' {
    $r = Build-Here 'first\windows.zip'
    Equal $r.verified $true
    Equal $r.bytes (Get-Item -LiteralPath (Join-Path $temp 'first\windows.zip')).Length
    Equal $r.name 'windows.zip'
}

Scenario 'Return exactly the same digest as an independent post-publication read' {
    $r = Build-Here 'hash\payload.zip'
    Equal $r.sha256 (Get-FileHash -LiteralPath (Join-Path $temp 'hash\payload.zip')).Hash.ToLowerInvariant()
}

Scenario 'Leave no hidden staging files after a normal build' {
    $r = Build-Here 'fresh\ok.zip'
    Equal @([IO.Directory]::GetFiles((Join-Path $temp 'fresh'))) @((Join-Path $temp 'fresh\ok.zip'))
}

Scenario 'Keep a caller-supplied bracketed path literal in a JSON build' {
    $r = & $builder -OutputPath (Join-Path $temp '[alpha]\release [1].ZIP') -AsJson | ConvertFrom-Json
    Equal $r.name 'release [1].ZIP'
    Equal $r.verified $true
}

Scenario 'Preserve a pre-existing unrelated file at the target even if it is empty' {
    $p = Join-Path $temp 'reserved.zip'
    [IO.File]::WriteAllText($p,'')
    Reject { & $builder -OutputPath $p } 'Refusing to overwrite'
    Equal (Get-Item -LiteralPath $p).Length 0
}

Scenario 'Reject a wrong extension before creating parent directories' {
    Reject { Build-Here 'untouched\package.txt' } 'new .zip file'
    Check (-not [IO.Directory]::Exists((Join-Path $temp 'untouched')))
}

Scenario 'Abort without a partial archive if the last source entry is absent' {
    With-BuildCopy {
        param($copy,$cmd,$dest)
        [IO.File]::Move((Join-Path $copy 'scripts\uninstall-auto.ps1'), (Join-Path $copy 'missing'))
        Reject { & $cmd -OutputPath $dest } 'Missing portable source'
        Check (-not [IO.File]::Exists($dest))
    }
}

Scenario 'Apply the aggregate byte budget to source files even when compression would hide the overage' {
    With-BuildCopy {
        param($copy,$cmd,$dest)
        foreach ($n in 'LICENSE','docs\WINDOWS.md','launcher.example.json','scripts\Get-ShortcutMetadata.ps1') {
            [IO.File]::WriteAllBytes((Join-Path $copy $n),[byte[]]::new(2MB))
        }
        Reject { & $cmd -OutputPath $dest } 'payload exceeds'
        Check (-not [IO.File]::Exists($dest))
    }
}

Scenario 'Remove the temporary file when a verifier raises a terminating error' {
    With-BuildCopy {
        param($copy,$cmd,$dest)
        [IO.File]::WriteAllText((Join-Path $copy 'scripts\Test-LauncherPackage.ps1'),"throw 'fixture verification failure'")
        Reject { & $cmd -OutputPath $dest } 'fixture verification failure'
        Equal ([IO.Directory]::GetFiles([IO.Path]::GetDirectoryName($dest))).Length 0
    }
}

Scenario 'Do not publish when the staged verifier reports a different version' {
    With-BuildCopy {
        param($copy,$cmd,$dest)
        $mock = '[pscustomobject]@{verified=$true;version="0.0.0"}'
        [IO.File]::WriteAllText((Join-Path $copy 'scripts\Test-LauncherPackage.ps1'),$mock)
        Reject { & $cmd -OutputPath $dest } 'verification failed'
        Equal ([IO.Directory]::GetFiles([IO.Path]::GetDirectoryName($dest))).Length 0
    }
}
