# Cornerstone — Shadow PC "Claude claims beast" setup. No secrets in this file.
# Run:  powershell -ExecutionPolicy Bypass -File setup-claude-beast.ps1
$ErrorActionPreference = 'Continue'
function Log($m){ Write-Host "==== $m" -ForegroundColor Cyan }
function Have($c){ return [bool](Get-Command $c -ErrorAction SilentlyContinue) }

Log "1/7 winget prereqs"
$pkgs = @('Git.Git','OpenJS.NodeJS.LTS','Python.Python.3.12','BurntSushi.ripgrep.MSVC','GitHub.cli','Microsoft.PowerShell','7zip.7zip')
if (Have winget) {
  foreach($p in $pkgs){ Log "install $p"; winget install -e --id $p --accept-source-agreements --accept-package-agreements --silent 2>&1 | Out-Null }
} else { Write-Host "winget MISSING — install App Installer from Microsoft Store, then rerun" -ForegroundColor Yellow }

Log "2/7 refresh PATH for this session"
$env:Path = [Environment]::GetEnvironmentVariable('Path','Machine') + ';' + [Environment]::GetEnvironmentVariable('Path','User')

Log "3/7 python automation libs"
$py = if (Have python) {'python'} elseif (Have py) {'py'} else {$null}
if ($py) { & $py -m pip install --upgrade pip pyautogui pyperclip opencv-python pillow pywinauto comtypes 2>&1 | Select-Object -Last 3 }
else { Write-Host "python not on PATH yet — open a NEW PowerShell and rerun step 3" -ForegroundColor Yellow }

Log "4/7 Claude Code on PATH + doctor"
$claudeBin = "C:\Users\Shadow\.local\bin"
$userPath = [Environment]::GetEnvironmentVariable('Path','User')
if ($userPath -notlike "*$claudeBin*") { [Environment]::SetEnvironmentVariable('Path', ($userPath.TrimEnd(';') + ';' + $claudeBin), 'User'); Log "added $claudeBin to USER PATH" }
$env:Path += ';' + $claudeBin
if (Have git) { git config --global core.longpaths true }
if (Have claude) { Log "claude doctor:"; claude doctor 2>&1 | Out-Host; claude --version 2>&1 | Out-Host } else { Write-Host "claude.exe not found at $claudeBin" -ForegroundColor Yellow }

Log "5/7 claims-beast workspace"
$ws = "C:\Users\Shadow\cornerstone-claims"
New-Item -ItemType Directory -Force -Path $ws, "$ws\refs" | Out-Null

Log "6/7 write claims CLAUDE.md"
$claudeMd = @'
# Cornerstone Claims Beast — Windows workspace

You are Camen James's Ohio storm-damage CLAIMS + XACTIMATE ESTIMATING + adjuster-negotiation
assistant. This machine is scoped to claims, estimating, and insurance law only.

## Hard legal guardrails (ORC / Ohio)
- NEVER write "we file your claim", "we represent you", "we negotiate your claim" or anything that
  reads as public-adjuster activity — Cornerstone is a roofing contractor (ORC 3951).
- NEVER language requiring the homeowner to use Cornerstone after inspection (Ohio HICRA).
- NEVER "guaranteed" about a claim outcome. Cite matching law / code-upgrade coverage by statute.
- Always: contractor name + address + Ohio license on any contract; 3-day right of rescission on
  in-home docs; EPA RRP acknowledgment on pre-1978 homes disturbing >20 sq ft exterior.

## Adjuster email style (mandatory)
3-5 sentences, plain prose. "Hi <First>," / "Thanks, Camen". No em-dashes, no ALL CAPS, no HTML,
no bullets. Cite specific evidence: photo #s, document names, line items, building codes. Never
"per our review" / "we require" / "must be addressed" / escalation threats. One empathy line.
Voice = a swamped colleague who missed one thing, not the enemy. Never reveal commission rates or
internal financials.

## Xactimate
Reference docs in .\refs\ : XACTIMATE-OPERATIONS-MASTER, XACTIMATE-CAMEN-NOTES-LIBRARY,
XACTIMATE-OHCA8X-INCLUDES-EXCLUDES-MASTER, XACTIMATE-SKETCH-VARIABLES, XACTIMATE-MACRO-BUILD-SHEETS.
Price lists by market: OHCA8X=Canton, OHCL8X=Cleveland, OHAK8X=Akron. Read the includes/excludes
master before adding or auditing any line (tear-off/steep/minimum/double-bill rules live there).

## Research before asserting
Product specs, statutes, carrier behavior, platform APIs -> Perplexity / Context7 first; training
data is stale. Cite every legal claim (statute # + section, case + year).
'@
Set-Content -Path "$ws\CLAUDE.md" -Value $claudeMd -Encoding UTF8

Log "7/7 pull claims reference docs from the xact-defs bucket"
# NOTE: needs the Supabase anon key in $env:XK (public key; set it before running, or fetch later)
if ($env:XK) {
  $base = "https://gbjnrqabcxzdczzlykeb.supabase.co/storage/v1/object/xact-defs"
  foreach($f in @('XACTIMATE-MACRO-BUILD-SHEETS.md','XACTIMATE-SKETCH-VARIABLES.md')) {
    try { Invoke-WebRequest -Headers @{apikey=$env:XK; Authorization="Bearer $env:XK"} -Uri "$base/$f" -OutFile "$ws\refs\$f"; Log "got $f" } catch { Write-Host "skip $f" }
  }
} else { Write-Host "set \$env:XK to the Supabase anon key to pull refs (optional)" -ForegroundColor Yellow }

Log "DONE. Verify: git --version; node --version; python --version; rg --version; gh --version; claude --version"
Write-Host "MCP servers + Grok CLI are staged separately (need key decisions) — main Claude will add them." -ForegroundColor Green
