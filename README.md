# Data Reconciliation Portfolio

Original synthetic-data samples by S. Vydyanadham Draksharam. Not employer/client code, data, or credentials.

## Purpose
Prove that data moved or transformed between systems is complete, accurate, and explainable. Reconciliation answers: Did we lose, duplicate, change, or mis-time any records or amounts between source and target?

Use it after migrations, ETL/ELT loads, medallion (Bronze/Silver/Gold) promotion, report cutovers, and vendor/file exchanges.

## What to reconcile (in order)
1. **Control totals** - row counts, distinct keys, sum/min/max of measures, by date/partition/status.
2. **Keys** - missing in target, extra in target, duplicates on either side.
3. **Attributes** - field-by-field differences for matched keys (null-safe comparison).
4. **Aggregates** - totals by business dimensions (day, region, product, currency, status).
5. **Freshness/timing** - max event time, load lag, late-arriving and out-of-order records.
6. **Referential integrity** - orphan foreign keys, unknown dimension members.

## Standard steps
1. Freeze the comparison window (same as-of timestamp, timezone, filters on both sides).
2. Profile both sides: schema, types, null rates, distinct keys, duplicates.
3. Normalize before comparing: trim/case strings, cast decimals, align timezones, map codes/statuses, treat '' vs NULL consistently.
4. Compare control totals; if they match, still sample key/attribute checks.
5. Classify every difference: missing, extra, duplicate, value-changed, timing, rounding, mapping, expected exclusion.
6. Quantify impact (rows and amount), assign owner, fix at the earliest layer, reload/repair idempotently.
7. Re-run until differences are zero or documented, approved, and within tolerance.
8. Publish a reconciliation report: window, totals, differences, tolerances, sign-off.

## Debugging differences by source type
- **Database vs warehouse**: check incremental watermark, deletes/CDC tombstones, type precision, collation/case, timezone conversion.
- **File (CSV/Parquet/JSON) vs table**: encoding, delimiter/quoting, header/footer rows, schema evolution, partition pruning, truncated final file.
- **API vs table**: pagination gaps, rate-limit retries, eventual consistency, updated-at vs created-at, soft deletes.
- **Streaming vs batch**: late events, duplicates from at-least-once delivery, window boundaries, watermark drops.
- **Report/BI vs warehouse**: report filters, joins fanning out, distinct-count semantics, fiscal calendar, currency conversion date.
- **Rounding/money**: compare in minor units or DECIMAL, define tolerance (e.g. 0.01), never compare floats for equality.

## Tolerances and sign-off
- Exact for keys/counts; small documented tolerance only for rounding/converted currency.
- Any unexplained missing/extra key is a failure, even if totals net to zero.
- Keep evidence: queries, run IDs, timestamps, difference extracts (synthetic in this repo).

## Contents
- `best-practices.md` - detailed practices and anti-patterns
- `scripts/reconcile.sql` - control totals, missing/extra keys, attribute diffs
- `scripts/reconcile.py` - synthetic pandas-style comparison logic (stdlib only)
- `checks/validation-rules.md` - validation rule catalog and thresholds

## Tools this maps to
Microsoft Fabric, Azure Synapse/ADF, Databricks/PySpark, Snowflake, dbt tests, Great Expectations-style checks.
