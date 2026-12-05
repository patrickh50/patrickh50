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

## 2026-12-04 20:49 — copilot (review fixes) on Windows 11 laptop
- Fixed both findings of Codex's migration review (2026-12-04 20:45; FAIL for c5532a3..e0fffe8):
  - P1, pushes (AGENTS.md "Commits, pushes and human gates", and the Rules line that exempted
    the lead's pushes): the lead no longer pushes without asking. The repo is public, so a push
    needs the gate to pass, a review by a different agent and Patrick's approval of that push
    (in chat, or a standing approval at the top of this file that covers it).
  - P1, git calls (scripts\check.ps1; also the batch-wide P1): added the standard Invoke-Native
    helper and Stop-Gate. Every git call (diff HEAD --check, the changed-file count, the
    untracked-file list, the per-file whitespace check, the full-mode file list) stops the gate
    with exit 2 if git can't start or exits with an unexpected code, so a failed list can't
    become an empty list that passes. Tracked whitespace fails on exit 2 even with no output; a
    file git lists but that is missing stops the gate. The gate calls no node, uv or python.
- Before the fix, a git that started but failed passed the gate (exit 0): ls-files exiting 128
  with an untracked whitespace error (-Hook run), and diff --name-only exiting 128.
- Negative tests, exit codes:
  - fake zero-byte git.exe first on PATH: 2 (full), 2 (-Hook); stderr names git.exe
  - fake node.exe: 0 (the gate never calls node); fake uv.exe skipped (the gate never calls uv)
  - git exiting 128 on diff --check, diff --name-only, ls-files --others (-Hook), ls-files
    --cached, diff --no-index: 2 each
  - untracked ws-probe.md with trailing blanks: 2 (full), 2 (-Hook, Claude payload)
  - PowerShell syntax error: 2 (full); 2 each with Claude, Copilot and Codex payloads
  - JSON trailing comma: 2 (full), 2 (-Hook); empty JSON file: 2
  - tracked trailing blanks: 2 (full), 2 (-Hook); with ls-files also exiting 128: 2, both reported
  - untracked nested repo (git lists it as dir/): 0, skipped as before
- Gate before the commit: `check.ps1: all checks passed (whitespace: 3 changed + 0 new files; ps parse: 1 files; json parse: 0 files)`.
  Same suite counts as the migration run (ps parse 1, json parse 0).
- State: check.ps1 pass · fix commit on top of e0fffe8, not pushed.
- Next: Codex re-review of `e0fffe8..HEAD` (HEAD = the commit that adds this entry). After it
  passes, the lead pushes `c5532a3..HEAD` only once Patrick approves that push.
- Agent: copilot · Model: claude-opus-5.5 · Session: e69ac6ac-7840-4725-9e8d-32fbf8345e35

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
