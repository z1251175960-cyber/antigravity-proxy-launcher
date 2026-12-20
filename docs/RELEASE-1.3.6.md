# Release v1.3.6

Configuration metadata and status JSON now expose a small categorical
`errorContext`/`configErrorContext` value such as `unknown_field` or
`probe_target`, rather than requiring automation to parse raw error text.
