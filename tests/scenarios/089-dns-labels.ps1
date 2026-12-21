# Validate proxy DNS labels before constructing a URI

Scenario 'Require a label before the root dot' {
    Equal (Test-LauncherHostLabels '.test') $false
}

Scenario 'Reject consecutive dots between labels' {
    Equal (Test-LauncherHostLabels 'a..test') $false
}
