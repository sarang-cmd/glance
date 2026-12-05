<#
Creates a git worktree for one prompt variant and writes a ready-to-paste PROMPT.md into it.
  tools\run.cmd new-variant -Phase P04 -Variant B -Workflow W3
Remove a variant's worktree and branch when done:
  tools\run.cmd new-variant -Phase P04 -Variant B -Remove
Workflow genes are in docs/agent/genes (W1 to W4).
#>
param(
    [Parameter(Mandatory = $true)][string]$Phase,
    [Parameter(Mandatory = $true)][string]$Variant,
    [string]$Workflow = "W1",
    [switch]$Remove
)
$ErrorActionPreference = "Stop"

$root = (& git rev-parse --show-toplevel).Trim()
$parent = Split-Path $root -Parent
$wtName = "glance-" + $Phase + "-" + $Variant
$wt = Join-Path $parent $wtName
$branch = "exp/" + $Phase + "-" + $Variant

if ($Remove) {
    & git worktree remove --force $wt
    & git branch -D $branch
    Write-Host ("Removed " + $wt + " and branch " + $branch)
    exit 0
}

$promptFile = Get-ChildItem -Path (Join-Path $root "docs\agent\prompts") -Filter ($Phase + "-*.md") | Select-Object -First 1
if ($null -eq $promptFile) { throw ("No prompt file found for phase " + $Phase) }
$genePath = Join-Path $root ("docs\agent\genes\workflow-" + $Workflow + ".md")
if (-not (Test-Path $genePath)) { throw ("Gene file not found: " + $genePath) }
if (Test-Path $wt) { throw ("Worktree folder already exists: " + $wt) }

& git worktree add -b $branch $wt
if ($LASTEXITCODE -ne 0) { throw "git worktree add failed" }

$text = Get-Content -Raw -Path $promptFile.FullName
$gene = (Get-Content -Raw -Path $genePath).Trim()
$replacement = "<!-- GENE:workflow -->`n" + $gene + "`n<!-- /GENE:workflow -->"
$pattern = '(?s)<!-- GENE:workflow -->.*?<!-- /GENE:workflow -->'
$evaluator = [System.Text.RegularExpressions.MatchEvaluator]{ param($m) $replacement }
$text = [regex]::Replace($text, $pattern, $evaluator)

$header = "# Session prompt: " + $Phase + ", variant " + $Variant + " (workflow " + $Workflow + ")`n`n" +
    "Follow AGENTS.md. You are working in a dedicated worktree on branch " + $branch + ". " +
    "When finished, score the run with: tools\run.cmd score-run -Phase " + $Phase + " -Variant " + $Variant + " -Workflow " + $Workflow + "`n`n---`n`n"

$out = Join-Path $wt "PROMPT.md"
Set-Content -Path $out -Value ($header + $text) -Encoding UTF8

Write-Host ""
Write-Host ("Worktree: " + $wt)
Write-Host ("Branch:   " + $branch)
Write-Host ("Prompt:   " + $out)
Write-Host "Open a new agent session in that folder and paste PROMPT.md."
exit 0
