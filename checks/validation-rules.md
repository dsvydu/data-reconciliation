# Validation Rules - Reconciliation

Synthetic thresholds; tune per dataset and document exceptions.

| Check | Rule | Severity |
|---|---|---|
| Row count | source = target for same window/filter | Fail |
| Distinct keys | equal; missing/extra keys = 0 | Fail |
| Duplicates | 0 duplicate business keys | Fail |
| Amount total | diff <= 0.01 per currency (rounding only) | Fail if above |
| Null keys | 0 | Fail |
| Orphan FK | 0, or mapped to Unknown member with count reported | Fail/Warn |
| Freshness | max(event_time) lag within SLA (e.g. 2h) | Warn/Fail |
| Status values | only accepted values; unmapped codes = 0 | Fail |
| Date range | no future dates beyond tolerance; no pre-1900 dates | Warn |
| Attribute diffs | 0 unexplained for matched keys | Fail |

## Evidence to retain
Run ID, window, timezone, queries/code version, control totals, difference counts and amounts, owner, resolution, sign-off.
