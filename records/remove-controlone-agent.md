# remove-controlone-agent

## v2: reviewed, not marked safe yet

- File: [`scripts/A-409-remove-controlone-agent.ps1`](../scripts/A-409-remove-controlone-agent.ps1)
- SHA-256: `6cc3eceb1807ef933b79d74d4ac3d8b1953a5753e7108d9a22fa389b9004101a`
- Impact: **changes the PC**
- Reviewed: 2026-12-08
- Runs: 1 ok, 0 failed
- Review: Removes one exactly named and published MSI agent using its validated registration; reports installer errors and timeout. Verify removal independently.
- Changes: Runs the agent's MSI uninstaller silently without restarting. The agent and its service may be removed; active connectivity provided by the agent may be interrupted.
- Undo: Reinstall the agent using its approved installer and enrollment process; a restart may be needed.
- Risks: Connectivity may be interrupted on a PC relying on the agent. A timeout leaves the installer running and removal state uncertain. MSI may require a later restart; verify before retrying.
- Changed in this version: Bound installer wait to 10 minutes; report uncertain state on timeout without terminating or retrying the uninstall.

| Date | Log |
|---|---|
| 2026-12-08 | ran ok on 1 device |
