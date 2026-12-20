# Release v1.2.7

`Test-ReleaseMetadata.ps1` now exposes `tagAnnotated` and `tagSubject` in its
JSON result. The existing release gate still requires an annotated tag to
resolve to the current HEAD when `-RequireTag` is selected.
