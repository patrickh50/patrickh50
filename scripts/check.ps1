# The one verification gate (minimal set, PLAN 16 row 10), used by people and by any agent hook.
# Stack: Markdown + images (PNG, SVG) + this script; no build, dependencies or tests.
# Manual run = full check: git's whitespace rules on changed and new files, then parse every
#   PowerShell (.ps1/.psm1/.psd1) and strict-JSON file in the repo.
# -Hook = fast check after an edit: the whitespace check, plus a parse of the edited PowerShell
#   and JSON files. An edit payload we can't read runs the full check.
# Failure: exit 2 with details on stderr. A selected check whose prerequisite is missing FAILS.
# Every git call runs through Invoke-Native: if git can't start or exits with an unexpected code,
#   the gate stops with exit 2. It never trusts a stale exit code or an empty file list.
param([switch]$Hook)

# Writes the failures found so far plus this message to stderr, then exits 2 (finally still runs).
function Stop-Gate([string]$Message) {
  [Console]::Error.WriteLine((@(@($script:fail) + "check.ps1: $Message" | Where-Object { $_ }) -join "`n"))
  exit 2
}

# Runs a native command; fails the gate (exit 2) if it can't start or exits with a code outside -Ok.
function Invoke-Native {
    param(
        [Parameter(Mandatory)][string]$Exe,
        [string[]]$ArgList = @(),
        [int[]]$Ok = @(0),
        [string]$What = "$Exe $($ArgList -join ' ')"
    )
    $PSNativeCommandUseErrorActionPreference = $false
    $global:LASTEXITCODE = -1
    try { $out = @(& $Exe @ArgList 2>&1) }
    catch { Stop-Gate "$What could not start: $($_.Exception.Message)" }
    $code = $global:LASTEXITCODE
    $all = @($out | ForEach-Object { "$_" })
    if ($code -notin $Ok) { Stop-Gate "$What failed (exit $code)$(if ($all) { ":`n" + ($all -join "`n") })" }
    [pscustomobject]@{
        Code  = $code
        Lines = @($out | Where-Object { $_ -isnot [System.Management.Automation.ErrorRecord] } | ForEach-Object { "$_" })
        All   = $all
    }
}

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

# ---- Hook mode: find the edited files from the hook payload ----
# Claude Code: tool_input.file_path · Codex apply_patch: patch text in tool_input.command
# Copilot: toolArgs (object or JSON string) with path/file_path.
$files = @()
$readOnly = $false
if ($Hook -and [Console]::IsInputRedirected) {
  $raw = [Console]::In.ReadToEnd()
  try { $j = $raw | ConvertFrom-Json } catch { $j = $null }
  if ($j) {
    $tool = [string]($j.toolName, $j.tool_name | Where-Object { $_ } | Select-Object -First 1)
    if ($tool -match '^(view|read|grep|glob|ls|Read|Grep|Glob|LS)$') { $readOnly = $true }
    $ti = $j.tool_input
    foreach ($c in @($ti.file_path, $ti.path)) { if ($c -is [string] -and $c) { $files += $c } }
    if ($ti.command -is [string] -and $ti.command -match '\*\*\* (Add|Update|Delete) File:') {
      $files += [regex]::Matches($ti.command, '(?m)^\*\*\* (?:(?:Add|Update|Delete) File|Move to): *(.+?)\s*$') |
        ForEach-Object { $_.Groups[1].Value }
    }
    $ta = $j.toolArgs
    if ($ta -is [string]) { try { $ta = $ta | ConvertFrom-Json } catch { $ta = $null } }
    if ($ta) { foreach ($c in @($ta.path, $ta.file_path)) { if ($c -is [string] -and $c) { $files += $c } } }
  }
}
if ($readOnly) { exit 0 }

# ---- Which checks to run ----
$all = -not $Hook -or $files.Count -eq 0     # manual run, or an edit payload we couldn't read: be safe
$psRx = '\.ps[md]?1$'
$psFiles = @($files | Where-Object { $_ -match $psRx })
$jsonFiles = @($files | Where-Object { $_ -match '\.json$' })

# JSON-with-comments files aren't strict JSON: skip them.
function Test-Jsonc([string]$path) {
  $name = [IO.Path]::GetFileName($path)
  $dir = [IO.Path]::GetFileName([IO.Path]::GetDirectoryName($path))
  ($name -like 'tsconfig*.json') -or ($name -like 'jsconfig*.json') -or
    ($name -eq 'devcontainer.json') -or ($name -eq '.devcontainer.json') -or ($dir -eq '.vscode')
}
function Get-FullPath([string]$path) { if ([IO.Path]::IsPathRooted($path)) { $path } else { Join-Path $root $path } }
function Split-Z($out) { @((($out -join '') -split "`0") | Where-Object { $_ }) }

$fail = @(); $ok = @(); $code = 2
# One gate at a time per project. Lowercased: Windows paths ignore case, mutex names don't.
$mutex = [System.Threading.Mutex]::new($false, 'Global\check-' + (Split-Path -Leaf $root).ToLowerInvariant())
try { $got = $mutex.WaitOne([TimeSpan]::FromSeconds(100)) } catch [System.Threading.AbandonedMutexException] { $got = $true }
if (-not $got) { [Console]::Error.WriteLine('check.ps1: another agent''s check is still running; retry.'); exit 2 }
try {
  # Prerequisite: git lists the repo files and applies the whitespace rules.
  $git = (Get-Command git -CommandType Application -ErrorAction SilentlyContinue | Select-Object -First 1).Source
  $gitStd = Join-Path $env:ProgramFiles 'Git\cmd\git.exe'
  if (-not $git -and (Test-Path -LiteralPath $gitStd -PathType Leaf)) { $git = $gitStd }
  if (-not $git) {
    $fail += "git: not found on PATH or at $gitStd (the gate lists repo files and checks whitespace with it)"
  } else {
    # Whitespace: git's rules (trailing blanks, space before tab, blank lines at EOF; CR at EOL is
    # fine) on tracked changes against HEAD, then on each new, not-ignored file. git skips binaries.
    # diff HEAD --check: 0 clean, 2 problems (a failure even if git prints nothing), else an error.
    $r = Invoke-Native $git -ArgList '-C', $root, '-c', 'core.whitespace=cr-at-eol', 'diff', 'HEAD', '--check' -Ok 0, 2
    if ($r.Code -eq 2) { $fail += "whitespace (changes against HEAD, exit 2):`n" + ($r.All -join "`n") }
    $nChanged = (Invoke-Native $git -ArgList '-C', $root, 'diff', 'HEAD', '--name-only').Lines.Count
    # New, not-ignored files. git lists an untracked nested repo as "dir/": not a file, so skip it.
    $listed = Split-Z (Invoke-Native $git -ArgList '-C', $root, 'ls-files', '-z', '--others', '--exclude-standard').Lines
    $new = @()
    foreach ($f in $listed) {
      $full = Join-Path $root $f
      if (Test-Path -LiteralPath $full -PathType Leaf) { $new += $f }
      elseif (-not (Test-Path -LiteralPath $full -PathType Container)) { Stop-Gate "file listed by git is missing: $f" }
    }
    foreach ($f in $new) {
      # --no-index: 1 clean (the file differs from empty, even when empty), 3 problems, else an error.
      $r = Invoke-Native $git -Ok 1, 3 -ArgList ('-C', $root, '-c', 'core.whitespace=cr-at-eol',
        'diff', '--no-index', '--check', '--', '/dev/null', $f)
      if ($r.Code -eq 3) { $fail += "whitespace (new file $f, exit 3):`n" + ($r.All -join "`n") }
    }
    $ok += "whitespace: $nChanged changed + $($new.Count) new files"

    if ($all) {
      $repo = Split-Z (Invoke-Native $git -ArgList ('-C', $root, 'ls-files', '-z', '--cached', '--others',
        '--exclude-standard')).Lines
      $psFiles = @($repo | Where-Object { $_ -match $psRx })
      $jsonFiles = @($repo | Where-Object { $_ -match '\.json$' })
    }
  }

  if ($all -or $psFiles.Count -gt 0) {
    $n = 0
    foreach ($f in $psFiles) {
      $full = Get-FullPath $f
      if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }   # deleted by this edit
      $tokens = $null; $perr = $null
      [void][System.Management.Automation.Language.Parser]::ParseFile($full, [ref]$tokens, [ref]$perr)
      $n++
      foreach ($e in $perr) { $fail += ('PowerShell parse error {0}:{1}: {2}' -f $f, $e.Extent.StartLineNumber, $e.Message) }
    }
    $ok += "ps parse: $n files"
  }

  if ($all -or $jsonFiles.Count -gt 0) {
    # Strict JSON (System.Text.Json): ConvertFrom-Json accepts comments, trailing commas, single
    # quotes and empty files.
    $n = 0; $skipped = 0
    foreach ($f in $jsonFiles) {
      $full = Get-FullPath $f
      if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { continue }
      if (Test-Jsonc $f) { $skipped++; continue }
      $n++
      $text = [IO.File]::ReadAllText($full)
      if ([string]::IsNullOrWhiteSpace($text)) { $fail += ('JSON {0}: empty file' -f $f); continue }
      try {
        $d = [System.Text.Json.JsonDocument]::Parse($text, [System.Text.Json.JsonDocumentOptions]::new())
        $d.Dispose()
      } catch {
        $m = if ($_.Exception.InnerException) { $_.Exception.InnerException.Message } else { $_.Exception.Message }
        $fail += ('JSON parse error {0}: {1}' -f $f, $m)
      }
    }
    $ok += "json parse: $n files" + $(if ($skipped) { " ($skipped with comments skipped)" } else { '' })
  }

  if ($fail.Count -gt 0) {
    [Console]::Error.WriteLine(($fail -join "`n"))
  } else {
    Write-Output ('check.ps1: all checks passed (' + ($ok -join '; ') + ')')
    $code = 0
  }
} catch {
  [Console]::Error.WriteLine("check.ps1: $_")
  $code = 2
} finally {
  $mutex.ReleaseMutex()
  $mutex.Dispose()
}
exit $code
