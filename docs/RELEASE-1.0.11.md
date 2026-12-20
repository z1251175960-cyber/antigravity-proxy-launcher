# v1.0.11 CI hotfix

`v1.0.10` passed the local clean-tree/tag gate but its GitHub Actions run
exposed an environment difference: `actions/checkout` does not create the
optional `upstream/main` remote-tracking ref. The repository-health test had
incorrectly required that local-only ref.

This hotfix does not rewrite `v1.0.10`. It makes the test conditional:

- with `upstream/main`, origin/upstream divergence remains checked;
- without it, the report must expose the documented null optional fields.

The launcher behavior and upstream provenance are otherwise unchanged.
