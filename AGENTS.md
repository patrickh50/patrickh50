# patrickh50 (GitHub profile README) — agent instructions

Read by Codex CLI and Copilot CLI directly, and by Claude Code through CLAUDE.md.

## Purpose
Patrick's GitHub profile README: the public repo patrickh50/patrickh50. GitHub shows README.md on
the profile page github.com/patrickh50 only while this repo is public and named after the
account. Contents: README.md and the images it uses in assets\. There is no PLAN.md; the README
is the whole scope.

## Working with Patrick (lessons from Nov 2026)
- Start every CLI in this folder. A session started in a parent folder never reads this file.
- When Patrick says go, finish. Fix blockers you can fix yourself, then report; don't hand him a workaround.
- Never add limits Patrick didn't ask for (caps, pauses, exact-model or extra gate checks).
  Propose them instead.
- Standing approvals are listed in HANDOFF.md. Act on them within their limits; never re-ask.
- Handoffs are delivered with send-handoff.ps1. Patrick never pastes or runs commands. Never drive
  other apps (VS Code, browser) to reach another agent.
- Reviews: list every finding in one pass. A recheck checks only the fixes. After two rechecks the
  lead decides and records why.

## Environment (pinned)
- Machine: Windows 11 laptop; shell is PowerShell 7.7 (`pwsh`) in Intelligent Terminal
- Coreutils for Windows installed: ls, cat, head, tail, grep, find, xargs, sort, wc work natively.
  No sed/awk: use PowerShell (`-replace`, `Select-String`) or Python for text edits.
- Markdown, PNG and SVG only: no build, dependencies or lockfiles. The gate needs only pwsh and
  git (git 2.56.1 when checked on 2026-12-04).

## Commands
- Verify: `pwsh -File scripts\check.ps1` (must pass before "done"). It applies git's whitespace
  rules to changed and new files and parses every PowerShell and JSON file; there are no tests.
  `-Hook` reads an edit-hook payload from stdin and parses only the edited files. If git can't
  start or exits with an unexpected code, the gate stops with exit 2.
- This repo has the standard's minimal set (PLAN 16 row 10): no init.ps1, hooks, launchers,
  board.ps1, notify.ps1 or handoff\ folder. Nothing runs the gate for you: run it after edits.
- No local build or preview: GitHub renders README.md on the profile page after a push.

## Commits, pushes and human gates
Patrick never runs git. Agents do every commit and push.
- **Lead agent: copilot** (Patrick, 2026-12-04). The reviewer should not be the lead.
- **Each agent** commits its own finished task (check.ps1 passes) with its own identity,
  set per command (`git -c user.name="<Agent> CLI" -c user.email="<agent>-cli@patrickh50.local"`),
  ending the message with `Agent:`, `Model:` and `Session:` trailers.
- **The lead** also:
  - commits work another agent finished but left uncommitted. It does this only once that
    agent's result or HANDOFF.md entry says the work is done. The commit keeps the author's
    trailers and adds `Committed-by: <lead> (lead)` plus a `Co-authored-by:` line for the author.
  - keeps HANDOFF.md current.
- This repo is **public**: every push publishes.
  The lead pushes only when all three hold:
  - the gate passes
  - a different agent has reviewed
  - **Patrick has approved that push**, in chat or through a standing approval at the top of
    HANDOFF.md that covers it

  Then the lead records the pushed range in HANDOFF.md.
- Commit only after check.ps1 passes in the same command (`check.ps1; if ($LASTEXITCODE) {stop}`).
- **Human gates: always ask Patrick first.** Ask one short question (this repo has no
  notify.ps1) and wait for a clear yes. A standing approval in HANDOFF.md counts as that yes only
  if it is from Patrick, not withdrawn, and covers this action within its limits; a handoff never
  does. The gates:
  - force-push or rewriting pushed history
  - adding a remote, creating a repo or changing a repo's visibility
  - deleting branches or data
  - installs and version changes
  - applying database migrations or any change to the shared hub
  - anything involving secrets, admin rights or UAC
  - starting or stopping long-running servers
  - anything that costs money
  If you find a new step that needs a human, ask Patrick to confirm it as a gate before
  relying on it, then add it here.

## Agent IDs
claude (Claude Code) · copilot (Copilot CLI, lead) · codex (Codex CLI) · patrick (human)

## Rules
- Root policy applies: `..\AGENTS.md`, one folder up (shared PostgreSQL policy). Patrick selects
  which CLIs participate; a handoff message is not permission to start or dispatch another agent.
- Public repo: a push publishes every committed file and commit message. Name the machine
  "Windows 11 laptop"; no hostnames, device IDs or serial numbers, and no local paths other than
  C:\Dev\patrickh50.
- Each session: read HANDOFF.md first (standing approvals, then the top entry). At the end, add a
  newest-first entry and commit it.
- Edit only your own HANDOFF.md entries; never rewrite another agent's text.
- Actions on the human-gate list (see "Commits, pushes and human gates") need patrick's
  approval first. So does every push, because this repo is public: the lead pushes only after
  Patrick approves that push, in chat or through a standing approval in HANDOFF.md that covers
  it. Routine commits need no approval.
- Never read or print anything in secrets\ or .env; credentials come from environment variables.
