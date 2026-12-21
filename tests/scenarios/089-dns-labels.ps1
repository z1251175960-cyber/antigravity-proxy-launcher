# Validate proxy DNS labels before constructing a URI

Scenario 'Require a label before the root dot' {
    Equal (Test-LauncherHostLabels '.test') $false
}

Scenario 'Reject consecutive dots between labels' {
    Equal (Test-LauncherHostLabels 'a..test') $false
}

Scenario 'Disallow edge hyphens on the first or a later label' {
    Equal (Test-LauncherHostLabels 'bad-.test') $false
    Equal (Test-LauncherHostLabels 'name.-test') $false
}
