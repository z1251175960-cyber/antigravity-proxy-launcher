# Release v1.2.12

Launcher JSON now reports `proxyIdentity` using the same canonical identity
used for discovery deduplication, plus `proxySourceCount` for automation that
wants to distinguish a single source from a merged candidate.
