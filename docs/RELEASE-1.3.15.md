# Release v1.3.15

The Windows workflow now groups runs by workflow and ref and cancels superseded
runs. `Test-Workflow.ps1` and the regression suite verify this policy without
executing untrusted workflow expressions.
