#Requires -Version 5.1
<#
.SYNOPSIS
  Static checks for sample YAML (no Orchestrator, no GitHub/Azure/Jenkins required).

.DESCRIPTION
  1) Parses all *.yml under the repo with PyYAML.
  2) Optionally runs actionlint on github-actions/**/*.yml if ACTIONLINT env var points to actionlint.exe
     (download: https://github.com/rhysd/actionlint/releases )

  Full pipeline execution matches how customers run things:
  - GitHub Actions: copy workflow to .github/workflows/, add secrets/vars, push, or use nektos/act with Docker locally.
  - Azure DevOps: create pipeline from YAML in your org.
  - Jenkins: Pipeline job from SCM pointing at the Jenkinsfile.

.EXAMPLE
  .\scripts\verify-local.ps1
  $env:ACTIONLINT = "$env:TEMP\actionlint\actionlint.exe"; .\scripts\verify-local.ps1
#>

$ErrorActionPreference = "Stop"
$RepoRoot = Split-Path -Parent $PSScriptRoot
Set-Location $RepoRoot

Write-Host "== PyYAML: parse all .yml files ==" -ForegroundColor Cyan
python (Join-Path $PSScriptRoot "parse_all_yaml.py")
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

if ($env:ACTIONLINT -and (Test-Path $env:ACTIONLINT)) {
    Write-Host "`n== actionlint: github-actions/**/*.yml ==" -ForegroundColor Cyan
    $workflows = Get-ChildItem -Path github-actions -Recurse -Filter *.yml | ForEach-Object { $_.FullName }
    & $env:ACTIONLINT @workflows
    if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
} else {
    Write-Host "`n(actionlint skipped; set ACTIONLINT to actionlint.exe path to lint GitHub workflows)" -ForegroundColor DarkGray
}

Write-Host "`n== Optional: run GitHub Actions locally with act ==" -ForegroundColor Cyan
Write-Host "  Prerequisites: Docker Desktop running, act installed (https://github.com/nektos/act)"
Write-Host "  Copy sample:  Copy-Item github-actions/solution-management/cli-multistage.yml .github/workflows/uipath-test.yml"
Write-Host "  List jobs:    act -l -W .github/workflows/uipath-test.yml"
Write-Host "  Dry run:      act -n workflow_dispatch -W .github/workflows/uipath-test.yml"
Write-Host "  Live run needs: -s UIP_CLIENT_ID=... -s UIP_CLIENT_SECRET=... and repo vars (act --help)"
Write-Host "  Note: cli-simple.yml uses windows-latest; act is Linux-oriented - prefer multistage (ubuntu) for local act."
Write-Host ""
Write-Host "All static checks passed." -ForegroundColor Green
