function Invoke-HealthFixtureGit {
    param([string]$Directory, [string[]]$Arguments)
    foreach ($key in 'GIT_DIR','GIT_COMMON_DIR','GIT_WORK_TREE','GIT_OBJECT_DIRECTORY','GIT_INDEX_FILE','GIT_NAMESPACE') {
        if ([Environment]::GetEnvironmentVariable($key)) { throw "Unset $key before isolated Git tests." }
    }
    if ($Arguments[0] -ne 'init' -and -not [IO.Directory]::Exists((Join-Path $Directory '.git'))) {
        throw 'The fixture does not own a Git directory.'
    }
    $result = & git.exe -C $Directory -c "core.hooksPath=$Directory/disabled-hooks" -c user.name=Fixture -c user.email=fixture@example.invalid -c commit.gpgSign=false -c tag.gpgSign=false @Arguments
    if ($LASTEXITCODE) { throw "Fixture Git operation failed: $($Arguments[0])" }
    $result
}
function New-HealthFixture([string]$Parent) {
    $folder = Join-Path $Parent ([guid]::NewGuid().ToString('N'))
    $null = [IO.Directory]::CreateDirectory($folder)
    Invoke-HealthFixtureGit $folder @('init','-q')
    [IO.File]::WriteAllText((Join-Path $folder 'VERSION'),'1.0.0')
    Invoke-HealthFixtureGit $folder @('add','VERSION')
    Invoke-HealthFixtureGit $folder @('commit','-q','-m','original')
    return $folder
}
