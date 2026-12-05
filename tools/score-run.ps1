<#
Scores one agent run automatically and appends a row to the fitness log.
Run from the repository (or worktree) root:
  tools\run.cmd score-run -Phase P04 -Variant B -Workflow W3
Options: -Base main (branch to diff against), -LogPath <csv>
Auto score is out of 100: build 30, tests 30, report 10, no placeholders 10, no secrets 10, diff size 10.
A secret hit zeroes the score. Add your human score to the CSV afterwards (see docs/agent/EVOLVE.md).
#>
param(
    [Parameter(Mandatory = $true)][string]$Phase,
    [string]$Variant = "A",
    [string]$Workflow = "W1",
    [string]$Base = "main",
    [string]$LogPath = ""
)
$ErrorActionPreference = "Continue"

$root = (& git rev-parse --show-toplevel 2>$null)
if (-not $root) { Write-Host "Run this inside the Glance git repository." -ForegroundColor Red; exit 1 }
$root = $root.Trim()
Set-Location $root
if (-not $LogPath) { $LogPath = Join-Path (Split-Path $root -Parent) "glance-fitness-log.csv" }

# 1. Build
$sln = Get-ChildItem -Path $root -Filter *.sln -Recurse -Depth 2 -ErrorAction SilentlyContinue | Select-Object -First 1
$buildOk = $false
$passed = 0
$failed = 0
if ($null -ne $sln) {
    Write-Host ("Building " + $sln.Name + " ...")
    $buildOut = & dotnet build $sln.FullName -c Release --nologo 2>&1 | Out-String
    $buildOk = ($LASTEXITCODE -eq 0)
    if (-not $buildOk) { Write-Host "Build failed. Last lines:" -ForegroundColor Yellow; ($buildOut -split "`n" | Select-Object -Last 15) | ForEach-Object { Write-Host $_ } }

    # 2. Tests
    if ($buildOk) {
        Write-Host "Running tests ..."
        $testOut = & dotnet test $sln.FullName -c Release --no-build --nologo 2>&1 | Out-String
        foreach ($m in [regex]::Matches($testOut, 'Failed:\s+(\d+),\s+Passed:\s+(\d+)')) {
            $failed += [int]$m.Groups[1].Value
            $passed += [int]$m.Groups[2].Value
        }
    }
} else {
    Write-Host "No .sln found. Build and tests score zero." -ForegroundColor Yellow
}

# 3. Diff size against base
$changed = 0
$stat = (& git diff --shortstat "$Base...HEAD" 2>$null)
if ($stat) {
    if ($stat -match '(\d+) insertion') { $changed += [int]$Matches[1] }
    if ($stat -match '(\d+) deletion')  { $changed += [int]$Matches[1] }
}

# 4. Placeholders in shipped code (src and tests)
$placeholderHits = @()
$codeFiles = @(& git ls-files -- src tests 2>$null | Where-Object { $_ -match '\.(cs|xaml|json|xml|ps1|cmd|md)$' })
if ($codeFiles.Count -gt 0) {
    $placeholderHits = @(Select-String -Path $codeFiles -Pattern 'TODO|FIXME|NotImplementedException|lorem ipsum' -ErrorAction SilentlyContinue)
}

# 5. Secrets in any tracked text file
$secretPatterns = @(
    'AIza[0-9A-Za-z_\-]{35}',
    'ghp_[A-Za-z0-9]{36}',
    'github_pat_[A-Za-z0-9_]{20,}',
    'GOCSPX-[A-Za-z0-9_\-]{20,}',
    '-----BEGIN [A-Z ]*PRIVATE KEY-----',
    '"client_secret"\s*:\s*"[^"]+"'
)
$textFiles = @(& git ls-files 2>$null | Where-Object { $_ -match '\.(cs|csproj|json|xml|md|ps1|cmd|yml|yaml|txt|config|props|xaml|appxmanifest|js|ts)$' })
$secretHits = @()
if ($textFiles.Count -gt 0) {
    foreach ($p in $secretPatterns) {
        $secretHits += @(Select-String -Path $textFiles -Pattern $p -ErrorAction SilentlyContinue)
    }
}

# 6. Report
$reportOk = Test-Path (Join-Path $root ("docs\agent\reports\" + $Phase + ".md"))

# Score
$score = 0
if ($buildOk) { $score += 30 }
$total = $passed + $failed
if ($total -gt 0) { $score += [int][math]::Round(30 * $passed / $total) }
if ($reportOk) { $score += 10 }
if ($placeholderHits.Count -eq 0) { $score += 10 }
if ($changed -le 1500) { $score += 10 } else { $score += [int][math]::Max(0, 10 - [math]::Ceiling(($changed - 1500) / 300)) }
if ($secretHits.Count -gt 0) { $score = 0 }

# Log
if (-not (Test-Path $LogPath)) {
    Set-Content -Path $LogPath -Value "date,phase,variant,workflow,build,tests_passed,tests_failed,changed_lines,auto_score,human_score,combined,notes" -Encoding UTF8
}
$row = ("{0},{1},{2},{3},{4},{5},{6},{7},{8},,," -f (Get-Date -Format "yyyy-MM-dd HH:mm"), $Phase, $Variant, $Workflow, $buildOk, $passed, $failed, $changed, $score)
Add-Content -Path $LogPath -Value $row -Encoding UTF8

# Summary
Write-Host ""
Write-Host ("Phase " + $Phase + ", variant " + $Variant + ", workflow " + $Workflow)
Write-Host ("  Build passes:    " + $buildOk)
Write-Host ("  Tests:           " + $passed + " passed, " + $failed + " failed")
Write-Host ("  Report present:  " + $reportOk)
Write-Host ("  Placeholders:    " + $placeholderHits.Count)
Write-Host ("  Secret hits:     " + $secretHits.Count)
Write-Host ("  Changed lines:   " + $changed)
Write-Host ("  AUTO SCORE:      " + $score + " / 100") -ForegroundColor Cyan
if ($placeholderHits.Count -gt 0) {
    Write-Host "First placeholder hits:" -ForegroundColor Yellow
    $placeholderHits | Select-Object -First 10 | ForEach-Object { Write-Host ("  " + $_.Path + ":" + $_.LineNumber) }
}
if ($secretHits.Count -gt 0) {
    Write-Host "SECRET PATTERNS FOUND (file and line only; remove and rotate the key):" -ForegroundColor Red
    $secretHits | Select-Object -First 10 | ForEach-Object { Write-Host ("  " + $_.Path + ":" + $_.LineNumber) }
}
Write-Host ""
Write-Host ("Logged to " + $LogPath)
Write-Host "Add your human score (0 to 100) in the human_score column, then combined = 0.4 * auto + 0.6 * human."
if ($secretHits.Count -gt 0 -or -not $buildOk) { exit 1 }
exit 0
