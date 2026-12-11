# inspect-guest-disk-timeseries

## v3: reviewed, not marked safe yet

- File: [`scripts/A-456-inspect-guest-disk-timeseries.ps1`](../scripts/A-456-inspect-guest-disk-timeseries.ps1)
- SHA-256: `0874f2ebc96ee310ee3ac92f30cfe0809c3afe10dcc64656fad6168be97204c8`
- Impact: read-only
- Reviewed: 2026-12-11
- Runs: 3 ok, 1 failed
- Review: Reads disk performance counter samples and ranks valid final process I/O samples. Invalid sample statuses are reported and excluded from measurements and rankings.
- Changes: None; reads performance counters and prints results.
- Undo: None needed.
- Risks: English counter names may be unavailable on localized Windows; errors are reported. Invalid samples are reported without values; if no process samples are valid, the ranking is empty. Process rates are limited to the final sample.
- Changed in this version: Report every counter status and exclude invalid samples from measurements and process rankings, addressing QA feedback.

| Date | Log |
|---|---|
| 2026-12-11 | ran ok on 3 devices |
| 2026-12-11 | failed, exit code 1 on 1 device |

## v2: reviewed, not marked safe yet

- File: [`scripts/A-457-inspect-guest-disk-timeseries.ps1`](../scripts/A-457-inspect-guest-disk-timeseries.ps1)
- SHA-256: `1c08acd3ca290ec6eb78fc719bf7929f72f91d77cbfcdcd2178143d6e5048c87`
- Impact: read-only
- Reviewed: 2026-12-11
- Runs: 1 ok, 0 failed
- Review: Reads disk performance counter samples and ranks valid process I/O rates; reports invalid samples and measurement errors.
- Changes: None; reads performance counters and prints results.
- Undo: None needed.
- Risks: English counter names may be unavailable on localized Windows; errors are reported. Process I/O includes non-disk I/O, and rankings omit invalid samples. Individual invalid disk samples are reported.
- Changed in this version: Check every counter status and exclude invalid samples from measurements and process rankings, per QA.

| Date | Log |
|---|---|
| 2026-12-11 | ran ok on 1 device |
