# discover-local-ipv4-neighbors

## v4: reviewed, not marked safe yet

- File: [`scripts/A-468-discover-local-ipv4-neighbors.ps1`](../scripts/A-468-discover-local-ipv4-neighbors.ps1)
- SHA-256: `fda8ae797c3d2eae060816c8bf01c12239238265f950a07071eb29e39cde91ae`
- Impact: **changes the PC**
- Reviewed: 2026-12-14
- Runs: 0 ok, 1 failed
- Review: Discovers neighbors on one selected directly connected private IPv4 /24 using source-specific ARP; reports individual errors and labels results as potentially cached.
- Changes: Sends ARP requests to up to 253 other addresses; may update neighbor caches on the PC and peers and trigger monitoring or device responses. Add-Type compiles interop code; no intended persistent configuration change.
- Undo: Requests cannot be recalled; neighbor cache entries normally expire. Investigate resulting alerts through normal procedures.
- Risks: Monitoring or devices may react to the sweep. ARP results may be cached; no result does not prove absence. More-specific or changing routes may affect probes. Ambiguous interfaces stop discovery; interruption or the run limit leaves a partial sweep.
- Changed in this version: Label returned ARP results as potentially cached, as requested; resubmit for current QA rules.

| Date | Log |
|---|---|
| 2026-12-14 | failed, exit code 1 on 1 device |
