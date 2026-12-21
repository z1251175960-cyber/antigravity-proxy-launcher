# Never echo arbitrary remote strings. They can carry userinfo, query tokens,
# local filesystem paths or provider-specific credentials. Only the simple
# GitHub forms used by this repository are displayed.
function ConvertTo-RepositoryDisplayUrl {
    param([AllowEmptyString()] [string]$Remote)
    if (-not $Remote) { return $null }
    if ($Remote -cmatch '\A(?:https://github\.com/|git@github\.com:|ssh://git@github\.com/)[A-Za-z0-9][A-Za-z0-9-]{0,38}/[A-Za-z0-9_][A-Za-z0-9._-]{0,103}/?\z') {
        return $Remote
    }
    return '[configured]'
}
