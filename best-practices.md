# Reconciliation Best Practices

Synthetic examples only. Not employer/client code or data.

## Design
- Define grain and business key first; reconcile at that grain before aggregates.
- Store control totals per load: rows read/written/rejected, distinct keys, sum of amounts, min/max dates, checksum/hash of keys.
- Make loads idempotent (merge/upsert on key + effective date) so a repair re-run cannot duplicate.
- Capture lineage: source system, extract window, run ID, code version, watermark.
- Quarantine bad rows with reason codes; never silently drop.

## Comparison rules
- Same filters, window, timezone, and as-of time on both sides.
- Null-safe equality; decide NULL vs '' vs 'UNKNOWN' mapping explicitly.
- DECIMAL for money; tolerance only for rounding/conversion, documented per measure.
- Normalize codes through a mapping table, not scattered CASE logic.
- Compare hashes of normalized columns for wide tables, then drill into differing rows.

## Debugging playbook
1. Totals differ -> split by date/status/partition to localize.
2. Count same, amount differs -> duplicates offset by missing, sign/credit-debit, currency, rounding.
3. Missing keys clustered by time -> watermark, late data, partition, pagination.
4. Extra keys -> deletes not applied, test rows, retry duplicates, join fan-out.
5. Attribute diffs only -> mapping, type cast, trimming, timezone, SCD effective dating.
6. Report differs, tables match -> BI filters, joins, distinct semantics, fiscal calendar.

## Automation
- Run reconciliation as a pipeline gate: fail/warn thresholds, alert with difference summary.
- Persist results history to trend difference rate; a rising rate is an early warning.
- dbt: unique/not_null/relationships/accepted_values + custom singular tests for totals.
- Fabric/Synapse/Databricks/Snowflake: scheduled SQL checks writing to a recon_results table.

## Anti-patterns
- Comparing only row counts; netting differences; float equality; manual spreadsheet sign-off with no queries retained; fixing target rows by hand instead of the pipeline.

## Architecture data flow

```mermaid
flowchart LR
  S[Source] --> I[Ingest] --> B[(Bronze)] --> SV[(Silver)] --> G[(Gold)] --> BI[BI]
  R{Reconciliation gate} -.-> B
  R -.-> SV
  R -.-> G
```

**Components:** Reconciliation gates check each medallion layer against source control totals before BI consumption. See README for detailed flow.

## Artifacts

| Artifact | Description | Location | Owner | Lifecycle |
|---|---|---|---|---|
| Scripts/rules | Checks and thresholds | scripts/, checks/ | Data Engineering | Versioned |
| Results/quarantine | Evidence and failed rows | Warehouse/lakehouse | Data Engineering | Retained/replayed |
| Reports/alerts | Trends and sign-off | BI/monitoring | BI/Data Eng | SLA |
