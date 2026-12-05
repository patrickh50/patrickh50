# Session log (newest first)

## Standing approvals (Patrick; every agent acts on these without asking again)
<!-- One line each: date, what is approved, any limit. Example:
- 2026-11-27: restart the demo server after each new piece of work.
Remove a line only when Patrick withdraws it. -->

<!-- Template:
## yyyy-mm-dd hh:mm — <agent> on <machine>
- Tasks: T-### (status now)
- Did: ...
- State: check.ps1 pass/fail · last commit <hash>
- Dead ends: ...
- Next: ...
-->

## 2026-12-04 19:14 — copilot on Windows 11 laptop
- Migrated to the agent project standard (PLAN 16) with the minimal set for this repo (PLAN 16
  row 10): added AGENTS.md, CLAUDE.md, HANDOFF.md, scripts\check.ps1 and .gitignore. README.md
  and assets\ are unchanged.
- Lead agent: copilot. Patrick approved migrating all projects with Copilot as lead on
  2026-12-04 ("Proceed").
- Public repo (visibility checked read-only with gh): the agent files name the machine
  "Windows 11 laptop" and leave out hostnames, device IDs and local paths other than
  C:\Dev\patrickh50.
- Baseline: no tests. There were no test suites, package manifests, CI workflows or check scripts.
- Gate: `check.ps1: all checks passed (whitespace: 5 changed + 0 new files; ps parse: 1 files; json parse: 0 files)`
- Negative tests, all exit 2: a PowerShell syntax error (full run, and -Hook runs with Claude,
  Copilot and Codex payloads), a JSON trailing comma, an empty JSON file, trailing blanks.
- Gaps: no check waits for a deferred tool. Left out by design (minimal set): hooks, notify.ps1,
  launchers, board.ps1, the handoff\ folder and the model-policy table, so nothing runs the gate
  automatically.
- State: check.ps1 pass · one migration commit, not pushed (waits for review).
- Next: an independent review by Codex, started by Patrick in this folder. No `/hooks` trust is
  needed: this repo has no .codex\hooks.json. After the review passes, the lead pushes; that
  publishes these agent files in the public profile repo (README display is unaffected).
- Agent: copilot · Model: claude-opus-5.5 · Session: e69ac6ac-7840-4725-9e8d-32fbf8345e35
