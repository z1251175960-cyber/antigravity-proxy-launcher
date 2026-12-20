# Release v1.2.4

`NO_PROXY` injection now has one deterministic normalization path. Tokens are
deduplicated case-insensitively and sorted by invariant lowercase form, so
structured child-process behavior does not depend on registry or environment
entry order.
