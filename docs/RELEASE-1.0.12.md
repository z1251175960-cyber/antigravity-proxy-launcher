# v1.0.12 CI hotfix

`v1.0.11` correctly handled a missing optional `upstream/main` ref, but its
regression suite still used `powershell.exe -?` to assert that the release gate
exposed `-RunBothPowerShell`. GitHub Actions rendered that help differently
from the local host, so both CI jobs failed before the launcher tests finished.

This hotfix checks the checked-in parameter declaration directly and leaves
the runtime dual-host release gate unchanged. The failed `v1.0.11` runs remain
in GitHub history; no tag is rewritten.
