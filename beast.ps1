# beast.ps1 — one-line bootstrap for the Claims Beast on the Shadow PC. Secret-free.
# Typed from the Mac through the Shadow stream ('/' and '=' cannot be typed there, hence -replace):
#   irm ('https:\\raw.githubusercontent.com\camen-collab\xctdefs\min\beast.ps1' -replace '\\',(47 -as 'char'))|iex
# Or on the VM directly:  irm https://raw.githubusercontent.com/camen-collab/xctdefs/min/beast.ps1 | iex
$ErrorActionPreference = 'Continue'
$t = Invoke-RestMethod 'https://raw.githubusercontent.com/camen-collab/xctdefs/min/TASK.md'
$k = ([regex]::Match($t,'apikey: (eyJ[A-Za-z0-9._-]+)')).Groups[1].Value
if ($k) { $env:XK = $k; [Environment]::SetEnvironmentVariable('XK',$k,'User') }
$H = @{ apikey = $env:XK; Authorization = "Bearer $env:XK" }
$dst = Join-Path $env:TEMP 'install-beast.ps1'
Invoke-WebRequest -Headers $H -Uri 'https://gbjnrqabcxzdczzlykeb.supabase.co/storage/v1/object/xact-defs/beast/install-beast.ps1' -OutFile $dst -UseBasicParsing
$pw = if (Get-Command pwsh -ErrorAction SilentlyContinue) { 'pwsh' } else { 'powershell' }
& $pw -NoProfile -ExecutionPolicy Bypass -File $dst @args
