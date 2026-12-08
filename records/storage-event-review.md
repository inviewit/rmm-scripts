# storage-event-review

## v3: reviewed, not marked safe yet

- File: [`scripts/A-415-storage-event-review.ps1`](../scripts/A-415-storage-event-review.ps1)
- SHA-256: `15b4ec35795ec60836781d84bb37f7c54e7711ab9d4661e1a125f1cef0851be5`
- Impact: **changes the PC**
- Reviewed: 2026-12-08
- Runs: 1 ok, 0 failed
- Review: Reads selected System event evidence from the last seven days using raw XML; reports failures and coverage limits.
- Changes: None; reads the System event log and prints selected event data.
- Undo: None needed.
- Risks: Only selected providers and IDs in the System log are reviewed; retention may be shorter than seven days. Large logs can consume substantial memory or exceed the launcher limit.
- Changed in this version: Use raw XML from wevtutil rather than Get-WinEvent message rendering after a resource lookup failure; report query failures and selection limits.

| Date | Log |
|---|---|
| 2026-12-08 | ran ok on 1 device |

## v2: reviewed, not marked safe yet

- File: [`scripts/A-414-storage-event-review.ps1`](../scripts/A-414-storage-event-review.ps1)
- SHA-256: `0b72f42c2ef38afbf5118c22df484241429c544d5d3d39082510cac798544461`
- Impact: read-only
- Reviewed: 2026-12-08
- Runs: 0 ok, 1 failed
- Review: Reads selected System log events from the past seven days, reports retained-log coverage, and prints matching event details.
- Changes: None; reads and prints System event data.
- Undo: None required; no changes made.
- Risks: Only selected System providers and IDs are reviewed; other logs and events are omitted. Retention may cover less than seven days. A busy log can consume substantial memory or exceed the launcher limit.
- Changed in this version: Include informational restart and crash events, show log coverage and make selection limits explicit.

| Date | Log |
|---|---|
| 2026-12-08 | failed, exit code 1 on 1 device |
