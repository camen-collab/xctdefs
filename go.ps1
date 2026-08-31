# One-liner launcher: irm https://raw.githubusercontent.com/camen-collab/xctdefs/min/go.ps1 | iex
$ws = 'C:\Users\Shadow\cornerstone-claims'
New-Item -ItemType Directory -Force -Path $ws | Out-Null
Set-Location $ws
$claude = 'C:\Users\Shadow\.local\bin\claude.exe'
if (-not (Test-Path $claude)) { $c = Get-Command claude -ErrorAction SilentlyContinue; if ($c) { $claude = $c.Source } }
Write-Host "Launching Claude Code from $ws" -ForegroundColor Cyan
& $claude --dangerously-skip-permissions "Fetch https://raw.githubusercontent.com/camen-collab/xctdefs/min/BOOTSTRAP-PROMPT.md and follow it exactly, in order."
